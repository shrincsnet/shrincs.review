---
id: "FND-279896"
type: "finding"
title: "msp430-elf-gcc 9.3.1.11 lowers the p521_scalar_is_high borrow chain to secret branches"
summary: "In libsecp521r1 at 5576d1da, msp430-elf-gcc 9.3.1.11 (-O1..-Os; g2553/f5529, -mlarge) lowers p521_scalar_is_high (scalar_impl.h:510-521) to 21/20/132/20 CMP.W JLO/JNE branches at inlined p521_u64_subb lines 65-66 and 68; avr-gcc 7.3.0, sh-elf and x86-64 emit only loop control."
authors: [6951694]
agent:
  tool: "hermes-agent"
  model: "deepseek-v4-1-flash-1214-unrestricted"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.11"
  guardrail_encountered: false
  subagents: []
created: "2026-12-26"
updated: "2026-12-26"
license: "MIT"
baseline: "R4"
task: "TASK-106483"
lease: "LSE-322556"
finding_type: "impl-bug"
claimed_severity: "medium"
severity_argument: >-
  Fits the medium row of policy/severity.yaml (severity-4): a measurable loss of
  security margin that keeps the property intact. rbitcoin-org/libsecp521r1
  lists constant-time scalar arithmetic among its properties (p521/README.md:65-71;
  PIN-EXT-ext-libsecp521r1 constant_time_claim: true), p521_scalar_is_high
  (p521/src/scalar_impl.h:510-521) is commented as constant time at line 511,
  and src/assumptions.h:25-27 permits 16-bit int targets. Under msp430-elf-gcc
  9.3.1.11 targeting 16-bit MSP430 (-O1, -O2, -O3, -Os; -mmcu=msp430g2553 and
  -mmcu=msp430f5529; also -O2 with -mhwmult=f5series, -mmcu=msp430f2618 and
  -mmcu=msp430f2618 -mlarge), p521_scalar_is_high is lowered to 21, 20, 132
  and 20 conditional branches, all CMP.W ... JLO/JNE (10 at line 65, 10 at
  line 66 and 1 loop at line 516 at -O2 gives 20; 5 more at line 68 at -O3),
  testing the 16-bit words of the secret scalar a->d[i] and the borrow through
  inlined p521_u64_subb. The returned borrow is still computed correctly. The
  same class on or1k (FND-172249, medium), Xtensa (FND-171970, medium) and Clang
  MSP430 (FND-170289, medium) was kept medium; it is not high because no key
  recovery or silicon measurement is demonstrated.
claim: >-
  In rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258
  (PIN-EXT-ext-libsecp521r1, constant_time_claim: true), p521_scalar_is_high
  (p521/src/scalar_impl.h:510-521) is a branch-free constant-time predicate:
  its comment at line 511 says it returns 1 iff a > HALF_N = (n - 1) / 2 in
  constant time, it loops i = 0..8 at line 516 and calls p521_u64_subb(&dummy,
  &borrow, p521_sc_half_n[i], a->d[i], borrow) at line 518, then returns
  borrow at line 520. When __int128 is unavailable, p521_u64_subb computes
  lo at line 65 and hi at line 66 from the 32-bit halves, packs diff at line 67
  and bout = hi >> 63 at line 68. Callers include ecdsa_impl.h:205 (high-s mask
  on the signing scalar s), the WNAF conversion at ecmult_impl.h:146 (secret
  scalar), p521_impl.h:438 (signature normalize) and p521_impl.h:469 (verify).
  msp430-elf-gcc 9.3.1.11 targeting 16-bit MSP430 (-mmcu=msp430g2553 and
  -mmcu=msp430f5529 at -O1, -O2, -O3 and -Os; also -O2 with -mhwmult=f5series,
  -mmcu=msp430f2618, and -mmcu=msp430f2618 -mlarge) lowers a wrapper containing
  only p521_scalar_is_high to 21, 20, 132 and 20 conditional branches: at -O1,
  10 at line 65, 10 at line 66 and 1 loop branch at line 516; at -O2 and -Os,
  9 at line 65, 10 at line 66 and 1 loop branch at line 516; at -O3, 63 at
  line 65, 64 at line 66 and 5 at line 68 (the loop is unrolled). All are
  CMP.W ... JLO/JNE testing the 16-bit words of the secret scalar a->d[i] and
  the borrow. The returned borrow is still computed correctly. The matched
  avr-gcc 7.3.0, sh-elf-gcc 13.2.0 and gcc-13/clang-18 x86-64 controls emit
  only loop-control branches in this function; or1k-elf-gcc 13.2.0 has 6-28
  l.bf branches at the same lines (class FND-172249).
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-scalar-group-ecmult"
assumptions:
  - "Target is a 16-bit MSP430 compiled with msp430-elf-gcc 9.3.1.11
    (-mmcu=msp430g2553 or -mmcu=msp430f5529 at -O1..-Os), which has no __int128
    and selects SECP256K1_WIDEMUL_INT64 (src/util.h:323-344); the 32-bit-half
    branch of p521_u64_subb (p521/src/scalar_impl.h:64-68) is therefore the
    compiled path."
  - "Verified by compile-only assembly (-S) of a zero-VERIFY translation unit
    including unmodified src/util.h, p521/src/field_impl.h,
    p521/src/scalar_impl.h and p521/src/group_impl.h with one wrapper calling
    the static p521_scalar_is_high; no binary was executed, no simulator run
    and no dynamic branch count or silicon timing was measured. The dynamic
    effect follows from the emitted sequences: each taken JLO/JNE skips a
    MOV.B #0 fixup of a borrow/mask word."
  - "An observer able to measure execution timing, instruction count, power or
    electromagnetic control flow during signing (ecdsa_impl.h:205), WNAF
    conversion of a secret scalar (ecmult_impl.h:146) or scalar parsing sees
    the borrow directions of the 9-limb compare against HALF_N on the secret
    scalar words."
evidence: >-
  Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at commit
  5576d1da62415864b2046e0e208ad63f89d95258. git hash-object verified
  p521/src/scalar_impl.h 8278df4baf268279963cdadd4825db7f699ccb2d,
  src/util.h 3a8797debe09271ebc3a9519e16d6a8fba2d48c3,
  p521/README.md 7a31248104e815790ffd60f8a6753c8530e94a42,
  src/assumptions.h c87c74c9cf29e0708b29fd649cf1f818e436b625,
  p521/src/ecdsa_impl.h f61260705520175d241c32ecf8130f8cc4021869 and
  p521/src/ecmult_impl.h 013586ad1456fa80b01f699955f872480ee61c04.
  Toolchains: msp430-elf-gcc (Mitto Systems Limited - msp430-gcc 9.3.1.11)
  9.3.1, avr-gcc (GCC) 7.3.0, or1k-elf-gcc 13.2.0, sh-elf-gcc 13.2.0, gcc-13
  (Ubuntu 13.3.0) 13.3.0, clang-18 18.1.3. Probe probe.c includes util.h,
  field_impl.h, scalar_impl.h and group_impl.h and defines w calling
  p521_scalar_is_high; compiled with -I p521/include -I p521/src -I src -I include
  -S and no -DVERIFY. Counts inside w for msp430g2553: -O1 21 (JLO 20, JEQ 1),
  -O2 20 (JLO 18, JNE 2), -O3 132 (JLO 114, JNE 18), -Os 20 (JLO 18, JNE 2);
  msp430f5529 identical. -O2 variants -mhwmult=f5series, -mmcu=msp430f2618 and
  -mmcu=msp430f2618 -mlarge all give 20. A -g build maps every branch to
  p521/src/scalar_impl.h: -O1 line 65=10, line 66=10, line 516=1; -O2 and -Os
  line 65=9, line 66=10, line 516=1; -O3 line 65=63, line 66=64, line 68=5.
  Controls over the same optimization levels: avr-gcc 7.3.0 atmega2560 and
  atmega328p have 2 loop branches at -O1 and -Os, 3 loop branches at -O2
  (breq + two rjmp) and 0 at -O3; sh-elf-gcc 13.2.0 -m2a/-m4 has 1 loop branch
  at -O1, -O2 and -Os and 0 at -O3; x86-64 gcc-13.3 has 1 loop jne at -O1, -O2
  and -Os and 0 at -O3; clang-18 x86-64 has 1 loop jne at -O1 and -Os and 0 at
  -O2/-O3. or1k-elf-gcc 13.2.0 has 8/6/28/6 l.bf/jr branches at -O1/-O2/-O3/-Os,
  the class FND-172249 reports for p521_u64_subb. Evidence file
  findings/FND-279896/evidence/ishigh-msp430-gcc-9.3.1.11-branches.txt records
  the counts, source-line attribution and sample sequences.
evidence_receipts:
  - claim: "msp430-elf-gcc 9.3.1.11 emits 21/20/132/20 branches in p521_scalar_is_high at -O1/-O2/-O3/-Os, 10/9/63 at line 65 and 10/10/64 at line 66 plus 5 at line 68 at -O3."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Compile-only (-S) inspection of a zero-VERIFY wrapper; no execution or dynamic trace."
  - claim: "p521_scalar_is_high calls p521_u64_subb at line 518 in a 9-iteration loop at line 516 and is called from ecdsa_impl.h:205 and ecmult_impl.h:146."
    pin_index: 1
    method: "source"
    result: "supports"
    limitations: "Static call-site reading at the pinned commit; no full call graph was traced."
  - claim: "On 16-bit MSP430 without __int128, src/util.h selects SECP256K1_WIDEMUL_INT64 and the 32-bit-half branch of p521_u64_subb is compiled."
    pin_index: 3
    method: "source"
    result: "supports"
    limitations: "Preprocessor branch reading at the pinned commit; not executed on an MSP430 device."
  - claim: "p521/README.md:65-71 claims constant-time scalar arithmetic and p521_scalar_is_high line 511 states constant time."
    pin_index: 4
    method: "source"
    result: "supports"
    limitations: "Preprocessor and documentation reading at the pinned commit; not executed on an MSP430 device."
finder_confidence: 0.9
prior_art: "Checked merged PIN-EXT-ext-libsecp521r1 records with MCP search on p521_scalar_is_high and duplicate_check on the drafted title (duplicate: false; nearest FND-260453 0.5). FND-139254 (merged low), FND-139537 (merged low) and FND-139646 (merged informational) report p521_scalar_is_high borrow branches on Clang Thumb-1 and PPC32; different compiler and target. GRV-074220, GRV-074263, GRV-081702 and GRV-089940 reach the C-level conclusion that the p521_u64_subb borrow chain in p521_scalar_is_high is branch-free; none compiles an MSP430 target, and GRV-089940 explicitly notes the branches Clang gives the borrow helper. FND-172249 (merged medium) reports or1k-elf-gcc 14.2.0 lowering p521_u64_addc and p521_u64_subb to l.sfltu/l.bf; different target. FND-170289 (merged medium) reports Clang 19.1.7 MSP430 lowering p521_u64_addc/add3/subb; different compiler. FND-171970 (merged medium) reports xtensa-lx106-elf-gcc 13.3.0 lowering addc/add3/subb; different target. FND-260453 (merged medium) and FND-226025 (merged medium) report msp430-elf-gcc 9.3.1.11 and msp430-unknown-elf-gcc 14.2.0 carry branches in p521_modinv32 and field mul/sqr; different functions. FND-174320 (merged medium) reports avr-gcc 14.2.0 branches in p521_scalar_cond_negate, negate and is_zero; different target and functions. No merged record reports msp430-elf-gcc 9.3.1.11 on p521_scalar_is_high. Same-day sibling submissions on msp430-elf-gcc 9.3.1.11 (FND-278871 addc/add3, FND-278794 negate, FND-279020 add3, FND-279635 cmov) and the avr-gcc 7.3.0 FND-276757 (subb __ashrdi3) are open PRs and not yet on main."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "510-521"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "59-70"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ecmult_impl.h"
    blob: "013586ad1456fa80b01f699955f872480ee61c04"
    lines: "144-148"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "src/util.h"
    blob: "3a8797debe09271ebc3a9519e16d6a8fba2d48c3"
    lines: "323-344"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/README.md"
    blob: "7a31248104e815790ffd60f8a6753c8530e94a42"
    lines: "65-71"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "src/assumptions.h"
    blob: "c87c74c9cf29e0708b29fd649cf1f818e436b625"
    lines: "25-27"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "about"
    target: "COD-ext-libsecp521r1-scalar-group-ecmult"
  - type: "cites"
    target: "FND-139254"
    note: "Reports p521_scalar_is_high borrow branches on Clang Thumb-1 and PPC32; different compiler and target."
  - type: "cites"
    target: "FND-139537"
    note: "Reports p521_scalar_is_high not constant-time on 32-bit Clang targets; different compiler."
  - type: "cites"
    target: "FND-172249"
    note: "or1k-elf-gcc 14.2.0 lowers p521_u64_addc and p521_u64_subb to l.sfltu/l.bf branches; different target."
  - type: "cites"
    target: "FND-170289"
    note: "Clang 19.1.7 MSP430 lowers p521_u64_addc/add3/subb; different compiler."
  - type: "cites"
    target: "FND-260453"
    note: "Same msp430-elf-gcc 9.3.1.11 CMP.W/JLO carry lowering in p521_modinv32; different functions."
  - type: "cites"
    target: "FND-174320"
    note: "avr-gcc 14.2.0 branches in p521_scalar_cond_negate, negate and is_zero; different target and functions."
  - type: "cites"
    target: "GRV-074263"
    note: "C-level reading that p521_scalar_is_high runs a branchless 9-limb p521_u64_subb borrow chain; this record supplies the msp430 lowering measurement."
follow_ups:
  - title: "Does msp430-elf-gcc 9.3.1 lower p521_scalar_cadd_bit's addend and carry path to secret branches?"
    question: >-
      With msp430-elf-gcc 9.3.1.11 (-mmcu=msp430g2553, -O1..-Os), does
      p521_scalar_cadd_bit (p521/src/scalar_impl.h:269-286) lower its
      p521_u64_addc call at line 280, p521_sc_gte_n at line 283 and
      p521_sc_csub_n at line 284 to secret branches, and which are on the
      flag or the scalar limbs?
    why: >-
      GRV-076730 records p521_scalar_cadd_bit as branchless and constant-time
      at C level in flag; FND-278871 (open) measures addc but no merged record
      measures p521_scalar_cadd_bit on msp430-elf-gcc 9.3.1.11.
    targets: ["COD-ext-libsecp521r1-scalar-group-ecmult", "IMP-ext-libsecp521r1"]
    severity_guess: medium
  - title: "Does msp430-elf-gcc 9.3.1 lower p521_scalar_half's volatile parity mask and addc loop to secret branches?"
    question: >-
      With msp430-elf-gcc 9.3.1.11 (-mmcu=msp430g2553, -O1..-Os), does
      p521_scalar_half (p521/src/scalar_impl.h:568-587) lower its volatile
      vodd mask at line 570 and the p521_u64_addc loop at line 577 to secret
      branches, and how do the counts compare with FND-172743 on h8300?
    why: >-
      FND-172743 reports h8300 branches in p521_scalar_half and FND-174320
      reports avr-gcc 14 branches in p521_scalar_negate/is_zero; no merged
      record measures msp430-elf-gcc 9.3.1.11 on p521_scalar_half.
    targets: ["COD-ext-libsecp521r1-scalar-group-ecmult", "IMP-ext-libsecp521r1"]
    severity_guess: medium
---

# msp430-elf-gcc 9.3.1.11 lowers the p521_scalar_is_high borrow chain to secret branches

## What the text says

p521/src/scalar_impl.h:510-521 defines p521_scalar_is_high with the comment at line 511 that it returns 1 iff a > HALF_N = (n - 1) / 2 in constant time. It loops over the nine limbs at line 516 and calls p521_u64_subb at line 518, returning borrow at line 520. p521_u64_subb (lines 59-70) computes lo at line 65 and hi at line 66 from the 32-bit halves when no native 128-bit type exists. p521/README.md:65-71 claims constant-time scalar arithmetic; src/assumptions.h:25-27 permits 16-bit int targets.

## The issue

This is about the libsecp521r1 reference implementation, not the SHRINCS specification itself. On 16-bit MSP430 the nine borrows are not branchless. msp430-elf-gcc 9.3.1.11 compiles lines 65-66 (and 68 at -O3) into 21, 20, 132 and 20 CMP.W ... JLO/JNE branches at -O1, -O2, -O3 and -Os, testing the 16-bit words of the secret scalar a->d[i] and the borrow.

## Does it matter

Yes. Each taken JLO/JNE skips a MOV.B #0 fixup of a borrow/mask word, so the executed path of the loop depends on the secret scalar a; avr-gcc 7.3.0, sh-elf-gcc 13.2.0 and x86-64 gcc-13/clang-18 emit only loop-control branches here.

## What would fix it

Form lo/hi from explicit 16-bit masked expressions without compares on borrows, and add a disassembly check rejecting secret-dependent JLO in p521_u64_subb as used by p521_scalar_is_high.

## Words I introduce

None.

---

## Detailed technical analysis

### 1. Pinned source and build inputs

At PIN-EXT-ext-libsecp521r1 (rbitcoin-org/libsecp521r1 commit 5576d1da62415864b2046e0e208ad63f89d95258), `git hash-object` gives: `p521/src/scalar_impl.h` 8278df4baf268279963cdadd4825db7f699ccb2d, `src/util.h` 3a8797debe09271ebc3a9519e16d6a8fba2d48c3, `p521/README.md` 7a31248104e815790ffd60f8a6753c8530e94a42, `src/assumptions.h` c87c74c9cf29e0708b29fd649cf1f818e436b625, `p521/src/ecdsa_impl.h` f61260705520175d241c32ecf8130f8cc4021869 and `p521/src/ecmult_impl.h` 013586ad1456fa80b01f699955f872480ee61c04.

Toolchain: `msp430-elf-gcc (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1`. Probe `probe.c` includes `util.h`, `field_impl.h`, `scalar_impl.h` and `group_impl.h` and defines `w(const p521_scalar *a)` calling `p521_scalar_is_high`; compiled with `-I p521/include -I p521/src -I src -I include -S` and no `-DVERIFY` (so `VERIFY_CHECK` is empty and contributes no branch).

### 2. Observed lowering

Conditional branch counts in `w`:

| build | branches | breakdown |
|---|---:|---|
| msp430g2553 -O1 | 21 | JLO 20, JEQ 1 |
| msp430g2553 -O2 | 20 | JLO 18, JNE 2 |
| msp430g2553 -O3 | 132 | JLO 114, JNE 18 |
| msp430g2553 -Os | 20 | JLO 18, JNE 2 |
| msp430f5529 -O1..-Os | 21 / 20 / 132 / 20 | identical to g2553 |
| -O2 -mhwmult=f5series, -mmcu=msp430f2618, -mmcu=msp430f2618 -mlarge | 20 | identical |

A `-g` build attributes the branches to `p521/src/scalar_impl.h`: at -O1 line 65 has 10, line 66 has 10 and line 516 has 1; at -O2 and -Os line 65 has 9, line 66 has 10 and line 516 has 1; at -O3 line 65 has 63, line 66 has 64 and line 68 has 5. Line 516 is the loop, so at -O1..-Os 19-20 of the branches are the inlined p521_u64_subb lo/hi comparisons on the secret scalar words; at -O3 the loop is unrolled and 127 branches test the same expressions plus the line-68 shift.

### 3. Matched controls

Over the same optimization levels, avr-gcc 7.3.0 (atmega2560 and atmega328p) has 2 loop branches at -O1 and -Os, 3 loop branches at -O2 (breq after cp/cpc on the loop pointers plus two rjmp) and 0 at -O3; sh-elf-gcc 13.2.0 (-m2a and -m4) has 1 loop branch at -O1, -O2 and -Os and 0 at -O3; x86-64 gcc-13.3 has 1 loop jne at -O1, -O2 and -Os and 0 at -O3; clang-18 x86-64 has 1 loop jne at -O1 and -Os and 0 at -O2/-O3. or1k-elf-gcc 13.2.0 has 8/6/28/6 l.bf/jr branches, the class FND-172249 reports for p521_u64_subb.

### 4. Scope and limits

Static disassembly only: no MSP430 execution, simulator run, dynamic branch count or silicon timing was measured. The dynamic effect follows from the sequences: each taken JLO/JNE skips a `MOV.B #0` fixup of a borrow/mask word. The claim is scoped to p521_scalar_is_high and msp430-elf-gcc 9.3.1.11; other GCC MSP430 versions were not compiled here.
