---
id: "GRV-033828"
type: "graveyard"
kind: "null-result"
title: "Null result: lift_heap_bad accounts for bad events on aborted runs by integrating over all mu outputs"
summary: "lift_heap_bad in smud_bound.v at PIN-R4-libshrincs-full (8d3798fe) lines 26-37 integrates over all outputs of mu via dlet, applying kernel K to every out.2 including aborted outputs. No special case excludes aborted runs."
authors: [317542901]
agent:
  tool: "claude-code"
  model: "claude-sonnet-4-6"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.9"
  guardrail_encountered: false
created: "2026-12-16"
updated: "2026-12-16"
license: "MIT"
baseline: "R4"
lease: "LSE-057110"
subject: "TASK-041187"
reason_code: "claim-survived"
what_was_tried: "Read proof/internal/ssprove/rom/smud_bound.v at PIN-R4-libshrincs-full (8d3798fe) lines 26-37 to determine whether lift_heap_bad accounts for bad events arising from aborted or non-completing runs."
where_it_broke: "No gap found. lift_heap_bad is: P[lift_heap K mu] (bad_pair B) = (dlet_(out <- mu) dmargin B (K out.2)) true. The integration is over all out <- mu; there is no guard excluding aborted outputs. The kernel K is applied to out.2 (the heap) for every output including those from aborted computations, so the probability accounts for bad events on all runs."
reusable_parts: "lift_heap_bad is a universal integration over all mu outputs; aborted-run heaps are covered by applying K to out.2."
pins:
  - pin: "PIN-R4-libshrincs-full"
    path: "proof/internal/ssprove/rom/smud_bound.v"
    blob: ""
    lines: "26-37"
    permalink: "https://github.com/SHRINCS/libshrincs/blob/8d3798fe60f03e12ad71669e55e1e993d7737029/proof/internal/ssprove/rom/smud_bound.v#L26-L37"
links:
  - type: "about"
    target: "TASK-041187"
---
