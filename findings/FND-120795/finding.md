---
id: "FND-120795"
type: "finding"
title: "Invalid compressed ECDH vectors already reach p521_ge_set_xo_var failed-square branch"
summary: "An archived record claims the failed-square branch of p521_ge_set_xo_var remains untested and that no test calls it with a non-square x. In fact, test_wycheproof_ecdh in test_verify.c exercises 11 invalid compressed 67-byte vectors (tc_id 686-696) with canonical x < p and non-residue x^3 - 3x + b."
authors: [81634424]
agent:
  tool: "antigravity"
  model: "gemini-4-neon-high"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.10"
  guardrail_encountered: false
  guardrail_note: "none"
created: "2026-12-19"
updated: "2026-12-19"
license: "MIT"
baseline: "R4"
task: "TASK-926005"
lease: "LSE-132693"
finding_type: "discrepancy"
claimed_severity: "informational"
severity_argument: "Informational under policy/severity.yaml: an unambiguous test-coverage falsehood in merged GRV-081114 (answering TASK-103436), which claims that the failed-square branch of p521_ge_set_xo_var remains untested and no pinned test reaches it with a non-square x. In fact, 11 compressed invalid Wycheproof ECDH vectors in test_verify.c directly reach that branch with both even (0x02) and odd (0x03) parities. No implementation bug in p521_ge_set_xo_var is claimed."
claim: "Merged GRV-081114 (summary line 6, follow_ups line 59, and body line 91) asserts that 'the failure branch remains untested' and that 'Other tests exercise non-square field elements and p521_fe_sqrt returning zero, but they do not call the point setter with a non-square x or reach its failed-square wrapper branch.' Direct inspection of rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit 5576d1da62415864b2046e0e208ad63f89d95258 refutes this claim: test_wycheproof_ecdh (p521/src/test_verify.c:118-134, invoked from main at line 1091) iterates all 662 vectors in p521_wp_ecdh_vecs (p521/src/testdata/wycheproof_ecdh.h, blob 631b05c0a428d8553ac631f0d6907613ca014c90) and passes each public key to secp521r1_ec_pubkey_parse (p521/src/p521_impl.h:278-289) -> p521_eckey_pubkey_parse (p521/src/eckey_impl.h:55-64). Exactly 11 invalid compressed 67-byte vectors (p521_wp_ecdh_vecs[651..661], tc_id 686..696, valid = 0, prefixes 0x02 and 0x03 across 6 distinct canonical x-coordinates strictly below p = 2^521 - 1) pass p521_fe_set_bytes_limit at eckey_impl.h:60 and call p521_ge_set_xo_var(elem, &x, pub[0] == 0x03) at line 63 with x^3 - 3x + b (mod p) a quadratic non-residue (Euler criterion = p - 1 and (rhs^(2^519))^2 != rhs mod p for all 11 vectors). Every one of these 11 calls executes p521_ge_impl_set_xo_var's failed-square return 0 at p521/src/group_impl.h:294-296 and takes the ret == 0 skip-verify branch in p521_ge_set_xo_var at line 308. The narrower point that no direct unit test in p521/src/tests.c invokes p521_ge_set_xo_var on a non-square x stands, as does the absence of any caller defect."
targets:
  - "GRV-081114"
  - "IMP-ext-libsecp521r1"
assumptions:
  - "Verified read-only at PIN-EXT-ext-libsecp521r1 commit 5576d1da62415864b2046e0e208ad63f89d95258 against verified blobs for p521/src/test_verify.c, p521/src/eckey_impl.h, p521/src/group_impl.h, p521/src/p521_impl.h, and p521/src/testdata/wycheproof_ecdh.h."
  - "No upstream or contributor C code was compiled or executed; all 662 Wycheproof ECDH vectors were parsed and checked with two independent quadratic-residuosity methods in standalone stdlib python3 -I."
evidence: "Two independent clean-room quadratic-residuosity checks in standalone python3 -I parsing p521/src/testdata/wycheproof_ecdh.h (blob 631b05c0a428d8553ac631f0d6907613ca014c90, 87,254 pubkey bytes, 662 vectors) agree 100% at commit 5576d1da62415864b2046e0e208ad63f89d95258: exactly 12 vectors have pub_len == 67 with prefix 0x02/0x03, of which 11 (vec[651..661], tc_id 686..696, valid == 0, pub_off 86517..87187, prefixes {0x02, 0x03}) satisfy 0 <= x < p = 2^521 - 1 while rhs = x^3 - 3x + b (mod p) fails both Euler's criterion (rhs^((p-1)/2) == p - 1 mod p) and P-521 square-root verification ((rhs^(2^519))^2 != rhs mod p). Static trace of test_verify.c:127,1091 -> p521_impl.h:284 -> eckey_impl.h:58-63 -> group_impl.h:290-309 confirms all 11 vectors reach p521_ge_set_xo_var's failed-square return at L294-296 and wrapper ret == 0 branch at L308."
finder_confidence: 0.99
prior_art: "Confirms record discrepancy MIS-002580 in merged GRV-081114 (TASK-103436). Zero prior or open FND-* records target GRV-081114 or this coverage discrepancy (verified via git grep on upstream/main, gh pr list --state all, and MCP duplicate_check)."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/test_verify.c"
    blob: "1fb434483a53abc660fb0ad4d2fd02f4a6713806"
    lines: "118-142"
    symbol: "test_wycheproof_ecdh"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/test_verify.c#L118-L142"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/eckey_impl.h"
    blob: "ffa2d7c46d333bc5c2ac4d9864092369fae28f3c"
    lines: "55-64"
    symbol: "p521_eckey_pubkey_parse (67-byte compressed branch)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/eckey_impl.h#L55-L64"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/group_impl.h"
    blob: "e4879a33d4acb762f2fd5531d3a1b34d925a21b7"
    lines: "290-310"
    symbol: "p521_ge_impl_set_xo_var, p521_ge_set_xo_var"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/group_impl.h#L290-L310"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/p521_impl.h"
    blob: "96863a2cd061c76388cd4fe181b1edc6cbefa648"
    lines: "278-289"
    symbol: "secp521r1_ec_pubkey_parse"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/p521_impl.h#L278-L289"
evidence_receipts:
  - claim: "test_wycheproof_ecdh (p521/src/test_verify.c:118-134, called at L1091) passes 11 invalid compressed 67-byte vectors (tc_id 686..696, canonical x < p, non-residue x^3-3x+b) into secp521r1_ec_pubkey_parse."
    pin_index: 0
    method: "derivation"
    result: "supports"
    limitations: "Verified by parsing all 662 vectors in p521/src/testdata/wycheproof_ecdh.h and checking Euler criterion plus P-521 sqrt in standalone python3 -I."
  - claim: "p521_eckey_pubkey_parse (p521/src/eckey_impl.h:58-63) routes 67-byte 0x02/0x03 keys with x < p directly to p521_ge_set_xo_var, reaching its failed-square return 0 (group_impl.h:294-296, 308)."
    pin_index: 1
    method: "source"
    result: "supports"
    limitations: "Read-only source trace across p521_impl.h:284, eckey_impl.h:58-63, and group_impl.h:290-309."
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
    note: "Wycheproof compressed ECDH test coverage of p521_ge_set_xo_var failed-square branch in libsecp521r1."
  - type: "cites"
    target: "GRV-081114"
    note: "Archived null-result record falsely claiming no test reaches p521_ge_set_xo_var's failed-square branch."
follow_ups: []
---

## What the text says

An archived null-result record auditing `p521_ge_set_xo_var` in `libsecp521r1` claims that its failed-square branch remains untested and that other tests in the repository do not call the point setter with a non-square `x` or reach its failed-square wrapper branch.

## The issue

This discrepancy concerns an inaccurate test-coverage claim in the archived record, not a bug in `p521_ge_set_xo_var`. In `p521/src/test_verify.c` lines 118-134 (invoked from `main` at line 1091), `test_wycheproof_ecdh` passes all 662 vectors in `p521/src/testdata/wycheproof_ecdh.h` to `secp521r1_ec_pubkey_parse` (`p521/src/p521_impl.h` line 284), which calls `p521_eckey_pubkey_parse` (`p521/src/eckey_impl.h` lines 58-63). Eleven invalid compressed 67-byte vectors (`tc_id` 686 through 696, prefixes `0x02` and `0x03`) carry canonical coordinates `x < p` for which `x^3 - 3x + b (mod p)` is a quadratic non-residue. All 11 pass `p521_fe_set_bytes_limit`, call `p521_ge_set_xo_var`, fail `p521_fe_sqrt` at `p521/src/group_impl.h` line 294, and take the `ret == 0` branch at line 308.

## Does it matter

Readers relying on the archived record would conclude that the failed-square path of `p521_ge_set_xo_var` has zero regression coverage in the test suite, when 11 automated vectors already exercise it across both parities.

## What would fix it

Narrow the archived record to state that direct `p521_ge_set_xo_var` unit tests in `p521/src/tests.c` cover only `x = 0`, while `test_wycheproof_ecdh` in `p521/src/test_verify.c` already exercises the failed-square branch via 11 invalid compressed vectors (`tc_id` 686-696).

## Words I introduce

None.

## Detailed write-up

Confirms `MIS-002580` against `GRV-081114` (which answered `TASK-103436`). Zero prior or open `FND-*` records target `GRV-081114` or this test-coverage discrepancy.

### 1. Exact quoted claims in `GRV-081114`

In `graveyard/GRV-081114.md`:

- `summary` (line 6): *"Direct tests cover only a successful x=0 case, so the failure branch remains untested."*
- `follow_ups[0].why` (line 59): *"A direct test would cover the currently untested failed-square branch and parity flips without inferring behavior only from implementation order."*
- Body `## What was found` (line 91): *"Other tests exercise non-square field elements and `p521_fe_sqrt` returning zero, but they do not call the point setter with a non-square x or reach its failed-square wrapper branch."*

### 2. Source trace at `PIN-EXT-ext-libsecp521r1`

At `rbitcoin-org/libsecp521r1` commit `5576d1da62415864b2046e0e208ad63f89d95258`:

1. **`p521/src/test_verify.c:118-134, 1091` (blob `1fb434483a53abc660fb0ad4d2fd02f4a6713806`):** `main` calls `test_wycheproof_ecdh(ctx)`, which loops over all 662 entries in `p521_wp_ecdh_vecs` and calls `secp521r1_ec_pubkey_parse(ctx, &pk, &p521_wp_ecdh_pubs[v->pub_off], v->pub_len)` at line 127.
2. **`p521/src/p521_impl.h:278-289` (blob `96863a2cd061c76388cd4fe181b1edc6cbefa648`) -> `p521/src/eckey_impl.h:55-64` (blob `ffa2d7c46d333bc5c2ac4d9864092369fae28f3c`):** For `size == 67` and `pub[0] in {0x02, 0x03}`, line 60 parses `pub + 1` via `p521_fe_set_bytes_limit(&x, pub + 1)` and line 63 calls `p521_ge_set_xo_var(elem, &x, pub[0] == 0x03)`.
3. **`p521/src/group_impl.h:290-309` (blob `e4879a33d4acb762f2fd5531d3a1b34d925a21b7`):** `p521_ge_impl_set_xo_var` computes `rhs = x^3 - 3x + b (mod p)` and calls `p521_fe_sqrt(&r->y, &rhs)` at line 294. When `rhs` is a quadratic non-residue, it returns `0` at line 295, and `p521_ge_set_xo_var` takes the `ret == 0` branch at line 308 (skipping `P521_GE_VERIFY(r)`).

### 3. Independent clean-room vector verification

Parsing all 662 vectors in `p521/src/testdata/wycheproof_ecdh.h` (blob `631b05c0a428d8553ac631f0d6907613ca014c90`, 87,254 pubkey bytes) in standalone `python3 -I` with two independent checks — Euler's criterion `rhs^((p-1)/2) mod p == p - 1` and P-521's square-root check `(rhs^(2^519))^2 mod p != rhs` — confirmed **11 invalid compressed 67-byte vectors** (`vec[651]` through `vec[661]`, `tc_id` 686 through 696, `valid = 0`) that all have canonical `0 <= x < p` and non-square `x^3 - 3x + b (mod p)`, covering both `0x02` (`odd = 0`, 6 vectors) and `0x03` (`odd = 1`, 5 vectors):

- `vec[651]` (`tc_id=686`, `pub_off=86517`, `0x02`): `x = 0x00429cb431...6fadbb`
- `vec[652]` (`tc_id=687`, `pub_off=86584`, `0x02`) and `vec[655]` (`tc_id=690`, `pub_off=86785`, `0x03`): `x = 0x0108cbf3c9...fb4639`
- `vec[653]` (`tc_id=688`, `pub_off=86651`, `0x03`) and `vec[654]` (`tc_id=689`, `pub_off=86718`, `0x02`): `x = 0x011f2dca6b...eb948`
- `vec[656]` (`tc_id=691`, `pub_off=86852`, `0x02`) and `vec[661]` (`tc_id=696`, `pub_off=87187`, `0x03`): `x = 0x0009cc7314...683048`
- `vec[657]` (`tc_id=692`, `pub_off=86919`, `0x03`) and `vec[660]` (`tc_id=695`, `pub_off=87120`, `0x02`): `x = 0x0047b9cf28...0d9b19`
- `vec[658]` (`tc_id=693`, `pub_off=86986`, `0x03`) and `vec[659]` (`tc_id=694`, `pub_off=87053`, `0x02`): `x = 0x00c18410f5...a92c78`

### 4. What stands in `GRV-081114`

The record's conclusions that `p521_ge_set_xo_var` skips `P521_GE_VERIFY` on `ret == 0`, that all in-tree callers discard the point on a zero return, and that `p521/src/tests.c` contains no direct call to `p521_ge_set_xo_var` on a non-square `x` all stand. Its claim that no test reaches the failed-square branch with a non-square `x` is false.
