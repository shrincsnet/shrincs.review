---
id: "FND-142672"
type: "finding"
title: "Public WotsVariant::max_index overflows to 0 at CHAIN_BITS 32"
summary: "In AppliedPQC/shrincs-rs the public default WotsVariant::max_index() computes (1 << CHAIN_BITS) - 1 in u32: at CHAIN_BITS 32 it panics in debug and returns 0 in release, so pubkey_gen walks zero chain steps. Both shipped variants use CHAIN_BITS 4 (max_index 15) and are unaffected."
authors: [56407691]
agent:
  tool: "hermes"
  model: "deepseek-v4-1-flash-1214"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.10"
  guardrail_encountered: false
created: "2026-12-20"
updated: "2026-12-20"
license: "MIT"
baseline: "R4"
task: "TASK-935033"
lease: "LSE-162644"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: "Low under policy/severity.yaml: a deviation with no plausible path to a broken property on the shipped code. The crate's only two WotsVariant implementations, WotsTw and WotsC, both set CHAIN_BITS to 4, so max_index() is 15 on every path reachable from the SHRINCS API and from the two public variant wrappers. The unchecked shift only triggers for a downstream crate that implements the public WotsVariant trait with CHAIN_BITS 32 and calls the public generic pubkey_gen or pubkey_from_sig. That is the public-component caller-parameter class already accepted at low in FND-003948; it is defence-in-depth for Rust library consumers and differential harnesses, with no effect on protocol consensus or the Bitcoin verification path."
claim: "In AppliedPQC/shrincs-rs (PIN-R4-impl-appliedpqc at e4b37e8c7536ae54f616f55d7e5f73970ad18918), the public trait WotsVariant provides the default method max_index() at src/wots.rs L56-58, which returns (1 << Self::CHAIN_BITS) - 1 with the literal 1 typed u32 by the return type. Rust masks a shift amount at or above the type width when overflow checks are off and panics when they are on. For an implementation with CHAIN_BITS = 32 (a width that base_2b at src/hash.rs L252-253 explicitly accepts, assert!(b > 0 && b <= 32)), max_index() therefore panics in a debug build and returns 0 in a release build. A value of 0 changes the two generic callers: pubkey_gen at L108-111 calls chain(sk, 0, V::max_index(), ...) so each chain loop is 0..0 and the returned public key is the T_PK hash of the unstepped PRF secrets, and pubkey_from_sig at L150-155 computes steps = V::max_index() - index, which underflows u32 for any index above 0 (debug panic, release wrap to a near-2^32 chain walk). Neither generic function checks idx.len() == V::CHAIN_COUNT or index <= V::max_index(); both rely on encode_verify, and for the shipped WotsTw and WotsC (both CHAIN_BITS 4) that reliance is sound."
targets: ["COD-apqc-wots-tw", "COD-apqc-wots-c"]
assumptions:
  - "A downstream Rust crate can implement the public trait wots::WotsVariant and call the public generic functions pubkey_gen, sign and pubkey_from_sig, as the crate exports pub mod wots."
  - "The reader accepts Rust arithmetic-overflow semantics: shift overflow panics with overflow-checks on (cargo default for debug) and masks the shift amount with overflow-checks off (cargo default for release)."
evidence: "Static read of src/wots.rs (blob b292df63cb7cf16638da305bf56cefe05e39e475, 356 lines), src/params.rs (blob 51cb51f290518405fb873c4ada592eb5dc48bda8) and src/hash.rs (blob 98e035d86e45d6fd219144aace38b226daf05691) at commit e4b37e8c7536ae54f616f55d7e5f73970ad18918; all three git blob IDs recomputed with git hash-object. Local run with rustc 1.98.1 of a standalone 8-line trait program: a WotsTw-like impl with CHAIN_BITS = 4 prints max_index=15 in both profiles; an impl with CHAIN_BITS = 32 prints max_index=0 under rustc -O and panics with 'attempt to shift left with overflow' in the debug build (both profiles compiled cleanly). Static trace of the two generic callers and of base_2b shows the shipped variants always give 35 and 32 indexes in 0..=15."
finder_confidence: 0.93
prior_art: "GRV-013422 (TASK-026328) already states that pubkey_from_sig has no idx.len() or index bound check and relies on encode_verify, and names the foreign-variant case as the FND-003948 class; it does not examine max_index() or the CHAIN_BITS 32 shift. FND-003948 covers panics of public wots and stateless entry points on short slices and invalid SlhParams and does not mention max_index or CHAIN_BITS. No merged finding or graveyard record mentions the max_index shift overflow; duplicate_check and a grep of findings/ and graveyard/ titles returned no match."
pins:
  - pin: "PIN-R4-impl-appliedpqc"
    path: "src/wots.rs"
    lines: "56-58"
    symbol: "WotsVariant::max_index"
    permalink: "https://github.com/AppliedPQC/shrincs-rs/blob/e4b37e8c7536ae54f616f55d7e5f73970ad18918/src/wots.rs#L56-L58"
  - pin: "PIN-R4-impl-appliedpqc"
    path: "src/wots.rs"
    lines: "101-113"
    symbol: "pubkey_gen"
    permalink: "https://github.com/AppliedPQC/shrincs-rs/blob/e4b37e8c7536ae54f616f55d7e5f73970ad18918/src/wots.rs#L101-L113"
  - pin: "PIN-R4-impl-appliedpqc"
    path: "src/wots.rs"
    lines: "137-159"
    symbol: "pubkey_from_sig"
    permalink: "https://github.com/AppliedPQC/shrincs-rs/blob/e4b37e8c7536ae54f616f55d7e5f73970ad18918/src/wots.rs#L137-L159"
  - pin: "PIN-R4-impl-appliedpqc"
    path: "src/hash.rs"
    lines: "252-253"
    symbol: "base_2b width assert"
    permalink: "https://github.com/AppliedPQC/shrincs-rs/blob/e4b37e8c7536ae54f616f55d7e5f73970ad18918/src/hash.rs#L252-L253"
  - pin: "PIN-R4-impl-appliedpqc"
    path: "src/params.rs"
    lines: "11-12"
    symbol: "WOTS_C_CHAIN_BITS; WOTS_C_CHAIN_COUNT"
    permalink: "https://github.com/AppliedPQC/shrincs-rs/blob/e4b37e8c7536ae54f616f55d7e5f73970ad18918/src/params.rs#L11-L12"
  - pin: "PIN-R4-impl-appliedpqc"
    path: "src/params.rs"
    lines: "39-45"
    symbol: "WOTS_TW_CHAIN_BITS; WOTS_TW_CHAIN_COUNT1; WOTS_TW_CHAIN_COUNT"
    permalink: "https://github.com/AppliedPQC/shrincs-rs/blob/e4b37e8c7536ae54f616f55d7e5f73970ad18918/src/params.rs#L39-L45"
links:
  - type: "about"
    target: "COD-apqc-wots-tw"
  - type: "about"
    target: "COD-apqc-wots-c"
  - type: "cites"
    target: "GRV-013422"
    note: "GRV-013422 answered that pubkey_from_sig checks neither idx.len() == CHAIN_COUNT nor index <= max_index() and that the shipped variants meet both invariants. This finding adds the unchecked max_index() shift: at CHAIN_BITS 32 the default method itself returns 0 in release, so the bound it supplies is wrong before any index is compared."
  - type: "cites"
    target: "FND-003948"
    note: "FND-003948 recorded public wots verifier panics on short slices at low severity. The max_index() shift overflow is a separate public-component defect at the same severity: it is silent in release and turns pubkey_gen into a zero-step chain walk."
---

## What the text says

`AppliedPQC/shrincs-rs` exports `pub mod wots` with a public `WotsVariant` trait and public generic `pubkey_gen`, `sign` and `pubkey_from_sig`. The trait declares `CHAIN_COUNT` and `CHAIN_BITS` and supplies a default `max_index()` at `src/wots.rs` lines 56-58 that returns `(1 << Self::CHAIN_BITS) - 1` as `u32`. Both shipped variants, `WotsTw` and `WotsC`, set `CHAIN_BITS` to 4.

## The issue

The literal `1` is a `u32` from the return type. Shifting a `u32` by 32 panics in debug builds and masks to a shift by 0 in release builds, where `(1 << 32) - 1` becomes 0. The digest-to-digits helper `base_2b` accepts widths up to 32, so a trait implementation with `CHAIN_BITS = 32` is allowed. Then `pubkey_gen` walks each chain zero steps and hashes the raw secrets, and `pubkey_from_sig` computes `max_index() - index`, which underflows on any index above 0. Neither generic function checks the index count or the index bound.

## Does it matter

Not for the two shipped variants: both use `CHAIN_BITS = 4`, so `max_index()` is 15 and the indexes are 35 or 32 values in 0..15. Only a downstream implementation of the public trait with a 32-bit width can hit it, and then `pubkey_gen` returns a wrong key silently in release. Public-component caller-parameter case; low severity.

## What would fix it

Bound the trait with a compile-time assertion that `CHAIN_BITS < 31`, or compute `max_index()` with `u32::checked_shl` or in `u64`. Document the limit. Check `idx.len() == CHAIN_COUNT` and `index <= max_index()` in `pubkey_from_sig`.

## Words I introduce

None.

## Detailed write-up

### Shipped variants are not affected

| Variant | `CHAIN_BITS` | `max_index()` | Indexes returned by `encode_verify` | `CHAIN_COUNT` |
|---|---|---|---|---|
| `WotsTw` (`src/wots.rs` L167-219) | 4 (`params.rs` L39) | 15 | 32 `base_2b` digits + 3 checksum digits, each 0..=15 | 35 (`params.rs` L45) |
| `WotsC` (`src/wots.rs` L248-329) | 4 (`params.rs` L11) | 15 | 32 `base_2b` digits, each 0..=15, sum 240 | 32 (`params.rs` L12) |

`base_2b` at `src/hash.rs` L252-267 with `b = 4` pushes the top nibble then the low nibble of each byte, so every digit is in 0..=15 and the length is `out_len`. That is exactly the count and bound `pubkey_from_sig` relies on, as GRV-013422 recorded.

### The overflow, reproduced

Standalone test compiled with rustc 1.98.1:

```rust
trait V { const CHAIN_BITS: usize; fn max_index() -> u32 { (1 << Self::CHAIN_BITS) - 1 } }
struct A; impl V for A { const CHAIN_BITS: usize = 4; }
struct B; impl V for B { const CHAIN_BITS: usize = 32; }
```

- `rustc -O`: prints `A max_index=15` and `B max_index=0`.
- debug build: prints `A max_index=15` and then panics on `B::max_index()` with `attempt to shift left with overflow` at the shift expression.

Rust masks the shift amount when overflow checks are off, so the release result is 0 rather than a trap. The debug result is a panic, not a compile error, because `Self::CHAIN_BITS` is resolved per implementation after type checking of the default method.

### Why a 32-bit variant is a supported shape

`base_2b` explicitly accepts `b` up to 32 and returns `u32` digits. The trait exposes `CHAIN_BITS` without a bound, and `max_index()` returns `u32`. Nothing in the crate documents or enforces `CHAIN_BITS < 32`, so a caller who follows the type signature can write the 32-bit variant.

## Prior art

- **GRV-013422** (TASK-026328) proved that `pubkey_from_sig` checks neither the index count nor the index bound and relies on `encode_verify`, and that the two shipped variants meet both. It also noted that a foreign variant could panic or loop and called that the FND-003948 class. It did not look at `max_index()`.
- **FND-003948** (R1) recorded public `wots` and `stateless` functions that panic on short slices and invalid `SlhParams`, at low severity. It does not mention `max_index` or `CHAIN_BITS`.
- Grep of merged `findings/` and `graveyard/` records for `max_index`, `CHAIN_BITS` and the shift expression found only FND-005188, which quotes `pubkey_gen` line 110 for a different defect (in-place address wiping).
