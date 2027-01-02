//! Verification of migration v31 SQLite indexes, EXPLAIN QUERY PLAN plans, sargable outage_grace cleanup,
//! and lease_reservations cleanup.
mod common;

use common::Env;
use shrincs_api::{
    db::{Db, open_db, params},
    leases::sweep,
    migrations::MIGRATIONS,
    util::{DAY, HOUR, iso},
};

fn explain(db: &Db, sql: &str) -> Vec<String> {
    db.all::<(i64, i64, i64, String)>(&format!("EXPLAIN QUERY PLAN {sql}"), [])
        .unwrap_or_else(|e| panic!("EXPLAIN failed for `{sql}`: {e:?}"))
        .into_iter()
        .map(|(_, _, _, detail)| detail)
        .collect()
}

#[test]
fn v31_indexes_exist_and_query_plans_use_them() {
    assert_eq!(MIGRATIONS.len(), 34);
    let shared = open_db(None).unwrap();
    let db = Db::hold(&shared);
    assert_eq!(db.count("SELECT version FROM schema_version", []).unwrap(), 34);

    let expected_indexes = [
        "leases_issued_at",
        "submissions_at",
        "merges_merged_at",
        "prs_merged_updated",
        "auto_review_jobs_done_updated",
        "auto_review_jobs_dispatched_updated",
        "auto_review_jobs_queued_created",
        "intake_state_received_at",
        "reports_state_at",
        "designations_provisional",
        "designations_prover_unverified",
        "lease_reservations_ended",
        // Existing index preserved for rollback safety and live_status GROUP BY / queued MIN.
        "auto_review_jobs_state",
    ];
    for idx in expected_indexes {
        assert!(
            db.exists("SELECT 1 FROM sqlite_master WHERE type = 'index' AND name = ?", [idx]).unwrap(),
            "missing expected index `{idx}`",
        );
    }

    let cases = [
        ("leases_issued_at", "SELECT issued_at FROM leases WHERE issued_at >= '2026-12-01T00:00:00Z'"),
        ("submissions_at", "SELECT at FROM submissions WHERE at >= '2026-12-01T00:00:00Z'"),
        ("merges_merged_at", "SELECT merged_at FROM merges WHERE merged_at >= '2026-12-01T00:00:00Z'"),
        (
            "prs_merged_updated",
            "SELECT updated_at FROM prs INDEXED BY prs_merged_updated WHERE state = 'merged' AND updated_at >= '2026-12-01T00:00:00Z'",
        ),
        (
            "auto_review_jobs_done_updated",
            "SELECT updated_at FROM auto_review_jobs INDEXED BY auto_review_jobs_done_updated WHERE state = 'done' AND updated_at >= '2026-12-01T00:00:00Z'",
        ),
        (
            "auto_review_jobs_dispatched_updated",
            "SELECT COUNT(*) FROM auto_review_jobs INDEXED BY auto_review_jobs_dispatched_updated WHERE state = 'dispatched' AND updated_at <= '2026-12-01T00:00:00Z'",
        ),
        (
            "auto_review_jobs_queued_created",
            "SELECT * FROM auto_review_jobs INDEXED BY auto_review_jobs_queued_created WHERE state = 'queued' ORDER BY created_at ASC, id ASC LIMIT 20",
        ),
        (
            "intake_state_received_at",
            "SELECT id FROM intake WHERE state = 'intake' ORDER BY received_at ASC, id ASC LIMIT 20",
        ),
        (
            "reports_state_at",
            "SELECT id FROM reports WHERE state = 'open' ORDER BY at ASC, id ASC LIMIT 20",
        ),
        (
            "designations_provisional",
            "SELECT object FROM designations WHERE effect = 'provisional' AND confirmed_by IS NULL ORDER BY at ASC, object ASC LIMIT 20",
        ),
        (
            "designations_prover_unverified",
            "SELECT object FROM designations WHERE proof_related = 1 AND prover_verified_by IS NULL ORDER BY at ASC, object ASC LIMIT 20",
        ),
        (
            "lease_reservations_ended",
            "DELETE FROM lease_reservations WHERE state != 'pending' AND COALESCE(ended_at, expires_at) < '2026-12-01T00:00:00Z'",
        ),
        (
            "sqlite_autoindex_meta_1",
            "DELETE FROM meta WHERE key >= 'outage_grace:' AND key < 'outage_grace;' AND value < '2026-12-01T00:00:00Z'",
        ),
    ];

    for (index_name, sql) in cases {
        let plan = explain(&db, sql);
        let joined = plan.join(" | ");
        assert!(
            joined.contains(index_name),
            "expected `{index_name}` in query plan for `{sql}`, got: {joined}",
        );
        // Reject full table scans (`SCAN <table>` without `USING`) and temporary sort B-trees.
        let has_table_scan = plan.iter().any(|d| d.starts_with("SCAN ") && !d.contains(" USING "));
        assert!(
            !has_table_scan && !joined.contains("TEMP B-TREE"),
            "unexpected table SCAN or TEMP B-TREE for `{sql}`: {joined}",
        );
    }
}

#[test]
fn sweep_outage_grace_range_and_lease_reservations_cleanup_boundaries() {
    let env = Env::new();
    let ctx = env.app.ctx(Db::hold(&env.db));
    let now = ctx.now();
    let old = iso(now - 2 * DAY);
    let fresh = iso(now - HOUR);
    let future = iso(now + HOUR);

    // Seed outage_grace boundaries: ':' is ASCII 58, ';' is ASCII 59.
    for (k, v) in [
        ("outage_grace:LSE-1", &old),
        ("outage_grace:LSE-2", &fresh),
        ("outage_grace;other", &old),
        ("worker_sweep_at", &old),
    ] {
        ctx.db.run("INSERT OR REPLACE INTO meta (key, value) VALUES (?, ?)", [k, v.as_str()]).unwrap();
    }

    // Seed lease_reservations: old non-pending (deleted), fresh non-pending (retained),
    // old non-pending with NULL ended_at falling back to expires_at (deleted),
    // and future pending (retained).
    ctx.db
        .run(
            "INSERT INTO lease_reservations (id, task, holder, state, created_at, expires_at, ended_at) VALUES
             ('RES-OLD-CANCELLED', 'TASK-000001', 101, 'cancelled', ?1, ?1, ?1),
             ('RES-OLD-NULL-END',  'TASK-000002', 102, 'expired',   ?1, ?1, NULL),
             ('RES-FRESH-DONE',    'TASK-000003', 103, 'confirmed', ?2, ?2, ?2),
             ('RES-PENDING',       'TASK-000004', 104, 'pending',   ?2, ?3, NULL)",
            params![&old, &fresh, &future],
        )
        .unwrap();

    sweep(&ctx, now, Some("test-v31-cleanup")).unwrap();

    let remaining_meta: Vec<String> = ctx
        .db
        .all("SELECT key FROM meta WHERE key IN ('outage_grace:LSE-1','outage_grace:LSE-2','outage_grace;other','worker_sweep_at') ORDER BY key", [])
        .unwrap();
    assert_eq!(remaining_meta, vec!["outage_grace:LSE-2", "outage_grace;other", "worker_sweep_at"]);

    let remaining_res: Vec<String> = ctx
        .db
        .all("SELECT id FROM lease_reservations ORDER BY id", [])
        .unwrap();
    assert_eq!(remaining_res, vec!["RES-FRESH-DONE", "RES-PENDING"]);
}

/// Closing one PR looks up that PR's submissions by index. The condition it replaced, shared with the pass over all PRs,
/// read every closing submission while holding the writer.
#[test]
fn closing_one_pr_finds_its_leases_by_index() {
    let shared = open_db(None).unwrap();
    let db = Db::hold(&shared);
    let plan = |pr: Option<i64>| {
        let sql = format!("EXPLAIN QUERY PLAN {}", shrincs_api::internal::closed_pr_leases_sql(pr.is_some()));
        db.all::<(i64, i64, i64, String)>(&sql, [pr]).unwrap().into_iter().map(|r| r.3).collect::<Vec<_>>().join(" | ")
    };
    let one = plan(Some(1));
    assert!(one.starts_with("SEARCH s USING INDEX submissions_pr_at (pr=?)"), "{one}");
    assert!(!one.contains("SCAN"), "{one}");
    assert!(plan(None).contains(" s "), "{}", plan(None));
}

/// The fixture's content in a database file, and a connection of the pool.
fn with_reader(fill: impl Fn(&Db)) -> (common::Temp, std::sync::Arc<shrincs_api::context::App>, shrincs_api::db::Shared, shrincs_api::db::Shared) {
    let (env, tmp) = (Env::new(), common::Temp::new());
    let file = tmp.join("a.sqlite");
    let writer = open_db(Some(&file)).unwrap();
    let repo = env.app.content.read().repo.clone();
    shrincs_api::tasks::import_repo(&env.app.ctx(Db::hold(&writer)), "startup", "system:import", repo, true).unwrap();
    fill(&Db::hold(&writer));
    let reader = shrincs_api::db::open_reader(&file).unwrap();
    (tmp, env.app, writer, reader)
}

/// A page that judges one record asks for the rows of that record. It must give what a pass over all of them gives.
#[test]
fn a_reader_judges_one_record_as_a_pass_over_all_records_does() {
    use std::collections::HashMap;
    let reviews = ["REV-000100", "REV-000201", "REV-000202", "REV-000203", "REV-000204", "REV-999999"];
    let subjects = ["FND-000001", "FND-000002", "FND-00000", "GRV-000001"];
    let objects = ["FND-000001", "FND-000002", "FND-000003", "FND-000004", "GRV-000001", "GRV-000777", "GRV-000778", "SPC-none"];
    let (_tmp, app, writer, reader) = with_reader(|db| {
        // With submissions (the last one counts), without, still open, with a time that is none, and no row at all.
        for (i, (review, ended, sent)) in [
            ("REV-000201", Some("2026-12-20T10:00:00.000Z"), vec!["2026-12-20T08:00:00.000Z", "2026-12-20T09:00:00.000Z"]), ("REV-000202", Some("2026-12-20T11:00:00.000Z"), vec![]),
            ("REV-000203", None, vec![]), ("REV-000204", Some("2026-12-20"), vec![]),
        ].into_iter().enumerate() {
            let lease = format!("LSE-90000{i}");
            db.run(
                "INSERT INTO leases (id, task, slot, holder, kind, agent, issued_at, last_heartbeat_at, expires_at, hard_deadline, state, ended_at, last_checkpoint_at)
                 VALUES (?1, 'TASK-none', ?2, 7, 'finding-review', '{}', 'x', 'x', 'x', 'x', 'fulfilled', ?3, 'x')", params![lease, i as i64, ended]).unwrap();
            db.run("INSERT INTO lease_ids (id, lease, prefix, person, at) VALUES (?, ?, 'REV', 7, 'x')", params![review, lease]).unwrap();
            for (pr, at) in sent.into_iter().enumerate() {
                db.run("INSERT INTO submissions (lease, pr, pr_url, claim_hash, receipt_time, closing, at) VALUES (?, ?, 'u', 'h', ?, 1, ?)", params![lease, pr as i64, at, at]).unwrap();
            }
        }
        for (author, subject, at, source) in [
            (1, "FND-000001", "2026-12-21T01:00:00.000Z", "outcome"), (1, "FND-000001#r2", "2026-12-21T02:00:00.000Z", "outcome"), (2, "FND-000001", "2026-12-21T03:00:00.000Z", "repo"),
            (1, "FND-000002", "2026-12-21", "outcome"), (3, "FND-000001x", "2026-12-21T04:00:00.000Z", "outcome"), (1, "GRV-000001#r1", "2026-12-21T05:00:00.000Z", "outcome"),
        ] {
            db.run("INSERT INTO review_history (reviewer, author, subject, at, source) VALUES (7, ?, ?, ?, ?)", params![author, subject, at, source]).unwrap();
        }
        // The verdict on the content's own finding is about another version of it, so it does not apply.
        for (object, kind, verdict, hash, by) in [
            ("FND-000001", "finding", "valid", Some("another version of it"), None), ("FND-000002", "finding", "invalid", None, None), ("FND-000003", "finding", "trivial", None, Some("1")), ("GRV-000778", "object", "valid", None, None),
        ] {
            db.run(
                "INSERT INTO designations (object, kind, job, content_hash, verdict, severity, confidence, citations, reasoning, model, cost_micros, effect, confirmed_by, at, finding_hash)
                 VALUES (?, ?, 'J', 'h', ?, 'high', 0.9, '[]', 'r', 'm', 0, 'provisional', ?, '2026-12-22T00:00:00.000Z', ?)", params![object, kind, verdict, by, hash]).unwrap();
        }
        for (mis, grv) in [("MIS-000001", "GRV-000777"), ("MIS-000002", "GRV-000778"), ("MIS-000003", "GRV-000001")] {
            db.run(
                "INSERT INTO misalignments (id, grv_id, mission_lease, proposer, title, proposal, task_id, state, created_at, promoted_at)
                 VALUES (?, ?, 'L', 1, 't', 'p', 'T', 'promoted', '2026-12-22T00:00:00.000Z', '2026-12-23T00:00:00.000Z')", params![mis, grv]).unwrap();
        }
    });
    let ask = |db: Db, rounds: usize, fresh: bool| {
        let ctx = app.ctx(db);
        let make = || shrincs_api::tasks::derive_ctx(&ctx, ctx.repo.as_ref()).unwrap();
        let mut kept = make();
        let (mut times, mut verdicts) = (HashMap::new(), HashMap::new());
        for _ in 0..rounds {
            for review in reviews {
                for subject in subjects {
                    for reviewer in [7, 8] {
                        if fresh { kept = make(); }
                        times.insert((review, reviewer, subject), (kept.review_recorded_at.as_ref().unwrap())(review, reviewer, subject).unwrap());
                    }
                }
            }
            for object in objects {
                if fresh { kept = make(); }
                verdicts.insert(object, format!("{:?}", (kept.designation.as_ref().unwrap())(object).unwrap()));
            }
        }
        (times, verdicts)
    };
    let all = ask(Db::hold(&writer), 1, false);
    assert_eq!(all.0[&("REV-000201", 8, "FND-00000")].as_deref(), Some("2026-12-20T09:00:00.000Z"));
    assert_eq!(all.0[&("REV-999999", 7, "FND-000001")].as_deref(), Some("2026-12-21T02:00:00.000Z"));
    assert_eq!(all.0[&("REV-999999", 7, "FND-000002")], None);
    let given: Vec<bool> = objects.iter().map(|o| all.1[o].starts_with("Some")).collect();
    assert_eq!(given, [false, true, true, false, true, true, true, false], "{:?}", all.1);
    assert_eq!(ask(Db::hold_reader(&reader), 1, true), all, "each record alone");
    assert_eq!(ask(Db::hold_reader(&reader), 9, false), all, "a pass that begins with single reads and goes on with all rows");
}

/// Lists look up the leases of their own tasks. They must say what the read of all leases says.
#[test]
fn a_task_list_counts_the_same_leases_as_the_whole_catalog() {
    let (_tmp, app, _writer, reader) = with_reader(|db| {
        let tasks = db.all::<String>("SELECT id FROM tasks ORDER BY id LIMIT 6", []).unwrap();
        assert!(tasks.len() >= 4);
        for (i, state) in ["active", "fulfilled", "released", "fulfilled", "active", "expired", "fulfilled", "active"].into_iter().enumerate() {
            let (lease, task) = (format!("LSE-91000{i}"), &tasks[i / 2]);
            let until = if i == 4 { "2020-01-01T00:00:00.000Z" } else { "2099-01-01T00:00:00.000Z" };
            db.run(
                "INSERT INTO leases (id, task, slot, holder, kind, agent, issued_at, last_heartbeat_at, expires_at, hard_deadline, state, last_checkpoint_at)
                 VALUES (?1, ?2, ?3, 7, 'lead-research', '{}', 'x', 'x', ?4, ?4, ?5, 'x')", params![lease, task, i as i64, until, state]).unwrap();
            db.run("INSERT INTO submissions (lease, pr, pr_url, claim_hash, receipt_time, closing, at) VALUES (?, ?, 'u', 'h', 'x', 1, 'x')", params![lease, i as i64]).unwrap();
            db.run("INSERT INTO prs (pr, author, state, lease, updated_at) VALUES (?, 7, ?, ?, 'x')", params![i as i64, if i == 3 { "open" } else { "merged" }, lease]).unwrap();
        }
    });
    let mut whole = vec![];
    shrincs_api::task_catalog::each_task_public(&app.ctx(Db::hold_reader(&reader)), true, |t| whole.push(t)).unwrap();
    let mut states = std::collections::BTreeSet::new();
    for t in &whole {
        states.insert(t["state"].as_str().unwrap().to_owned());
        let query = shrincs_api::task_catalog::TaskCatalogQuery { state: Some(t["state"].as_str().unwrap().into()), ..Default::default() };
        let (_, list) = shrincs_api::task_catalog::read_task_catalog_page(&app.ctx(Db::hold_reader(&reader)), &query).unwrap();
        assert_eq!(list.iter().find(|l| l["id"] == t["id"]), Some(t));
    }
    assert!(states.len() > 1 && whole.iter().any(|t| t["fulfilled"] == 1) && whole.iter().any(|t| t["active"] == 1), "{states:?}");
}

#[test]
fn the_reads_for_one_record_use_indexes() {
    let shared = open_db(None).unwrap();
    let db = Db::hold(&shared);
    for sql in [
        "SELECT COALESCE((SELECT MAX(s.at) FROM submissions s WHERE s.lease = l.id), l.ended_at) AS recorded_at FROM lease_ids i JOIN leases l ON l.id = i.lease WHERE i.id = 'REV-000001'",
        "SELECT subject, at FROM review_history WHERE reviewer = 7 AND at LIKE '%T%' AND source != 'repo'",
        "SELECT * FROM designations WHERE object = 'FND-000001'",
    ] {
        let plan = explain(&db, sql);
        assert!(plan.iter().all(|p| !p.starts_with("SCAN")), "{sql}: {plan:?}");
    }
}
