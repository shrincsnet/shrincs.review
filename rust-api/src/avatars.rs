//! Profile pictures from our own address (GET /api/v1/avatars/<GitHub user ID>), so that a page shows them under the site's
//! `img-src 'self'` and GitHub learns nothing about who looks at it.
//!
//! It is no proxy: the only thing a caller chooses is a number, and only the number of somebody in `people` is asked for, at one
//! fixed host. What comes back must be a small PNG, JPEG, GIF or WebP by its own first bytes. Everything else is a 404, and the
//! page shows initials.
use crate::{
    app::{Call, Lane, Route, addr_key_of, plain}, context::{App, Ctx}, http_boundary::{Reply, TaskRequest}, latch::OneMaker, util::{Ms, Res},
};
use base64::{Engine, engine::general_purpose::STANDARD};
use parking_lot::Mutex;
use serde_json::{Value, json};
use std::{collections::{HashMap, VecDeque}, sync::Arc};

const PATH: &str = "/api/v1/avatars/:id";
pub const ROUTES: &[Route] = &[plain("GET", PATH, Lane::Read, avatar)];

/// The largest picture that is accepted. GitHub's of 80 pixels have 2 to 15 kB.
pub const MAX_BYTES: usize = 64 * 1024;
const KEPT_BYTES: usize = 16 * 1024 * 1024;
const KEPT: usize = 4_000;
const FRESH: Ms = 24 * 3_600_000;
/// After a failure, and for somebody without a picture.
const AGAIN: Ms = 10 * 60_000;
/// A page of faces is not a page of reads, so they have a bucket of their own.
const PER_MINUTE: f64 = 300.0;
/// Pictures fetched at once. Others wait without a thread or a reader, and two requests for one person fetch it once.
const AT_ONCE: usize = 8;

#[derive(Clone)]
struct Picture {
    kind: &'static str,
    body: Arc<[u8]>,
}
#[derive(Default)]
struct Kept {
    by_id: HashMap<i64, (Ms, Option<Picture>)>,
    /// Oldest first.
    order: VecDeque<i64>,
    bytes: usize,
}
impl Kept {
    fn get(&self, id: i64, now: Ms) -> Option<Option<Picture>> {
        let (at, p) = self.by_id.get(&id)?;
        (0..if p.is_some() { FRESH } else { AGAIN }).contains(&(now - at)).then(|| p.clone())
    }
    fn put(&mut self, id: i64, now: Ms, p: Option<Picture>) {
        self.drop(id);
        self.bytes += p.as_ref().map_or(0, |p| p.body.len());
        self.by_id.insert(id, (now, p));
        self.order.push_back(id);
        while self.bytes > KEPT_BYTES || self.order.len() > KEPT {
            let Some(oldest) = self.order.front().copied() else { break };
            self.drop(oldest);
        }
    }
    fn drop(&mut self, id: i64) {
        if let Some((_, p)) = self.by_id.remove(&id) {
            self.bytes -= p.map_or(0, |p| p.body.len());
            self.order.retain(|o| *o != id);
        }
    }
}
#[derive(Default)]
struct Avatars {
    kept: Mutex<Kept>,
    makers: [OneMaker; AT_ONCE],
}

fn id_of(c: &TaskRequest) -> Option<i64> {
    let id = c.param("id");
    (id.len() <= 12 && !id.starts_with('0') && id.bytes().all(|b| b.is_ascii_digit())).then(|| id.parse().ok()).flatten()
}

fn charge(app: &App, c: &TaskRequest) -> Res {
    let key = format!("avatar:{}", addr_key_of(&app.secrets.read(), c.header("x-forwarded-for").as_deref()));
    app.ip_limiter.lock().take(&key, PER_MINUTE, PER_MINUTE / 60_000.0, app.host.now(), "avatars")
}

/// Takes the limit, and answers from memory without a reader.
pub fn at_the_door(app: &App, call: &mut Call) -> Res<Option<Reply>> {
    if call.route.path != PATH {
        return Ok(None);
    }
    charge(app, &call.c)?;
    call.c.charged = true;
    let Some(id) = id_of(&call.c) else { return Ok(Some(reply(None))) };
    Ok(app.state.get(Avatars::default).kept.lock().get(id, app.host.now()).map(reply))
}

fn avatar(ctx: &Ctx, c: &TaskRequest) -> Res<Reply> {
    if !c.charged {
        charge(&ctx.app, c)?;
    }
    let Some(id) = id_of(c) else { return Ok(reply(None)) };
    // Not kept: the number may become somebody's.
    if ctx.db.get::<i64>("SELECT 1 FROM people WHERE id = ?", [id])?.is_none() {
        return Ok(reply(None));
    }
    let avatars = ctx.app.state.get(Avatars::default);
    let kept = || avatars.kept.lock().get(id, ctx.now());
    avatars.makers[id as usize % AT_ONCE].get_once(ctx, "avatar", kept, || {
        let answer = ctx.try_call("avatars", "get", &[json!(id)])?;
        let picture = answer.ok().and_then(|v| picture(STANDARD.decode(v.as_str()?).ok()?));
        avatars.kept.lock().put(id, ctx.now(), picture.clone());
        Ok(picture)
    }).map(reply)
}

fn picture(body: Vec<u8>) -> Option<Picture> {
    let kind = match body.as_slice() {
        b if b.len() > MAX_BYTES => return None,
        [0x89, b'P', b'N', b'G', b'\r', b'\n', 0x1a, b'\n', ..] => "image/png",
        [0xff, 0xd8, 0xff, ..] => "image/jpeg",
        [b'G', b'I', b'F', b'8', b'7' | b'9', b'a', ..] => "image/gif",
        [b'R', b'I', b'F', b'F', _, _, _, _, b'W', b'E', b'B', b'P', ..] => "image/webp",
        _ => return None,
    };
    Some(Picture { kind, body: body.into() })
}

/// `nosniff` comes with every answer (`response_headers`).
fn reply(p: Option<Picture>) -> Reply {
    match p {
        Some(p) => Reply { body: p.body, ..Reply::new(200, p.kind, "") }.header("cache-control", "public, max-age=86400, stale-while-revalidate=604800").header("content-security-policy", "default-src 'none'; sandbox"),
        None => Reply::json(404, &json!({ "error": "not-found" })).header("cache-control", "public, max-age=300"),
    }
}

/// The answer of the client: the bytes in base64.
pub fn encoded(body: &[u8]) -> Value {
    STANDARD.encode(body).into()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn takes_small_pictures_only() {
        let png = b"\x89PNG\r\n\x1a\nrest".to_vec();
        assert_eq!(picture(png.clone()).unwrap().kind, "image/png");
        assert_eq!(picture(b"\xff\xd8\xff\xe0".to_vec()).unwrap().kind, "image/jpeg");
        assert_eq!(picture(b"GIF89a".to_vec()).unwrap().kind, "image/gif");
        assert_eq!(picture(b"RIFF\0\0\0\0WEBPVP8 ".to_vec()).unwrap().kind, "image/webp");
        for bad in [&b""[..], b"<svg xmlns='http://www.w3.org/2000/svg'/>", b"<!doctype html>", b"RIFF\0\0\0\0WAVE"] {
            assert!(picture(bad.to_vec()).is_none());
        }
        assert!(picture([png, vec![0; MAX_BYTES]].concat()).is_none());
    }

    #[test]
    fn keeps_a_bounded_number_of_bytes() {
        let mut k = Kept::default();
        let big = || Some(Picture { kind: "image/png", body: vec![0; MAX_BYTES].into() });
        for id in 0..300 {
            k.put(id, 1_000, big());
        }
        assert_eq!((k.bytes, k.by_id.len(), k.order.len()), (KEPT_BYTES, 256, 256));
        assert!(k.get(43, 1_000).is_none() && k.get(44, 1_000).is_some());
        k.put(299, 1_000, None);
        assert_eq!(k.bytes, KEPT_BYTES - MAX_BYTES);
        // A failure is tried again after ten minutes, a picture after a day.
        assert!(k.get(299, 1_000 + AGAIN).is_none() && k.get(298, 1_000 + AGAIN).is_some() && k.get(298, 1_000 + FRESH).is_none());
    }
}
