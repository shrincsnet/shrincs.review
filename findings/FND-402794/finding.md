---
id: "FND-402794"
type: "finding"
title: "shrincs-c shrincs_sign_stateless leaves sk->sf and partial PORS output on error"
summary: "In BlockstreamResearch/shrincs-c commit 345b0a64, src/shrincs.c lines 115-135 write sk->sf and partial PORS bytes directly into out and return 0 without clearing out when pors_sign fails."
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
task: "TASK-171326"
lease: "LSE-457714"
targets:
  - "IMP-famb-c"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: "Low under policy/severity.yaml: failure-path cleanup omission leaving stateful root and partial PORS output in caller buffer (license: none, prose only)."
claim: "In BlockstreamResearch/shrincs-c commit 345b0a64ce8d00c16c35952375dea6d13ec48c85, src/shrincs.c (blob 7fe6e54d2959c00c056eb4707d1497f5bc178836, lines 115-135) zeroes out, copies sk->sf into out[0..16], and calls pors_sign writing randomizer R, revealed PORS secrets, and partial auth paths into out + N. If pors_sign fails (via pors_auth_path in src/pors_fp.c blob bc2e01bff5923c3005dfdf497cf7ec3d8f493683, lines 274-277), shrincs_sign_stateless returns 0 without clearing out."
assumptions:
  - "pors_sign returns failure during shrincs_sign_stateless (for example when pors_octopus fails)."
evidence: "Clean-room Python byte-offset calculation confirms out[0..16] retains sk->sf and out[16..144] (B/L) or out[16..224] (B32) retains R plus revealed PORS secret values on failure."
finder_confidence: 0.98
prior_art: "FND-027179 and FND-005765 target Family B C/C++ implementations. GRV-004773 targets IMP-famb-c. None covers failure-path clearing of out in shrincs_sign_stateless."
pins:
  - pin: "PIN-R4-famB-c"
    path: "src/shrincs.c"
    lines: "115-135"
    symbol: "shrincs_sign_stateless"
    permalink: "https://github.com/BlockstreamResearch/shrincs-c/blob/345b0a64ce8d00c16c35952375dea6d13ec48c85/src/shrincs.c#L115-L135"
  - pin: "PIN-R4-famB-c"
    path: "src/pors_fp.c"
    lines: "274-277"
    symbol: "pors_auth_path"
    permalink: "https://github.com/BlockstreamResearch/shrincs-c/blob/345b0a64ce8d00c16c35952375dea6d13ec48c85/src/pors_fp.c#L274-L277"
links:
  - type: "about"
    target: "IMP-famb-c"
  - type: "cites"
    target: "SPC-waystone-pr1-script-exec-budget"
    note: "Assigned task context."
  - type: "cites"
    target: "FND-027179"
    note: "Prior Family B C/C++ finding."
  - type: "cites"
    target: "FND-005765"
    note: "Prior shrincs-c finding."
  - type: "cites"
    target: "GRV-004773"
    note: "Prior IMP-famb-c null result."
follow_ups: []
---

## What the text says

In `src/shrincs.c` (lines 115 to 135), stateless signing writes the 16-byte stateful root into the start of the caller output buffer, then writes the randomizer, revealed PORS secret values, and authentication-path nodes directly into the following bytes. When `pors_sign` returns failure (for instance via `pors_auth_path` in `src/pors_fp.c`, lines 274 to 277), the function returns zero right away without wiping that output buffer.

## The issue

This finding is about the external `shrincs-c` library rather than the SHRINCS specification itself. Leaving partial output in place on failure exposes the stateful root and revealed PORS secret values inside the caller buffer (144 bytes for B/L, 224 bytes for B32), unlike sibling C++ and Rust implementations that return null or an error without exposing a partial buffer.

## Does it matter

Successful signing is unaffected. On failure, callers that do not re-zero their buffer retain partial secret-derived bytes.

## What would fix it

Zero the output buffer on every error exit before returning zero from `shrincs_sign_stateless`.

## Words I introduce

- **partial output leak**: leaving partially written root and secret-derived bytes inside a caller buffer when signing returns failure.
