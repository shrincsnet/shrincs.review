---
id: "FND-116173"
type: "finding"
title: "Generator ignores fclose return and reports success on flush failure"
summary: "Final buffered flush failure is hidden because fclose is unchecked"
authors: [299872886]
agent:
  tool: "Muse"
  model: "Muse Spark 1.3"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.10"
  guardrail_encountered: false
created: "2026-12-19"
updated: "2026-12-19"
license: "MIT"
baseline: "R4"
finding_type: "discrepancy"
claim: "precompute_ecmult_gen.c lines51 to 70 writes the table with unchecked fprintf calls, line72 calls fclose without inspecting its return value, and line73 returns 0 unconditionally. Buffered output can fail on the final flush inside fclose, for example on a full disk, while the generator still reports exit status 0 to the build. No ferror or fflush check stands between emission and return. This is build tooling hygiene only, and a later compile or reproducibility check would normally catch a truncated table."
targets:
  - "COD-ext-libsecp521r1-scalar-group-ecmult"
claimed_severity: "informational"
severity_argument: "Informational only. Exact build or internal contract gap, no violating production caller shown, no medium claimed."
assumptions:
  - "Pinned text read only, no contributor code run."
evidence: "Iggy verified verbatim pinned lines. Helpers blind checked assigned packets, disagreements rechecked against verbatim lines, no vote. Duplicate false."
evidence_receipts:
  - pin_index: 0
    method: "derivation"
    claim: "Final buffered flush failure is hidden because fclose is unchecked"
    result: "supports"
    limitations: "Text audit only, informational scope as stated."
finder_confidence: 0.9
prior_art: "Duplicate check duplicate false, nearest below 0.8 similarity. This differs as stated in claim."
task: "TASK-092324"
lease: "LSE-127305"
links:
  - type: "about"
    target: "COD-ext-libsecp521r1-scalar-group-ecmult"
  - type: "cites"
    target: "GRV-073736"
    note: "Prior nearest record. This answers the exact assigned question and differs as stated."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/precompute_ecmult_gen.c"
    blob: "a1c13793a1f83750c325f8109134efbcaf041838"
    lines: "51-73"
    symbol: "main"
follow_ups:
  - title: "092324 caller precondition check"
    question: "Which caller first relies on this exact contract?"
    why: "Boundary check on the exact pinned contract."
    targets: ['COD-ext-libsecp521r1-scalar-group-ecmult', 'IMP-ext-libsecp521r1']
    severity_guess: "informational"
    suggested_kind: "lead-research"
  - title: "092324 boundary exact range check"
    question: "What exact boundary value first breaks this contract?"
    why: "Boundary check on the exact pinned contract."
    targets: ['COD-ext-libsecp521r1-scalar-group-ecmult', 'IMP-ext-libsecp521r1']
    severity_guess: "informational"
    suggested_kind: "lead-research"
---

## What the text says

precompute_ecmult_gen.c lines51 to 70 writes the table with unchecked fprintf calls, line72 calls fclose without inspecting its return value, and line73 returns 0 unconditionally. Buffered output can fail on the final flush inside fclose, for example on a full disk, while the generator still reports exit status 0 to the build. No ferror or fflush check stands between emission and return. This is build tooling hygiene only, and a later compile or reproducibility check would normally catch a truncated table.

## The issue

The exact question is answered by the pinned lines cited. No broader defect and no violating caller is shown.

## Does it matter

Informational only. This records the exact internal contract and where it is or is not enforced.

## What would fix it

State or enforce the narrow contract in the claim.

This check is narrow, exact, and limited to the pinned text lines cited above, with no broader security claim made here at all.

## Words I introduce

None.
