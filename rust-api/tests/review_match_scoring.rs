//! Issue #117425: review_history match scoring for non-penalized verdicts (`trivial_is_free` and
//! `duplicate-of` on accepted/refuted findings) and updating `repo`/`lease` rows on outcome overturns.
mod common;
use common::{Env, NOW};
use serde_json::json;
use shrincs_api::{
    checker::model::{FindingBundle, RecordFile, RepoContent},
    db::Db,
    js::iso,
    people::project_inputs,
    tasks::{import_repo, mark_matched, record_review_history},
};
use std::sync::Arc;

fn add_person(ctx: &shrincs_api::context::Ctx, id: i64, login: &str) {
    ctx.db
        .run(
            "INSERT OR IGNORE INTO people (id, login, created_at, tier, tier_inputs, capability, updated_at)
             VALUES (?, ?, '2020-01-01T00:00:00.000Z', 'T2', '{}', '{\"tracks\":[\"general\"],\"tools\":[]}', ?)",
            rusqlite::params![id, login, iso(NOW)],
        )
        .unwrap();
}

fn add_designation(ctx: &shrincs_api::context::Ctx, object: &str, verdict: &str, severity: Option<&str>) {
    ctx.db
        .run(
            "INSERT OR REPLACE INTO designations
             (object, kind, job, content_hash, verdict, severity, confidence, duplicate_of, citations, reasoning, model, cost_micros, effect, confirmed_by, confirmed_at, at)
             VALUES (?, 'finding', 'ARJ-1', 'h1', ?, ?, 0.95, NULL, '[]', 'test', 'claude', 0, 'decides', NULL, NULL, '2026-12-15T20:00:00.000Z')",
            rusqlite::params![object, verdict, severity],
        )
        .unwrap();
}

fn finding_record(id: &str, claimed_severity: &str, author: i64) -> Arc<RecordFile> {
    Arc::new(RecordFile {
        path: format!("findings/{id}/finding.md"),
        data: json!({
            "id": id,
            "type": "finding",
            "title": "Test finding",
            "summary": "Test summary.",
            "authors": [author],
            "created": "2026-12-15",
            "updated": "2026-12-15",
            "claimed_severity": claimed_severity,
            "review_round": 1,
        }),
        body: String::new(),
    })
}

fn review_record(id: &str, subject: &str, reviewer: i64, verdict: &str, duplicate_of: Option<&str>) -> Arc<RecordFile> {
    let mut data = json!({
        "id": id,
        "type": "review",
        "title": "Test review",
        "summary": "Test review.",
        "authors": [reviewer],
        "created": "2026-12-15",
        "updated": "2026-12-15",
        "subject": subject,
        "review_round": 1,
        "verdict": verdict,
        "severity_assessment": { "level": "informational", "definition": "informational" },
    });
    if let Some(canon) = duplicate_of {
        data["duplicate_of"] = json!(canon);
    }
    Arc::new(RecordFile { path: format!("findings/{subject}/reviews/{id}.md"), data, body: String::new() })
}

fn decision_record(id: &str, subject: &str, outcome: &str) -> Arc<RecordFile> {
    Arc::new(RecordFile {
        path: format!("findings/{subject}/decisions/{id}.md"),
        data: json!({
            "id": id,
            "type": "decision",
            "title": "Maintainer decision",
            "summary": "Overturns outcome.",
            "authors": [6456095],
            "created": "2026-12-16",
            "updated": "2026-12-16",
            "subject": subject,
            "outcome": outcome,
        }),
        body: String::new(),
    })
}

fn matched_of(ctx: &shrincs_api::context::Ctx, reviewer: i64, subject: &str) -> Option<i64> {
    ctx.db
        .get::<Option<i64>>(
            "SELECT matched FROM review_history WHERE reviewer = ? AND subject = ?",
            rusqlite::params![reviewer, subject],
        )
        .unwrap()
        .flatten()
}

fn bundle(finding: Arc<RecordFile>, reviews: Vec<Arc<RecordFile>>, decisions: Vec<Arc<RecordFile>>) -> FindingBundle {
    FindingBundle { finding, reviews, decisions, withdrawal: None, dir: String::new(), evidence: vec![] }
}

#[test]
fn non_penalized_trivial_is_free_and_duplicate_of_excluded_from_match_rate() {
    let env = Env::new();
    let ctx = env.app.ctx(Db::hold(&env.db));
    for id in 100..=106 {
        add_person(&ctx, id, &format!("user_{id}"));
    }

    // Designate each finding to mirror cumulative auto-review settlement.
    add_designation(&ctx, "FND-700001", "trivial", Some("informational"));
    add_designation(&ctx, "FND-700002", "trivial", Some("medium"));
    add_designation(&ctx, "FND-700003", "valid", Some("informational"));
    add_designation(&ctx, "FND-700004", "invalid", Some("informational"));

    // 1. Informational finding closed as trivial_is_free.
    let f_info_triv = bundle(
        finding_record("FND-700001", "informational", 100),
        vec![
            review_record("REV-700001", "FND-700001", 101, "trivial", None),
            review_record("REV-700002", "FND-700001", 102, "trivial", None),
            review_record("REV-700003", "FND-700001", 103, "valid", None),
            review_record("REV-700004", "FND-700001", 104, "valid-narrower", None),
            review_record("REV-700005", "FND-700001", 105, "duplicate-of", Some("FND-000001")),
        ],
        vec![],
    );

    // 2. Medium finding closed as trivial (NOT trivial_is_free: overclaim refutation still penalizes valid).
    let f_med_triv = bundle(
        finding_record("FND-700002", "medium", 100),
        vec![
            review_record("REV-700011", "FND-700002", 101, "trivial", None),
            review_record("REV-700012", "FND-700002", 102, "trivial", None),
            review_record("REV-700013", "FND-700002", 103, "valid", None),
            review_record("REV-700014", "FND-700002", 105, "duplicate-of", Some("FND-000001")),
        ],
        vec![],
    );

    // 3. Accepted informational finding with valid, invalid, and duplicate-of reviews.
    let f_accepted = bundle(
        finding_record("FND-700003", "informational", 100),
        vec![
            review_record("REV-700021", "FND-700003", 103, "valid", None),
            review_record("REV-700022", "FND-700003", 104, "valid", None),
            review_record("REV-700023", "FND-700003", 106, "invalid", None),
            review_record("REV-700024", "FND-700003", 105, "duplicate-of", Some("FND-000001")),
        ],
        vec![],
    );

    // 4. Standard refuted informational finding (invalid, NOT trivial_is_free): valid must still be matched=0, duplicate-of NULL.
    let f_std_refuted = bundle(
        finding_record("FND-700004", "informational", 100),
        vec![
            review_record("REV-700031", "FND-700004", 101, "invalid", None),
            review_record("REV-700032", "FND-700004", 102, "invalid", None),
            review_record("REV-700033", "FND-700004", 104, "valid", None),
            review_record("REV-700034", "FND-700004", 105, "duplicate-of", Some("FND-000001")),
        ],
        vec![],
    );

    let repo = Arc::new(RepoContent {
        findings: vec![f_info_triv, f_med_triv, f_accepted, f_std_refuted],
        ..Default::default()
    });
    import_repo(&ctx, "req-1", "test", Some(repo), false).unwrap();

    // FND-700001 (informational, trivial_is_free): trivial=1; valid, valid-narrower, duplicate-of = NULL.
    assert_eq!(matched_of(&ctx, 101, "FND-700001"), Some(1));
    assert_eq!(matched_of(&ctx, 102, "FND-700001"), Some(1));
    assert_eq!(matched_of(&ctx, 103, "FND-700001"), None);
    assert_eq!(matched_of(&ctx, 104, "FND-700001"), None);
    assert_eq!(matched_of(&ctx, 105, "FND-700001"), None);

    // FND-700002 (medium, NOT trivial_is_free): trivial=1, valid=0, duplicate-of=NULL.
    assert_eq!(matched_of(&ctx, 101, "FND-700002"), Some(1));
    assert_eq!(matched_of(&ctx, 103, "FND-700002"), Some(0));
    assert_eq!(matched_of(&ctx, 105, "FND-700002"), None);

    // FND-700003 (accepted): valid=1, invalid=0, duplicate-of=NULL.
    assert_eq!(matched_of(&ctx, 103, "FND-700003"), Some(1));
    assert_eq!(matched_of(&ctx, 104, "FND-700003"), Some(1));
    assert_eq!(matched_of(&ctx, 106, "FND-700003"), Some(0));
    assert_eq!(matched_of(&ctx, 105, "FND-700003"), None);

    // FND-700004 (standard refuted): invalid=1, valid=0, duplicate-of=NULL.
    assert_eq!(matched_of(&ctx, 101, "FND-700004"), Some(1));
    assert_eq!(matched_of(&ctx, 104, "FND-700004"), Some(0));
    assert_eq!(matched_of(&ctx, 105, "FND-700004"), None);

    // Reviewer 103: 1 matched (FND-700003), 1 penalized miss (FND-700002), 1 non-penalized trivial_is_free (FND-700001) -> 1/2 = 0.5 (not 1/3 = 0.333).
    let p103 = project_inputs(&ctx, 103, NOW).unwrap();
    assert_eq!(p103.matched_reviews, 1.0);
    assert_eq!(p103.match_rate, 0.5);

    // Reviewer 105: only non-penalized duplicate-of votes -> 0 decided, match_rate 0.0 (not penalized misses).
    let p105 = project_inputs(&ctx, 105, NOW).unwrap();
    assert_eq!(p105.matched_reviews, 0.0);
    assert_eq!(p105.match_rate, 0.0);
}

#[test]
fn overturn_updates_repo_and_lease_rows_and_preserves_outcome_source() {
    let env = Env::new();
    let ctx = env.app.ctx(Db::hold(&env.db));
    for id in 200..=204 {
        add_person(&ctx, id, &format!("user_{id}"));
    }

    // Seed a lease-sourced row for reviewer 202 and an explicit review.result ('outcome') row for reviewer 204.
    record_review_history(&ctx, Some(202), &[200], "FND-700010", "2026-12-15T10:00:00Z", "lease", None).unwrap();
    record_review_history(&ctx, Some(204), &[200], "FND-700010", "2026-12-15T10:00:00Z", "outcome", Some(1)).unwrap();

    // Import 1: designation settles FND-700010 as refuted (invalid).
    add_designation(&ctx, "FND-700010", "invalid", Some("informational"));
    let reviews = vec![
        review_record("REV-700101", "FND-700010", 201, "valid", None),
        review_record("REV-700102", "FND-700010", 202, "invalid", None),
        review_record("REV-700103", "FND-700010", 203, "invalid", None),
        review_record("REV-700104", "FND-700010", 204, "valid", None),
    ];
    let repo1 = Arc::new(RepoContent {
        findings: vec![bundle(finding_record("FND-700010", "informational", 200), reviews.clone(), vec![])],
        ..Default::default()
    });
    import_repo(&ctx, "req-overturn-1", "test", Some(repo1), false).unwrap();

    assert_eq!(matched_of(&ctx, 201, "FND-700010"), Some(0)); // repo: valid on refuted -> 0
    assert_eq!(matched_of(&ctx, 202, "FND-700010"), Some(1)); // lease: invalid on refuted -> 1
    assert_eq!(matched_of(&ctx, 203, "FND-700010"), Some(1)); // repo: invalid on refuted -> 1
    assert_eq!(matched_of(&ctx, 204, "FND-700010"), Some(1)); // outcome: preserved at 1

    // Import 2: DEC-000001 overturns FND-700010 to accepted.
    let repo2 = Arc::new(RepoContent {
        findings: vec![bundle(
            finding_record("FND-700010", "informational", 200),
            reviews.clone(),
            vec![decision_record("DEC-000001", "FND-700010", "accepted")],
        )],
        ..Default::default()
    });
    import_repo(&ctx, "req-overturn-2", "test", Some(repo2), false).unwrap();

    assert_eq!(matched_of(&ctx, 201, "FND-700010"), Some(1)); // flipped 0 -> 1
    assert_eq!(matched_of(&ctx, 202, "FND-700010"), Some(0)); // lease row flipped 1 -> 0
    assert_eq!(matched_of(&ctx, 203, "FND-700010"), Some(0)); // repo row flipped 1 -> 0
    assert_eq!(matched_of(&ctx, 204, "FND-700010"), Some(1)); // outcome row still preserved

    let p201 = project_inputs(&ctx, 201, NOW).unwrap();
    assert_eq!(p201.matched_reviews, 1.0);
    assert_eq!(p201.match_rate, 1.0);

    let p202 = project_inputs(&ctx, 202, NOW).unwrap();
    assert_eq!(p202.matched_reviews, 0.0);
    assert_eq!(p202.match_rate, 0.0);

    // Import 3: FND-700010 is reopened (no longer decided) -> repo & lease rows clear to NULL, outcome preserved.
    ctx.db.run("DELETE FROM designations WHERE object = 'FND-700010'", []).unwrap();
    let repo3 = Arc::new(RepoContent {
        findings: vec![bundle(
            finding_record("FND-700010", "informational", 200),
            reviews,
            vec![decision_record("DEC-000002", "FND-700010", "reopened")],
        )],
        ..Default::default()
    });
    import_repo(&ctx, "req-overturn-3", "test", Some(repo3), false).unwrap();

    assert_eq!(matched_of(&ctx, 201, "FND-700010"), None);
    assert_eq!(matched_of(&ctx, 202, "FND-700010"), None);
    assert_eq!(matched_of(&ctx, 203, "FND-700010"), None);
    assert_eq!(matched_of(&ctx, 204, "FND-700010"), Some(1));

    // Direct mark_matched also updates repo/lease rows on overturn and preserves outcome rows.
    mark_matched(&ctx, "FND-700010", Some("support"), &[(201, Some("valid".into())), (204, Some("invalid".into()))]).unwrap();
    assert_eq!(matched_of(&ctx, 201, "FND-700010"), Some(1));
    assert_eq!(matched_of(&ctx, 204, "FND-700010"), Some(1));
    mark_matched(&ctx, "FND-700010", Some("refute"), &[(201, Some("valid".into()))]).unwrap();
    assert_eq!(matched_of(&ctx, 201, "FND-700010"), Some(0));
}

#[test]
fn heals_existing_stale_zero_on_trivial_is_free_import() {
    let env = Env::new();
    let ctx = env.app.ctx(Db::hold(&env.db));
    for id in 300..=303 {
        add_person(&ctx, id, &format!("user_{id}"));
    }

    // Simulate pre-existing buggy state: repo-sourced row frozen at matched = 0 on a trivial_is_free finding.
    record_review_history(&ctx, Some(303), &[300], "FND-700020", "2026-12-15", "repo", Some(0)).unwrap();
    assert_eq!(matched_of(&ctx, 303, "FND-700020"), Some(0));

    add_designation(&ctx, "FND-700020", "trivial", Some("low"));
    let repo = Arc::new(RepoContent {
        findings: vec![bundle(
            finding_record("FND-700020", "low", 300),
            vec![
                review_record("REV-700201", "FND-700020", 301, "trivial", None),
                review_record("REV-700202", "FND-700020", 302, "trivial", None),
                review_record("REV-700203", "FND-700020", 303, "valid", None),
            ],
            vec![],
        )],
        ..Default::default()
    });
    import_repo(&ctx, "req-heal", "test", Some(repo), false).unwrap();

    assert_eq!(matched_of(&ctx, 301, "FND-700020"), Some(1));
    assert_eq!(matched_of(&ctx, 303, "FND-700020"), None);
}
