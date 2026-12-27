//! Wave 4 regression tests: Qt/GUI question & follow-up scope rejection (#214658, #218633)
//! and MCP/work-packet parity fixes.
use serde_json::{Value, json};
use shrincs_api::{
    checker::{
        finding_scope::is_qt_gui_out_of_scope_text,
        loader::{load_governance, load_policy},
        model::{RecordFile, RepoContent},
    },
    context::{ApiConfig, ApiSecrets, App, CallError, Content, DiskLoader, Flags, Host, Outbound},
    db::{Db, Shared, open_db, params},
    questions::ask_question,
    tasks::{import_repo, task_row},
    util::{Error, Ms, Object},
};
use std::{
    path::Path,
    sync::{
        Arc,
        atomic::{AtomicI64, AtomicU64, Ordering},
    },
};

const BASE_NOW: Ms = 1_797_300_000_000; // 2026-12-15T02:00:00.000Z

struct TestClock {
    now: Arc<AtomicI64>,
    nonce: AtomicU64,
}

impl Host for TestClock {
    fn now(&self) -> Ms {
        self.now.load(Ordering::Relaxed)
    }
    fn random(&self) -> f64 {
        0.0
    }
    fn random_bytes(&self, n: usize) -> Vec<u8> {
        let seq = self.nonce.fetch_add(1, Ordering::Relaxed).to_le_bytes();
        (0..n).map(|i| seq[i % 8].wrapping_add(i as u8)).collect()
    }
}

struct NoOutbound;

impl Outbound for NoOutbound {
    fn call(&self, _: &str, _: &str, _: &[Value]) -> Result<Value, CallError> {
        Err(CallError::NotPorted("outbound"))
    }
}

fn repo_root() -> &'static Path {
    Path::new(env!("CARGO_MANIFEST_DIR")).parent().expect("workspace root")
}

fn make_app(clock: Arc<AtomicI64>, repo: Option<Arc<RepoContent>>) -> (Arc<App>, Shared) {
    let root = repo_root();
    let policy = load_policy(root).expect("load policy");
    let governance = load_governance(root).expect("load governance");
    let content = Content {
        policy: Arc::new(policy),
        governance: Arc::new(governance),
        repo,
        repo_root: root.to_string_lossy().into_owned().into(),
    };
    let app = Arc::new(App::new(
        Box::new(TestClock { now: clock, nonce: AtomicU64::new(1) }),
        Box::new(NoOutbound),
        Box::new(DiskLoader),
        ApiConfig::default(),
        ApiSecrets::default(),
        Flags::default(),
        content,
    ));
    let db = open_db(None).expect("open db");
    (app, db)
}

fn obj(v: Value) -> Object {
    v.as_object().cloned().expect("object")
}

fn seed_person(ctx: &shrincs_api::context::Ctx, id: i64, login: &str, tier: &str) {
    let now = ctx.now_iso();
    ctx.db
        .run(
            "INSERT INTO people (id, login, created_at, tier, tier_inputs, capability, updated_at)
             VALUES (?, ?, '2020-01-01T00:00:00.000Z', ?, '{}', '{}', ?)",
            params![id, login, tier, now],
        )
        .unwrap();
}

#[test]
fn qt_gui_questions_are_rejected_at_intake_and_excluded_from_follow_up_tasks() {
    assert!(is_qt_gui_out_of_scope_text("PSBTOperationsDialog display unit formatting for P2MR"));
    assert!(is_qt_gui_out_of_scope_text("Check src/qt/transactiondesc.cpp address rendering"));
    assert!(!is_qt_gui_out_of_scope_text("Verify P2MR witness v2 scriptPubKey serialization in src/script/p2mr.cpp"));

    let clock = Arc::new(AtomicI64::new(BASE_NOW));
    let repo = Arc::new(RepoContent {
        baseline_current: "R4".into(),
        graveyard: vec![Arc::new(RecordFile {
            path: "graveyard/GRV-090900.md".into(),
            data: json!({
                "id": "GRV-090900",
                "type": "graveyard",
                "kind": "null-result",
                "status": "accepted",
                "title": "P2MR witness encoding holds",
                "summary": "Verified witness encoding.",
                "authors": [101],
                "created": "2026-12-15",
                "baseline": "R4",
                "targets": ["IMP-net-node"],
                "follow_ups": [
                    {
                        "title": "Does PSBTOperationsDialog render 1250 sat P2MR amounts correctly",
                        "question": "Which address and amount strings does PSBTOperationsDialog derive when display unit switches from BTC to sat?",
                        "why": "Check desktop Qt display behavior.",
                        "targets": ["IMP-net-node"]
                    },
                    {
                        "title": "Does P2MR control block parser reject non-canonical 33-byte leaf hashes",
                        "question": "Check whether src/script/p2mr.cpp rejects non-canonical control block lengths.",
                        "why": "Verify consensus script validation.",
                        "targets": ["IMP-net-node"]
                    }
                ]
            }),
            body: String::new(),
        })],
        ..Default::default()
    });
    let (app, db) = make_app(clock, Some(repo.clone()));
    let ctx = app.ctx(Db::hold(&db));
    seed_person(&ctx, 101, "alice", "T2");

    // 1. Direct question citing PSBTOperationsDialog (#214658) is rejected at intake.
    let err_dialog = ask_question(
        &ctx,
        101,
        &obj(json!({
            "title": "Does PSBTOperationsDialog format P2MR outputs in sat units",
            "question": "Which address and amount strings does PSBTOperationsDialog derive for a 1,250 sat P2MR output?"
        })),
        "req-qt-dialog",
    )
    .unwrap_err();
    match err_dialog {
        Error::Api(e) => {
            assert_eq!(e.status, 400);
            assert!(
                e.reason.as_deref().is_some_and(|r| r.starts_with("out-of-scope-qt:")),
                "unexpected reason: {:?}",
                e.reason
            );
        }
        other => panic!("unexpected error: {other:?}"),
    }

    // 2. Direct question citing src/qt/transactiondesc.cpp (#218633) is rejected at intake even without net-node target.
    let err_path = ask_question(
        &ctx,
        101,
        &obj(json!({
            "title": "Does transaction details UI print P2MR address labels",
            "question": "Inspect src/qt/transactiondesc.cpp for P2MR Bech32m address rendering."
        })),
        "req-qt-path",
    )
    .unwrap_err();
    match err_path {
        Error::Api(e) => {
            assert_eq!(e.status, 400);
            assert!(
                e.reason.as_deref().is_some_and(|r| r.starts_with("out-of-scope-qt:")),
                "unexpected reason: {:?}",
                e.reason
            );
        }
        other => panic!("unexpected error: {other:?}"),
    }

    // 3. Follow-up auto-task synthesis skips Qt follow-ups while still creating non-Qt follow-up tasks.
    import_repo(&ctx, "req-import-qt", "test", Some(repo), false).unwrap();
    let qt_task: Option<String> = ctx
        .db
        .get("SELECT id FROM tasks WHERE subject = 'LEAD-auto-GRV-090900-1'", [])
        .unwrap();
    assert!(qt_task.is_none(), "Qt follow-up must not synthesize a task: {qt_task:?}");
    let ok_task: Option<String> = ctx
        .db
        .get("SELECT id FROM tasks WHERE subject = 'LEAD-auto-GRV-090900-2'", [])
        .unwrap();
    assert!(ok_task.is_some(), "Non-Qt follow-up should still synthesize a task");
    let row = task_row(&ctx, ok_task.as_deref().unwrap()).unwrap().unwrap();
    assert_eq!(row.base_state, "open");
}
