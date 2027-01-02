//! Least-privilege sessions must not inherit their owner's private worker reads.
mod common;

use common::api::{Api, Who, claim, profile};
use serde_json::json;
use shrincs_api::{auth::{ASK_ONLY_CHANNEL, SessionOptions, create_session}, db::Db};

#[test]
fn ask_only_tokens_cannot_read_holder_data_or_presubmit() {
    let api = Api::new();
    let worker = api.sign_in(42);
    assert_eq!(api.ask(&worker, "PUT", "/api/v1/me/profile", profile()).0, 200);
    let (status, packet) = api.ask(&worker, "POST", "/api/v1/leases/claim", claim("TASK-000002"));
    assert_eq!(status, 200, "{packet}");
    let lease = packet["lease"]["id"].as_str().unwrap();
    let notes_path = format!("/api/v1/leases/{lease}?include_notes=1");
    let packet_path = format!("/api/v1/leases/{lease}?include_packet=1");
    let presubmit_path = format!("/api/v1/leases/{lease}/presubmit");
    let (note_status, note) = api.ask(&worker, "POST", &format!("/api/v1/leases/{lease}/notes"), json!({
        "type": "progress", "content": "Private worker checkpoint, unavailable to ask-only credentials."
    }));
    assert_eq!(note_status, 200, "{note}");

    let scoped = {
        let ctx = api.env.app.ctx(Db::hold(&api.env.db));
        create_session(&ctx, 42, "contributor", ASK_ONLY_CHANNEL, SessionOptions::default()).unwrap()
    };
    let ask_token = Who::Token(scoped.access_token.clone());
    let ask_cookie = Who::Browser {
        cookie: format!("__Host-shrincs_session={}", scoped.access_token),
        csrf: scoped.csrf_token,
    };
    for path in ["/api/v1/leases?mine=1", &notes_path, &packet_path] {
        let (status, body) = api.get(&worker, path);
        assert_eq!(status, 200, "worker {path}: {body}");
        for who in [&ask_token, &ask_cookie] {
            let (status, body) = api.get(who, path);
            assert_eq!(status, 403, "ask-only {path}: {body}");
            assert_eq!(body["reason"], "ask-only-token-scope");
            assert!(!body.to_string().contains("Private worker checkpoint"));
        }
    }
    for who in [&ask_token, &ask_cookie] {
        let (status, body) = api.ask(who, "POST", &presubmit_path, json!({}));
        assert_eq!(status, 403, "{body}");
        assert_eq!(body["reason"], "ask-only-token-scope");
    }
    // Public lease browsing remains available to everyone, including Ask browser sessions.
    for who in [&Who::Nobody, &ask_token, &ask_cookie] {
        assert_eq!(api.get(who, "/api/v1/leases").0, 200);
        let (status, body) = api.get(who, &format!("/api/v1/leases/{lease}"));
        assert_eq!(status, 200, "{body}");
        assert!(body.get("notes").is_none());
    }
}
