---
id: "FND-120881"
type: "finding"
title: "Order 61 GX limbs are bit identical"
summary: "9 by 58 and 21 by 25 packings reconstruct equal"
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
claim: "Yes, bit identical. Reconstructing line 52 as nine 58 bit limbs and line 54 as twenty one 25 bit limbs of p521_exhaustive_groups.h gives the same integer, bit length 516, top limbs 0xa59d50d14d8a5 and 0xa59d, every limb inside its width bound. Exact equivalence between 58 bit and 25 bit representations for order 61 GX. Informational only, a verified equality record."
targets:
  - "IMP-ext-libsecp521r1"
claimed_severity: "informational"
severity_argument: "Informational only. Exact pinned contract, no medium claimed and no violating caller shown."
assumptions:
  - "Pinned text read only, no contributor code downloaded or run."
evidence: "Iggy verified verbatim pinned lines and recomputed arithmetic where applicable. Helpers blind checked assigned packet, cannot assess and blocked replies rechecked against verbatim lines, no vote. Duplicate check returned duplicate false. This answers the exact assigned question."
evidence_receipts:
  - pin_index: 0
    method: "source"
    claim: "9 by 58 and 21 by 25 packings reconstruct equal"
    result: "supports"
    limitations: "Text audit only, informational scope as stated."
finder_confidence: 0.9
prior_art: "FND-106146 is prior swarm work on this target. This record answers the exact assigned question TASK-094441 and differs in the specific contract stated in the claim."
task: "TASK-094441"
lease: "LSE-132871"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "cites"
    target: "FND-106146"
    note: "Prior swarm record on this target. This answers the exact assigned question and differs as stated in prior art."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/curves/p521_exhaustive_groups.h"
    blob: "82c891fe0b1266e7ca4f6e94e6197c7c9c3818aa"
    lines: "51-55"
    symbol: "P521_EXHAUSTIVE_GX_LIMBS"
follow_ups:
  - title: "094441 exact contract caller check"
    question: "Which caller relies on this exact pinned contract?"
    why: "Boundary check on the exact pinned contract."
    targets: ['IMP-ext-libsecp521r1']
    severity_guess: "informational"
    suggested_kind: "lead-research"
  - title: "094441 exact contract boundary check"
    question: "What boundary value first changes this exact contract?"
    why: "Boundary check on the exact pinned contract."
    targets: ['IMP-ext-libsecp521r1']
    severity_guess: "informational"
    suggested_kind: "lead-research"
---

## What the text says

Yes, bit identical. Reconstructing line 52 as nine 58 bit limbs and line 54 as twenty one 25 bit limbs of p521_exhaustive_groups.h gives the same integer, bit length 516, top limbs 0xa59d50d14d8a5 and 0xa59d, every limb inside its width bound. Exact equivalence between 58 bit and 25 bit representations for order 61 GX. Informational only, a verified equality record.

## The issue

The exact question is answered by the pinned lines cited. No broader defect and no violating caller is shown.

## Does it matter

Informational only. This records the exact internal contract and where it is or is not enforced.

## What would fix it

State or enforce the narrow contract in the claim.

This check is narrow, exact, and limited to the pinned text lines cited above, with no broader security claim made here at all.

## Words I introduce

None.
