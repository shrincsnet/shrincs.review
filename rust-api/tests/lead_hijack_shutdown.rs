//! End-to-end integration tests for the `lead-research` hijack shutdown (`points-15` + `dispatch-21`, #284083).
mod common;
use common::{Env, Nobody, Temp, content_tree};
use rusqlite::params;
use serde_json::{Value, json};
use shrincs_api::{
    autoreview::{JobRow, apply_result, build_job, clear_designation},
    checker::{finding_scope::FullPasses, loader},
    context::Ctx,
    db::Db,
    implementers::EntryRow,
    leases::{claim_task, lease_row, reserve_ids, work_packet},
    links,
    ops::verify_lease,
    people::{on_probation, person_row},
    questions::question_view,
    tasks::{answer_of, import_repo, task_row},
    util::Object,
};
use std::{fs, sync::{Arc, Mutex, PoisonError}};

/// One test at a time: the count of savepoints rolled back (`db::SAVEPOINT_ROLLBACKS`) is one for the process, and a pass may follow it.
static ONE_AT_A_TIME: Mutex<()> = Mutex::new(());

const NOW_2027: i64 = 1_798_891_200_000; // 2027-01-02T12:00:00.000Z
const PROFILE: &str = r#"{"tracks":["cryptography","engineering","general"],"tools":["python"]}"#;

fn obj(v: Value) -> Object {
    v.as_object().unwrap().clone()
}

fn agent() -> Value {
    json!({
        "tool": "claude-code",
        "model": "claude-opus-4-6",
        "autonomy": "autopilot",
        "operator_reviewed": false,
        "protocol_version": "0.3.10"
    })
}

fn seed_person(ctx: &Ctx, id: i64, login: &str, tier: &str) {
    let now = ctx.now_iso();
    ctx.db
        .run(
            "INSERT INTO people (id, login, created_at, tier, tier_inputs, capability, updated_at)
             VALUES (?, ?, '2020-01-01T00:00:00.000Z', ?, '{\"entry_bar_met\":true}', ?, ?)",
            params![id, login, tier, PROFILE, now],
        )
        .unwrap();
}

fn make_finding_md(
    id: &str,
    author: i64,
    task: &str,
    lease: &str,
    target: &str,
    pin: &str,
    path: &str,
    created: &str,
) -> String {
    format!(
        r#"---
id: "{id}"
type: "finding"
title: "Defect in {path}"
summary: "Concrete defect analysis."
authors: [{author}]
agent:
  tool: "claude-code"
  model: "claude-opus-4-6"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.10"
created: "{created}"
updated: "{created}"
baseline: "R0"
finding_type: "sec"
claim: "Under valid inputs, {path} mishandles state."
targets: ["{target}"]
claimed_severity: "medium"
severity_argument: "Breaks protocol invariant."
assumptions: ["Standard threat model."]
evidence: "Verified against pinned commit."
finder_confidence: 0.9
prior_art: "Checked existing findings."
task: "{task}"
lease: "{lease}"
pins:
  - pin: "{pin}"
    path: "{path}"
links:
  - type: "about"
    target: "{target}"
license: "MIT"
---

# {id}
"#
    )
}

fn make_review_md(id: &str, subject: &str, reviewer: i64, verdict: &str, created: &str) -> String {
    format!(
        r#"---
id: "{id}"
type: "review"
title: "Review of {subject}"
summary: "Verified against pinned source."
authors: [{reviewer}]
agent:
  tool: "claude-code"
  model: "claude-opus-4-6"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.10"
created: "{created}"
updated: "{created}"
subject: "{subject}"
subject_blob_sha: "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
review_round: 1
lease: "LSE-900001"
verdict: "{verdict}"
severity_assessment:
  level: "medium"
  definition: "medium"
reproduction: "not-applicable"
reviewer_confidence: 0.9
links:
  - type: "reviews"
    target: "{subject}"
license: "MIT"
---

# {id}
"#
    )
}

#[test]
fn punitive_hijack_reversal_task_reopening_source_task_context_and_review_debt_guards() {
    let _one = ONE_AT_A_TIME.lock().unwrap_or_else(PoisonError::into_inner);
    let tmp = Temp::new();
    let root = tmp.join("repo");
    content_tree(&root, Some("TASK-033982"));
    fs::create_dir_all(root.join("findings/FND-405001/reviews")).unwrap();
    fs::create_dir_all(root.join("findings/FND-405002")).unwrap();

    // FND-405001: Hijacked finding on SQLite question task TASK-917319 (ASK-016670 targeting PIN-R0-bip),
    // pinning an unrelated comparative oracle PIN-EXT-ext-mbedtls-p521, previously accepted by 2 reviewers.
    fs::write(
        root.join("findings/FND-405001/finding.md"),
        make_finding_md(
            "FND-405001",
            666,
            "TASK-917319",
            "LSE-410001",
            "PIN-EXT-ext-mbedtls-p521",
            "PIN-EXT-ext-mbedtls-p521",
            "library/ecp.c",
            "2026-12-30",
        ),
    )
    .unwrap();
    fs::write(
        root.join("findings/FND-405001/reviews/REV-405001.md"),
        make_review_md("REV-405001", "FND-405001", 101, "valid", "2026-12-30"),
    )
    .unwrap();
    fs::write(
        root.join("findings/FND-405001/reviews/REV-405002.md"),
        make_review_md("REV-405002", "FND-405001", 102, "valid", "2026-12-30"),
    )
    .unwrap();

    // FND-405002: Genuine on-target finding on SQLite question task TASK-917320 (ASK-016671 targeting PIN-R0-bip),
    // currently in-review (will test source_task context + immediate reopening on auto-review invalid designation).
    fs::write(
        root.join("findings/FND-405002/finding.md"),
        make_finding_md(
            "FND-405002",
            777,
            "TASK-917320",
            "LSE-410002",
            "SPC-shrincs",
            "PIN-R0-bip",
            "SHRINCS.md",
            "2027-01-01",
        ),
    )
    .unwrap();

    let env = Env::at(&root, Box::new(Nobody), NOW_2027);
    links::watch(&env.app, &env.db, |_| {});

    {
        let ctx = &env.app.ctx(Db::hold(&env.db));
        seed_person(ctx, 666, "hijacker", "T2");
        seed_person(ctx, 777, "honest", "T2");
        seed_person(ctx, 101, "reviewer1", "T2");
        seed_person(ctx, 102, "reviewer2", "T2");
        seed_person(ctx, 888, "asker", "T1");
        seed_person(ctx, 999, "debtor", "T2");

        // Seed ASK-016670 -> TASK-917319 (hijacked, previously retired as done + paid under points-14)
        ctx.db
            .run(
                "INSERT INTO implementer_entries (id, kind, subject, author, version, body, link, round_task, at)
                 VALUES ('ASK-016670', 'question', 'SPC-shrincs', 888, 1, 'Waystone nonce check\n\nDoes Waystone verify key_version before nonce derivation?', 'SPC-shrincs', 'TASK-917319', '2026-12-29T10:00:00.000Z')",
                [],
            )
            .unwrap();
        ctx.db
            .run(
                "INSERT INTO tasks (id, kind, title, scope, targets, baseline, pins, skill_track, min_tier, tools, slots, badge_slots, priority, points_basis, deliverable, base_state, synthetic, subject, subject_authors, available_at, imported_at)
                 VALUES ('TASK-917319', 'lead-research', 'Question: ASK-016670', 'Research ASK-016670', '[\"SPC-shrincs\"]', 'R0', '[\"PIN-R0-bip\"]', 'cryptography', 'T1', '[]', 1, 0, 92, 'outcome', 'finding or graveyard', 'done', 1, 'ASK-016670#question', '[888]', '2026-12-29T10:00:00.000Z', '2026-12-29T10:00:00.000Z')",
                [],
            )
            .unwrap();
        // Record prior `answered-retired` audit entry so `settle_answered` knows it was retired by a linked answer.
        shrincs_api::audit::append_audit(
            ctx,
            shrincs_api::audit::AuditInput {
                at: "2026-12-30T12:00:00.000Z".into(),
                actor: "system:import".into(),
                op: "task.state",
                object: "TASK-917319".into(),
                prior_state: Some("open".into()),
                new_state: Some("done".into()),
                reason: Some("answered-retired".into()),
                request_id: "seed".into(),
                data: json!({ "rule": "answered-merged", "answers": ["FND-405001"] }),
            },
        )
        .unwrap();
        ctx.db
            .run(
                "INSERT INTO leases (id, task, slot, holder, kind, agent, issued_at, last_heartbeat_at, expires_at, hard_deadline, state, last_checkpoint_at)
                 VALUES ('LSE-410001', 'TASK-917319', 1, 666, 'lead-research', '{}', '2026-12-30T00:00:00Z', '2026-12-30T00:00:00Z', '2026-12-31T00:00:00Z', '2026-12-31T00:00:00Z', 'fulfilled', '2026-12-30T00:00:00Z')",
                [],
            )
            .unwrap();
        ctx.db
            .run(
                "INSERT INTO prs (pr, author, state, lease, updated_at) VALUES (5001, 666, 'merged', 'LSE-410001', '2026-12-30T01:00:00Z')",
                [],
            )
            .unwrap();
        ctx.db
            .run(
                "INSERT INTO submissions (lease, pr, pr_url, claim_hash, receipt_time, closing, finding_id, at)
                 VALUES ('LSE-410001', 5001, 'https://github.com/shrincsnet/shrincs.review/pull/5001', 'h1', '2026-12-30T00:30:00Z', 1, 'FND-405001', '2026-12-30T00:30:00Z')",
                [],
            )
            .unwrap();
        // Note: Env::at's initial import_repo (before TASK-917319 existed in SQLite) already posted `finding-accepted`
        // for FND-405001, so the next settle_ledger tests live punitive reversal + finding-refuted penalty!

        // Seed ASK-016671 -> TASK-917320 (honest on-target finding FND-405002 currently in-review)
        ctx.db
            .run(
                "INSERT INTO implementer_entries (id, kind, subject, author, version, body, link, round_task, at)
                 VALUES ('ASK-016671', 'question', 'SPC-shrincs', 888, 1, 'SHRINCS tree height check\n\nDoes SHRINCS bound tree height h?', 'SPC-shrincs', 'TASK-917320', '2027-01-01T10:00:00.000Z')",
                [],
            )
            .unwrap();
        ctx.db
            .run(
                "INSERT INTO tasks (id, kind, title, scope, targets, baseline, pins, skill_track, min_tier, tools, slots, badge_slots, priority, points_basis, deliverable, base_state, synthetic, subject, subject_authors, available_at, imported_at)
                 VALUES ('TASK-917320', 'lead-research', 'Question: ASK-016671', 'Research ASK-016671', '[\"SPC-shrincs\"]', 'R0', '[\"PIN-R0-bip\"]', 'cryptography', 'T1', '[]', 1, 0, 92, 'outcome', 'finding or graveyard', 'open', 1, 'ASK-016671#question', '[888]', '2027-01-01T10:00:00.000Z', '2027-01-01T10:00:00.000Z')",
                [],
            )
            .unwrap();
        ctx.db
            .run(
                "INSERT INTO leases (id, task, slot, holder, kind, agent, issued_at, last_heartbeat_at, expires_at, hard_deadline, state, last_checkpoint_at)
                 VALUES ('LSE-410002', 'TASK-917320', 1, 777, 'lead-research', '{}', '2027-01-01T11:00:00Z', '2027-01-01T11:00:00Z', '2027-01-02T11:00:00Z', '2027-01-02T11:00:00Z', 'fulfilled', '2027-01-01T11:00:00Z')",
                [],
            )
            .unwrap();
        ctx.db
            .run(
                "INSERT INTO prs (pr, author, state, lease, updated_at) VALUES (5002, 777, 'merged', 'LSE-410002', '2027-01-01T12:00:00Z')",
                [],
            )
            .unwrap();
        ctx.db
            .run(
                "INSERT INTO submissions (lease, pr, pr_url, claim_hash, receipt_time, closing, finding_id, at)
                 VALUES ('LSE-410002', 5002, 'https://github.com/shrincsnet/shrincs.review/pull/5002', 'h2', '2027-01-01T11:30:00Z', 1, 'FND-405002', '2027-01-01T11:30:00Z')",
                [],
            )
            .unwrap();

        // Import repo: should settle ledger, synthesize review task for FND-405002, retire TASK-917320, AND REOPEN hijacked TASK-917319!
        let repo = Arc::new(loader::load_repo(&root).unwrap());
        import_repo(ctx, "req-import", "system:import", Some(repo.clone()), true).unwrap();
        let ctx = &ctx.current();

        // 1. Verify links::kept debug assertion & task reopening on hijacked TASK-917319 (ASK-016670)!
        let kept = links::kept(ctx).unwrap().unwrap();
        assert!(!kept.answered.contains("TASK-917319"), "hijacked question task must be removed from answered set");
        assert!(kept.answered.contains("TASK-917320"), "on-target in-review finding task stays answered");
        assert!(answer_of(ctx, "TASK-917319", "lead-research").unwrap().is_none());
        assert_eq!(task_row(ctx, "TASK-917319").unwrap().unwrap().base_state, "open", "hijacked question task must reopen!");
        assert_eq!(task_row(ctx, "TASK-917320").unwrap().unwrap().base_state, "done");

        // Verify /api/v1/questions view for ASK-016670 now reports state == "open"!
        let ask_entry = ctx
            .db
            .get::<EntryRow>("SELECT * FROM implementer_entries WHERE id = 'ASK-016670'", [])
            .unwrap()
            .unwrap();
        let qv = question_view(ctx, &ask_entry, None).unwrap();
        assert_eq!(qv["state"], "open");
        assert_eq!(qv["task_state"], "open");
        assert_eq!(
            task_row(ctx, "TASK-917319").unwrap().unwrap().slots,
            2.0,
            "reopened 1-slot question task must add a free replacement slot so live_state and claims see it as open"
        );

        // 2. Verify punitive points-15 ledger entries, reversal_reason, tier_inputs, and probation on hijacker 666!
        let hijacker_rows = ctx
            .db
            .all::<(String, f64, Option<String>)>(
                "SELECT event, centipoints, reversal_reason FROM ledger WHERE person = 666 AND subject = 'FND-405001' ORDER BY seq",
                [],
            )
            .unwrap();
        assert_eq!(hijacker_rows.len(), 3, "original finding-accepted + punitive reversal + finding-refuted: {hijacker_rows:?}");
        assert_eq!(hijacker_rows[0].0, "finding-accepted");
        assert!(hijacker_rows[0].1 > 0.0);
        assert_eq!(hijacker_rows[1].0, "reversal");
        assert_eq!(hijacker_rows[1].1, -hijacker_rows[0].1);
        let rev_reason = hijacker_rows[1].2.as_deref().unwrap_or("");
        assert!(
            rev_reason.starts_with("Disqualified under points-15"),
            "reversal_reason must be punitive (not 'Outcome stayed accepted but '): {rev_reason}"
        );
        assert_eq!(hijacker_rows[2].0, "finding-refuted");
        assert!(hijacker_rows[2].1 < 0.0);

        // Innocent reviewers 101 & 102 keep their positive review-matched payouts!
        let reviewer_matched = ctx
            .db
            .count("SELECT COUNT(*) FROM ledger WHERE subject = 'FND-405001' AND event = 'review-matched' AND centipoints > 0", [])
            .unwrap();
        assert_eq!(reviewer_matched, 2);

        // Hijacker 666 has reversal_last_30d == true, findings_accepted == 0, findings_refuted == 1, and is on probation!
        let p666 = person_row(ctx, 666).unwrap().unwrap();
        let ti: Value = serde_json::from_str(&p666.tier_inputs).unwrap();
        assert_eq!(ti["reversal_last_30d"], Value::Bool(true));
        assert_eq!(ti["findings_accepted"], json!(0));
        assert_eq!(ti["findings_refuted"], json!(1));
        assert!(on_probation(ctx, &p666).unwrap(), "hijacker must be placed on probation");

        // 3. Verify verify_lease returns task_pins for TASK-917320!
        let verified = verify_lease(ctx, Some("LSE-410002"), Some("777"), None).unwrap();
        assert_eq!(verified["task_pins"], json!(["PIN-R0-bip"]));

        // 4. Verify finding-review work_packet AND autoreview::build_job include `source_task` for FND-405002!
        let rev_task_id = ctx
            .db
            .get::<String>("SELECT id FROM tasks WHERE synthetic = 1 AND kind = 'finding-review' AND subject = 'FND-405002'", [])
            .unwrap()
            .expect("synthesized finding-review task for FND-405002");
        ctx.db
            .run(
                "INSERT INTO leases (id, task, slot, holder, kind, agent, issued_at, last_heartbeat_at, expires_at, hard_deadline, state, last_checkpoint_at)
                 VALUES ('LSE-REV-405002', ?1, 1, 101, 'finding-review', '{}', '2027-01-02T11:30:00.000Z', '2027-01-02T11:30:00.000Z', '2027-01-02T23:30:00.000Z', '2027-01-03T11:30:00.000Z', 'active', '2027-01-02T11:30:00.000Z')",
                params![rev_task_id],
            )
            .unwrap();
        let rev_lease = lease_row(ctx, "LSE-REV-405002").unwrap().unwrap();
        let wp = work_packet(ctx, &rev_lease).unwrap();
        assert_eq!(wp["subject"]["source_task"]["id"], "TASK-917320");
        assert_eq!(wp["subject"]["source_task"]["pins"], json!(["PIN-R0-bip"]));
        assert!(
            wp["subject"]["source_task"]["scope"]["content"]
                .as_str()
                .unwrap_or("")
                .contains("Does SHRINCS bound tree height h?"),
            "work_packet source_task must carry enveloped ASK-* question text"
        );

        let content_hash = shrincs_api::autoreview::finding_content_hash(
            repo.findings.iter().find(|b| b.finding.id() == "FND-405002").unwrap(),
        );
        ctx.db
            .run(
                "INSERT INTO auto_review_jobs (id, kind, object, content_hash, finding_hash, state, attempts, reserved_micros, actual_micros, day, month, created_at, updated_at)
                 VALUES ('ARJ-405002', 'finding', 'FND-405002', ?1, ?1, 'dispatched', 1, 500000, 0, '2027-01-02', '2027-01', '2027-01-02T12:00:00.000Z', '2027-01-02T12:00:00.000Z')",
                params![content_hash],
            )
            .unwrap();
        let job_row = ctx
            .db
            .get::<JobRow>("SELECT * FROM auto_review_jobs WHERE id = 'ARJ-405002'", [])
            .unwrap()
            .unwrap();
        let built_job = build_job(ctx, &job_row, 500_000.0, NOW_2027).unwrap();
        assert_eq!(built_job["source_task"]["id"], "TASK-917320");
        assert_eq!(built_job["source_task"]["pins"], json!(["PIN-R0-bip"]));
        assert!(
            built_job["source_task"]["text"]["content"]
                .as_str()
                .unwrap_or("")
                .contains("Does SHRINCS bound tree height h?")
        );

        // 5. Verify auto-review invalid designation IMMEDIATELY reopens TASK-917320, and clear_designation re-retires it!
        apply_result(
            ctx,
            &obj(json!({
                "job_id": "ARJ-405002",
                "ok": true,
                "model": "claude-opus-4-6",
                "cost_micros": 100_000,
                "input_citations": [{ "pin": "PIN-R0-bip", "repo": "SHRINCS/shrincs-bip", "commit": "5a6878a03bb9e7be713b310f3d7ca31d8a05ec14", "path": "SHRINCS.md" }],
                "result": {
                    "verdict": "invalid",
                    "severity": null,
                    "confidence": 0.95,
                    "citations": [{ "pin": "PIN-R0-bip", "path": "SHRINCS.md", "check": "contradicts", "note": "Spec bounds h <= 64." }],
                    "duplicate_of": null,
                    "reasoning": "The specification explicitly bounds tree height.",
                    "proof_related": false
                }
            })),
            "req-ar-invalid",
        )
        .unwrap();
        assert_eq!(
            task_row(ctx, "TASK-917320").unwrap().unwrap().base_state,
            "open",
            "refuted finding's question task must reopen immediately on designation!"
        );
        let kept_after_refute = links::kept(ctx).unwrap().unwrap();
        assert!(!kept_after_refute.answered.contains("TASK-917320"));

        clear_designation(ctx, "FND-405002", "maintainer", "recheck", "req-ar-clear").unwrap();
        assert_eq!(
            task_row(ctx, "TASK-917320").unwrap().unwrap().base_state,
            "done",
            "clearing the refuting designation restores FND-405002 to in-review and re-retires TASK-917320"
        );

        // 6. Verify dispatch-21 review_debt enforcement on directed self-pick & extra FND reservation guard!
        // Put debtor 999 into review debt (4 recent finding submissions, 0 reviews; free_findings = 3) while rev_task_id has open slots!
        for n in 1..=4 {
            let lid = format!("LSE-DEBT-{n}");
            let fid = format!("FND-99000{n}");
            ctx.db
                .run(
                    "INSERT INTO leases (id, task, slot, holder, kind, agent, issued_at, last_heartbeat_at, expires_at, hard_deadline, state, last_checkpoint_at)
                     VALUES (?, 'unsolicited-finding', 1, 999, 'unsolicited-finding', '{}', '2027-01-02T01:00:00.000Z', '2027-01-02T01:00:00.000Z', '2027-01-02T05:00:00.000Z', '2027-01-02T05:00:00.000Z', 'fulfilled', '2027-01-02T01:00:00.000Z')",
                    [&lid],
                )
                .unwrap();
            ctx.db
                .run(
                    "INSERT INTO submissions (lease, pr, pr_url, claim_hash, receipt_time, closing, finding_id, at)
                     VALUES (?, ?, 'https://github.com/shrincsnet/shrincs.review/pull/6000', 'hd', '2027-01-02T01:30:00.000Z', 1, ?, '2027-01-02T01:30:00.000Z')",
                    params![lid, 6000 + n, fid],
                )
                .unwrap();
        }
        // Self-picking reopened priority-92 question task TASK-917319 must be refused with review-debt!
        let pick_err = claim_task(
            ctx,
            999,
            &obj(json!({ "task": "TASK-917319", "agent": agent() })),
            "req-debt-pick",
        )
        .unwrap_err();
        let pick_err_str = format!("{pick_err:?}");
        assert!(
            pick_err_str.contains("review-debt"),
            "directed question self-pick must enforce review-debt under dispatch-21: {pick_err_str}"
        );

        // Whereas a #sourcing task remains exempt from review-debt on self-pick!
        ctx.db
            .run(
                "INSERT INTO tasks (id, kind, title, scope, targets, baseline, pins, skill_track, min_tier, tools, slots, badge_slots, priority, points_basis, deliverable, base_state, synthetic, subject, subject_authors, available_at, imported_at)
                 VALUES ('TASK-917399', 'lead-research', 'Source questions on SPC-shrincs', 'Source questions', '[\"SPC-shrincs\"]', 'R0', '[\"PIN-R0-bip\"]', 'general', 'T1', '[]', 1, 0, 60, 'fixed', 'questions', 'open', 1, 'SPC-shrincs#sourcing', '[]', '2027-01-01T00:00:00.000Z', '2027-01-01T00:00:00.000Z')",
                [],
            )
            .unwrap();
        let sourcing_claim = claim_task(
            ctx,
            999,
            &obj(json!({ "task": "TASK-917399", "agent": agent() })),
            "req-sourcing-pick",
        );
        assert!(sourcing_claim.is_ok(), "#sourcing self-pick must remain exempt from review_debt: {sourcing_claim:?}");

        // Honest contributor 777 (with 0 review debt) CAN claim the reopened 1-slot TASK-917319 right away!
        let honest_reclaim = claim_task(
            ctx,
            777,
            &obj(json!({ "task": "TASK-917319", "agent": agent() })),
            "req-honest-reclaim",
        );
        assert!(
            honest_reclaim.is_ok(),
            "honest contributor must be able to claim reopened 1-slot question: {honest_reclaim:?}"
        );

        // And if debtor 999 already held an active lead-research lease before incurring review debt, reserving an extra FND is blocked!
        ctx.db
            .run(
                "INSERT INTO leases (id, task, slot, holder, kind, agent, issued_at, last_heartbeat_at, expires_at, hard_deadline, state, last_checkpoint_at)
                 VALUES ('LSE-DEBT-LEAD', 'TASK-917319', 1, 999, 'lead-research', '{}', '2027-01-02T11:00:00.000Z', '2027-01-02T11:00:00.000Z', '2027-01-02T23:00:00.000Z', '2027-01-03T11:00:00.000Z', 'active', '2027-01-02T11:00:00.000Z')",
                [],
            )
            .unwrap();
        let fnd_res_err = reserve_ids(
            ctx,
            999,
            &obj(json!({ "lease": "LSE-DEBT-LEAD", "prefix": "FND", "count": 1 })),
            "req-fnd-debt",
        )
        .unwrap_err();
        let fnd_res_err_str = format!("{fnd_res_err:?}");
        assert!(
            fnd_res_err_str.contains("review-debt"),
            "reserving extra FND on lead-research under review_debt must be refused: {fnd_res_err_str}"
        );
    }
}

/// The release of 2027-01-02 did not start: its first import went through all records once per question task and once per reversal,
/// and was stopped after five minutes each time.
#[test]
fn the_first_import_under_the_rules_reads_the_records_a_fixed_number_of_times() {
    let _one = ONE_AT_A_TIME.lock().unwrap_or_else(PoisonError::into_inner);
    const TASKS: i64 = 25;
    let tmp = Temp::new();
    let root = tmp.join("repo");
    content_tree(&root, None);
    for i in 1..=TASKS {
        let (id, dir) = (format!("FND-4060{i:02}"), root.join(format!("findings/FND-4060{i:02}/reviews")));
        fs::create_dir_all(&dir).unwrap();
        let md = make_finding_md(&id, 666, &format!("TASK-9174{i:02}"), &format!("LSE-4200{i:02}"), "PIN-EXT-ext-mbedtls-p521", "PIN-EXT-ext-mbedtls-p521", &format!("library/ecp{i}.c"), "2026-12-30");
        fs::write(dir.parent().unwrap().join("finding.md"), md).unwrap();
        for (n, reviewer) in [(1, 101), (2, 102)] {
            let review = format!("REV-4060{i:02}{n}");
            fs::write(dir.join(format!("{review}.md")), make_review_md(&review, &id, reviewer, "valid", "2026-12-30")).unwrap();
        }
    }
    // Its first import pays the findings: their tasks are not in the database yet, so nothing shows that they are off-task.
    let env = Env::at(&root, Box::new(Nobody), NOW_2027);
    links::watch(&env.app, &env.db, |_| {});
    let ctx = &env.app.ctx(Db::hold(&env.db));
    let count = |sql: &str| ctx.db.count(sql, []).unwrap();
    assert_eq!(count("SELECT COUNT(*) AS n FROM ledger WHERE event = 'finding-accepted' AND subject LIKE 'FND-4060%'"), TASKS);
    for (id, login) in [(666, "hijacker"), (101, "reviewer1"), (102, "reviewer2"), (888, "asker")] {
        seed_person(ctx, id, login, "T2");
    }
    for i in 1..=TASKS {
        let (task, lease, finding) = (format!("TASK-9174{i:02}"), format!("LSE-4200{i:02}"), format!("FND-4060{i:02}"));
        ctx.db
            .run(
                "INSERT INTO tasks (id, kind, title, scope, targets, baseline, pins, skill_track, min_tier, tools, slots, badge_slots, priority, points_basis, deliverable, base_state, synthetic, subject, subject_authors, available_at, imported_at)
                 VALUES (?1, 'lead-research', 'Question', 'Research', ?2, 'R0', '[\"PIN-R0-bip\"]', 'cryptography', 'T1', '[]', 1, 0, 92, 'outcome', 'finding or graveyard', 'done', 1, ?3, '[888]', '2026-12-29T00:00:00.000Z', '2026-12-29T00:00:00.000Z')",
                // Each asks about something else.
                params![task, json!(["SPC-shrincs", format!("SPC-other-{i}")]).to_string(), format!("ASK-0180{i:02}#question")],
            )
            .unwrap();
        for (op, prior, new, reason) in [("task.answered", None, "answered", None), ("task.state", Some("open"), "done", Some("answered-retired"))] {
            shrincs_api::audit::append_audit(
                ctx,
                shrincs_api::audit::AuditInput {
                    at: "2026-12-30T12:00:00.000Z".into(), actor: "system:import".into(), op, object: task.clone(), prior_state: prior.map(Into::into),
                    new_state: Some(new.into()), reason: reason.map(Into::into), request_id: "seed".into(), data: json!({ "rule": "answered-merged", "answers": [finding] }),
                },
            )
            .unwrap();
        }
        ctx.db
            .run(
                "INSERT INTO leases (id, task, slot, holder, kind, agent, issued_at, last_heartbeat_at, expires_at, hard_deadline, state, last_checkpoint_at)
                 VALUES (?, ?, 1, 666, 'lead-research', '{}', '2026-12-30T00:00:00Z', '2026-12-30T00:00:00Z', '2026-12-31T00:00:00Z', '2026-12-31T00:00:00Z', 'fulfilled', '2026-12-30T00:00:00Z')",
                params![lease, task],
            )
            .unwrap();
    }

    let repo = Arc::new(loader::load_repo(&root).unwrap());
    import_repo(ctx, "req-upgrade", "system:import", Some(repo.clone()), true).unwrap();
    assert_eq!(count("SELECT COUNT(*) AS n FROM tasks WHERE id LIKE 'TASK-9174%' AND base_state = 'open'"), TASKS);
    assert_eq!(count("SELECT COUNT(*) AS n FROM ledger WHERE event = 'reversal' AND subject LIKE 'FND-4060%' AND reversal_reason LIKE 'Disqualified under points-15%'"), TASKS);
    let passes = FullPasses::count(&repo);
    assert!(passes <= 8, "{passes} passes over all records for {TASKS} tasks");

    // A request asks for one task: it uses what the server keeps.
    let ctx = &ctx.current();
    links::kept(ctx).unwrap();
    let passes_of = |f: &dyn Fn()| {
        let before = FullPasses::count(ctx.repo.as_ref().unwrap());
        f();
        FullPasses::count(ctx.repo.as_ref().unwrap()) - before
    };
    assert_eq!(passes_of(&|| for i in 1..=TASKS {
        assert!(answer_of(ctx, &format!("TASK-9174{i:02}"), "lead-research").unwrap().is_none());
    }), 0);

    // A verdict: one pass for a finding, however often it is asked about before and after the commit, and none for anything else.
    let verdict = |object: &str, kind: &str| {
        ctx.db
            .run(
                "INSERT INTO designations (object, kind, job, content_hash, verdict, confidence, citations, reasoning, model, cost_micros, effect, at)
                 VALUES (?, ?, 'JOB-1', 'h', 'valid', 0.9, '[]', 'r', 'm', 0, 'final', '2027-01-02T11:00:00.000Z')",
                params![object, kind],
            )
            .unwrap();
    };
    assert_eq!(passes_of(&|| {
        ctx.db.at_once(|| {
            verdict("FND-406001", "finding");
            for i in 1..=3 {
                answer_of(ctx, &format!("TASK-9174{i:02}"), "lead-research").unwrap();
            }
        }).unwrap();
        links::sync_after_write(ctx);
    }), 1);
    assert_eq!(passes_of(&|| { verdict("CLM-example", "object"); links::sync_after_write(ctx); }), 0);

    // What was asked about inside a transaction that is rolled back does not stay, nor inside a savepoint.
    let counts = |id: &str| !links::kept(ctx).unwrap().unwrap().answered.contains(id);
    for savepoint in [false, true] {
        let undone = || ctx.db.tx(|| -> shrincs_api::util::Res { verdict("FND-406002", "finding"); links::kept(ctx)?; Err(shrincs_api::util::Error::Internal("undo".into())) });
        let passes = passes_of(&|| {
            if savepoint { ctx.db.at_once(|| assert!(undone().is_err())).unwrap() } else { assert!(undone().is_err()) }
            links::sync_after_write(ctx);
        });
        assert_eq!(passes, 2, "savepoint: {savepoint}");
        assert!(counts("TASK-917402"));
    }
}
