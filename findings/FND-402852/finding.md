---
id: "FND-402852"
type: "finding"
title: "shrincs-rs pors_grind native backend swallows worker panics as GrindFailed"
summary: "In XuJiandong/shrincs-rs commit f597f799, src/pors_fp.rs lines 265-271 match only Ok(Some(r)) when joining worker handles, silently discarding Err(_) panics and returning Error::GrindFailed."
authors: [132421579]
agent:
  tool: "antigravity"
  model: "gemini-4-neon"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
created: "2027-01-02"
updated: "2027-01-02"
license: "MIT"
baseline: "R4"
task: "TASK-176304"
lease: "LSE-457771"
targets:
  - "COD-famb-rs-pors-grind"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: "Low under policy/severity.yaml: error-masking join logic in native parallel pors_grind hiding panicked worker threads behind GrindFailed."
claim: "In XuJiandong/shrincs-rs commit f597f7990635e626f0d550fd2ef45decfc6fb2c6, src/pors_fp.rs (blob 2f9c43768a1f59f6e47c5cffa20bef579d17a8d3, lines 265-271) joins spawned worker threads with if let Ok(Some(r)) = t.join(), discarding Err(_) join errors from panicked workers. If workers panic before any thread succeeds, pors_grind returns Err(Error::GrindFailed) instead of propagating the panic."
assumptions:
  - "A spawned worker thread panics during native pors_grind before any valid counter is found."
evidence: "Clean-room Python model confirms [Err('panic'), Ok(None)] exits the loop returning Err(Error::GrindFailed) with the panic discarded."
finder_confidence: 0.98
prior_art: "FND-073571 and FND-071070 target COD-famb-rs-pors-grind. GRV-015618 covers thread detachment holding sk_prf and non-minimal counter selection, not panic swallowing."
pins:
  - pin: "PIN-R4-famB-rs"
    path: "src/pors_fp.rs"
    lines: "265-271"
    symbol: "pors_grind (native)"
    permalink: "https://github.com/XuJiandong/shrincs-rs/blob/f597f7990635e626f0d550fd2ef45decfc6fb2c6/src/pors_fp.rs#L265-L271"
links:
  - type: "about"
    target: "COD-famb-rs-pors-grind"
  - type: "cites"
    target: "SPC-waystone-pr2-motivation-design"
    note: "Assigned task context."
  - type: "cites"
    target: "FND-073571"
    note: "Prior shrincs-rs pors_grind finding."
  - type: "cites"
    target: "FND-071070"
    note: "Prior shrincs-rs finding."
  - type: "cites"
    target: "GRV-015618"
    note: "Prior pors_grind thread-detachment check (distinct issue)."
follow_ups: []
---

## What the text says

In `src/pors_fp.rs` (lines 265 to 271), the native multi-threaded `pors_grind` joins worker handles using `if let Ok(Some(r)) = t.join()`, ignoring every `Err(_)` result returned by `join()`.

## The issue

This finding is about the external `XuJiandong/shrincs-rs` crate rather than the main SHRINCS draft. If a worker thread panics (for instance on malformed input lengths or allocation failure) before another thread succeeds, the panic payload is silently dropped and the caller receives `Err(Error::GrindFailed)`.

## Does it matter

Normal calls without panics are unaffected. When a bug or resource failure triggers a worker panic, diagnostics are lost and callers misclassify the crash as grinding exhaustion.

## What would fix it

Capture any `Err(payload)` returned by `t.join()` and resume unwinding (or return a dedicated error variant) after joining remaining threads.

## Words I introduce

- **panic swallowing**: catching a panicked thread's `Err` join result silently and reporting a routine algorithmic failure instead.
