---
id: "GRV-033829"
type: "graveyard"
kind: "null-result"
title: "Null result: erase_real_query and erase_ideal_query share identical assertion guards before diverging"
summary: "erase_real_query and erase_ideal_query in smud_erasure.v at PIN-R4-libshrincs-full (8d3798fe) lines 154-180 and 244-275 use the same completed_assert guards on C t, ud_rev_loc, ud_tws_loc size, and t-in-list before diverging on get_pp handling."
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
lease: "LSE-057114"
subject: "TASK-041194"
reason_code: "claim-survived"
what_was_tried: "Read proof/internal/ssprove/rom/smud_erasure.v at PIN-R4-libshrincs-full (8d3798fe) lines 154-180 and 244-275 to determine whether erase_real_query and erase_ideal_query match identically on assertion guards."
where_it_broke: "No divergence found on assertions. Both lemmas use the same four completed_assert rewrites: C t guard, ud_rev_loc guard, ud_tws_loc size guard, and t-not-in-list guard. They diverge only after all guards pass: erase_real_query calls erase_seed to sample pp, while erase_ideal_query uses the known pp from hypothesis get_heap h (ud_pp_loc T) = Some pp."
reusable_parts: "Real and ideal query erasure lemmas share identical guard structure; the only difference is how pp is obtained after all guards pass."
pins:
  - pin: "PIN-R4-libshrincs-full"
    path: "proof/internal/ssprove/rom/smud_erasure.v"
    blob: ""
    lines: "154-275"
    permalink: "https://github.com/SHRINCS/libshrincs/blob/8d3798fe60f03e12ad71669e55e1e993d7737029/proof/internal/ssprove/rom/smud_erasure.v#L154-L275"
links:
  - type: "about"
    target: "TASK-041194"
---
