//! Rules that no change may break by accident: who may do what, what a caller is limited to, and that points can be made again from
//! the content and the audit log. `tests/replay` has many more cases, but its answers can be written anew; these say why.
mod common;
use common::{Env, Temp, api::{Api, GitHub, MIN, Signed, Who, answer, claim, profile}, checkout, copy};
use serde_json::{Value, json};
use shrincs_api::{audit::all_audit, context::{CallError, Outbound}, db::{Db, open_db}, http_boundary::Reply, js, snapshot::rebuild_from_audit, tasks::{derive_ctx, import_repo}, util::{ApiError, Category}};
use std::{path::Path, sync::{Arc, atomic::{AtomicUsize, Ordering}}};

const HOUR: i64 = 60 * MIN;
/// The fixture's governance names them.
const MAINTAINER: i64 = 1;
const BADGE: i64 = 2;

#[test]
fn write_health_expires_from_the_last_refusal_and_respects_a_global_pause() {
    let dir = Temp::new();
    let file = dir.join("api.sqlite");
    let mut api = Api::new();
    api.env.db = open_db(Some(&file)).unwrap();
    let who = api.sign_in(42);
    api.env.db.lock().busy_timeout(std::time::Duration::ZERO).unwrap();
    let other = rusqlite::Connection::open(file).unwrap();
    let refuse = || {
        other.execute_batch("BEGIN IMMEDIATE").unwrap();
        let (code, body) = api.ask(&who, "POST", "/api/v1/leases/claim", claim("TASK-000001"));
        other.execute_batch("ROLLBACK").unwrap();
        assert_eq!((code, body["reason"].as_str()), (503, Some("writes-overloaded")), "{body}");
    };
    let check = |state: &str| {
        for (path, key) in [("/api/v1/status", "/components"), ("/api/v1/status/live", "/service/components")] {
            let (code, body) = api.get(&Who::Nobody, path);
            assert_eq!(code, 200, "{body}");
            let components = body.pointer(key).unwrap();
            assert_eq!(components[0]["state"], state, "{path}");
            assert_eq!(components[1]["state"], state, "{path}");
        }
    };
    refuse();
    api.pass(10_000);
    refuse();
    api.pass(29_999);
    check("degraded");
    api.pass(1);
    check("ok");
    shrincs_api::controls::set_control(&api.env.app.ctx(Db::hold(&api.env.db)), "pause:global", &json!({}), "maintenance", "test").unwrap();
    refuse();
    check("paused");
}

// ---- sessions ------------------------------------------------------------------------------------------------------------------------

#[test]
fn a_session_ends_by_itself_and_when_it_is_revoked() {
    let api = Api::new();
    let me = api.sign_in(9_500_001);
    let (status, body) = api.get(&me, "/api/v1/me");
    assert_eq!((status, &body["id"]), (200, &json!(9_500_001)));
    for who in [Who::Nobody, Who::Token("shr_at_made-up".into()), Who::Token(String::new())] {
        assert_eq!(api.get(&who, "/api/v1/me").0, 401);
    }
    // The second session revokes the first.
    let other = api.sign_in(9_500_001);
    let (_, list) = api.get(&other, "/api/v1/auth/sessions");
    let first = list["sessions"].as_array().unwrap().iter().find(|s| s["current"] != true).expect("two sessions")["session_id"].as_str().unwrap().to_owned();
    // Not somebody else's.
    let stranger = api.sign_in(9_500_002);
    assert_ne!(api.ask(&stranger, "DELETE", &format!("/api/v1/auth/sessions/{first}"), json!({})).0, 200);
    assert_eq!(api.get(&me, "/api/v1/me").0, 200);
    assert_eq!(api.ask(&other, "DELETE", &format!("/api/v1/auth/sessions/{first}"), json!({})).0, 200);
    assert_eq!(api.get(&me, "/api/v1/me").0, 401);
    api.pass(24 * HOUR - 1);
    assert_eq!(api.get(&other, "/api/v1/me").0, 200);
    api.pass(1);
    assert_eq!(api.get(&other, "/api/v1/me").0, 401);
}

/// Who shows a refresh token that was used before may have stolen it: the whole session ends.
#[test]
fn a_refresh_token_works_once() {
    let api = Api::new();
    let first = api.device(9_500_001);
    let refresh = |token: &Value| api.ask(&Who::Nobody, "POST", "/api/v1/auth/refresh", json!({ "refresh_token": token }));
    let (status, second) = refresh(&first["refresh_token"]);
    assert_eq!(status, 200);
    let now = Who::Token(second["access_token"].as_str().unwrap().into());
    assert_eq!(api.get(&now, "/api/v1/me").0, 200);
    api.pass(HOUR);
    assert_eq!(refresh(&first["refresh_token"]).0, 401);
    assert_eq!(api.get(&now, "/api/v1/me").0, 401);
    assert_eq!(refresh(&second["refresh_token"]).0, 401);
}

#[test]
fn no_token_is_stored() {
    let api = Api::new();
    *api.next.0.lock().unwrap() = 9_500_001;
    let (st, start) = api.ask(&Who::Nobody, "POST", "/api/v1/auth/device/start", json!({}));
    assert_eq!(st, 200, "{start}");
    let poll_token = start["poll_token"].as_str().unwrap().to_owned();
    let (st, s) = api.ask(&Who::Nobody, "POST", "/api/v1/auth/device/poll", json!({ "poll_token": poll_token }));
    assert_eq!(st, 200, "{s}");
    let mut all = String::new();
    for t in ["sessions", "audit", "meta", "device_flows", "idempotency"] {
        all += &js::stringify::<Value>(&api.env.rows(&format!("SELECT * FROM {t}")).into());
    }
    assert!(!all.contains(&poll_token), "poll_token is in the database");
    for k in ["access_token", "refresh_token"] {
        assert!(!all.contains(s[k].as_str().unwrap()), "{k} is in the database");
    }
    // Also verify a pending sealed exchange stores no plaintext GitHub token or poll token.
    struct TransientGitHub;
    impl shrincs_api::context::Outbound for TransientGitHub {
        fn call(&self, dep: &str, function: &str, _args: &[Value]) -> Result<Value, shrincs_api::context::CallError> {
            assert_eq!(dep, "github");
            match function {
                "startDeviceFlow" => Ok(json!({ "device_code": "dc-secret-1", "user_code": "ABCD-1234", "verification_uri": "https://github.com/login/device", "interval": 5, "expires_in": 900 })),
                "pollDeviceFlow" => Ok(json!({ "status": "ok", "token": "gho_plaintext_must_not_appear_in_sqlite" })),
                "fetchViewer" => Err(shrincs_api::context::CallError::Api(shrincs_api::util::ApiError::new(shrincs_api::util::Category::Unavailable, "github-graphql-503"))),
                _ => Err(shrincs_api::context::CallError::NotPorted("test")),
            }
        }
    }
    let env2 = Env::with(&common::fixture(), Box::new(TransientGitHub));
    let ctx2 = env2.app.ctx(Db::hold(&env2.db));
    let started2 = shrincs_api::auth::device_start(&ctx2, "req-start").unwrap();
    let poll2 = started2["poll_token"].as_str().unwrap().to_owned();
    assert!(shrincs_api::auth::device_poll(&ctx2, &poll2, "req-poll").is_err());
    drop(ctx2);
    let mut all2 = String::new();
    for t in ["sessions", "audit", "meta", "device_flows", "idempotency"] {
        all2 += &js::stringify::<Value>(&env2.rows(&format!("SELECT * FROM {t}")).into());
    }
    assert!(!all2.contains(&poll2), "pending poll_token leaked into database");
    assert!(!all2.contains("gho_plaintext_must_not_appear_in_sqlite"), "pending GitHub token leaked into database");
}

/// A page of somebody else can make a browser send the cookie. It cannot read the CSRF token, nor say that it is another page.
#[test]
fn a_cookie_alone_changes_nothing() {
    let api = Api::new();
    let browser = api.browser(9_500_001);
    let Who::Browser { cookie, csrf } = browser.clone() else { unreachable!() };
    assert_eq!(api.get(&browser, "/api/v1/me").0, 200);
    let csrf = csrf.unwrap();
    for origin in [None, Some("null"), Some("https://shrincs.review.example"), Some("http://shrincs.review")] {
        let mut headers = vec![("x-forwarded-for", "10.6.0.1"), ("cookie", cookie.as_str()), ("x-csrf-token", csrf.as_str()), ("idempotency-key", "key-of-a-page"), ("content-type", "application/json")];
        headers.extend(origin.map(|o| ("origin", o)));
        let (status, body) = answer(&api.send("PUT", "/api/v1/me/profile", &headers, &profile().to_string()));
        assert_eq!((status, &body["reason"]), (401, &json!("origin-mismatch")), "{origin:?}");
    }
    for wrong in [None, Some(String::new()), Some("x".repeat(csrf.len()))] {
        let (status, body) = api.ask(&Who::Browser { cookie: cookie.clone(), csrf: wrong }, "PUT", "/api/v1/me/profile", profile());
        assert_eq!((status, &body["reason"]), (401, &json!("csrf-token-invalid")));
    }
    assert_eq!(api.ask(&browser, "PUT", "/api/v1/me/profile", profile()).0, 200);
}

/// The state ties the answer of GitHub to the browser that asked.
#[test]
fn a_web_sign_in_of_somebody_else_is_refused() {
    let api = Api::new();
    *api.next.0.lock().unwrap() = 9_500_001;
    let login = api.send("GET", "/auth/github/login", &[("x-forwarded-for", "10.2.0.1")], "");
    let state = login.headers.iter().find(|h| h.0 == "set-cookie").unwrap().1.split(['=', ';']).nth(1).unwrap().to_owned();
    let path = format!("/auth/github/callback?code=c&state={state}");
    for cookie in [None, Some("__Host-shrincs_oauth=other")] {
        let mut headers = vec![("x-forwarded-for", "10.2.0.2")];
        headers.extend(cookie.map(|c| ("cookie", c)));
        assert_eq!(api.send("GET", &path, &headers, "").status, 401);
    }
    // Later than 10 minutes, also for the right browser.
    api.pass(10 * MIN + 1);
    assert_eq!(api.send("GET", &path, &[("x-forwarded-for", "10.2.0.2"), ("cookie", &format!("__Host-shrincs_oauth={state}"))], "").status, 401);
    assert_eq!(api.count("SELECT COUNT(*) FROM sessions"), 0);
}

/// GitHub with a fault: 0 none, 1 it refuses the code, 2 it is down.
struct Faulty(GitHub, Arc<AtomicUsize>);
impl Outbound for Faulty {
    fn call(&self, dep: &str, function: &str, args: &[Value]) -> Result<Value, CallError> {
        match (function, self.1.load(Ordering::SeqCst)) {
            ("exchangeWebCode", 1) => Ok(Value::Null),
            ("exchangeWebCode", 2) => Err(CallError::Api(ApiError::new(Category::Unavailable, "github-oauth-exchange-timeout"))),
            _ => self.0.call(dep, function, args),
        }
    }
}
fn with_faulty_github() -> (Api, Arc<AtomicUsize>) {
    let (next, fault) = (GitHub::default(), Arc::new(AtomicUsize::new(0)));
    *next.0.lock().unwrap() = 9_500_001;
    (Api { env: Env::with(&common::fixture(), Box::new(Faulty(next.clone(), fault.clone()))), next }, fault)
}
fn all_headers<'a>(r: &'a Reply, name: &str) -> Vec<&'a str> {
    r.headers.iter().filter(|(k, _)| k == name).map(|(_, v)| v.as_str()).collect()
}
/// Begins a sign-in and gives its state.
fn begin_sign_in(api: &Api, query: &str) -> String {
    let login = api.send("GET", &format!("/auth/github/login{query}"), &[("x-forwarded-for", "10.2.0.1")], "");
    assert_eq!(login.status, 302);
    all_headers(&login, "set-cookie")[0].split(['=', ';']).nth(1).unwrap().to_owned()
}
fn come_back(api: &Api, query: &str, cookie: Option<&str>) -> Reply {
    let cookie = cookie.map(|c| format!("__Host-shrincs_oauth={c}"));
    let mut headers = vec![("x-forwarded-for", "10.2.0.2")];
    headers.extend(cookie.as_deref().map(|c| ("cookie", c)));
    api.send("GET", &format!("/auth/github/callback?{query}"), &headers, "")
}

/// Whatever goes wrong with a sign-in to ask, the browser ends on /ask/ with a word for it, not on JSON.
#[test]
fn a_failed_sign_in_to_ask_goes_back_to_the_page() {
    // The address to return to is for a sign-in that worked.
    const ASK: &str = "?intent=ask&return_to=/questions/";
    /// The cookie of the sign-in that failed goes. One that is not of it stays, and so does one that a refused start did not set.
    const CLEARED: &[&str] = &["__Host-shrincs_oauth=; Path=/; Secure; HttpOnly; SameSite=Lax; Max-Age=0"];
    const KEPT: &[&str] = &[];
    let (api, fault) = with_faulty_github();
    let sessions = || api.count("SELECT COUNT(*) FROM sessions");
    let goes_to = |r: &Reply, word: &str, cookie: &[&str]| {
        assert_eq!((r.status, all_headers(r, "location")), (302, vec![format!("/ask/?signin={word}").as_str()]));
        assert_eq!(all_headers(r, "set-cookie"), cookie);
        assert_eq!(all_headers(r, "cache-control"), ["no-store"]);
        assert!(r.body.is_empty());
    };

    // Refused at GitHub: also when it comes too late, or a second time.
    let state = begin_sign_in(&api, ASK);
    assert!(state.starts_with("ask."));
    fault.store(2, Ordering::SeqCst); // nobody asks GitHub about it
    for _ in 0..2 {
        goes_to(&come_back(&api, &format!("error=access_denied&error_description=x&state={state}"), Some(&state)), "cancelled", CLEARED);
    }
    assert_eq!(api.count("SELECT COUNT(*) FROM meta WHERE key LIKE 'oauth-state:%'"), 0);
    let state = begin_sign_in(&api, ASK);
    goes_to(&come_back(&api, &format!("error=application_suspended&state={state}"), Some(&state)), "failed", CLEARED);

    // No cookie, the cookie of another sign-in, used before, too old, and so old that another sign-in removed it.
    fault.store(0, Ordering::SeqCst);
    let state = begin_sign_in(&api, ASK);
    let back = format!("code=c&state={state}");
    goes_to(&come_back(&api, &back, None), "expired", KEPT);
    goes_to(&come_back(&api, &back, Some("ask.other")), "expired", KEPT);
    assert_eq!(all_headers(&come_back(&api, &back, Some(&state)), "location"), ["/questions/"]);
    goes_to(&come_back(&api, &back, Some(&state)), "expired", CLEARED);
    let state = begin_sign_in(&api, ASK);
    api.pass(10 * MIN + 1);
    goes_to(&come_back(&api, &format!("code=c&state={state}"), Some(&state)), "expired", CLEARED);
    begin_sign_in(&api, ASK);
    assert_eq!(api.count("SELECT COUNT(*) FROM meta WHERE key LIKE 'oauth-state:%'"), 1);
    goes_to(&come_back(&api, &format!("code=c&state={state}"), Some(&state)), "expired", CLEARED);
    // Made up: the same harmless page, whatever else it says.
    goes_to(&come_back(&api, "code=c&state=ask.https://evil.example&return_to=https://evil.example&intent=ask", Some("ask.x")), "expired", KEPT);
    assert_eq!(sessions(), 1);
    // Two tabs: the browser has the cookie of the one that began last, and that one still works, whatever it is for.
    for (last, status) in [(ASK, 302), ("", 200)] {
        let (first, last) = (begin_sign_in(&api, ASK), begin_sign_in(&api, last));
        goes_to(&come_back(&api, &format!("code=c&state={first}"), Some(&last)), "expired", KEPT);
        let r = come_back(&api, &format!("code=c&state={last}"), Some(&last));
        assert_eq!((r.status, all_headers(&r, "location").first().copied()), (status, (status == 302).then_some("/questions/")));
    }

    // GitHub refuses the code, or is down.
    for (kind, word) in [(1, "failed"), (2, "busy")] {
        fault.store(0, Ordering::SeqCst);
        let state = begin_sign_in(&api, ASK);
        fault.store(kind, Ordering::SeqCst);
        goes_to(&come_back(&api, &format!("code=c&state={state}"), Some(&state)), word, CLEARED);
    }
    fault.store(0, Ordering::SeqCst);

    // Suspended, as somebody public and as somebody who only ever asked.
    let maintainer = api.browser(MAINTAINER);
    *api.next.0.lock().unwrap() = 9_500_001;
    assert_eq!(api.ask(&maintainer, "POST", "/api/v1/admin/control", json!({ "action": "suspend", "person": 9_500_001, "reason": "a test" })).0, 200);
    let before = sessions();
    let state = begin_sign_in(&api, ASK);
    goes_to(&come_back(&api, &format!("code=c&state={state}"), Some(&state)), "suspended", CLEARED);
    assert_eq!(sessions(), before);

    // Too many of one address, at both ends.
    let many = |path: &str| {
        let send = || api.send("GET", path, &[("x-forwarded-for", "10.2.0.3")], "");
        for _ in 0..60 {
            send();
        }
        send()
    };
    goes_to(&many("/auth/github/login?intent=ask"), "busy", KEPT);
    assert_eq!(api.send("GET", "/auth/github/login", &[("x-forwarded-for", "10.2.0.3")], "").status, 429);
    goes_to(&many("/auth/github/callback?code=c&state=ask.x"), "busy", KEPT);
    // Too many sign-ins under way.
    {
        let db = Db::hold(&api.env.db);
        let now = api.env.app.ctx(Db::hold(&open_db(None).unwrap())).now_iso();
        for i in 0..2_000 {
            db.run("INSERT INTO meta (key, value) VALUES (?, ?)", [&format!("oauth-state:{i}"), &now]).unwrap();
        }
    }
    goes_to(&api.send("GET", "/auth/github/login?intent=ask", &[("x-forwarded-for", "10.2.0.4")], ""), "busy", KEPT);
    let r = api.send("GET", "/auth/github/login", &[("x-forwarded-for", "10.2.0.4")], "");
    assert_eq!((r.status, &answer(&r).1["reason"]), (429, &json!("oauth-state-capacity")));
    // Only these two pages: a command with such a query fails as ever.
    assert_eq!(api.send("POST", "/auth/github/login?intent=ask", &[("x-forwarded-for", "10.2.0.5")], "").status, 404);
}

#[test]
fn any_other_failed_sign_in_answers_as_before() {
    let (api, fault) = with_faulty_github();
    let says = |r: &Reply, status: u16, reason: &str| {
        let (got, body) = answer(r);
        assert_eq!((got, &body["reason"]), (status, &json!(reason)), "{body}");
        assert!(all_headers(r, "location").is_empty() && all_headers(r, "set-cookie").is_empty());
    };
    for query in ["", "?return_to=/ask/", "?intent=other"] {
        let state = begin_sign_in(&api, query);
        assert!(!state.contains('.'));
        says(&come_back(&api, &format!("code=c&state={state}"), None), 401, "oauth-state-invalid");
        // As ever, GitHub is asked about the code that is not there.
        fault.store(1, Ordering::SeqCst);
        says(&come_back(&api, &format!("error=access_denied&state={state}"), Some(&state)), 401, "oauth-code-invalid");
        says(&come_back(&api, &format!("error=access_denied&state={state}"), Some(&state)), 401, "oauth-state-invalid");
        fault.store(0, Ordering::SeqCst);
        let state = begin_sign_in(&api, query);
        fault.store(2, Ordering::SeqCst);
        says(&come_back(&api, &format!("code=c&state={state}"), Some(&state)), 503, "github-oauth-exchange-timeout");
        fault.store(0, Ordering::SeqCst);
    }
    // The state says only where a failure goes. What the sign-in is for stands in the stored state.
    let now = api.env.app.ctx(Db::hold(&api.env.db)).now_iso();
    Db::hold(&api.env.db).run("INSERT INTO meta (key, value) VALUES (?, ?)", [format!("oauth-state:{}", shrincs_api::util::sha256("ask.stored")), now]).unwrap();
    assert_eq!(come_back(&api, "code=c&state=ask.stored", Some("ask.stored")).status, 200);
    let channels: Vec<String> = Db::hold(&api.env.db).all("SELECT channel FROM sessions", []).unwrap();
    assert_eq!(channels, ["browser"]);
}

// ---- rights --------------------------------------------------------------------------------------------------------------------------

#[test]
fn only_a_maintainer_who_signed_in_just_now_administers() {
    let api = Api::new();
    let contributor = api.browser(9_500_001);
    let maintainer = api.browser(MAINTAINER);
    let command = || json!({ "action": "pause", "target": "global", "reason": "a test" });
    let routes = ["/api/v1/admin/control", "/api/v1/admin/leases/LSE-000001/revoke", "/api/v1/admin/leases/LSE-000001/reassign", "/api/v1/admin/questions/review", "/api/v1/admin/prs/1/approve-runner"];
    for route in routes {
        assert_eq!(api.ask(&Who::Nobody, "POST", route, command()).0, 401, "{route}");
        assert_eq!(api.ask(&contributor, "POST", route, command()).0, 403, "{route}");
    }
    assert_eq!(api.get(&contributor, "/api/v1/admin/controls").0, 403);
    assert_eq!(api.count("SELECT COUNT(*) FROM controls"), 0);
    // After 15 minutes the maintainer has to sign in again.
    api.pass(15 * MIN + 1);
    for route in routes {
        assert!([401, 403].contains(&api.ask(&maintainer, "POST", route, command()).0), "{route}");
    }
    assert_eq!(api.count("SELECT COUNT(*) FROM controls"), 0);
    let again = api.browser(MAINTAINER);
    let (status, body) = api.ask(&again, "POST", "/api/v1/admin/control", command());
    assert_eq!(status, 200, "{body}");
    assert_eq!(api.count("SELECT COUNT(*) FROM controls WHERE scope = 'pause:global'"), 1);
}

#[test]
fn a_lease_belongs_to_its_holder() {
    let api = Api::new();
    let (holder, other) = (api.sign_in(9_500_001), api.sign_in(9_500_002));
    for who in [&holder, &other] {
        assert_eq!(api.ask(who, "PUT", "/api/v1/me/profile", profile()).0, 200);
    }
    let (status, body) = api.ask(&holder, "POST", "/api/v1/leases/claim", claim("TASK-000002"));
    assert_eq!(status, 200, "{body}");
    let id = body["lease"]["id"].as_str().unwrap().to_owned();
    let calls = [("heartbeat", json!({})), ("extend", json!({})), ("release", json!({ "reason": "other" })), ("notes", json!({ "type": "progress", "text": "x" })), ("submissions", json!({ "pr": 7, "claim": "c" }))];
    for (what, body) in calls {
        let status = api.ask(&other, "POST", &format!("/api/v1/leases/{id}/{what}"), body.clone()).0;
        assert!([403, 404].contains(&status), "{what}: {status}");
        assert_eq!(api.ask(&Who::Nobody, "POST", &format!("/api/v1/leases/{id}/{what}"), body).0, 401);
    }
    assert_eq!(api.count("SELECT COUNT(*) FROM leases WHERE state = 'active'"), 1);
    assert_eq!(api.count("SELECT COUNT(*) FROM submissions") + api.count("SELECT COUNT(*) FROM notes"), 0);
}

/// The front matter of a review says who confirmed it, and anybody can write that.
#[test]
fn a_human_confirmation_is_one_made_in_the_browser() {
    let env = Env::new();
    let confirmed = |person| {
        let ctx = env.app.ctx(Db::hold(&env.db));
        derive_ctx(&ctx, ctx.repo.as_ref()).unwrap().human_confirmed.unwrap()("REV-000900", person).unwrap()
    };
    assert!(!confirmed(BADGE));
    Db::hold(&env.db).run("INSERT INTO human_confirmations (review, person, at) VALUES ('REV-000900', 2, '2026-12-10T00:00:00.000Z')", []).unwrap();
    assert!(confirmed(BADGE));
    assert!(!confirmed(3));
}

// ---- signed commands -----------------------------------------------------------------------------------------------------------------

#[test]
fn internal_commands_need_a_fresh_signature_over_all_of_them() {
    let api = Api::new();
    let body = r#"{"type":"pr.opened","pr":41,"author":9500001}"#;
    let good = || Signed { key: "hmac", delivery: "d-1", seconds: 0, path: "/internal/events", body, signed_path: None, signed_body: None };
    let wrong = [
        ("another key", Signed { key: "other", ..good() }),
        ("too old", Signed { seconds: -301, ..good() }),
        ("from the future", Signed { seconds: 301, ..good() }),
        ("another body", Signed { signed_body: Some("{}"), ..good() }),
        ("another path", Signed { signed_path: Some("/internal/quotas/consume"), ..good() }),
    ];
    for (why, s) in &wrong {
        assert_eq!(api.signed(s).0, 401, "{why}");
    }
    let no_headers = api.send("POST", "/internal/events", &[("x-forwarded-for", "10.3.0.1")], body);
    assert_eq!(no_headers.status, 401);
    assert_eq!(api.count("SELECT COUNT(*) FROM prs"), 0);
    assert_eq!(api.signed(&good()).0, 200);
    assert_eq!(api.count("SELECT COUNT(*) FROM prs WHERE pr = 41"), 1);
    // The same delivery does its work once.
    let audit = api.count("SELECT COUNT(*) FROM audit");
    let (status, _) = api.signed(&good());
    assert!(status < 500);
    assert_eq!(api.count("SELECT COUNT(*) FROM audit"), audit);
    // A session is no signature, a maintainer's neither.
    let maintainer = api.browser(MAINTAINER);
    for path in ["/internal/people", "/internal/designations", "/internal/ids/held", "/internal/leases/reassignable", "/internal/orchestrator/research"] {
        assert_eq!(api.get(&maintainer, path).0, 401, "{path}");
    }
}

// ---- limits --------------------------------------------------------------------------------------------------------------------------

#[test]
fn public_reads_are_limited_per_address() {
    let api = Api::new();
    let read = |address: &str| api.send("GET", "/api/v1/queue", &[("x-forwarded-for", address)], "");
    let burst = api.env.app.content.read().policy.rate("public_burst", 30.0) as usize;
    for i in 0..burst {
        assert_eq!(read("203.0.113.7").status, 200, "{i}");
    }
    let refused = read("203.0.113.7");
    assert_eq!(refused.status, 429);
    assert!(refused.headers.iter().any(|h| h.0 == "retry-after"));
    // Only the last address counts: the CDN appends it, the rest is the caller's word.
    assert_eq!(read("198.51.100.1, 203.0.113.7").status, 429);
    assert_eq!(read("203.0.113.7, 198.51.100.1").status, 200);
    // One host has a whole /64.
    for i in 0..burst {
        assert_eq!(read(&format!("2001:db8::{i:x}")).status, 200);
    }
    assert_eq!(read("2001:db8::ffff").status, 429);
    assert_eq!(read("2001:db8:0:1::1").status, 200);
    api.pass(MIN);
    assert_eq!(read("203.0.113.7").status, 200);
}

#[test]
fn a_command_sent_twice_is_done_once() {
    let api = Api::new();
    let Who::Token(token) = api.sign_in(9_500_001) else { unreachable!() };
    assert_eq!(api.ask(&Who::Token(token.clone()), "PUT", "/api/v1/me/profile", profile()).0, 200);
    let send_raw = |key: Option<&str>, body: Value| {
        let bearer = format!("Bearer {token}");
        let mut headers = vec![("x-forwarded-for", "10.4.0.1"), ("authorization", bearer.as_str()), ("content-type", "application/json")];
        headers.extend(key.map(|k| ("idempotency-key", k)));
        api.send("POST", "/api/v1/leases/claim", &headers, &body.to_string())
    };
    let send = |key: Option<&str>, body: Value| answer(&send_raw(key, body));
    let first_reply = send_raw(Some("a-key-0001"), claim("TASK-000002"));
    let (status, first) = answer(&first_reply);
    assert_eq!(status, 200, "{first}");
    let second_reply = send_raw(Some("a-key-0001"), claim("TASK-000002"));
    let (status, second) = answer(&second_reply);
    assert_eq!((status, &second["lease"]["id"]), (200, &first["lease"]["id"]));
    assert_eq!(first_reply.body, second_reply.body, "replayed idempotent response must be byte-identical");
    assert_eq!(first["reserved_ids"], second["reserved_ids"]);
    let stored_body: String = Db::hold(&api.env.db)
        .get("SELECT body FROM idempotency WHERE key = 'a-key-0001'", [])
        .unwrap()
        .expect("idempotency row");
    assert_eq!(stored_body.as_bytes(), &*first_reply.body);
    assert!(send(Some("a-key-0001"), claim("TASK-000003")).0 >= 400);
    assert_eq!(send(None, claim("TASK-000003")).0, 400);
    assert_eq!(api.count("SELECT COUNT(*) FROM leases"), 1);
}

/// CloudFront keeps these answers and gives them to everybody.
#[test]
fn what_the_edge_keeps_is_the_same_for_everybody() {
    let header = |r: &Reply, name: &str| r.headers.iter().find(|h| h.0 == name).map(|h| h.1.clone());
    for path in ["/api/v1/snapshot", "/api/v1/snapshot/site", "/api/v1/status", "/api/v1/queue", "/api/v1/board", "/api/v1/leaderboards", "/api/v1/leaderboards/overall/all", "/api/v1/designations", "/api/v1/guardrails", "/node/TASK-000001/"] {
        let api = Api::new();
        let Who::Token(token) = api.sign_in(9_500_001) else { unreachable!() };
        let Who::Browser { cookie, .. } = api.browser(MAINTAINER) else { unreachable!() };
        // After the 15 s of the cache each time, so that nobody gets the answer made for another.
        let ask = |extra: &[(&str, &str)]| {
            api.pass(16_000);
            let r = api.send("GET", path, &[&[("x-forwarded-for", "10.5.0.1")], extra].concat(), "");
            assert!(r.status == 200 && header(&r, "set-cookie").is_none(), "{path}");
            assert!(header(&r, "cache-control").is_some_and(|c| c.starts_with("public, ") && c.contains("max-age=")), "{path}");
            // The time of the answer and the boundaries are new each time.
            let body = js::from_utf8(&r.body).into_owned();
            js::regex(r"[0-9a-f]{32}|\d{4}-\d\d-\d\dT[\d:.]+Z", "").unwrap().replace_all(&body, "X")
        };
        let anonymous = ask(&[]);
        assert_eq!(ask(&[("authorization", &format!("Bearer {token}"))]), anonymous, "{path}");
        assert_eq!(ask(&[("cookie", &cookie)]), anonymous, "{path}");
    }
    let api = Api::new();
    let Who::Token(t) = api.sign_in(9_500_001) else { unreachable!() };
    for path in ["/api/v1/me", "/api/v1/me/ledger", "/api/v1/me/attention", "/api/v1/auth/sessions"] {
        let r = api.send("GET", path, &[("x-forwarded-for", "10.5.0.2"), ("authorization", &format!("Bearer {t}"))], "");
        assert_eq!((r.status, header(&r, "cache-control").as_deref()), (200, Some("no-store")), "{path}");
    }
}

// ---- points --------------------------------------------------------------------------------------------------------------------------

/// The content of checker's fixture with a second review that accepts CON-one-time-signature.
fn settled_content(dir: &Path) {
    copy(&checkout().join("tests/fixtures/content"), dir);
    std::fs::write(dir.join("reviews/REV-000101.md"), "---\nid: REV-000101\ntype: review\ntitle: Object review of CON-one-time-signature\nsummary: Second fixture object review.\nauthors:\n  - 9000005\n\
        agent:\n  tool: fixture-agent-cli\n  model: fixture-model-b\n  autonomy: supervised\n  operator_reviewed: true\n  protocol_version: 0.1.0\ncreated: 2026-12-03\nupdated: 2026-12-03\nlicense: MIT\n\
        links:\n  - type: reviews\n    target: CON-one-time-signature\nsubject: CON-one-time-signature\nsubject_blob_sha: a3dbc4b644a9a2c51e74509ded5c46ccf31d84c6\nreview_round: 1\nlease: LSE-000201\n\
        verdict: valid\nreproduction: not-applicable\nreviewer_confidence: 0.9\n---\nAgrees with the first review.\n").unwrap();
}

#[test]
fn the_ledger_can_be_made_again() {
    let tmp = Temp::new();
    let root = tmp.join("content");
    settled_content(&root);
    let env = Api::on(&root).env;
    let ledger = |db| js::stringify::<Value>(&Db::hold(db).all::<Value>("SELECT * FROM ledger ORDER BY seq", []).unwrap().into());
    let before = ledger(&env.db);
    assert!(before.contains("graph-accepted") && before.contains("CON-one-time-signature") && before.contains("finding-accepted"), "{before}");
    let again = |db, id: &str| { let ctx = env.app.ctx(Db::hold(db)); import_repo(&ctx, id, "system:import", ctx.repo.clone(), true).unwrap(); };
    // Another import of the same content posts nothing.
    again(&env.db, "again");
    assert_eq!(ledger(&env.db), before);
    // A new database, from the audit log and the content.
    let fresh = open_db(None).unwrap();
    rebuild_from_audit(&env.app.ctx(Db::hold(&fresh)), &all_audit(&Db::hold(&env.db)).unwrap()).unwrap();
    assert_eq!(ledger(&fresh), before);
    again(&fresh, "after-rebuild");
    assert_eq!(ledger(&fresh), before);
    // And without any audit log: the same entries.
    let shape = |db| Db::hold(db).all::<Value>("SELECT seq, person, centipoints, event, subject, reverses FROM ledger ORDER BY seq", []).unwrap();
    assert_eq!(shape(&Api::on(&root).env.db), shape(&env.db));
}

/// GOVERNANCE.md: a throughput profile is about limits only.
#[test]
fn a_throughput_profile_changes_no_points() {
    let tmp = Temp::new();
    let (plain, fast) = (tmp.join("plain"), tmp.join("fast"));
    settled_content(&plain);
    copy(&plain, &fast);
    let ledger = |root: &Path| js::stringify::<Value>(&Db::hold(&Api::on(root).env.db).all::<Value>("SELECT person, centipoints, event, subject FROM ledger ORDER BY seq", []).unwrap().into());
    let without = ledger(&plain);
    let people = Db::hold(&Api::on(&plain).env.db).all::<i64>("SELECT DISTINCT person FROM ledger", []).unwrap();
    assert!(people.len() > 2);
    let grants: String = people.iter().map(|id| format!("  - {{ id: {id}, login: p{id}, profile: unrestricted, granted_by: maint, granted_at: \"2026-12-01\", expires: \"2027-06-01\", reason: a test }}\n")).collect();
    std::fs::create_dir_all(fast.join("governance")).unwrap();
    std::fs::write(fast.join("governance/throughput.yaml"), format!("throughput:\n{grants}")).unwrap();
    let api = Api::on(&fast);
    assert_eq!(api.env.app.content.read().governance.throughput.as_ref().map(Vec::len), Some(people.len()));
    assert_eq!(ledger(&fast), without);
}

/// Entries are added, never changed: a correction is an entry of its own.
#[test]
fn the_ledger_and_the_audit_log_only_grow() {
    let tmp = Temp::new();
    let root = tmp.join("content");
    settled_content(&root);
    let env = Api::on(&root).env;
    let db = Db::hold(&env.db);
    for sql in ["UPDATE ledger SET centipoints = 1", "DELETE FROM ledger", "UPDATE audit SET actor = 'x'", "DELETE FROM audit"] {
        assert!(db.run(sql, []).is_err(), "{sql}");
    }
}

// ---- Wave 3 security hardening -------------------------------------------------------------------------------------------------------

#[test]
fn browser_oauth_records_signin_address_omits_refresh_token_and_clears_cookies_on_current_revoke() {
    let api = Api::new();
    let browser = api.browser(9_500_001);
    let Who::Browser { cookie, csrf } = browser.clone() else { unreachable!() };
    // Browser sign-in must record signin_addresses (REQ-1318) and never store a refresh token hash.
    assert_eq!(api.count("SELECT COUNT(*) FROM signin_addresses WHERE person = 9500001"), 1);
    assert_eq!(api.count("SELECT COUNT(*) FROM sessions WHERE person = 9500001 AND channel = 'browser' AND refresh_hash IS NULL AND refresh_expires IS NULL"), 1);

    // Revoking another session must NOT emit cookie-clearing Set-Cookie headers.
    let other_device = api.device(9_500_001);
    let other_id = other_device["session_id"].as_str().unwrap();
    let csrf = csrf.unwrap();
    let headers = [
        ("x-forwarded-for", "10.9.0.1"),
        ("cookie", cookie.as_str()),
        ("origin", "https://shrincs.review"),
        ("x-csrf-token", csrf.as_str()),
        ("idempotency-key", "revoke-other-0001"),
        ("content-type", "application/json"),
    ];
    let other_reply = api.send("DELETE", &format!("/auth/sessions/{other_id}"), &headers, "{}");
    assert_eq!(other_reply.status, 200);
    assert!(!other_reply.headers.iter().any(|(k, _)| k == "set-cookie"));

    // Revoking the current cookie session MUST append both clearing Set-Cookie headers.
    let current_headers = [
        ("x-forwarded-for", "10.9.0.1"),
        ("cookie", cookie.as_str()),
        ("origin", "https://shrincs.review"),
        ("x-csrf-token", csrf.as_str()),
        ("idempotency-key", "revoke-curr-0001"),
        ("content-type", "application/json"),
    ];
    let current_reply = api.send("DELETE", "/auth/sessions/current", &current_headers, "{}");
    assert_eq!(current_reply.status, 200);
    let set_cookies: Vec<&str> = current_reply.headers.iter().filter(|(k, _)| k == "set-cookie").map(|(_, v)| v.as_str()).collect();
    assert!(set_cookies.iter().any(|v| v.contains("__Host-shrincs_session=;") && v.contains("Max-Age=0") && v.contains("HttpOnly")), "{set_cookies:?}");
    assert!(set_cookies.iter().any(|v| v.contains("__Host-shrincs_csrf=;") && v.contains("Max-Age=0")), "{set_cookies:?}");
}

#[test]
fn oauth_start_enforces_global_cap_and_callback_and_maintainer_timestamps_fail_closed() {
    let api = Api::new();
    // 1. OAuth callback with an unparseable timestamp in `meta` must fail closed.
    let bad_state = "bad-ts-state-token";
    Db::hold(&api.env.db)
        .run("INSERT OR REPLACE INTO meta (key, value) VALUES (?, 'not-a-timestamp')", [format!("oauth-state:{}", shrincs_api::util::sha256(bad_state))])
        .unwrap();
    let cb = api.send(
        "GET",
        &format!("/auth/github/callback?code=c&state={bad_state}"),
        &[("x-forwarded-for", "10.9.0.2"), ("cookie", &format!("__Host-shrincs_oauth={bad_state}"))],
        "",
    );
    assert_eq!(cb.status, 401);

    // 2. Maintainer freshness must fail closed on non-browser channel or unparseable authenticated_at.
    let ctx = api.env.app.ctx(Db::hold(&api.env.db));
    let mut non_browser = shrincs_api::auth::Auth {
        person: MAINTAINER,
        via_cookie: false,
        session: shrincs_api::auth::SessionRow {
            id: "ses_test".into(), person: MAINTAINER, role: "maintainer".into(), channel: "device".into(),
            access_hash: String::new(), access_expires: String::new(), refresh_hash: None, refresh_expires: None,
            prev_refresh_hash: None, csrf_hash: None, run_id: None, created_at: ctx.now_iso(), authenticated_at: ctx.now_iso(), revoked_at: None,
        },
    };
    assert!(shrincs_api::auth::check_maintainer_fresh(&ctx, &non_browser).is_err());
    non_browser.session.channel = "browser".into();
    assert!(shrincs_api::auth::check_maintainer_fresh(&ctx, &non_browser).is_ok());
    non_browser.session.authenticated_at = "not-a-date".into();
    assert!(shrincs_api::auth::check_maintainer_fresh(&ctx, &non_browser).is_err());
    drop(ctx);

    // 3. Global OAuth start rate cap blocks across rotating IPs once exhausted.
    let global_cap = api.env.app.content.read().policy.rate("oauth_start_global_per_hour", api.env.app.content.read().policy.rate("signin_start_global_per_hour", 300.0)) as usize;
    for i in 0..global_cap {
        let r = api.send("GET", "/auth/github/login", &[("x-forwarded-for", &format!("198.51.{}.{}", i / 250, (i % 250) + 1))], "");
        assert_eq!(r.status, 302, "request {i}");
    }
    let capped = api.send("GET", "/auth/github/login", &[("x-forwarded-for", "198.51.200.200")], "");
    assert_eq!(capped.status, 429);
}

#[test]
fn progress_notes_enforce_finite_exempt_ceiling() {
    let api = Api::new();
    let holder = api.sign_in(9_500_001);
    assert_eq!(api.ask(&holder, "PUT", "/api/v1/me/profile", profile()).0, 200);
    let (status, body) = api.ask(&holder, "POST", "/api/v1/leases/claim", claim("TASK-000002"));
    assert_eq!(status, 200, "{body}");
    let lease_id = body["lease"]["id"].as_str().unwrap().to_owned();
    // Seed 200 existing progress notes directly so we hit the default exempt ceiling without tripping per-minute rate limits.
    {
        let db = Db::hold(&api.env.db);
        for i in 0..200 {
            db.run(
                "INSERT INTO notes (lease, task, author, type, content, flags, at) VALUES (?, 'TASK-000002', 9500001, 'progress', ?, '[]', '2026-12-10T00:00:00.000Z')",
                shrincs_api::db::params![&lease_id, format!("progress {i}")],
            ).unwrap();
        }
    }
    let (status, body) = api.ask(&holder, "POST", &format!("/api/v1/leases/{lease_id}/notes"), json!({ "type": "progress", "text": "one too many" }));
    assert_eq!((status, body["error"].as_str(), body["reason"].as_str()), (403, Some("limit-reached"), Some("notes-per-lease")), "{body}");
}

#[test]
fn snapshot_site_omits_bloat_and_preserves_site_contract() {
    let api = Api::new();
    let holder = api.sign_in(9_500_001);
    assert_eq!(api.ask(&holder, "PUT", "/api/v1/me/profile", profile()).0, 200);
    let (status, claimed) = api.ask(&holder, "POST", "/api/v1/leases/claim", claim("TASK-000002"));
    assert_eq!(status, 200, "{claimed}");
    let active_lease_id = claimed["lease"]["id"].as_str().unwrap().to_owned();
    assert_eq!(
        api.ask(&holder, "POST", &format!("/api/v1/leases/{active_lease_id}/notes"), json!({ "type": "progress", "text": "verbose secret-free progress note body" })).0,
        200
    );
    // Seed an ended lease, a designation with citations + prover verification, and an execution attestation with a large log excerpt.
    {
        let db = Db::hold(&api.env.db);
        db.run(
            "INSERT INTO leases (id, task, slot, holder, kind, agent, issued_at, last_heartbeat_at, expires_at, hard_deadline, state, release_reason, ended_at, last_checkpoint_at, public_reason, points_locked)
             VALUES ('LSE-999001', 'TASK-000002', 2, 9500001, 'lead-research', '{\"tool\":\"t\",\"model\":\"m\",\"autonomy\":\"supervised\",\"protocol_version\":\"0.1.0\"}', '2026-12-09T00:00:00.000Z', '2026-12-09T00:05:00.000Z', '2026-12-09T01:00:00.000Z', '2026-12-09T02:00:00.000Z', 'released', 'other', '2026-12-09T00:10:00.000Z', '', 'public', 10)",
            [],
        ).unwrap();
        db.run(
            "INSERT INTO designations (object, kind, job, content_hash, verdict, severity, confidence, citations, reasoning, model, cost_micros, effect, at, proof_related, prover_verified_by, prover_verified_at, prover_evidence)
             VALUES ('FND-999001', 'finding', 'job-1', 'hash-1', 'accept', 'medium', 0.9, '[{\"pin\":\"PIN-1\",\"path\":\"a.rs\",\"lines\":\"1-2\",\"check\":\"supports\",\"note\":\"long unused note\",\"panel_counts\":{\"supports\":2,\"contradicts\":1,\"not-found\":0}}]', 'clear reasoning', 'm1+m2+m3', 42000, 'decides', '2026-12-09T00:00:00.000Z', 1, 'alice', '2026-12-09T01:00:00.000Z', 'large prover evidence')",
            [],
        ).unwrap();
        db.run(
            "INSERT INTO execution_attestations (object, content_hash, job_type, status, exit_code, duration_s, toolchain_digest, log_excerpt, check_url, at, delivery_key)
             VALUES ('FND-999001', 'hash-1', 'crosstest', 'passed', 0, 12, 'sha256:tc', 'huge runner log output', 'https://example.com/run/1', '2026-12-09T00:00:00.000Z', 'dlv-1')",
            [],
        ).unwrap();
    }

    let full_reply = api.send("GET", "/api/v1/snapshot", &[("x-forwarded-for", "10.8.0.1")], "");
    let site_reply = api.send("GET", "/api/v1/snapshot/site", &[("x-forwarded-for", "10.8.0.1")], "");
    assert_eq!((full_reply.status, site_reply.status), (200, 200));

    let full: Value = serde_json::from_slice(&full_reply.body).unwrap();
    let site: Value = serde_json::from_slice(&site_reply.body).unwrap();

    // Full snapshot remains unchanged and keeps follow_ups + full fields.
    assert!(full.get("follow_ups").is_some());
    assert!(full["execution_attestations"][0].get("log_excerpt").is_some());
    assert!(full["designations"][0].get("cost_usd").is_some());

    // Site snapshot preserves required top-level schema and omits follow_ups.
    assert_eq!(site["schema"], "shrincs-api-snapshot/1");
    assert_eq!(site["ledger_entry_count"], full["ledger_entry_count"]);
    assert_eq!(site["ledger_max_seq"], full["ledger_max_seq"]);
    assert!(site.get("follow_ups").is_none());
    for key in ["generated_at", "status", "tasks", "leases", "audit", "ledger", "people", "intake", "orchestrator_runs", "designations", "execution_attestations", "mirrors", "review_recorded_at"] {
        assert!(site.get(key).is_some(), "missing required site key {key}");
    }

    // Active lease retains dashboard fields + note count without note text; ended lease drops active-only fields.
    let active_lease = site["leases"].as_array().unwrap().iter().find(|l| l["id"] == active_lease_id).unwrap();
    assert!(active_lease.get("slot").is_none() && active_lease.get("hard_deadline").is_none() && active_lease.get("points_locked").is_none() && active_lease.get("reserved_ids").is_none());
    assert_eq!(active_lease["notes"].as_array().unwrap().len(), 1);
    assert_eq!(active_lease["notes"][0]["content"], "");
    assert!(active_lease["agent_declared"].get("tool").is_some() && active_lease["agent_declared"].get("protocol_version").is_none());

    let ended_lease = site["leases"].as_array().unwrap().iter().find(|l| l["id"] == "LSE-999001").unwrap();
    assert_eq!(ended_lease["state"], "released");
    assert!(ended_lease.get("agent_declared").is_none() && ended_lease.get("submissions").is_none() && ended_lease.get("notes").is_none() && ended_lease.get("public_reason").is_none());

    // Execution attestation omits log_excerpt and delivery_key while keeping site fields.
    let att = &site["execution_attestations"][0];
    assert_eq!(att["object"], "FND-999001");
    assert!(att.get("log_excerpt").is_none() && att.get("delivery_key").is_none());
    assert_eq!(att["status"], "passed");

    // Designation omits cost_usd/kind/automatic, citation note/check, and prover_verification by/evidence.
    let des = &site["designations"][0];
    assert_eq!(des["object"], "FND-999001");
    assert!(des.get("cost_usd").is_none() && des.get("kind").is_none() && des.get("automatic").is_none());
    assert!(des["citations"][0].get("note").is_none() && des["citations"][0].get("check").is_none());
    assert_eq!(des["citations"][0]["pin"], "PIN-1");
    assert_eq!(des["prover_verification"]["at"], "2026-12-09T01:00:00.000Z");
    assert!(des["prover_verification"].get("by").is_none() && des["prover_verification"].get("evidence").is_none());

    // Audit entries drop prev_hash and request_id.
    if let Some(a) = site["audit"].as_array().and_then(|arr| arr.first()) {
        assert!(a.get("prev_hash").is_none() && a.get("request_id").is_none());
        assert!(a.get("hash").is_some());
    }

    // Site payload is strictly smaller than full payload.
    assert!(site_reply.body.len() < full_reply.body.len());
}

#[test]
fn write_overload_counters_and_incidents_are_additive() {
    let dir = Temp::new();
    let file = dir.join("api.sqlite");
    let mut api = Api::new();
    api.env.db = open_db(Some(&file)).unwrap();
    let who = api.sign_in(42);
    api.env.db.lock().busy_timeout(std::time::Duration::ZERO).unwrap();
    let other = rusqlite::Connection::open(file).unwrap();

    // Normal state: write_overload omitted, incidents empty.
    let (code, st0) = api.get(&Who::Nobody, "/api/v1/status");
    assert_eq!(code, 200);
    assert!(st0.get("write_overload").is_none());
    assert_eq!(st0["incidents"], json!([]));
    let (code, live0) = api.get(&Who::Nobody, "/api/v1/status/live");
    assert_eq!(code, 200);
    assert!(live0["service"].get("write_overload").is_none());

    let refuse = || {
        other.execute_batch("BEGIN IMMEDIATE").unwrap();
        let (code, body) = api.ask(&who, "POST", "/api/v1/leases/claim", claim("TASK-000001"));
        other.execute_batch("ROLLBACK").unwrap();
        assert_eq!((code, body["reason"].as_str()), (503, Some("writes-overloaded")), "{body}");
    };

    // 1st isolated refusal: write_overload telemetry records refusals_1m == 1, while components stay ok and incidents stays empty (#128844).
    refuse();
    let (_, st1) = api.get(&Who::Nobody, "/api/v1/status");
    assert_eq!(st1["components"][0]["state"], "ok");
    assert_eq!(st1["components"][1]["state"], "ok");
    assert_eq!(st1["write_overload"]["refusals_1m"], json!(1));
    assert_eq!(st1["write_overload"]["refusals_5m"], json!(1));
    assert_eq!(st1["incidents"], json!([]));
    let (_, live1) = api.get(&Who::Nobody, "/api/v1/status/live");
    assert_eq!(live1["service"]["write_overload"]["refusals_1m"], json!(1));

    // Advance past 15 s public status cache (still inside 30 s burst window), trigger 2nd refusal -> components degraded & sustained incident.
    api.pass(15_001);
    refuse();
    let (_, st2) = api.get(&Who::Nobody, "/api/v1/status");
    assert_eq!(st2["components"][0]["state"], "degraded");
    assert_eq!(st2["components"][1]["state"], "degraded");
    assert_eq!(st2["write_overload"]["refusals_5m"], json!(2));
    let incidents = st2["incidents"].as_array().unwrap();
    assert_eq!(incidents.len(), 1, "{st2}");
    assert!(incidents[0]["summary"].as_str().unwrap().contains("Task API writes overloaded: 2 write(s) refused in the last 5 minutes"));
    let (_, live2) = api.get(&Who::Nobody, "/api/v1/status/live");
    assert_eq!(live2["service"]["write_overload"]["refusals_5m"], json!(2));

    // Issue #218499: sustain refusals across >5 minutes so cumulative episode refusals > refusals_5m;
    // the incident summary must still report the exact 5-minute window count matching write_overload.refusals_5m.
    for _ in 0..15 {
        api.pass(25_000);
        refuse();
    }
    let (_, st_long) = api.get(&Who::Nobody, "/api/v1/status");
    let refusals_5m = st_long["write_overload"]["refusals_5m"].as_u64().unwrap();
    assert!(refusals_5m < 17, "5m ring must roll off refusals older than 5 minutes: {st_long}");
    let expected_phrase = format!("Task API writes overloaded: {refusals_5m} write(s) refused in the last 5 minutes");
    assert!(
        st_long["incidents"][0]["summary"].as_str().unwrap().contains(&expected_phrase),
        "expected {expected_phrase:?} in {}",
        st_long["incidents"][0]["summary"],
    );

    // After 30 s recovery window, write_overload is omitted and incidents are cleared again.
    api.pass(30_000);
    let (_, st3) = api.get(&Who::Nobody, "/api/v1/status");
    assert!(st3.get("write_overload").is_none(), "{st3}");
    assert_eq!(st3["incidents"], json!([]));
    assert_eq!(st3["components"][0]["state"], "ok");
    let (_, live3) = api.get(&Who::Nobody, "/api/v1/status/live");
    assert!(live3["service"].get("write_overload").is_none(), "{live3}");

    // The day keeps what `write_overload` has forgotten: all 17, without a class, as SQLite was busy under a request that had its turn.
    assert!(live0["service"].get("write_refusals").is_none(), "{live0}");
    let all = json!([{ "reason": "sqlite-busy", "count": 17 }]);
    assert_eq!(live3["service"]["write_refusals"], json!({ "1h": all, "24h": all }), "{live3}");
    api.pass(62 * 60_000);
    let (_, live4) = api.get(&Who::Nobody, "/api/v1/status/live");
    assert_eq!(live4["service"]["write_refusals"], json!({ "1h": [], "24h": all }), "{live4}");
    api.pass(24 * 60 * 60_000);
    let (_, live5) = api.get(&Who::Nobody, "/api/v1/status/live");
    assert!(live5["service"].get("write_refusals").is_none(), "{live5}");
}

#[test]
fn auto_review_budget_cap_and_null_fallback() {
    let api = Api::new();
    // 1. null cap overrides fall back to safe defaults (not $0).
    {
        let mut flags = (*api.env.app.flags.read().as_ref()).clone();
        flags.auto_review = Some(json!({
            "functionName": "reviewer",
            "model": "test",
            "limits": { "perItemUsd": null, "perDayUsd": null, "perMonthUsd": null }
        }));
        *api.env.app.flags.write() = std::sync::Arc::new(flags);
    }
    {
        let ctx = api.env.app.ctx(Db::hold(&api.env.db));
        let resolved = shrincs_api::autoreview::limits_resolved(&ctx);
        assert_eq!(resolved.per_item_usd, shrincs_api::autoreview::PER_ITEM_USD);
        assert_eq!(resolved.per_day_usd, shrincs_api::autoreview::PER_DAY_USD);
        assert_eq!(resolved.per_month_usd, shrincs_api::autoreview::PER_MONTH_USD);
        assert_eq!(shrincs_api::autoreview::active_budget_cap(&ctx, ctx.now()).unwrap(), None);
    }
    let (_, live_ok) = api.get(&Who::Nobody, "/api/v1/status/live");
    assert_eq!(live_ok["throughput"]["budgets"]["auto_review"]["day_cap_usd"], js::num(shrincs_api::autoreview::PER_DAY_USD));
    assert_eq!(live_ok["throughput"]["budgets"]["auto_review"]["month_cap_usd"], js::num(shrincs_api::autoreview::PER_MONTH_USD));
    assert!(live_ok["throughput"]["budgets"]["auto_review"].get("capped").is_none());

    // 2. Exhausted day cap exposes `capped: "day-cap"` on /status/live and incident on /status when audited.
    {
        let mut flags = (*api.env.app.flags.read().as_ref()).clone();
        flags.auto_review = Some(json!({
            "functionName": "reviewer",
            "model": "test",
            "limits": { "perItemUsd": 2.0, "perDayUsd": 2.0, "perMonthUsd": 100.0 }
        }));
        *api.env.app.flags.write() = std::sync::Arc::new(flags);
    }
    let now_iso = js::iso(api.env.clock.load(std::sync::atomic::Ordering::SeqCst));
    let day = &now_iso[..10];
    let month = &now_iso[..7];
    {
        let ctx = api.env.app.ctx(Db::hold(&api.env.db));
        ctx.db.run(
            "INSERT INTO auto_review_jobs (id, kind, object, content_hash, state, reserved_micros, actual_micros, day, month, created_at, updated_at)
             VALUES ('ARJ-CAP-1', 'finding', 'FND-000001', 'h', 'done', 0, 1500000, ?, ?, ?, ?)",
            rusqlite::params![day, month, &now_iso, &now_iso],
        ).unwrap();
        shrincs_api::audit::append_audit(&ctx, shrincs_api::audit::AuditInput {
            at: now_iso.clone(),
            actor: "system:auto-review".into(),
            op: "auto-review.budget",
            object: "day-cap".into(),
            new_state: Some("refused".into()),
            request_id: "auto-review".into(),
            ..Default::default()
        }).unwrap();
    }
    // Advance clock slightly past caches so both /status and /status/live rebuild cleanly.
    api.pass(20_000);
    let (_, live_cap) = api.get(&Who::Nobody, "/api/v1/status/live");
    assert_eq!(live_cap["throughput"]["budgets"]["auto_review"]["capped"], json!("day-cap"));
    let (_, status_cap) = api.get(&Who::Nobody, "/api/v1/status");
    let incidents = status_cap["incidents"].as_array().unwrap();
    assert_eq!(incidents.len(), 1, "{status_cap}");
    assert!(incidents[0]["summary"].as_str().unwrap().contains("Auto-review paused by budget cap (day-cap)"));
}

#[test]
fn heartbeat_and_next_reuse_authorized_throughput_and_audit_expire_once() {
    let api = Api::new();
    let person_id = 9_500_077;
    let who = api.sign_in(person_id);
    assert_eq!(api.ask(&who, "PUT", "/api/v1/me/profile", profile()).0, 200);
    // Promote to T2 and attach an expired throughput override so the very first mutation triggers `throughput.expire`.
    {
        let db = Db::hold(&api.env.db);
        db.run("UPDATE people SET tier = 'T2' WHERE id = ?", [person_id]).unwrap();
        db.run(
            "INSERT INTO controls (scope, value, reason, by, at)
             VALUES (?, '{\"profile\":\"earned-proven\",\"expires\":\"2026-01-01T00:00:00.000Z\",\"reason\":\"r\",\"by\":\"u1\"}', 'r', 'u1', '2025-12-30T00:00:00.000Z')",
            [format!("throughput:{person_id}")],
        )
        .unwrap();
    }

    // Claim a task (also exercises authorize -> throughput reuse and expires the stale throughput override exactly once).
    let (code, claimed) = api.ask(&who, "POST", "/api/v1/leases/claim", claim("TASK-000002"));
    assert_eq!(code, 200, "{claimed}");
    let lease_id = claimed["lease"]["id"].as_str().unwrap().to_owned();
    assert_eq!(
        api.count(&format!("SELECT COUNT(*) FROM audit WHERE op = 'throughput.expire' AND object = 'u{person_id}'")),
        1,
        "expired throughput override must be audited exactly once",
    );

    // First heartbeat (hb_seq 0 -> 1) always succeeds.
    let (code, hb1) = api.ask(&who, "POST", &format!("/api/v1/leases/{lease_id}/heartbeat"), json!({ "seq": 1 }));
    assert_eq!(code, 200, "{hb1}");
    // Immediate second heartbeat (hb_seq 1 -> 2, 1 second later) must enforce T2 heartbeat_min_interval_seconds via cached AuthorizedThroughput.
    api.pass(1_000);
    let (code, hb2) = api.ask(&who, "POST", &format!("/api/v1/leases/{lease_id}/heartbeat"), json!({ "seq": 2 }));
    assert_eq!((code, hb2["reason"].as_str()), (429, Some("heartbeat-min-interval")), "{hb2}");

    // Grant an active throughput profile with shorter heartbeat_min_interval_seconds (or check fresh request sees updated control):
    // Fresh request after control/profile change computes fresh throughput (not stale across requests).
    let short_profile = {
        let pol = api.env.app.content.read().policy.clone();
        pol.at(&["rates", "profiles"])
            .and_then(Value::as_object)
            .and_then(|m| {
                m.iter().find_map(|(name, v)| {
                    let s = v.get("heartbeat_min_interval_seconds").and_then(Value::as_f64)?;
                    (s <= 10.0).then(|| (name.clone(), s))
                })
            })
    };
    if let Some((prof_name, secs)) = short_profile {
        {
            let db = Db::hold(&api.env.db);
            db.run(
                "INSERT OR REPLACE INTO controls (scope, value, reason, by, at) VALUES (?, ?, 'r', 'u1', '2026-12-10T00:00:00.000Z')",
                [
                    format!("throughput:{person_id}"),
                    json!({ "profile": prof_name, "expires": "2099-01-01T00:00:00.000Z", "reason": "r", "by": "u1" }).to_string(),
                ],
            )
            .unwrap();
        }
        api.pass((secs as i64 + 1) * 1_000);
        let (code, hb3) = api.ask(&who, "POST", &format!("/api/v1/leases/{lease_id}/heartbeat"), json!({ "seq": 2 }));
        assert_eq!(code, 200, "fresh request after profile change must see updated heartbeat_min_interval_seconds: {hb3}");
    }
    assert_eq!(
        api.count(&format!("SELECT COUNT(*) FROM audit WHERE op = 'throughput.expire' AND object = 'u{person_id}'")),
        1,
    );
}

#[test]
fn release_accepts_inline_outcome_note_and_post_release_grace_allows_one_outcome_note() {
    let api = Api::new();
    let holder = api.sign_in(9_500_088);
    assert_eq!(api.ask(&holder, "PUT", "/api/v1/me/profile", profile()).0, 200);

    // 1. Atomic inline outcome note on POST /api/v1/leases/:id/release (plain string).
    let (code, c1) = api.ask(&holder, "POST", "/api/v1/leases/claim", claim("TASK-000002"));
    assert_eq!(code, 200, "{c1}");
    let l1 = c1["lease"]["id"].as_str().unwrap().to_owned();
    let (code, rel1) = api.ask(
        &holder,
        "POST",
        &format!("/api/v1/leases/{l1}/release"),
        json!({ "reason": "other", "note": "Stopped after verifying preconditions do not hold." }),
    );
    assert_eq!(code, 200, "{rel1}");
    assert_eq!(rel1["note"]["type"], "outcome");
    assert_eq!(api.count(&format!("SELECT COUNT(*) FROM notes WHERE lease = '{l1}' AND type = 'outcome'")), 1);
    // A second outcome note during grace is refused because one already exists.
    let (code, dup) = api.ask(&holder, "POST", &format!("/api/v1/leases/{l1}/notes"), json!({ "type": "outcome", "text": "Second outcome note." }));
    assert_eq!((code, dup["reason"].as_str()), (400, Some("lease-released")), "{dup}");

    // 2. Release without inline note, then post one outcome note within the 10-minute grace window.
    let holder2 = api.sign_in(9_500_089);
    assert_eq!(api.ask(&holder2, "PUT", "/api/v1/me/profile", profile()).0, 200);
    let (code, c2) = api.ask(&holder2, "POST", "/api/v1/leases/claim", claim("TASK-000002"));
    assert_eq!(code, 200, "{c2}");
    let l2 = c2["lease"]["id"].as_str().unwrap().to_owned();
    let (code, rel2) = api.ask(&holder2, "POST", &format!("/api/v1/leases/{l2}/release"), json!({ "reason": "other" }));
    assert_eq!(code, 200, "{rel2}");
    // Non-outcome notes remain refused after release.
    let (code, prog) = api.ask(&holder2, "POST", &format!("/api/v1/leases/{l2}/notes"), json!({ "type": "progress", "text": "Late progress note." }));
    assert_eq!((code, prog["reason"].as_str()), (400, Some("lease-released")), "{prog}");
    // One outcome note within 10 min succeeds.
    api.pass(5 * 60 * 1000);
    let (code, ok_note) = api.ask(&holder2, "POST", &format!("/api/v1/leases/{l2}/notes"), json!({ "type": "outcome", "text": "Delayed outcome note after 503." }));
    assert_eq!(code, 200, "{ok_note}");
    assert_eq!(ok_note["type"], "outcome");

    // 3. Past the 10-minute grace window, even an outcome note is refused.
    let holder3 = api.sign_in(9_500_090);
    assert_eq!(api.ask(&holder3, "PUT", "/api/v1/me/profile", profile()).0, 200);
    let (code, c3) = api.ask(&holder3, "POST", "/api/v1/leases/claim", claim("TASK-000002"));
    assert_eq!(code, 200, "{c3}");
    let l3 = c3["lease"]["id"].as_str().unwrap().to_owned();
    let (code, rel3) = api.ask(&holder3, "POST", &format!("/api/v1/leases/{l3}/release"), json!({ "reason": "other" }));
    assert_eq!(code, 200, "{rel3}");
    api.pass(11 * 60 * 1000);
    let (code, late) = api.ask(&holder3, "POST", &format!("/api/v1/leases/{l3}/notes"), json!({ "type": "outcome", "text": "Too late." }));
    assert_eq!((code, late["reason"].as_str()), (400, Some("lease-released")), "{late}");
}
