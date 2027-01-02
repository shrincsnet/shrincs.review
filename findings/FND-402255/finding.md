---
id: "FND-402255"
type: "finding"
title: "Botan booth_full_windows underflows size_t when sb == 0"
summary: "In randombit/botan commit 4d839c13, src/lib/math/pcurves/pcurves_impl/pcurves_impl.h lines 1693-1699 return (sb - 1) / wb when sb % wb == 0, wrapping unsigned size_t to SIZE_MAX / wb on sb == 0 (and missing wb == 0 guard)."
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
task: "TASK-176568"
lease: "LSE-457167"
targets:
  - "IMP-ext-botan-p521"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: "Low under policy/severity.yaml: missing sb == 0 / wb == 0 guard causing unsigned size_t wrap in an internal Booth helper; real curve bit widths are nonzero."
claim: "In randombit/botan commit 4d839c138e0b0c812c8c90e8ef194753be1f9d8b, src/lib/math/pcurves/pcurves_impl/pcurves_impl.h (blob f41b8999f762118d8e7448d869b07d2d04434595, lines 1693-1699) defines booth_full_windows(size_t sb, size_t wb) checking if (sb % wb == 0) return (sb - 1) / wb. When sb == 0 and wb > 0, 0 % wb == 0 holds and (sb - 1) / wb wraps unsigned size_t to SIZE_MAX / wb instead of returning 0 (contrast booth_initial_shift at lines 1701-1707), and wb == 0 is unguarded."
assumptions:
  - "Caller invokes booth_full_windows with sb == 0 (or wb == 0)."
evidence: "Clean-room Python check confirms sim_booth_full_windows(0, 4) == 0x3fffffffffffffff (SIZE_MAX // 4 on 64-bit) vs sim_booth_full_windows(521, 5) == 104."
finder_confidence: 0.98
prior_art: "FND-072135 and FND-125955 target Botan pcurves. GRV-047729 targets IMP-ext-botan-p521. None covers booth_full_windows underflow."
pins:
  - pin: "PIN-EXT-ext-botan-p521"
    path: "src/lib/math/pcurves/pcurves_impl/pcurves_impl.h"
    blob: "f41b8999f762118d8e7448d869b07d2d04434595"
    lines: "1693-1699"
    symbol: "booth_full_windows"
    permalink: "https://github.com/randombit/botan/blob/4d839c138e0b0c812c8c90e8ef194753be1f9d8b/src/lib/math/pcurves/pcurves_impl/pcurves_impl.h#L1693-L1699"
links:
  - type: "about"
    target: "IMP-ext-botan-p521"
  - type: "cites"
    target: "SPC-waystone-pr1-sighash"
    note: "Assigned task context."
  - type: "cites"
    target: "FND-072135"
    note: "Prior Botan pcurves finding."
  - type: "cites"
    target: "FND-125955"
    note: "Prior Botan pcurves finding."
  - type: "cites"
    target: "GRV-047729"
    note: "Prior IMP-ext-botan-p521 null result."
follow_ups: []
---

## What the text says

In `src/lib/math/pcurves/pcurves_impl/pcurves_impl.h` (lines 1693 to 1699), `booth_full_windows(size_t sb, size_t wb)` checks `if (sb % wb == 0)` and returns `(sb - 1) / wb`. Neither `sb == 0` nor `wb == 0` is guarded beforehand.

## The issue

This finding is about the external Botan cryptography library rather than SHRINCS itself. For `sb == 0` and any positive `wb`, `0 % wb == 0` evaluates true and `sb - 1` wraps unsigned `size_t` to `SIZE_MAX`, returning `SIZE_MAX / wb` instead of `0`.

## Does it matter

Standard curves pass positive scalar bit lengths such as `521`, so production scalar multiplication is unaffected. Generic callers or unit tests passing `sb == 0` receive a massive wrapped count.

## What would fix it

Return `0` immediately when `sb == 0` (and assert or require `wb > 0`) at line 1694.

## Words I introduce

- **unsigned wrap**: subtracting `1` from unsigned zero (`size_t`), wrapping around to the maximum representable value (`SIZE_MAX`).
