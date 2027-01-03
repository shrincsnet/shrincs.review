//! The seam to the proof research service: off by default, its own key, standing and capped credit.
mod common;
use common::{NOW, api::{Api, Signed, Who}, checkout};
use serde_json::{Value, json};
use shrincs_api::{
    api_config::{Env, load_api_config}, auth::mint_patron_bot_session, checker::model::Member, context::Ctx, controls::{delete_control, set_control}, db::Db,
    http_research::{EVENT, SeamConfig, make_ticket}, ops::{LedgerInput, post_ledger, reverse_ledger}, people::project_inputs,
};
use std::sync::{Arc, atomic::{AtomicUsize, Ordering}};

const KEY: &str = "research-test-key-0123456789abcdef";
const TICKET: &str = "/api/v1/me/research-ticket";
const STANDING: &str = "/internal/research/standing";
const CREDIT: &str = "/internal/research/credit";
const A: i64 = 9_600_001;
const B: i64 = 9_600_002;
const BOT: i64 = 9_600_003;

fn configure(api: &Api, budget: i64) {
    Arc::make_mut(&mut *api.env.app.config.write()).research = Some(SeamConfig { key: KEY.into(), budget, max_award: 1000, per_day: 1500 });
}
fn on() -> Api {
    let api = Api::new();
    configure(&api, 2500);
    api
}
fn ctx(api: &Api) -> Ctx {
    api.env.app.ctx(Db::hold(&api.env.db))
}
fn call_with(api: &Api, key: &str, path: &str, body: Value) -> (u16, Value) {
    static N: AtomicUsize = AtomicUsize::new(0);
    let delivery = format!("d{}", N.fetch_add(1, Ordering::Relaxed));
    api.signed(&Signed { key, delivery: &delivery, seconds: 0, path, body: &body.to_string(), signed_path: None, signed_body: None })
}
fn standing(api: &Api, id: i64) -> Value {
    let (status, body) = call_with(api, KEY, STANDING, json!({ "people": [id] }));
    assert_eq!(status, 200, "{body}");
    body["people"][0].clone()
}
fn award(id: &str, person: i64, cp: i64) -> Value {
    json!({ "id": id, "person": person, "centipoints": cp })
}
fn credit(api: &Api, awards: Vec<Value>) -> Vec<Value> {
    let (status, body) = call_with(api, KEY, CREDIT, json!({ "awards": awards }));
    assert_eq!(status, 200, "{body}");
    body["results"].as_array().unwrap().clone()
}
fn outcome(r: &Value) -> String {
    match r["reason"].as_str() { Some(why) => format!("{}:{why}", r["status"].as_str().unwrap()), None => r["status"].as_str().unwrap().into() }
}
fn one(api: &Api, id: &str, person: i64, cp: i64) -> String {
    outcome(&credit(api, vec![award(id, person, cp)])[0])
}
fn sql(api: &Api, q: &str) {
    Db::hold(&api.env.db).run(q, []).unwrap();
}

#[test]
fn routes_are_absent_until_configured() {
    let api = Api::new();
    let who = api.sign_in(A);
    assert_eq!(api.get(&who, TICKET).0, 404);
    for path in [STANDING, CREDIT] {
        assert_eq!(call_with(&api, KEY, path, json!({})).0, 404);
        assert_eq!(call_with(&api, "hmac", path, json!({})).0, 404);
    }
}

#[test]
fn only_its_own_key_opens_it_and_that_key_opens_nothing_else() {
    let api = on();
    for path in [STANDING, CREDIT] {
        assert_eq!(call_with(&api, "hmac", path, json!({})).0, 401);
        assert_eq!(api.ask(&Who::Nobody, "POST", path, json!({})).0, 401);
        assert_eq!(call_with(&api, KEY, path, json!({})).0, 400);
    }
    assert_eq!(call_with(&api, KEY, "/internal/events", json!({ "type": "push" })).0, 401);
    assert_eq!(call_with(&api, KEY, "/internal/quotas/consume", json!({ "job_id": "j", "person": 1 })).0, 401);
    let body = json!({ "people": [A] }).to_string();
    let moved = Signed { key: KEY, delivery: "x1", seconds: 0, path: CREDIT, body: &body, signed_path: Some(STANDING), signed_body: None };
    assert_eq!(api.signed(&moved).0, 401);
    let body = json!({ "awards": [award("a", A, 1)] }).to_string();
    let twice = Signed { key: KEY, delivery: "x2", seconds: 0, path: CREDIT, body: &body, signed_path: None, signed_body: None };
    assert_eq!(api.signed(&twice).0, 200);
    assert_eq!(api.signed(&twice).0, 409);
    assert_eq!(api.count("SELECT COUNT(*) FROM deliveries WHERE id = 'x2'"), 0);
}

#[test]
fn tickets_go_to_device_and_patron_bot_sessions() {
    assert_eq!(make_ticket(KEY, 42, 1_800_000_000, "n0nce"), "rt1.42.1800000000.n0nce.12e60dc3f006d993f30f214815afa77f7a0879cbfec573dd9a20af0fc4afb332");
    let api = on();
    assert_eq!(api.get(&Who::Nobody, TICKET).0, 401);
    let who = api.sign_in(A);
    let (status, body) = api.get(&who, TICKET);
    assert_eq!(status, 200, "{body}");
    let t = body["ticket"].as_str().unwrap();
    let parts: Vec<&str> = t.split('.').collect();
    assert_eq!(t, make_ticket(KEY, A, NOW / 1000 + 600, parts[3]));
    assert_eq!(api.get(&api.browser(B), TICKET).0, 403);
    assert_eq!(api.get(&api.browser_ask(B + 50), TICKET).0, 403);
    let bot = mint_patron_bot_session(&ctx(&api), BOT, "some-bot", "test", "r").unwrap();
    let bot = Who::Token(bot["access_token"].as_str().unwrap().into());
    assert_eq!(api.get(&bot, TICKET).0, 200);
    set_control(&ctx(&api), "pause:kind:research", &json!({}), "test", "test").unwrap();
    assert_eq!(api.get(&who, TICKET).0, 503);
}

#[test]
fn standing_reports_gates_groups_and_funding() {
    let api = on();
    api.sign_in(A);
    api.sign_in(B);
    mint_patron_bot_session(&ctx(&api), BOT, "some-bot", "test", "r").unwrap();
    assert_eq!(standing(&api, A), json!({ "person": A, "eligible": true, "reason": null, "tier": "T1", "group": A, "funded": false }));
    assert_eq!(standing(&api, BOT)["funded"], true);
    assert_eq!(standing(&api, 123)["reason"], "unknown-person");
    // A cooldown does not apply.
    sql(&api, &format!("UPDATE people SET cooldown_until = '2099-01-01T00:00:00.000Z' WHERE id = {A}"));
    assert_eq!(standing(&api, A)["eligible"], true);
    // Linked through a third account.
    set_control(&ctx(&api), "cluster:a", &json!({ "members": [A, 9_700_000] }), "test", "test").unwrap();
    set_control(&ctx(&api), "cluster:b", &json!({ "members": [B, 9_700_000] }), "test", "test").unwrap();
    assert_eq!(standing(&api, B)["group"], A);
    set_control(&ctx(&api), "pause:global", &json!({}), "test", "test").unwrap();
    assert_eq!(standing(&api, A)["reason"], "paused");
    delete_control(&ctx(&api), "pause:global").unwrap();
    sql(&api, &format!("UPDATE people SET suspended_reason = 'x' WHERE id = {A}"));
    assert_eq!(standing(&api, A)["reason"], "account-suspended");
    sql(&api, &format!("UPDATE people SET tier = 'T0' WHERE id = {B}"));
    assert_eq!(standing(&api, B)["reason"], "tier");
    Arc::make_mut(&mut api.env.app.content.write().governance).org_admins.push(Member { id: B, login: format!("user{B}"), rest: Default::default() });
    assert_eq!(standing(&api, B)["reason"], "org-admin-account");
    assert_eq!(one(&api, "o1", B, 10), "refused:org-admin-account");
}

#[test]
fn credit_posts_once_within_caps() {
    let api = on();
    api.sign_in(A);
    api.sign_in(B);
    mint_patron_bot_session(&ctx(&api), BOT, "some-bot", "test", "r").unwrap();
    let r = credit(&api, vec![award("m1.w1.full", A, 1000), award("m1.w1.full", A, 1000), award("m1.w1.full", B, 1000), award("Bad Id", A, 5), award("z", A, 0),
        award("u", 123, 5), award("f", BOT, 5), award("big", A, 1001), award("m1.w2.full", B, 600), award("m1.w3.full", B, 500)]);
    let got: Vec<String> = r.iter().map(outcome).collect();
    assert_eq!(got, ["posted", "duplicate", "refused:conflict", "refused:invalid", "refused:invalid", "refused:unknown-person", "refused:funded",
        "deferred:over-award-cap", "deferred:daily-cap", "posted"]);
    assert_eq!(r[0]["seq"], r[1]["seq"]);
    assert_eq!(api.count(&format!("SELECT SUM(centipoints) FROM ledger WHERE event = '{EVENT}'")), 1500);
    assert_eq!(call_with(&api, KEY, CREDIT, json!({ "awards": vec![award("a", A, 1); 21] })).0, 400);

    api.pass(86_400_000);
    set_control(&ctx(&api), "pause:kind:research", &json!({}), "test", "test").unwrap();
    assert_eq!(one(&api, "m1.w2.full", B, 600), "deferred:paused");
    assert_eq!(one(&api, "m1.w1.full", A, 1000), "duplicate");
    delete_control(&ctx(&api), "pause:kind:research").unwrap();
    sql(&api, &format!("UPDATE people SET suspended_reason = 'x' WHERE id = {B}"));
    assert_eq!(one(&api, "m1.w2.full", B, 600), "deferred:account-suspended");
    sql(&api, &format!("UPDATE people SET suspended_reason = NULL WHERE id = {B}"));
    assert_eq!(one(&api, "m1.w2.full", B, 600), "posted");
    assert_eq!(one(&api, "m1.w4.full", B, 500), "deferred:budget");
    configure(&api, 0);
    assert_eq!(one(&api, "m1.w5.full", B, 1), "deferred:budget");
}

#[test]
fn credit_does_not_count_for_tiers() {
    let api = on();
    api.sign_in(A);
    let seq = credit(&api, vec![award("m1.w1.full", A, 1000)])[0]["seq"].as_i64().unwrap();
    let c = ctx(&api);
    let i = project_inputs(&c, A, NOW).unwrap();
    assert_eq!((i.centipoints, i.accepted_outputs), (0.0, 0.0));
    post_ledger(&c, &LedgerInput { person: A, centipoints: 300.0, event: "proof-accepted".into(), subject: "PRF-000001".into(), ..Default::default() }, "test", "r", None).unwrap();
    reverse_ledger(&c, seq, "test", "r").unwrap();
    assert_eq!(project_inputs(&c, A, NOW).unwrap().centipoints, 300.0);
    drop(c);
    // A reversal frees no budget.
    assert_eq!(one(&api, "m1.w2.full", A, 600), "deferred:daily-cap");
}

#[test]
fn config_needs_a_key_of_its_own() {
    let load = |extra: &[(&str, &str)]| {
        let root = checkout().to_str().unwrap().to_owned();
        let mut env: Env = [("CONTENT_ROOT", root.as_str()), ("INTERNAL_HMAC_KEY", "core"), ("ADDRESS_HASH_KEY", "addr"), ("BOT_REQUEST_KEY", "bot")]
            .iter().chain(extra).map(|(k, v)| ((*k).to_owned(), (*v).to_owned())).collect();
        env.insert("CONTENT_SYNC".into(), "0".into());
        load_api_config(&env, &|_| {}).map(|s| s.config.research)
    };
    assert!(load(&[]).unwrap().is_none());
    assert!(load(&[("INTERNAL_HMAC_KEY_RESEARCH", "short")]).is_err());
    assert!(load(&[("INTERNAL_HMAC_KEY_RESEARCH", KEY), ("INTERNAL_HMAC_KEY", KEY)]).is_err());
    let d = load(&[("INTERNAL_HMAC_KEY_RESEARCH", KEY)]).unwrap().unwrap();
    assert_eq!((d.budget, d.max_award, d.per_day), (0, 60_000, 150_000));
    assert!(!format!("{d:?}").contains(KEY));
    assert_eq!(load(&[("INTERNAL_HMAC_KEY_RESEARCH", KEY), ("RESEARCH_CREDIT_BUDGET_CP", "210000")]).unwrap().unwrap().budget, 210_000);
    assert!(load(&[("INTERNAL_HMAC_KEY_RESEARCH", KEY), ("RESEARCH_CREDIT_BUDGET_CP", "-1")]).is_err());
}
