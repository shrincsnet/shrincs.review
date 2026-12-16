---
id: "GRV-033790"
type: "graveyard"
kind: "null-result"
title: "Null result: protected_mark_code cannot drop bad because bad_hit_mono enforces monotone update"
summary: "protected_mark_code in smtcr_sticky.v at PIN-R4-libshrincs-full preserves protected s including bad monotonicity. protected_hit (lines 87-92) requires get_heap h hit_loc -> b before updating hit, ensuring bad cannot be dropped when hit is updated."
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
lease: "LSE-057073"
subject: "TASK-041178"
reason_code: "claim-survived"
what_was_tried: "Read proof/internal/ssprove/rom/smtcr_sticky.v at PIN-R4-libshrincs-full (8d3798fe) lines 49-92 and 127 to determine whether protected_mark_code can drop seed-hit bad when updating hit_loc."
where_it_broke: "No drop path found. protected s h includes (bad T s -> bad T h) as its bad-persistence component. protected_hit (lines 87-92) requires a monotonicity proof get_heap h hit_loc -> b before updating hit_loc, so the update cannot clear hit_loc from true to false. bad_hit_mono (called at line 92) propagates bad through the hit update. protected_mark_code (line 127) uses these lemmas; no code path in mark T x y can lower hit_loc or suppress bad."
reusable_parts: "protected s enforces bad persistence; protected_hit enforces hit_loc monotonicity; both together prevent mark from dropping the bad event."
pins:
  - pin: "PIN-R4-libshrincs-full"
    path: "proof/internal/ssprove/rom/smtcr_sticky.v"
    blob: ""
    lines: "49-92"
    permalink: "https://github.com/SHRINCS/libshrincs/blob/8d3798fe60f03e12ad71669e55e1e993d7737029/proof/internal/ssprove/rom/smtcr_sticky.v#L49-L92"
links:
  - type: "about"
    target: "TASK-041178"
---
