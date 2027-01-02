//! Answers of the live pages that are ready before anyone asks: `GET /api/v1/status/live`, `GET /api/v1/ops/live`,
//! the anonymous `GET /api/v1/tasks/map`, `GET /api/v1/telemetry/events` and `GET /api/v1/telemetry/live`.
//!
//! The live status takes seconds to make and was kept for two, so nearly every poll waited for a new one. Here the server makes it
//! beside the requests, and the request takes what is there, without a reader, a thread or a turn. It still pays the limit of its
//! address. How often an answer is made depends on whether somebody asks for it and on what it costs: at most about a fifth of the
//! time goes into the live status, however many people watch.
//!
//! Only the server starts this (`spawn`, unless LIVE_AHEAD=0). Without it every route answers as before, from its handler.
use crate::{
    app::{Call, charge_address}, context::App, db::{Db, Shared}, http_boundary::Reply, http_client::Stop, http_issue_map, js, live_events, live_status, ops_live, server::Server, telemetry, util::Res,
};
use parking_lot::Mutex;
use std::{sync::{Arc, OnceLock, Weak}, time::{Duration, Instant}};
use tokio::task::{JoinHandle, spawn_blocking};

/// How an answer is kept fresh.
struct Pace {
    /// Somebody who asked this long ago is still watching.
    watched: Duration,
    /// The pause after a build is `rest` times what the build took, within these bounds.
    rest: u32,
    least: Duration,
    most: Duration,
    /// The pause while nobody watches.
    idle: Duration,
    /// An older answer is not given: the request makes its own, as without this module.
    oldest: Duration,
}
const STATUS: Pace = Pace { watched: Duration::from_secs(30), rest: 4, least: Duration::from_secs(4), most: Duration::from_secs(20), idle: Duration::from_secs(120), oldest: Duration::from_secs(150) };
const OPS: Pace = Pace { watched: Duration::from_secs(30), rest: 3, least: Duration::from_secs(3), most: Duration::from_secs(12), idle: Duration::from_secs(90), oldest: Duration::from_secs(120) };
const MAP: Pace = Pace { watched: Duration::from_secs(100), rest: 10, least: Duration::from_secs(15), most: Duration::from_secs(40), idle: Duration::from_secs(55), oldest: Duration::from_secs(75) };
const EVENTS: Pace = Pace { watched: Duration::from_secs(10), rest: 4, least: Duration::from_secs(1), most: Duration::from_secs(5), idle: Duration::from_secs(5), oldest: Duration::from_secs(15) };
/// The telemetry is counted in memory. Making its JSON for each of many viewers would still cost more than this.
const TELEMETRY_KEPT: Duration = Duration::from_millis(500);

#[derive(Default)]
struct Feed {
    asked: Option<Instant>,
    /// When the last try ended and how long it took.
    tried: Option<(Instant, Duration)>,
    /// The end of the last one that worked.
    built: Option<Instant>,
}
impl Feed {
    fn due(&self, pace: &Pace, now: Instant) -> bool {
        let Some((at, took)) = self.tried else { return true };
        let watched = self.asked.is_some_and(|a| now.duration_since(a) < pace.watched);
        now.duration_since(at) >= if watched { (took * pace.rest).clamp(pace.least, pace.most) } else { pace.idle }
    }
    fn young(&self, pace: &Pace, now: Instant) -> bool {
        self.built.is_some_and(|at| now.duration_since(at) < pace.oldest)
    }
    fn done(&mut self, started: Instant, ok: bool) {
        let now = Instant::now();
        self.tried = Some((now, now.duration_since(started)));
        if ok {
            self.built = Some(now);
        }
    }
}

#[derive(Default)]
pub struct Ahead {
    on: OnceLock<()>,
    status: Mutex<Feed>,
    ops: Mutex<Feed>,
    map: Mutex<(Feed, Option<Arc<[u8]>>)>,
    events: Mutex<(Feed, live_events::Ring)>,
    telemetry: Mutex<Option<(Instant, Arc<[u8]>)>>,
}

/// Whether background `live_ahead` pre-warming is active on this `App`.
pub fn is_active(app: &App) -> bool {
    app.state.get(Ahead::default).on.get().is_some()
}

/// The answer to a request when it is ready, with its limit paid. `None` leaves the request as it was.
pub fn at_the_door(app: &App, call: &mut Call) -> Res<Option<Reply>> {
    let path = call.route.path;
    if !matches!(path, "/api/v1/status/live" | "/api/v1/ops/live" | "/api/v1/tasks/map" | live_events::PATH | telemetry::PATH) {
        return Ok(None);
    }
    let ahead = app.state.get(Ahead::default);
    // A bearer may be free of the public limit, which only the database knows.
    if ahead.on.get().is_none() || call.c.raw.has("authorization") {
        return Ok(None);
    }
    let now = Instant::now();
    let json = |body: Arc<[u8]>| Reply { body, ..Reply::new(200, "application/json", "") }.header("cache-control", "no-store");
    let reply = match path {
        "/api/v1/status/live" => {
            let mut feed = ahead.status.lock();
            feed.asked = Some(now);
            let young = feed.young(&STATUS, now);
            drop(feed);
            // Not when the service has become better or worse since: that answer is made anew.
            live_status::ready(app).filter(|_| young).map(json)
        }
        "/api/v1/ops/live" => {
            let mut feed = ahead.ops.lock();
            feed.asked = Some(now);
            let young = feed.young(&OPS, now);
            drop(feed);
            // A Battle Station viewer also relies on warm live_status rollups.
            ahead.status.lock().asked = Some(now);
            ops_live::ready(app).filter(|_| young).map(json)
        }
        // For a signed-in person the map is their own, and a query asks for another one.
        "/api/v1/tasks/map" if !call.c.raw.has("cookie") && call.c.raw.query.is_empty() => {
            let mut map = ahead.map.lock();
            map.0.asked = Some(now);
            if map.0.young(&MAP, now) { map.1.clone().map(|b| json(b).header("vary", "Authorization, Cookie")) } else { None }
        }
        live_events::PATH => {
            let Ok(after) = live_events::after_of(&call.c) else { return Ok(None) };
            let mut events = ahead.events.lock();
            events.0.asked = Some(now);
            if events.0.young(&EVENTS, now) { Some(events.1.reply(after)) } else { None }
        }
        telemetry::PATH => {
            let mut kept = ahead.telemetry.lock();
            let body = match kept.as_ref().filter(|k| now.duration_since(k.0) < TELEMETRY_KEPT) {
                Some(k) => k.1.clone(),
                None => {
                    let body: Arc<[u8]> = js::stringify(&telemetry::body(app)).into_bytes().into();
                    *kept = Some((now, body.clone()));
                    body
                }
            };
            Some(json(body))
        }
        _ => None,
    };
    if reply.is_some() {
        charge_address(app, &mut call.c)?;
    }
    Ok(reply)
}

/// How often the loops look whether something is due. Each look costs nothing.
const LOOK: Duration = Duration::from_millis(250);

/// Starts the two loops: events over a connection of their own, so that they never wait for a slow read, and the heavy answers.
pub fn spawn(server: &Arc<Server>, events_reader: Shared, stop: &Stop) -> Vec<JoinHandle<()>> {
    let ahead = server.app.state.get(Ahead::default);
    let _ = ahead.on.set(());
    let run = |reader: Option<Shared>| {
        let (ahead, server, stop): (_, Weak<Server>, _) = (ahead.clone(), Arc::downgrade(server), stop.clone());
        tokio::spawn(async move {
            loop {
                tokio::select! { biased; () = stop.wait() => return, () = tokio::time::sleep(LOOK) => {} }
                let Some(server) = server.upgrade() else { return };
                let now = Instant::now();
                match &reader {
                    Some(reader) => if ahead.events.lock().0.due(&EVENTS, now) { build_events(&server, &ahead, reader).await },
                    None => {
                        if ahead.status.lock().due(&STATUS, now) { build_status(&server, &ahead).await }
                        if ahead.ops.lock().due(&OPS, now) { build_ops(&server, &ahead).await }
                        if ahead.map.lock().0.due(&MAP, now) { build_map(&server, &ahead).await }
                    }
                }
            }
        })
    };
    vec![run(Some(events_reader)), run(None)]
}

async fn build_events(server: &Arc<Server>, ahead: &Arc<Ahead>, reader: &Shared) {
    let Some(active) = server.working() else { return };
    let (server, ahead, reader) = (server.clone(), ahead.clone(), reader.clone());
    let _ = spawn_blocking(move || {
        let _active = active;
        let started = Instant::now();
        let after = ahead.events.lock().1.latest();
        let ctx = server.app.ctx(Db::hold_reader(&reader));
        let new = live_events::read(&ctx, after);
        let now = ctx.now();
        drop(ctx);
        let mut events = ahead.events.lock();
        let ok = new.map(|new| events.1.add(new, now)).is_ok();
        events.0.done(started, ok);
    }).await;
}

async fn build_status(server: &Arc<Server>, ahead: &Arc<Ahead>) {
    let ahead = ahead.clone();
    server.on_reader(move |ctx| {
        let started = Instant::now();
        let ok = live_status::live_status_bytes(ctx).is_ok();
        ahead.status.lock().done(started, ok);
    }).await;
}

async fn build_ops(server: &Arc<Server>, ahead: &Arc<Ahead>) {
    let ahead = ahead.clone();
    server.on_reader(move |ctx| {
        let started = Instant::now();
        let ok = ops_live::ops_live_bytes(ctx).is_ok();
        ahead.ops.lock().done(started, ok);
    }).await;
}

async fn build_map(server: &Arc<Server>, ahead: &Arc<Ahead>) {
    let ahead = ahead.clone();
    server.on_reader(move |ctx| {
        let started = Instant::now();
        let body = http_issue_map::anonymous_map(ctx);
        let mut map = ahead.map.lock();
        let ok = body.map(|b| map.1 = Some(b)).is_ok();
        map.0.done(started, ok);
    }).await;
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn rests_in_proportion_to_the_work_and_longer_when_nobody_watches() {
        let now = Instant::now();
        let ago = |s: u64| now.checked_sub(Duration::from_secs(s)).unwrap();
        let feed = |asked: Option<u64>, ended: u64, took: u64| Feed { asked: asked.map(ago), tried: Some((ago(ended), Duration::from_secs(took))), built: None };
        assert!(Feed::default().due(&STATUS, now));
        // A build of 4 s rests 16 s while somebody watches, and one of 30 s no more than 20 s.
        assert!(!feed(Some(1), 15, 4).due(&STATUS, now) && feed(Some(1), 16, 4).due(&STATUS, now));
        assert!(feed(Some(1), 20, 30).due(&STATUS, now));
        // A quick one rests 4 s all the same.
        assert!(!feed(Some(1), 3, 0).due(&STATUS, now) && feed(Some(1), 4, 0).due(&STATUS, now));
        for asked in [None, Some(31)] {
            assert!(!feed(asked, 119, 4).due(&STATUS, now) && feed(asked, 120, 4).due(&STATUS, now));
        }
        // What is made while nobody watches is young enough to be given.
        for p in [STATUS, OPS, MAP, EVENTS] {
            assert!(p.idle < p.oldest && p.most < p.oldest);
        }
    }
}
