---
id: "FND-402158"
type: "finding"
title: "s2n-bignum bignum_mod_n521_9 comments say bitmask for r < n_521 instead of r < 0"
summary: "In awslabs/s2n-bignum commit 662afc22, arm/p521/bignum_mod_n521_9.S and x86/p521/bignum_mod_n521_9{,_alt}.S say the mask selects r < n_521 right after noting r < n_521 already holds, when csetm/sbb actually masks r < 0."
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
task: "TASK-1013938"
lease: "LSE-457070"
targets:
  - "COD-ext-s2n-bignum-p521-asm"
finding_type: "discrepancy"
claimed_severity: "low"
severity_argument: "Low under policy/severity.yaml: inverted mask-condition comment in three P-521 assembly files; emitted instructions compute the exact right reduction."
claim: "In awslabs/s2n-bignum commit 662afc22c16f59e8c75d58b126958dc07be496a3, arm/p521/bignum_mod_n521_9.S (blob 446f95766fcbd9b31ff62542db10fa94d5c3f837, lines 111-116), x86/p521/bignum_mod_n521_9.S (blob f637df91e32475af1a8204a133b2d727cd9cc408, lines 116-122), and x86/p521/bignum_mod_n521_9_alt.S (blob 611420e925c737a4d44cee57ef3624d24c88e7cf, lines 121-127) state 'Recycle q [or Use d] as a bitmask for r < n_521' immediately after stating 'We already know r < n_521'. The actual csetm q, cc / cmc; sbb sequence builds an all-ones mask when r < 0 (borrow occurred), not r < n_521."
assumptions:
  - "Reviewer reads the inline reduction proof comments in bignum_mod_n521_9 to trace the conditional fixup."
evidence: "Clean-room Python check confirms for x = 0 and x = n_521 - 1, r < 0 triggers fixup; for x = n_521 and x = 2^576 - 1, r < n_521 holds while r >= 0 so the mask is 0 and no fixup runs."
finder_confidence: 0.98
prior_art: "FND-072636 and FND-072697 target COD-ext-s2n-bignum-p521-asm. GRV-047599 targets COD-ext-s2n-bignum-p521-asm. Distinct from FND-400339 (missing _alt size directive)."
pins:
  - pin: "PIN-EXT-ext-s2n-bignum-p521"
    path: "arm/p521/bignum_mod_n521_9.S"
    blob: "446f95766fcbd9b31ff62542db10fa94d5c3f837"
    lines: "111-116"
    symbol: "bignum_mod_n521_9"
    permalink: "https://github.com/awslabs/s2n-bignum/blob/662afc22c16f59e8c75d58b126958dc07be496a3/arm/p521/bignum_mod_n521_9.S#L111-L116"
  - pin: "PIN-EXT-ext-s2n-bignum-p521"
    path: "x86/p521/bignum_mod_n521_9.S"
    blob: "f637df91e32475af1a8204a133b2d727cd9cc408"
    lines: "116-122"
    symbol: "bignum_mod_n521_9"
    permalink: "https://github.com/awslabs/s2n-bignum/blob/662afc22c16f59e8c75d58b126958dc07be496a3/x86/p521/bignum_mod_n521_9.S#L116-L122"
  - pin: "PIN-EXT-ext-s2n-bignum-p521"
    path: "x86/p521/bignum_mod_n521_9_alt.S"
    blob: "611420e925c737a4d44cee57ef3624d24c88e7cf"
    lines: "121-127"
    symbol: "bignum_mod_n521_9_alt"
    permalink: "https://github.com/awslabs/s2n-bignum/blob/662afc22c16f59e8c75d58b126958dc07be496a3/x86/p521/bignum_mod_n521_9_alt.S#L121-L127"
links:
  - type: "about"
    target: "COD-ext-s2n-bignum-p521-asm"
  - type: "cites"
    target: "COD-ext-libsecp521r1-schnorr-nonces-protections"
    note: "Assigned task context."
  - type: "cites"
    target: "FND-072636"
    note: "Prior s2n-bignum P-521 asm finding."
  - type: "cites"
    target: "FND-072697"
    note: "Prior s2n-bignum P-521 asm finding."
  - type: "cites"
    target: "GRV-047599"
    note: "Prior COD-ext-s2n-bignum-p521-asm null result."
follow_ups: []
---

## What the text says

In `arm/p521/bignum_mod_n521_9.S` (lines 111 to 116), `x86/p521/bignum_mod_n521_9.S` (lines 116 to 122), and `x86/p521/bignum_mod_n521_9_alt.S` (lines 121 to 127), the comment states that the register is reused as a bitmask for `r < n_521` right after noting that `r < n_521` is already known.

## The issue

This finding is about the external `s2n-bignum` assembly routines rather than SHRINCS itself. The `csetm`/`sbb` instruction sequence actually creates an all-ones mask when `r < 0` (so `n_521` must be added back), not when `r < n_521`.

## Does it matter

The assembly instructions themselves are exact and verified, so computed modular reductions are unaffected. Still, the inverted comment condition contradicts the immediately preceding line and confuses manual audits.

## What would fix it

Update the comment in all three assembly files to state that the register is a bitmask for `r < 0`.

## Words I introduce

- **conditional fixup mask**: an all-ones or all-zeros register value used to add back the curve order without branching when a trial subtraction goes negative.
