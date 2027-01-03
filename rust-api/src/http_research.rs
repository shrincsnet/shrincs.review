//! The seam to the separate proof research service. Off unless `INTERNAL_HMAC_KEY_RESEARCH` is set: without it these routes do
//! not exist. That key opens the two `/internal/research/*` routes and nothing else, and no other key opens them.
//!
//! - `GET /api/v1/me/research-ticket` gives a signed-in contributor a short-lived ticket that names them to the service.
//! - `POST /internal/research/standing` says who may take part.
//! - `POST /internal/research/credit` posts capped credit, once per award.
use crate::{
    app::{Lane, Route, plain, require_auth}, auth::PATRON_BOT_CHANNEL, checker::internal_hmac::{RequestBinding, verify_internal}, context::Ctx, controls::{is_paused, mode},
    http_boundary::{PUBLIC_BODY_LIMIT, Reply, TaskRequest, attempt, parse_json_object, read_body}, http_internal::hmac_headers, js::{self, Ms},
    leases::{blocking_obligations, org_admin_entry}, linked_accounts::{LinkedAccounts, linked_accounts}, ops::{LedgerInput, ledger_batch, record_delivery},
    people::{PersonRow, effective_tier, is_conflicted, on_probation, person_row, with_exception}, throughput::is_schnitzel,
    util::{ApiError, Category, Object, Res, fail, hmac_hex, invalid, not_found, tier_rank},
};
use rusqlite::params;
use serde::Deserialize;
use serde_json::{Value, json};
use std::collections::BTreeSet;

/// The ledger event of research credit. It counts neither for tiers (`people.rs`) nor for prizes (site `leaderboard-telemetry.ts`).
pub const EVENT: &str = "research-proof-accepted";
const ACTOR: &str = "system:research";
pub const TICKET_PATH: &str = "/api/v1/me/research-ticket";
const STANDING_PATH: &str = "/internal/research/standing";
const CREDIT_PATH: &str = "/internal/research/credit";
const TICKET_S: i64 = 600;
const MAX_PEOPLE: usize = 50;
const MAX_AWARDS: usize = 20;

pub const ROUTES: &[Route] = &[
    plain("GET", TICKET_PATH, Lane::Try, ticket),
    plain("POST", STANDING_PATH, Lane::Read, standing),
    plain("POST", CREDIT_PATH, Lane::Write, credit),
];

/// Settings of the seam. Amounts are centipoints.
#[derive(Clone, Deserialize)]
#[serde(rename_all = "camelCase", default)]
pub struct SeamConfig {
    pub key: String,
    /// All research credit ever posted. 0, the default, posts nothing.
    pub budget: i64,
    pub max_award: i64,
    /// All research credit posted in one UTC day.
    pub per_day: i64,
}

impl Default for SeamConfig {
    fn default() -> Self {
        SeamConfig { key: String::new(), budget: 0, max_award: 60_000, per_day: 150_000 }
    }
}

impl std::fmt::Debug for SeamConfig {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        f.debug_struct("SeamConfig").field("budget", &self.budget).field("max_award", &self.max_award).field("per_day", &self.per_day).finish_non_exhaustive()
    }
}

pub fn is_route(path: &str) -> bool {
    path == TICKET_PATH || is_signed(path)
}
pub fn is_signed(path: &str) -> bool {
    matches!(path, STANDING_PATH | CREDIT_PATH)
}

fn config(ctx: &Ctx) -> Res<&SeamConfig> {
    ctx.config.research.as_ref().ok_or_else(|| not_found("route"))
}

/// The delivery ID of a request signed with the seam's key.
pub fn verify(cfg: Option<&SeamConfig>, now: Ms, c: &TaskRequest, body: &str) -> Res<String> {
    let cfg = cfg.ok_or_else(|| not_found("route"))?;
    let bound = RequestBinding { method: &c.raw.method, path_with_query: &c.raw_path_with_query() };
    verify_internal(&cfg.key, &hmac_headers(c), body, now, Some(bound)).map(str::to_owned).map_err(|r| ApiError::new(Category::Unauthenticated, r).into())
}

fn signed_body(ctx: &Ctx, c: &TaskRequest) -> Res<(String, Object)> {
    let raw = read_body(c, PUBLIC_BODY_LIMIT)?;
    let delivery = verify(ctx.config.research.as_ref(), ctx.now(), c, &raw)?;
    Ok((delivery, parse_json_object(&raw)?))
}

/// `rt1.<person>.<expiry>.<nonce>.<mac>`, under a key derived from the seam's.
pub fn make_ticket(key: &str, person: i64, expires: i64, nonce: &str) -> String {
    let body = format!("rt1.{person}.{expires}.{nonce}");
    let mac = hmac_hex(&hmac_hex(key, "research-ticket/1"), body.as_str());
    format!("{body}.{mac}")
}

fn ticket(ctx: &Ctx, c: &TaskRequest) -> Res<Reply> {
    let cfg = config(ctx)?;
    let a = attempt(require_auth(ctx, c))?;
    if a.via_cookie || a.session.role == "orchestrator" || !matches!(a.session.channel.as_str(), "device" | PATRON_BOT_CHANNEL) {
        return fail(Category::NotEligible, "device-session-required");
    }
    if !c.charged {
        ctx.app.limiter.lock().take(&format!("research-ticket:{}", a.person), 10.0, 10.0 / 60_000.0, ctx.now(), "research-tickets")?;
    }
    if let Some(reason) = attempt(person(ctx, a.person).and_then(|p| refusal(ctx, p.as_ref())))? {
        return fail(if reason == "paused" { Category::Paused } else { Category::NotEligible }, reason);
    }
    let expires = ctx.now() / 1000 + TICKET_S;
    Ok(Reply::json_reply(&json!({ "ticket": make_ticket(&cfg.key, a.person, expires, &ctx.random_token(16)), "expires": expires })))
}

fn person(ctx: &Ctx, id: i64) -> Res<Option<PersonRow>> {
    person_row(ctx, id)?.map(|p| with_exception(ctx, p)).transpose()
}

/// A global pause, the degraded mode, or `ctl control pause scope=kind:research`.
fn paused(ctx: &Ctx) -> Res<bool> {
    Ok(matches!(mode(ctx)?.as_str(), "paused" | "degraded-no-leases") || is_paused(ctx, "research", "research")?)
}

fn suspended(p: &PersonRow) -> bool {
    p.suspended_reason.as_deref().is_some_and(|r| !r.is_empty())
}

fn org_admin(ctx: &Ctx, p: &PersonRow) -> bool {
    ctx.policy.on(&["leases", "refuse_org_admin_claims"]) && org_admin_entry(ctx, p).is_some()
}

/// Why this person may not take part now. The same gates as a lease, without its cooldown, review debt and lease counts.
fn refusal(ctx: &Ctx, p: Option<&PersonRow>) -> Res<Option<&'static str>> {
    let Some(p) = p else { return Ok(Some("unknown-person")) };
    Ok(if suspended(p) {
        Some("account-suspended")
    } else if org_admin(ctx, p) {
        Some("org-admin-account")
    } else if paused(ctx)? {
        Some("paused")
    } else if tier_rank(effective_tier(ctx, p)) < 1 && !is_conflicted(ctx, p)? {
        Some("tier")
    } else if on_probation(ctx, p)? {
        Some("probation")
    } else if !is_schnitzel(ctx, p.id)? && blocking_obligations(ctx, p.id)?.iter().any(|i| i.blocks_leasing) {
        Some("attention-required")
    } else {
        None
    })
}

/// Accounts that ever held a patron-bot session. They are funded and earn no research credit.
fn funded(ctx: &Ctx) -> Res<BTreeSet<i64>> {
    let ids = ctx.db.all::<Option<i64>>("SELECT DISTINCT json_extract(data, '$.person_id') FROM audit WHERE op = 'auth.patron_bot.mint_session'", [])?;
    Ok(ids.into_iter().flatten().collect())
}

/// The lowest ID among everybody linked to `id`, directly or through others.
fn group(links: &LinkedAccounts, id: i64) -> i64 {
    let (mut seen, mut todo) = (BTreeSet::from([id]), vec![id]);
    while let Some(x) = todo.pop() {
        for y in links.peers_of(x) {
            if seen.insert(y) {
                todo.push(y);
            }
        }
    }
    seen.first().copied().unwrap_or(id)
}

fn list<'a>(body: &'a Object, name: &str, max: usize) -> Res<&'a Vec<Value>> {
    match body.get(name).and_then(Value::as_array) {
        Some(l) if !l.is_empty() && l.len() <= max => Ok(l),
        _ => invalid(format!("{name}: 1 to {max} entries")),
    }
}

fn standing(ctx: &Ctx, c: &TaskRequest) -> Res<Reply> {
    let (_, body) = signed_body(ctx, c)?;
    let Some(ids) = list(&body, "people", MAX_PEOPLE)?.iter().map(Value::as_i64).collect::<Option<Vec<i64>>>() else { return invalid("people: integer IDs") };
    let out = attempt((|| {
        let (links, funded) = (linked_accounts(ctx, ctx.repo.as_deref())?, funded(ctx)?);
        ids.into_iter().map(|id| {
            let p = person(ctx, id)?;
            let reason = refusal(ctx, p.as_ref())?;
            let tier = p.as_ref().map_or("T0", |p| effective_tier(ctx, p));
            Ok(json!({ "person": id, "eligible": reason.is_none(), "reason": reason, "tier": tier, "group": group(&links, id), "funded": funded.contains(&id) }))
        }).collect::<Res<Vec<Value>>>()
    })())?;
    Ok(Reply::json_reply(&json!({ "people": out })))
}

fn award_id(v: &Value) -> Option<&str> {
    v.get("id")?.as_str().filter(|s| (1..=80).contains(&s.len()) && s.bytes().all(|b| matches!(b, b'a'..=b'z' | b'0'..=b'9' | b'.' | b'_' | b'-')))
}

fn answer(id: &Value, status: &str, seq: Option<i64>, reason: Option<&str>) -> Value {
    json!({ "id": id, "status": status, "seq": seq, "reason": reason })
}

/// `posted`, `duplicate` and `refused` are final. `deferred` asks the caller to try again later.
fn credit(ctx: &Ctx, c: &TaskRequest) -> Res<Reply> {
    let cfg = config(ctx)?;
    let (delivery, body) = signed_body(ctx, c)?;
    let awards = list(&body, "awards", MAX_AWARDS)?;
    let rid = format!("delivery:research-{delivery}");
    let results = attempt(ledger_batch(ctx, &rid, |batch| {
        // A namespace of its own, so that this key cannot use up the delivery IDs of other callers.
        record_delivery(ctx, &format!("research:{delivery}"))?;
        let (paused, funded) = (paused(ctx)?, funded(ctx)?);
        let mut total = ctx.db.count("SELECT SUM(centipoints) FROM ledger WHERE event = ?", [EVENT])?;
        let mut today = ctx.db.count("SELECT SUM(centipoints) FROM ledger WHERE event = ? AND at >= ?", [EVENT, &js::utc_day(ctx.now())])?;
        let mut out = vec![];
        for a in awards {
            let id = a.get("id").cloned().unwrap_or_default();
            let refuse = |r: &str| answer(&id, "refused", None, Some(r));
            let defer = |r: &str| answer(&id, "deferred", None, Some(r));
            let (Some(name), Some(who), Some(cp)) = (award_id(a), a.get("person").and_then(Value::as_i64), a.get("centipoints").and_then(Value::as_i64)) else {
                out.push(refuse("invalid"));
                continue;
            };
            if cp <= 0 {
                out.push(refuse("invalid"));
                continue;
            }
            let subject = format!("research:{name}");
            if let Some((seq, p0, cp0)) = ctx.db.get::<(i64, i64, i64)>("SELECT seq, person, centipoints FROM ledger WHERE event = ? AND subject = ?", params![EVENT, subject])? {
                out.push(if (p0, cp0) == (who, cp) { answer(&id, "duplicate", Some(seq), None) } else { refuse("conflict") });
                continue;
            }
            let Some(p) = person_row(ctx, who)? else {
                out.push(refuse("unknown-person"));
                continue;
            };
            let held = if funded.contains(&who) {
                Some(refuse("funded"))
            } else if org_admin(ctx, &p) {
                Some(refuse("org-admin-account"))
            } else if paused {
                Some(defer("paused"))
            } else if suspended(&p) {
                Some(defer("account-suspended"))
            } else if cp > cfg.max_award {
                Some(defer("over-award-cap"))
            } else if cp > cfg.budget.saturating_sub(total) {
                Some(defer("budget"))
            } else if cp > cfg.per_day.saturating_sub(today) {
                Some(defer("daily-cap"))
            } else {
                None
            };
            if let Some(r) = held {
                out.push(r);
                continue;
            }
            let e = LedgerInput { person: who, centipoints: cp as f64, event: EVENT.into(), subject, ..Default::default() };
            let seq = batch.post(ctx, &e, ACTOR, &rid, None)?;
            (total, today) = (total + cp, today + cp);
            out.push(answer(&id, "posted", Some(seq), None));
        }
        Ok(out)
    }))?;
    Ok(Reply::json_reply(&json!({ "results": results })))
}
