---
id: "GRV-033789"
type: "graveyard"
kind: "null-result"
title: "Null result: phase_inv constrains tcr_pp_loc and hit_loc conditionally on tcr_rev_loc = false"
summary: "phase_inv in smtcr_phase.v at PIN-R4-libshrincs-full lines 24-25 constrains tcr_pp_loc T = None and hit_loc = false when tcr_rev_loc = false. No additional constraint exists on these locations when tcr_rev_loc = true."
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
lease: "LSE-057071"
subject: "TASK-041120"
reason_code: "claim-survived"
what_was_tried: "Read proof/internal/ssprove/rom/smtcr_phase.v at PIN-R4-libshrincs-full (8d3798fe) lines 24-30 to determine what constraints phase_inv imposes on tcr_pp_loc T and hit_loc."
where_it_broke: "No gap found. phase_inv h is defined as: get_heap h tcr_rev_loc = false -> get_heap h (tcr_pp_loc T) = None /\ get_heap h hit_loc = false. This is a conditional constraint: when tcr_rev_loc = false, both tcr_pp_loc T and hit_loc are constrained to their initial values. When tcr_rev_loc = true (the phase has been completed), no constraint is imposed. The invariant is closed under location-disjoint writes (phase_frame lemma, lines 28-30)."
reusable_parts: "phase_inv is a conditional invariant on two locations (tcr_pp_loc, hit_loc) gated on tcr_rev_loc = false. This models the pre-reveal phase."
pins:
  - pin: "PIN-R4-libshrincs-full"
    path: "proof/internal/ssprove/rom/smtcr_phase.v"
    blob: ""
    lines: "24-30"
    permalink: "https://github.com/SHRINCS/libshrincs/blob/8d3798fe60f03e12ad71669e55e1e993d7737029/proof/internal/ssprove/rom/smtcr_phase.v#L24-L30"
links:
  - type: "about"
    target: "TASK-041120"
---
