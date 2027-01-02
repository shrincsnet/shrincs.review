//! The newest entries of the public audit log for the live pages (GET /api/v1/telemetry/events?after=<seq>): the same fields as
//! `recent_events` of the live status, and for what happened to a lease also its task, title, topic and holder, all of which
//! `GET /api/v1/leases` and the task search show too. A title that a contributor wrote is in an envelope, as everywhere. So a page
//! can draw an event when it arrives, without another request.
use crate::{
    app::{Lane, Route, plain, public_read}, context::Ctx, http_boundary::{Reply, TaskRequest}, issue_map::{add_known_sublayers, known_title}, js, live_status::audit_events,
    snapshot::{LeaseSelection, read_leases}, util::{Ms, Res, invalid},
};
use serde_json::{Value, json};
use std::collections::VecDeque;

pub const PATH: &str = "/api/v1/telemetry/events";
pub const ROUTES: &[Route] = &[plain("GET", PATH, Lane::Read, events)];

/// Entries kept, and given to a caller that is behind.
const KEPT: usize = 200;
/// Entries given to a caller that names no `after`.
const FIRST: usize = 40;
const LEASE_FIELDS: [&str; 11] = ["id", "task", "title", "sublayer", "kind", "holder", "holder_login", "agent_declared", "state", "issued_at", "last_heartbeat_at"];
/// What a page shows of a lease. A heartbeat is not in the audit log.
const LEASE_OPS: [&str; 7] = ["lease.issue", "lease.fulfill", "lease.submission", "lease.release", "lease.expire", "lease.checkpoint", "lease.note"];

/// The value of `after`: a whole number, or nothing.
pub fn after_of(c: &TaskRequest) -> Res<Option<i64>> {
    match c.query("after").filter(|a| !a.is_empty()) {
        None => Ok(None),
        Some(a) if a.len() <= 15 && a.bytes().all(|b| b.is_ascii_digit()) => Ok(a.parse().ok()),
        Some(_) => invalid("after: must be a whole number"),
    }
}

/// Without the prepared answers (`live_ahead`) the handler reads the same from the database.
fn events(ctx: &Ctx, c: &TaskRequest) -> Res<Reply> {
    public_read(ctx, c)?;
    let after = after_of(c)?;
    let mut ring = Ring::default();
    ring.add(read(ctx, None)?, ctx.now());
    Ok(ring.reply(after))
}

/// The entries after `after`, at most the newest `KEPT`, oldest first.
pub fn read(ctx: &Ctx, after: Option<i64>) -> Res<Vec<Value>> {
    let mut rows = audit_events(ctx, after.unwrap_or(0), KEPT)?;
    rows.reverse();
    for e in &mut rows {
        if !e["op"].as_str().is_some_and(|op| LEASE_OPS.contains(&op)) {
            continue;
        }
        let id = e["object"].as_str().unwrap_or("").to_owned();
        let mut leases = json!(read_leases(ctx, LeaseSelection::Id(&id))?);
        add_known_sublayers(ctx, &mut leases);
        if let Some(lease) = leases.get_mut(0) {
            if let Some(title) = lease["task"].as_str().and_then(|t| known_title(ctx, t)) {
                lease["title"] = title;
            }
            e["lease"] = LEASE_FIELDS.iter().filter_map(|k| Some(((*k).to_owned(), lease.get(*k).filter(|v| !v.is_null())?.clone()))).collect::<serde_json::Map<_, _>>().into();
        }
    }
    Ok(rows)
}

#[derive(Default)]
pub struct Ring {
    /// With their JSON, oldest first.
    events: VecDeque<(i64, String)>,
    at: Ms,
}
impl Ring {
    pub fn latest(&self) -> Option<i64> {
        self.events.back().map(|e| e.0)
    }
    /// `at`: when the log was read. A page sees from it that the events are not live any more.
    pub fn add(&mut self, new: Vec<Value>, at: Ms) {
        self.at = at;
        self.events.extend(new.into_iter().filter_map(|e| Some((e["seq"].as_i64()?, js::stringify(&e)))));
        let over = self.events.len().saturating_sub(KEPT);
        self.events.drain(..over);
    }
    /// `complete` is false when there may be entries between `after` and the first one given.
    pub fn reply(&self, after: Option<i64>) -> Reply {
        let (first, latest) = (self.events.front().map_or(0, |e| e.0), self.latest().unwrap_or(0));
        // A number past the end is not of this log, and gets what a new caller gets.
        let known = after.filter(|a| *a <= latest);
        let from = known.map_or_else(|| self.events.len().saturating_sub(FIRST), |a| self.events.partition_point(|e| e.0 <= a));
        let complete = known.is_some_and(|a| a + 1 >= first);
        let list: Vec<&str> = self.events.range(from..).map(|e| e.1.as_str()).collect();
        let head = js::stringify(&json!({ "schema": "shrincs-live-events/1", "generated_at": js::iso(self.at), "latest_seq": latest, "complete": complete }));
        Reply::new(200, "application/json", format!("{},\"events\":[{}]}}", head.trim_end_matches('}'), list.join(","))).header("cache-control", "no-store")
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn given(r: &Ring, after: Option<i64>) -> (Vec<i64>, bool) {
        let v: Value = serde_json::from_slice(&r.reply(after).body).unwrap();
        (v["events"].as_array().unwrap().iter().map(|e| e["seq"].as_i64().unwrap()).collect(), v["complete"].as_bool().unwrap())
    }

    #[test]
    fn gives_what_is_new_and_says_when_something_is_missing() {
        let mut r = Ring::default();
        assert_eq!(given(&r, None), (vec![], false));
        r.add((1..=500).map(|n| json!({ "seq": n })).collect(), 1);
        assert_eq!((r.events.len(), r.latest()), (KEPT, Some(500)));
        assert_eq!(given(&r, Some(498)), (vec![499, 500], true));
        assert_eq!(given(&r, Some(500)), (vec![], true));
        assert_eq!(given(&r, Some(300)).0.len(), 200);
        assert!(given(&r, Some(300)).1 && !given(&r, Some(299)).1);
        // Nobody behind, and somebody from another log.
        assert_eq!(given(&r, None).0.len(), FIRST);
        assert_eq!(given(&r, Some(900)).0, (461..=500).collect::<Vec<_>>());
    }
}
