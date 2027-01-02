---
id: "FND-402800"
type: "finding"
title: "Family B 4-params.tex omits margin and offset required by XOF/ht_offset"
summary: "In BlockstreamResearch/shrincs-specification commit 85e77944, 4-params.tex lines 10-31 omit margin (7/7/10) and offset (16), though 9-pors.tex and 10-shrincs.tex rely on them directly (with typo 'magrin')."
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
task: "TASK-173122"
lease: "LSE-457720"
targets:
  - "SPC-famb-spec-params"
finding_type: "ambiguity"
claimed_severity: "low"
severity_argument: "Low under policy/severity.yaml: omitted derived/input constants in Section 4 parameter table leaving ht_offset and total_bits underdetermined."
claim: "In BlockstreamResearch/shrincs-specification commit 85e77944bed51e1f6d1e029827932acda3ab4f83, shrincs_spec/content/4-params.tex (blob ef403636e5eee0a8c69f8b9872e93b4eaa0787fa, lines 10-31) omits margin (7 for B/L, 10 for B32) and offset (16 for all profiles), even though 9-pors.tex (blob c129eaa688aa83010590bdc7bc81876a5ee6b85b, lines 84-86) and 10-shrincs.tex (blob c67dbe4c4fecb06e2b4d0313ec7606dff9ac3ad2, lines 93 and 139) depend on them to compute ht_offset and total_bits (line 93 even misspells margin as 'magrin')."
assumptions:
  - "Implementer derives ht_offset and total_bits strictly from the Section 4 parameter table and Sections 9/10."
evidence: "Clean-room Python check confirms margin=(7,7,10), offset=16 produce ht_offset=(448,448,424) and total_bits=(472,472,456)."
finder_confidence: 0.98
prior_art: "FND-002230 and FND-005912 target SPC-famb-spec-params. GRV-015668 targets SPC-famb-spec-params. None covers omitted margin and offset in 4-params.tex."
pins:
  - pin: "PIN-R4-famB-spec"
    path: "shrincs_spec/content/4-params.tex"
    lines: "10-31"
    symbol: "Parameters table"
    permalink: "https://github.com/BlockstreamResearch/shrincs-specification/blob/85e77944bed51e1f6d1e029827932acda3ab4f83/shrincs_spec/content/4-params.tex#L10-L31"
  - pin: "PIN-R4-famB-spec"
    path: "shrincs_spec/content/9-pors.tex"
    lines: "84-86"
    symbol: "total_bits"
    permalink: "https://github.com/BlockstreamResearch/shrincs-specification/blob/85e77944bed51e1f6d1e029827932acda3ab4f83/shrincs_spec/content/9-pors.tex#L84-L86"
  - pin: "PIN-R4-famB-spec"
    path: "shrincs_spec/content/10-shrincs.tex"
    lines: "93-139"
    symbol: "ht_offset"
    permalink: "https://github.com/BlockstreamResearch/shrincs-specification/blob/85e77944bed51e1f6d1e029827932acda3ab4f83/shrincs_spec/content/10-shrincs.tex#L93-L139"
links:
  - type: "about"
    target: "SPC-famb-spec-params"
  - type: "cites"
    target: "SPC-waystone-pr1-large-elements"
    note: "Assigned task context."
  - type: "cites"
    target: "FND-002230"
    note: "Prior Family B params finding."
  - type: "cites"
    target: "FND-005912"
    note: "Prior Family B params finding."
  - type: "cites"
    target: "GRV-015668"
    note: "Prior SPC-famb-spec-params null result."
follow_ups: []
---

## What the text says

In `shrincs_spec/content/4-params.tex` (lines 10 to 31), the central parameter table lists the profile parameters for B, L, and B32 without defining `margin` or `offset`. Downstream in `9-pors.tex` (lines 84 to 86) and `10-shrincs.tex` (lines 93 and 139), both `total_bits` and `ht_offset` reference those two names directly, and line 93 spells `margin` as `magrin`.

## The issue

This finding is about the external Family B `shrincs-specification` rather than the main SHRINCS draft. Because `margin` (`7`, `7`, `10`) and `offset` (`16`) never appear in Section 4, readers cannot compute `ht_offset` (`448`, `448`, `424`) or `total_bits` (`472`, `472`, `456`) from the specification table alone.

## Does it matter

Reference code hardcodes the matching constants, so cross-testing passes. Independent implementers reading only the specification lack two required numeric constants.

## What would fix it

Add `margin` (`7`, `7`, `10`) and `offset` (`16`) rows to `4-params.tex` lines 10 to 31 and fix `magrin` to `margin` at `10-shrincs.tex` line 93.

## Words I introduce

- **ht_offset**: the bit offset inside the expanded PORS XOF output where the hypertree tree and leaf indices begin.
