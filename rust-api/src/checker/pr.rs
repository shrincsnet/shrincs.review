//! Pull request rules that the MCP tool `validate_draft` uses. Mirrors parts of checker/src/pr.ts.
//! Not ported: everything else of the gate. `files` is the one new file that a draft is.
use super::issues::{Issue, err};
use crate::js;
use regex::Regex;
use serde_json::Value;
use std::sync::LazyLock;

/// What a PR head branch says (§7.2). Only `kind`, `task` and the normalized branch `lease` are used here.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct BranchInfo {
    pub kind: &'static str,
    pub task: Option<String>,
    /// Lease number as written in the branch (digits), normalised to `LSE-` form. None on lease-free branches
    /// and on task-only draft context.
    pub lease: Option<String>,
}

/// A branch's numeric lease, normalised to `LSE-` form with at least six digits (mirrors checker/src/pr.ts).
fn lease_id(n: &str) -> String {
    format!("LSE-{n:0>6}")
}

/// Embedded lease ID of a `COV-<digits>` or `COV-LSE-<digits>` coverage identifier, normalised to `LSE-` form.
fn cov_lease(s: &str) -> Option<String> {
    static COV_LEASE: LazyLock<Regex> = LazyLock::new(|| Regex::new(r"^COV-(?:LSE-)?([0-9]+)$").unwrap());
    COV_LEASE.captures(s).map(|m| lease_id(&m[1]))
}

/// Parse a PR head branch per the §7.2 naming table. None when it matches no row.
pub fn parse_branch(branch: &str) -> Option<BranchInfo> {
    static WITH_TASK: LazyLock<[(&str, Regex); 2]> = LazyLock::new(|| [
        ("finding", r"^t/(TASK-[0-9]{6,}|unsolicited-finding)/(?:LSE-)?([0-9]+)/FND-[0-9]{6,}$"),
        ("deliverable", r"^t/(TASK-[0-9]{6,})/(?:LSE-)?([0-9]+)$"),
    ].map(|(k, p)| (k, Regex::new(p).unwrap())));
    static OTHERS: LazyLock<[(&str, Regex); 6]> = LazyLock::new(|| [
        ("review", r"^r/REV-[0-9]{6,}$"),
        ("withdrawal", r"^w/FND-[0-9]{6,}$"),
        ("amendment", r"^a/FND-[0-9]{6,}$"),
        ("proposal", r"^p/[a-z0-9]+(?:-[a-z0-9]+)*$"),
        ("orchestrator", r"^orchestrator/[A-Za-z0-9._-]+/[0-9]+$"),
        ("maintainer", r"^m/[a-z0-9]+(?:-[a-z0-9]+)*$"),
    ].map(|(k, p)| (k, Regex::new(p).unwrap())));
    if let Some((kind, m)) = WITH_TASK.iter().find_map(|(k, p)| p.captures(branch).map(|m| (*k, m))) {
        return Some(BranchInfo { kind, task: Some(m[1].to_owned()), lease: Some(lease_id(&m[2])) });
    }
    OTHERS.iter().find(|(_, p)| p.is_match(branch)).map(|(kind, _)| BranchInfo { kind, task: None, lease: None })
}

/// A task that the API made (cross-checks, re-asks, follow-ups).
fn is_generated(task: &str) -> bool {
    task.strip_prefix("TASK-9").is_some_and(|n| n.len() >= 5 && n.bytes().all(|b| b.is_ascii_digit()))
}

/// Issue #36245: a graveyard record added or modified on a branch targeting a generated task (`TASK-900000+`) must carry
/// front-matter `task:` matching that task ID.
pub fn check_graveyard_task_required(branch: &BranchInfo, path: &str, data: &Value) -> Vec<Issue> {
    static GRAVEYARD: LazyLock<Regex> = LazyLock::new(|| Regex::new(r"^graveyard/GRV-[0-9]+\.md$").unwrap());
    let Some(task) = branch.task.as_deref().filter(|t| is_generated(t) && GRAVEYARD.is_match(path)) else { return vec![] };
    if data.get("task").and_then(Value::as_str) == Some(task) {
        return vec![];
    }
    vec![err(path, "graveyard.task-required", format!("graveyard record for generated task {task} must set front-matter `task: {task}`"))]
}

/// A new finding, coverage, graveyard or dossier record answers the task and lease of the branch it comes on. Its
/// front-matter `task` (and a graveyard `subject` naming a task) must be that task: settlement pays follow-up credit
/// to the task's asker and marks single-answer tasks answered from these fields, so pointing them at any other open
/// task would retire it or mint credit for it. When the record also names a `lease`, that must be the branch's lease:
/// the prior-work citation check exempts records of the same lease, so naming an earlier record's lease would switch
/// that requirement off. The `lease` field is optional on graveyard and dossier records, so an omitted value is left
/// to the schema; task-only draft context has no branch lease to bind against.
pub fn check_record_task_binding(branch: &BranchInfo, path: &str, data: &Value) -> Vec<Issue> {
    static TASK_BOUND: LazyLock<Regex> = LazyLock::new(|| Regex::new(r"^(?:findings/FND-[^/]+/finding\.md|findings/coverage/COV-[^/]+\.md|graveyard/GRV-[^/]+\.md|web/dossiers/DOS-[^/]+\.md)$").unwrap());
    let Some(task) = branch.task.as_deref().filter(|_| TASK_BOUND.is_match(path)) else { return vec![] };
    let given = |key: &str| data.get(key).filter(|v| !v.is_null() && v.as_str() != Some("")).map(|v| js::string_of(Some(v)));
    let (own, subject) = (given("task"), given("subject").filter(|s| path.starts_with("graveyard/") && s.starts_with("TASK-")));
    let mut out = vec![];
    // A generated task (cross-checks, re-asks) legitimately records the older task it is about as the graveyard `subject`, so
    // only `task` is bound on those branches. There, a record whose `subject` names another task must say which task it
    // answers: the API counts such a record for its `task` only, and with no `task` it would count for the subject, a task
    // this branch has no lease on.
    if is_generated(task) && own.is_none() && let Some(s) = subject.as_ref().filter(|s| *s != task) {
        out.push(err(path, "record.task-mismatch", format!("this record's subject names task {s}, so it must also carry task: {task}, the task of this branch")));
    }
    for named in own.into_iter().chain(subject.filter(|_| !is_generated(task))).filter(|n| n != task) {
        out.push(err(path, "record.task-mismatch", format!("this record names task {named}, but the branch is for {task}")));
    }
    if let Some(branch_lease) = branch.lease.as_deref() {
        if let Some(record_lease) = data.get("lease").and_then(Value::as_str).filter(|s| !s.is_empty())
            && record_lease != branch_lease
        {
            out.push(err(path, "record.lease-mismatch", format!("this record names lease {record_lease}, but the branch is for {branch_lease}")));
        }
        // #58386: bind newly added coverage record filename and front-matter `id` (`COV-<digits>` or `COV-LSE-<digits>`)
        // to the PR branch's lease so two deliverable PRs cannot collide on the same `findings/coverage/COV-*.md` path.
        if let Some(stem) = path.strip_prefix("findings/coverage/").and_then(|s| s.strip_suffix(".md")) {
            let path_lease = cov_lease(stem);
            let cov_id = data.get("id").and_then(Value::as_str);
            let id_lease = cov_id.and_then(cov_lease);
            let path_bad = path_lease.as_deref().is_some_and(|l| l != branch_lease);
            let id_bad = id_lease.as_deref().is_some_and(|l| l != branch_lease);
            if path_bad && id_bad && cov_id == Some(stem) {
                let lease = path_lease.as_deref().unwrap();
                out.push(err(path, "record.lease-mismatch", format!("coverage record {stem} names lease {lease}, but the branch is for {branch_lease}")));
            } else {
                if path_bad {
                    let lease = path_lease.as_deref().unwrap();
                    out.push(err(path, "record.lease-mismatch", format!("coverage filename {stem}.md names lease {lease}, but the branch is for {branch_lease}")));
                }
                if id_bad {
                    let id = cov_id.unwrap();
                    let lease = id_lease.as_deref().unwrap();
                    out.push(err(path, "record.lease-mismatch", format!("coverage id {id} names lease {lease}, but the branch is for {branch_lease}")));
                }
            }
        }
    }
    out
}

#[cfg(test)]
mod tests {
    use super::*;
    use serde_json::json;

    #[test]
    fn cov_record_id_and_filename_bind_to_branch_lease() {
        for branch_name in ["t/TASK-000789/789", "t/TASK-000789/LSE-000789"] {
            let branch = parse_branch(branch_name).unwrap();
            assert!(check_record_task_binding(
                &branch,
                "findings/coverage/COV-000789.md",
                &json!({ "id": "COV-000789", "task": "TASK-000789", "lease": "LSE-000789" }),
            ).is_empty());
            assert!(check_record_task_binding(
                &branch,
                "findings/coverage/COV-LSE-000789.md",
                &json!({ "id": "COV-LSE-000789", "task": "TASK-000789", "lease": "LSE-000789" }),
            ).is_empty());
        }

        let long_branch = parse_branch("t/TASK-000789/1234567").unwrap();
        assert!(check_record_task_binding(
            &long_branch,
            "findings/coverage/COV-LSE-1234567.md",
            &json!({ "id": "COV-LSE-1234567", "task": "TASK-000789", "lease": "LSE-1234567" }),
        ).is_empty());

        let branch = parse_branch("t/TASK-000789/789").unwrap();

        let both_lse = check_record_task_binding(
            &branch,
            "findings/coverage/COV-LSE-000456.md",
            &json!({ "id": "COV-LSE-000456", "task": "TASK-000789", "lease": "LSE-000789" }),
        );
        assert_eq!(both_lse.len(), 1);
        assert_eq!(both_lse[0].rule, "record.lease-mismatch");
        assert_eq!(both_lse[0].message, "coverage record COV-LSE-000456 names lease LSE-000456, but the branch is for LSE-000789");

        let both_bare = check_record_task_binding(
            &branch,
            "findings/coverage/COV-000456.md",
            &json!({ "id": "COV-000456", "task": "TASK-000789", "lease": "LSE-000789" }),
        );
        assert_eq!(both_bare.len(), 1);
        assert_eq!(both_bare[0].rule, "record.lease-mismatch");
        assert_eq!(both_bare[0].message, "coverage record COV-000456 names lease LSE-000456, but the branch is for LSE-000789");

        let file_only = check_record_task_binding(
            &branch,
            "findings/coverage/COV-000456.md",
            &json!({ "id": "COV-000789", "task": "TASK-000789", "lease": "LSE-000789" }),
        );
        assert_eq!(file_only.len(), 1);
        assert_eq!(file_only[0].rule, "record.lease-mismatch");
        assert_eq!(file_only[0].message, "coverage filename COV-000456.md names lease LSE-000456, but the branch is for LSE-000789");

        let id_only = check_record_task_binding(
            &branch,
            "findings/coverage/COV-000789.md",
            &json!({ "id": "COV-LSE-000456", "task": "TASK-000789", "lease": "LSE-000789" }),
        );
        assert_eq!(id_only.len(), 1);
        assert_eq!(id_only[0].rule, "record.lease-mismatch");
        assert_eq!(id_only[0].message, "coverage id COV-LSE-000456 names lease LSE-000456, but the branch is for LSE-000789");

        let distinct = check_record_task_binding(
            &branch,
            "findings/coverage/COV-LSE-000456.md",
            &json!({ "id": "COV-000999", "task": "TASK-000789", "lease": "LSE-000789" }),
        );
        assert_eq!(distinct.iter().map(|i| i.rule.as_str()).collect::<Vec<_>>(), vec!["record.lease-mismatch", "record.lease-mismatch"]);

        let extra_zero = check_record_task_binding(
            &branch,
            "findings/coverage/COV-0000789.md",
            &json!({ "id": "COV-0000789", "task": "TASK-000789", "lease": "LSE-000789" }),
        );
        assert_eq!(extra_zero.iter().map(|i| i.rule.as_str()).collect::<Vec<_>>(), vec!["record.lease-mismatch"]);

        // Task-only draft context and lease-free branches have no branch lease to bind against.
        let task_only = BranchInfo { kind: "deliverable", task: Some("TASK-000789".into()), lease: None };
        assert!(check_record_task_binding(
            &task_only,
            "findings/coverage/COV-LSE-000456.md",
            &json!({ "id": "COV-LSE-000456", "task": "TASK-000789", "lease": "LSE-000789" }),
        ).is_empty());
        let lease_free = parse_branch("m/fix").unwrap();
        assert!(check_record_task_binding(
            &lease_free,
            "findings/coverage/COV-LSE-000456.md",
            &json!({ "id": "COV-LSE-000456", "task": "TASK-000789", "lease": "LSE-000789" }),
        ).is_empty());
    }
}
