use super::*;

// ---- reserve IDs ----------------------------------------------------------------------------------------------------------------

pub const RESERVABLE: [&str; 9] = ["FND", "TASK", "LEAD", "PRF", "TVS", "ADP", "QST", "GRV", "EXP"];

/// TASK IDs one person may reserve in a UTC day. Task files take their numbers from a finite range (below
/// `GENERATED_TASK_ID_FLOOR`), a reservation is never given back, and reserving needs no lease: without a limit a
/// few accounts could use the range up for everyone.
pub const TASK_ID_RESERVATIONS_PER_DAY: i64 = 25;
/// Floor for lease-free LEAD, PRF, TVS, ADP, QST and GRV IDs one person may reserve per prefix in a UTC day;
/// scales with the person's resolved `submissions_per_day` throughput limit (issues #102277, #102338).
pub const ID_RESERVATIONS_PER_DAY: i64 = 25;
/// LEAD, PRF, TVS, ADP, QST and GRV IDs one active lease may reserve per prefix without hitting a daily cap,
/// so an already-held lease is never stranded waiting for a deliverable ID (issue #102277).
pub const LEASE_ID_RESERVATIONS_PER_LEASE: i64 = 10;
/// EXP IDs one person may reserve in a UTC day: explainer IDs come from a finite three-digit range.
pub const EXP_ID_RESERVATIONS_PER_DAY: i64 = 5;

/// Stores the IDs and writes the audit entry.
fn record_reserved_ids(ctx: &Ctx, person: i64, prefix: &str, ids: &[String], lease: Option<&str>, request_id: &str) -> Res<Value> {
    let now = ctx.now_iso();
    for id in ids {
        ctx.db.run("INSERT INTO lease_ids (id, lease, prefix, person, at) VALUES (?, ?, ?, ?, ?)", params![id, lease, prefix, person, now])?;
    }
    append_audit(ctx, AuditInput {
        at: now, actor: actor_of(person), op: "id.reserve", object: lease.map_or_else(|| actor_of(person), str::to_owned), new_state: Some(ids.join(",")), request_id: request_id.into(),
        data: json!({ "ids": ids, "prefix": prefix, "lease": lease, "person": person }), ..Default::default()
    })?;
    Ok(json!({ "ids": ids, "lease": lease }))
}

/// One REV- ID for an active lease of yours whose kind delivers a review file and that has none yet. Claims reserve it
/// already; this covers leases claimed before a kind needed one (issue 1264: reproduce leases had none).
fn reserve_review_id(ctx: &Ctx, person: i64, body: &Object, request_id: &str) -> Res<Value> {
    let Some(lease) = body.get("lease").and_then(Value::as_str) else { return bad_input("lease required for REV".into()) };
    if body.get("count").is_some_and(|c| c.as_f64() != Some(1.0)) {
        return bad_input("count must be 1 for REV".into());
    }
    require_person(ctx, person)?;
    ctx.db.tx(|| {
        let l = holder_lease(ctx, person, lease)?;
        if !needs_review_id(ctx, &l.kind) {
            return fail(Category::NotEligible, "lease-kind-not-review-producing");
        }
        if l.state != "active" {
            return lease_state_error(&l);
        }
        if ctx.db.exists("SELECT 1 AS x FROM lease_ids WHERE lease = ? AND prefix = 'REV'", [&l.id])? {
            return fail(Category::LimitReached, "one-rev-id-per-lease");
        }
        let id = next_id(ctx, "REV")?;
        record_reserved_ids(ctx, person, "REV", &[id], Some(&l.id), request_id)
    })
}

pub fn reserve_ids(ctx: &Ctx, person: i64, body: &Object, request_id: &str) -> Res<Value> {
    reserve_ids_for_channel(ctx, person, body, request_id, false)
}

pub fn reserve_ids_for_channel(ctx: &Ctx, person: i64, body: &Object, request_id: &str, patron_bot: bool) -> Res<Value> {
    let prefix = body.get("prefix").and_then(Value::as_str).unwrap_or("");
    let prefix = prefix.strip_suffix('-').unwrap_or(prefix);
    if patron_bot && is_forbidden_patron_id_prefix(prefix) {
        return fail(Category::NotEligible, PATRON_BOT_ID_PREFIX_FORBIDDEN);
    }
    if prefix == "REV" {
        return reserve_review_id(ctx, person, body, request_id);
    }
    if !RESERVABLE.contains(&prefix) {
        return bad_input(format!("prefix must be one of {},REV", RESERVABLE.join(",")));
    }
    let count = match body.get("count") { None => Some(1), v => js::integer(v) };
    let Some(count) = count.filter(|c| (1..=5).contains(c)) else { return bad_input("count 1..5".into()) };
    let p = require_person(ctx, person)?;
    if tier_rank(effective_tier(ctx, &p)) < 1 && !is_conflicted(ctx, &p)? {
        return fail(Category::NotEligible, "tier");
    }
    ctx.db.tx(|| {
        let mut lease = None;
        let named = body.get("lease").and_then(Value::as_str);
        if prefix == "FND" {
            let Some(id) = named else { return bad_input("lease required for FND".into()) };
            let l = holder_lease(ctx, person, id)?;
            if !is_finding_kind(ctx, &l.kind)? {
                return fail(Category::NotEligible, "lease-kind-not-finding-producing");
            }
            if misalignment_api_verify_only(ctx) && task_row(ctx, &l.task)?.is_some_and(|t| is_misalignment_task(&t)) {
                return fail(Category::NotEligible, "misalignment-verify-api-only");
            }
            if l.state != "active" {
                return lease_state_error(&l);
            }
            if l.kind == "lead-research" && !is_schnitzel(ctx, person)? {
                if !patron_bot
                    && ctx.policy.on(&["dispatch", "lead_research_finding_guard", "block_extra_fnd_on_review_debt"])
                    && review_debt(ctx, &p)? > 0.0
                {
                    return fail(Category::NotEligible, "review-debt");
                }
                if let Some(max_24h) = ctx.policy.num(&["dispatch", "lead_research_finding_guard", "max_findings_per_person_24h"]).filter(|n| *n > 0.0) {
                    let since_24h = iso(ctx.now() - DAY);
                    let recent = ctx.db.count(
                        "SELECT COUNT(DISTINCT s.finding_id) AS n FROM submissions s JOIN leases l2 ON l2.id = s.lease WHERE l2.holder = ? AND l2.kind = 'lead-research' AND s.finding_id IS NOT NULL AND s.at >= ?",
                        params![person, since_24h],
                    )?;
                    if (recent + count) as f64 > max_24h {
                        return Err(ApiError::new(Category::LimitReached, "lead-research-findings-per-24h").retry(3600.0).into());
                    }
                }
            }
            let extra = ctx.db.count("SELECT COUNT(*) AS n FROM lease_ids WHERE lease = ? AND prefix = 'FND' AND preallocated = 0", [&l.id])?;
            if (extra + count) as f64 > js::number_of(ctx.policy.at(&["leases", "extra_fnd_ids_per_lease"])) {
                return fail(Category::LimitReached, "extra-fnd-ids-per-lease");
            }
            lease = Some(l.id);
        } else if let Some(id) = named {
            let l = holder_lease(ctx, person, id)?;
            if prefix == "GRV" && misalignment_api_verify_only(ctx) && task_row(ctx, &l.task)?.is_some_and(|t| is_misalignment_task(&t)) {
                return fail(Category::NotEligible, "misalignment-verify-api-only");
            }
            if l.state != "active" {
                return lease_state_error(&l);
            }
            lease = Some(l.id);
        } else if prefix == "GRV" && misalignment_api_verify_only(ctx) {
            let active_leases = ctx.db.all::<LeaseRow>("SELECT * FROM leases WHERE holder = ? AND state = 'active'", [person])?;
            let mut has_api_only_mis = false;
            let mut has_other_grv_lease = false;
            for al in &active_leases {
                if lease_is_api_only_misalignment(ctx, al)? {
                    has_api_only_mis = true;
                } else if matches!(al.kind.as_str(), "lead-research" | "refute-attempt" | "area-review") {
                    has_other_grv_lease = true;
                }
            }
            if has_api_only_mis && !has_other_grv_lease {
                return fail(Category::NotEligible, "misalignment-verify-api-only");
            }
        }
        if !is_schnitzel(ctx, person)? {
            match prefix {
                "TASK" | "EXP" => {
                    let cap = if prefix == "TASK" { TASK_ID_RESERVATIONS_PER_DAY } else { EXP_ID_RESERVATIONS_PER_DAY };
                    let today = ctx.db.count(
                        "SELECT COUNT(*) AS n FROM lease_ids WHERE person = ? AND prefix = ? AND at >= ?",
                        params![person, prefix, js::utc_day(ctx.now())],
                    )?;
                    if today + count > cap {
                        return Err(ApiError::new(Category::LimitReached, format!("{}-ids-per-day", prefix.to_ascii_lowercase()))
                            .retry(crate::bugreport::seconds_until_utc_day_reset(ctx.now())).into());
                    }
                }
                "LEAD" | "PRF" | "TVS" | "ADP" | "QST" | "GRV" => {
                    if let Some(ref lease_id) = lease {
                        let on_lease = ctx.db.count(
                            "SELECT COUNT(*) AS n FROM lease_ids WHERE lease = ? AND prefix = ?",
                            params![lease_id, prefix],
                        )?;
                        if on_lease + count > LEASE_ID_RESERVATIONS_PER_LEASE {
                            return fail(Category::LimitReached, format!("{}-ids-per-lease", prefix.to_ascii_lowercase()));
                        }
                    } else if let Some(sub) = throughput(ctx, &p, false, None)?.limits.get("submissions_per_day") {
                        let cap = (sub.floor() as i64).max(ID_RESERVATIONS_PER_DAY);
                        let today = ctx.db.count(
                            "SELECT COUNT(*) AS n FROM lease_ids WHERE person = ? AND prefix = ? AND lease IS NULL AND at >= ?",
                            params![person, prefix, js::utc_day(ctx.now())],
                        )?;
                        if today + count > cap {
                            return Err(ApiError::new(Category::LimitReached, format!("{}-ids-per-day", prefix.to_ascii_lowercase()))
                                .retry(crate::bugreport::seconds_until_utc_day_reset(ctx.now())).into());
                        }
                    }
                }
                _ => {}
            }
        }
        let ids = (0..count).map(|_| next_id(ctx, prefix)).collect::<Res<Vec<_>>>()?;
        record_reserved_ids(ctx, person, prefix, &ids, lease.as_deref(), request_id)
    })
}
