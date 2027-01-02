//! Lease submissions, PR author-mismatch voiding, and `lead-research` source-task review context.
use super::*;

/// Source `lead-research` task context attached to `finding-review` packets so peer reviewers see the question/locus (#284083).
pub(super) fn finding_source_lead_task_context(ctx: &Ctx, finding_id: &str, boundary: Option<&str>) -> Res<Option<Value>> {
    let Some(repo) = ctx.repo.as_deref() else { return Ok(None) };
    let Some(bundle) = repo.findings.iter().find(|b| b.finding.id() == finding_id) else { return Ok(None) };
    let Some(task_id) = bundle.finding.str("task").filter(|t| t.starts_with("TASK-")) else { return Ok(None) };
    let resolved: Option<(String, String, Option<String>, Vec<String>, Vec<String>)> =
        if let Some((kind, title, scope, subject, targets_json, baseline, pins_json)) = ctx.db.get::<(String, String, String, Option<String>, String, String, String)>(
            "SELECT kind, title, scope, subject, targets, baseline, pins FROM tasks WHERE id = ?",
            [task_id],
        )? {
            if kind != "lead-research" {
                return Ok(None);
            }
            let targets = strings(Some(&parse_json(Some(&targets_json))));
            let mut pins = unique_pin_ids(&strings(Some(&parse_json(Some(&pins_json)))));
            if pins.is_empty() && !targets.is_empty() {
                pins = ask_target_pins(ctx, &targets);
            }
            let mut full_scope = scope;
            if let Some(subj) = subject.as_deref()
                && let Some(ask_id) = subj.strip_suffix("#question").or_else(|| subj.strip_suffix(FOCUS_SUFFIX))
                && let Some(body) = ctx.db.get::<String>("SELECT body FROM implementer_entries WHERE id = ?", [ask_id])?
            {
                full_scope = format!("{full_scope}\n\nAsked question ({ask_id}):\n{body}");
            }
            let _ = baseline;
            Some((title, full_scope, subject, targets, pins))
        } else if let Some(rt) = repo.tasks.iter().find(|t| t.id() == task_id && t.str("kind") == Some("lead-research")) {
            let targets = rt.strings("targets");
            let mut pins: Vec<String> = rt
                .get("pins")
                .and_then(crate::checker::packed_json::Json::as_array)
                .map(|arr| {
                    arr.iter()
                        .filter_map(|p| p.as_str().or_else(|| p.get("pin").and_then(crate::checker::packed_json::Json::as_str)))
                        .map(str::to_owned)
                        .collect()
                })
                .unwrap_or_default();
            pins = unique_pin_ids(&pins);
            if pins.is_empty() && !targets.is_empty() {
                pins = ask_target_pins(ctx, &targets);
            }
            let mut full_scope = rt.str("scope").unwrap_or("").to_owned();
            if !rt.body.is_empty() {
                let body_excerpt: String = rt.body.chars().take(2000).collect();
                full_scope = format!("{full_scope}\n\n{body_excerpt}");
            }
            Some((rt.str("title").unwrap_or("").to_owned(), full_scope, rt.str("subject").map(str::to_owned), targets, pins))
        } else {
            None
        };
    let Some((title, full_scope, subject, targets, pins)) = resolved else { return Ok(None) };
    Ok(Some(json!({
        "id": task_id,
        "kind": "lead-research",
        "subject": subject,
        "targets": targets,
        "pins": pins,
        "title": envelope(ctx, &title, task_id, None, boundary),
        "scope": envelope(ctx, &full_scope, task_id, None, boundary),
    })))
}

/// Whether a submission ends its lease: as sent, or every one but a finding of an area review or lead research.
pub fn is_closing(l: &LeaseRow, body: &Object) -> bool {
    let multi = l.kind == "area-review" || l.kind == "lead-research";
    let finding = body.get("finding_id").and_then(Value::as_str).is_some_and(|f| !f.is_empty());
    body.get("closing").and_then(Value::as_bool).unwrap_or(!(multi && finding))
}

/// Whether the holder must call POST /api/v1/leases/:id/release after this submission, and why.
pub(super) fn release_guidance(state: &str) -> (bool, String) {
    match state {
        "fulfilled" => (
            false,
            "Lease fulfilled by this submission; do not call POST /api/v1/leases/:id/release with reason submitted. Release applies only to active leases and returns 400 invalid-input lease-fulfilled.".into(),
        ),
        "active" => (
            true,
            "Lease remains active; call POST /api/v1/leases/:id/release with {\"reason\":\"submitted\"} when ending it without a closing submission.".into(),
        ),
        "expired" => (false, "Lease is expired; no release call is needed. A closing submission within the grace window can still fulfill it.".into()),
        other => (false, format!("Lease is already {other}; no release call is needed after this submission.")),
    }
}

/// Whether `l` is a post-`dispatch-16` API-only `#misalignment` verification lease (issued without a preallocated `FND-*` ID).
/// Pre-`dispatch-16` leases that already carry a preallocated `FND-*` ID remain allowed to complete any in-flight PR.
pub(crate) fn lease_is_api_only_misalignment(ctx: &Ctx, l: &LeaseRow) -> Res<bool> {
    if !misalignment_api_verify_only(ctx) {
        return Ok(false);
    }
    if !task_row(ctx, &l.task)?.is_some_and(|t| is_misalignment_task(&t)) {
        return Ok(false);
    }
    let has_preallocated = ctx.db.exists("SELECT 1 AS x FROM lease_ids WHERE lease = ? AND preallocated = 1 LIMIT 1", [&l.id])?;
    Ok(!has_preallocated)
}

/// Link a pull request to a lease (REQ-733). Also called for a `lease.link` event.
pub fn link_submission(ctx: &Ctx, actor: &str, l: &LeaseRow, body: &Object, request_id: &str) -> Res<Value> {
    ctx.db.tx(|| {
        let pr = submitted_pr(ctx, body)?;
        let pr_url = format!("https://github.com/{}/pull/{pr}", ctx.config.content_repo);
        let text = |k: &str| body.get(k).and_then(Value::as_str);
        let finding = text("finding_id");
        let fresh = lease_of(ctx, &l.id)?;
        if lease_is_api_only_misalignment(ctx, &fresh)? {
            return fail(Category::NotEligible, "misalignment-verify-api-only");
        }
        let now = ctx.now();
        let no_progress_grace = in_no_progress_grace(ctx, &fresh, now)?;
        let linkable = match fresh.state.as_str() {
            "active" | "fulfilled" => true,
            "expired" => in_grace(ctx, &fresh, now),
            "released" => (fresh.release_reason.as_deref() == Some("submitted") && in_grace(ctx, &fresh, now)) || no_progress_grace,
            _ => false,
        };
        if !linkable {
            return bad_input(format!("lease-{}-outside-grace", fresh.state));
        }
        let known = ctx.db.get::<(i64, String, Option<String>, String)>(
            "SELECT author, state, lease, updated_at FROM prs WHERE pr = ? LIMIT 1", [pr],
        )?;
        let linked_elsewhere = ctx.db.exists("SELECT lease FROM submissions WHERE pr = ? AND lease != ? LIMIT 1", params![pr, fresh.id])?;
        let unverified = || ApiError::new(Category::LimitReached, "unverified-submissions").retry(180.0);
        let elsewhere = || bad_input("pr-linked-to-another-lease".into());
        match &known {
            // Links to PR numbers GitHub does not have yet skip the author check, so bound them per holder whatever
            // `closing` or the lease state: otherwise one holder could reserve a run of future PR numbers.
            None => {
                let links = ctx.db.count(
                    "SELECT COUNT(*) AS n
                    FROM submissions s JOIN leases l ON l.id = s.lease LEFT JOIN prs p ON p.pr = s.pr
                    WHERE l.holder = ? AND p.pr IS NULL AND NOT (s.lease = ? AND s.pr = ?)", params![fresh.holder, fresh.id, pr],
                )?;
                if links >= UNVERIFIED_LINKS_PER_HOLDER {
                    return Err(unverified().into());
                }
            }
            Some((author, _, _, _)) if *author != fresh.holder => return fail(Category::NotEligible, "pr-author-mismatch"),
            Some((_, state, _, _)) if state == "closed" => return bad_input("pr-closed".into()),
            Some((_, _, Some(lease), _)) if *lease != fresh.id => return elsewhere(),
            Some((_, state, None, updated_at)) if state == "merged" => {
                if !is_review_kind(ctx, &fresh.kind)? || updated_at.as_str() < fresh.issued_at.as_str() {
                    return bad_input("pr-not-bound-to-lease".into());
                }
            }
            Some(_) => {}
        }
        if linked_elsewhere {
            return elsewhere();
        }
        if let Some(f) = finding.filter(|f| !f.is_empty()) && !ctx.db.exists("SELECT 1 AS x FROM lease_ids WHERE id = ? AND lease = ?", [f, &l.id])? {
            return bad_input("finding-id-not-reserved-under-lease".into());
        }
        let prev = ctx.db.get::<(String, String, bool, Option<String>)>("SELECT claim_hash, receipt_time, closing, finding_id FROM submissions WHERE lease = ? AND pr = ?", params![l.id, pr])?;
        if fresh.kind == "lead-research"
            && let Some(f) = finding.filter(|f| !f.is_empty())
            && prev.as_ref().and_then(|p| p.3.as_deref()) != Some(f)
            && !is_schnitzel(ctx, fresh.holder)?
            && let Some(max_24h) = ctx.policy.num(&["dispatch", "lead_research_finding_guard", "max_findings_per_person_24h"]).filter(|n| *n > 0.0)
        {
            let since_24h = iso(now - DAY);
            let recent = ctx.db.count(
                "SELECT COUNT(DISTINCT s.finding_id) AS n FROM submissions s JOIN leases l2 ON l2.id = s.lease WHERE l2.holder = ? AND l2.kind = 'lead-research' AND s.finding_id IS NOT NULL AND s.finding_id != ? AND s.at >= ?",
                params![fresh.holder, f, since_24h],
            )?;
            if (recent + 1) as f64 > max_24h {
                return Err(ApiError::new(Category::LimitReached, "lead-research-findings-per-24h").retry(3600.0).into());
            }
        }
        let guardrail = apply_guardrail_disclosure(ctx, &fresh, body)?;
        let prev_closing = prev.as_ref().is_some_and(|p| p.2);
        let explicit_closing = body.get("closing").and_then(Value::as_bool);
        let closing = match explicit_closing {
            Some(b) => b,
            None if prev_closing && fresh.state == "fulfilled" => true,
            None => is_closing(&fresh, body),
        };
        let ends = closing && (matches!(fresh.state.as_str(), "active" | "expired") || no_progress_grace);
        if ends && known.is_none() && unverified_fulfilled(ctx, &fresh)? >= UNVERIFIED_SUBMISSIONS_CAP {
            return Err(unverified().into());
        }
        let hash = claim_hash(text("claim").unwrap_or(""), &string_array(body.get("targets")).unwrap_or_default(), text("evidence").unwrap_or(""), pr);
        let now_iso = iso(now);
        let changed = prev.as_ref().is_some_and(|p| p.0 != hash);
        let meta_changed = prev.as_ref().is_some_and(|p| p.2 != closing || p.3.as_deref() != finding);
        let receipt = prev.as_ref().filter(|_| !changed).map_or_else(|| now_iso.clone(), |p| p.1.clone());
        // Quick submissions are flagged, never blocked (ADR 0032), so reviewers look harder.
        let quick_min = ctx.policy.number(&["leases", "quick_submission_flag_minutes"], 0.0);
        let quick = quick_min > 0.0 && now as f64 - time_of(&fresh.issued_at) < quick_min * MIN as f64;
        ctx.db.run(
            "INSERT INTO submissions (lease, pr, pr_url, claim_hash, receipt_time, closing, finding_id, at)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?)
            ON CONFLICT(lease, pr) DO UPDATE SET claim_hash = excluded.claim_hash, receipt_time = excluded.receipt_time, closing = excluded.closing, finding_id = excluded.finding_id, pr_url = excluded.pr_url",
            params![l.id, pr, pr_url, hash, receipt, closing, finding, now_iso],
        )?;
        if quick && prev.is_none() {
            ctx.db.run("INSERT OR IGNORE INTO advisory (kind, object, at) VALUES ('quick-submission', ?, ?)", [&format!("{}#pr{pr}", l.id), &now_iso])?;
        }
        if prev.is_none() || changed || meta_changed || !guardrail.is_empty() {
            let mut data = json!({ "pr": pr, "pr_url": pr_url, "claim_hash": hash, "receipt_time": receipt, "closing": closing, "finding_id": finding });
            data.as_object_mut().unwrap().extend(guardrail.clone());
            append_audit(ctx, AuditInput {
                at: now_iso.clone(), actor: actor.into(), op: "lease.submission", object: l.id.clone(), prior_state: Some(fresh.state.clone()), new_state: Some(fresh.state.clone()),
                request_id: request_id.into(), reason: changed.then(|| "receipt-reset".into()), data,
            })?;
        }
        let mut reopened = false;
        if ends {
            ctx.db.run("UPDATE leases SET state = 'fulfilled', release_reason = NULL, ended_at = COALESCE(ended_at, ?) WHERE id = ?", [&now_iso, &l.id])?;
            append_audit(ctx, AuditInput {
                at: now_iso.clone(), actor: actor.into(), op: "lease.fulfill", object: l.id.clone(), prior_state: Some(fresh.state.clone()), new_state: Some("fulfilled".into()),
                request_id: request_id.into(), data: json!({ "pr": pr }), ..Default::default()
            })?;
            if let Some(t) = task_row(ctx, &l.task)? && is_review_kind(ctx, &t.kind)? {
                let authors = numbers(Some(&parse_json(Some(&t.subject_authors))));
                record_review_history(ctx, Some(l.holder), &authors, t.subject.as_ref().unwrap_or(&t.id), &now_iso, "lease", None)?;
            }
        } else if explicit_closing == Some(false) && prev_closing && !closing && fresh.state == "fulfilled" && matches!(fresh.kind.as_str(), "area-review" | "lead-research") && fresh.hard_deadline > now_iso {
            let has_other_closing = ctx.db.exists(
                "SELECT 1 AS x FROM submissions s LEFT JOIN prs p ON p.pr = s.pr
                 WHERE s.lease = ?1 AND s.pr != ?2 AND s.closing = 1 AND COALESCE(p.state, 'open') IN ('open', 'merged')
                 LIMIT 1",
                params![l.id, pr],
            )?;
            let has_exclusive_conflict = fresh.exclusive != 0
                && ctx.db.exists("SELECT 1 AS x FROM leases WHERE task = ? AND state = 'active' AND exclusive = 1 LIMIT 1", [&fresh.task])?;
            if !has_other_closing && !has_exclusive_conflict && has_reopen_lease_room(ctx, &fresh, &now_iso)? {
                let silence = iso(add_ms(now, lease_minutes(ctx, "expire_after_silence_minutes"))?);
                let expires = if silence < fresh.hard_deadline { silence } else { fresh.hard_deadline.clone() };
                let updated = match ctx.db.try_run(
                    "UPDATE leases SET state = 'active', release_reason = NULL, ended_at = NULL, expires_at = ?1 WHERE id = ?2 AND state = 'fulfilled'",
                    params![expires, l.id],
                ) {
                    Ok(n) => n > 0,
                    Err(e) if is_unique_violation(&e) => false,
                    Err(e) => return Err(e.into()),
                };
                if updated {
                    append_audit(ctx, AuditInput {
                        at: now_iso.clone(), actor: actor.into(), op: "lease.reopen", object: l.id.clone(), prior_state: Some("fulfilled".into()), new_state: Some("active".into()),
                        reason: Some("submission-non-closing".into()), request_id: request_id.into(), data: json!({ "pr": pr, "finding_id": finding, "expires_at": expires }),
                    })?;
                    reopened = true;
                }
            }
        }
        let state = if ends { "fulfilled" } else if reopened { "active" } else { &fresh.state };
        let (release_required, guidance) = release_guidance(state);
        let mut out = json!({ "lease": l.id, "pr": pr, "state": state, "receipt_time": receipt, "claim_hash": hash, "closing": closing, "release_required": release_required, "release_guidance": guidance });
        if quick {
            out["flags"] = json!(["quick-submission"]);
        }
        out.as_object_mut().unwrap().extend(guardrail);
        Ok(out)
    })
}

/// A holder may link a PR number before GitHub has it (`link_submission` skips the author check then). Once the PR's
/// author is known, links from anyone else are void: they are dropped, so the author can link it, and a lease that
/// such a link fulfilled is no longer fulfilled. It goes back to active while its deadline and the holder's lease
/// limit allow, and is released as no-progress otherwise. Returns the leases whose state changed.
pub fn void_foreign_submissions(ctx: &Ctx, pr: i64, author: i64, request_id: &str, actor: &str) -> Res<Vec<String>> {
    ctx.db.tx(|| {
        let affected = ctx.db.all::<(String, i64, String)>(
            "SELECT DISTINCT l.id, l.holder, l.hard_deadline
            FROM submissions s
            JOIN leases l ON l.id = s.lease
            WHERE s.pr = ?1 AND s.closing = 1 AND l.holder != ?2 AND l.state = 'fulfilled'
              AND NOT EXISTS (
                SELECT 1 FROM submissions s2 LEFT JOIN prs p2 ON p2.pr = s2.pr
                WHERE s2.lease = l.id AND s2.pr != ?1 AND s2.closing = 1 AND COALESCE(p2.state, 'open') IN ('open', 'merged')
              )
            ORDER BY l.id", [pr, author],
        )?;
        ctx.db.run("DELETE FROM submissions WHERE pr = ? AND EXISTS (SELECT 1 FROM leases l WHERE l.id = submissions.lease AND l.holder != ?)", [pr, author])?;
        let now = ctx.now_iso();
        for (id, holder, hard_deadline) in &affected {
            let mut entry = AuditInput {
                at: now.clone(), actor: actor.into(), object: id.clone(), prior_state: Some("fulfilled".into()), request_id: request_id.into(), ..Default::default()
            };
            if *hard_deadline > now && has_active_lease_room(ctx, *holder)? {
                ctx.db.run("UPDATE leases SET state = 'active', release_reason = NULL, ended_at = NULL WHERE id = ? AND state = 'fulfilled'", [id])?;
                (entry.op, entry.new_state, entry.reason) = ("lease.reopen", Some("active".into()), Some("pr-author-mismatch".into()));
                entry.data = json!({ "pr": pr, "pr_author": author });
            } else {
                ctx.db.run("UPDATE leases SET state = 'released', release_reason = 'no-progress', ended_at = ? WHERE id = ? AND state = 'fulfilled'", [&now, id])?;
                (entry.op, entry.new_state, entry.reason) = ("lease.release", Some("released".into()), Some("no-progress".into()));
                entry.data = json!({ "pr": pr, "pr_author": author, "release_reason": "no-progress", "pr_author_mismatch": true });
            }
            append_audit(ctx, entry)?;
        }
        Ok(affected.into_iter().map(|l| l.0).collect())
    })
}

