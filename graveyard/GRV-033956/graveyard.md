---
id: "GRV-033956"
type: "graveyard"
kind: "null-result"
title: "Null result: transfer_output in tcrx_adaptive.v is an exact equality, preserving all abort mass"
summary: "transfer_output in tcrx_adaptive.v at PIN-R4-libshrincs-full (8d3798fe) lines 86-100 is an exact equality (=) of dfst Pr_code values. Abort mass is preserved exactly; the proof uses dmarginE and dlet_dmargin_ext, not an inequality."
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
lease: "LSE-057258"
subject: "TASK-041261"
reason_code: "claim-survived"
what_was_tried: "Read proof/internal/ssprove/rom/tcrx_adaptive.v at PIN-R4-libshrincs-full (8d3798fe) lines 86-100 to determine whether transfer_output preserves exact abort mass or only bounds it."
where_it_broke: "No gap found. transfer_output (lines 86-100) is stated as an exact equality: dfst (Pr_code (code_link c (reduced_game ...)) (transfer T partner h)) a = dfst (Pr_code (code_link c (TCRX_rom ...)) h) a. The proof uses dmarginE and dlet_dmargin_ext to show exact distribution equality, so abort mass (a = tt or false) is fully preserved on both sides."
reusable_parts: "transfer_output is an exact equality, not a bound; both sides of the reduced and oracle game have identical probability mass including abort mass."
pins:
  - pin: "PIN-R4-libshrincs-full"
    path: "proof/internal/ssprove/rom/tcrx_adaptive.v"
    blob: ""
    lines: "86-100"
    permalink: "https://github.com/SHRINCS/libshrincs/blob/8d3798fe60f03e12ad71669e55e1e993d7737029/proof/internal/ssprove/rom/tcrx_adaptive.v#L86-L100"
links:
  - type: "about"
    target: "TASK-041261"
---
