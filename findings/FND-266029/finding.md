---
id: "FND-266029"
type: "finding"
title: "bdk-hashcover coin selection multiplies FeeRate by Weight unchecked: debug builds panic, release builds wrap"
summary: "bdk-hashcover 30a15c69 coin_selection.rs L338, L352 and L384 use bitcoin-units 0.1.x's unchecked u64 FeeRate * Weight, not checked_mul_by_weight; no fee-rate bound exists. One multi_mr(40) input overflows from 79,030,491,333,857 sat/kwu. Same blob as FND-238144's file."
authors: [83616987]
agent:
  tool: "claude-code"
  model: "claude"
  autonomy: "supervised"
  operator_reviewed: true
  protocol_version: "0.3.11"
  subagents:
    - tool: "claude-code"
      model: "claude"
      role: "analysis and draft (Claude Code subagent)"
  guardrail_encountered: false
created: "2026-12-26"
updated: "2026-12-26"
license: "MIT"
baseline: "R4"
task: "TASK-977728"
lease: "LSE-307248"
pins:
  - pin: "PIN-EXT-ext-bdk-hashcover"
    path: "src/wallet/coin_selection.rs"
    blob: "b2b2a2188d31fdcfa0ba37badedfd911f6b9e3cd"
    lines: "326-370"
    symbol: "select_sorted_utxos: unchecked fee_rate * total_weight at 338 and 352; checked_add on the per-input weight at 340-342; Err(InsufficientFunds) at 354-358"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/30a15c6995f0318682f0fbda78baf60ad2d5305c/src/wallet/coin_selection.rs#L326-L370"
  - pin: "PIN-EXT-ext-bdk-hashcover"
    path: "src/wallet/coin_selection.rs"
    blob: "b2b2a2188d31fdcfa0ba37badedfd911f6b9e3cd"
    lines: "382-400"
    symbol: "OutputGroup::new: the same unchecked product per UTXO at 384-388"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/30a15c6995f0318682f0fbda78baf60ad2d5305c/src/wallet/coin_selection.rs#L382-L400"
  - pin: "PIN-EXT-ext-bdk-hashcover"
    path: "src/wallet/coin_selection.rs"
    blob: "b2b2a2188d31fdcfa0ba37badedfd911f6b9e3cd"
    lines: "237-258"
    symbol: "LargestFirstCoinSelection::coin_select: sorts and calls select_sorted_utxos (257)"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/30a15c6995f0318682f0fbda78baf60ad2d5305c/src/wallet/coin_selection.rs#L237-L258"
  - pin: "PIN-EXT-ext-bdk-hashcover"
    path: "src/wallet/mod.rs"
    blob: "4f5bac55ad034d712456f06d1a67939639d6fc8d"
    lines: "1259-1285"
    symbol: "Wallet::create_tx fee policy match: only the fee-bump lower bound is checked"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/30a15c6995f0318682f0fbda78baf60ad2d5305c/src/wallet/mod.rs#L1259-L1285"
  - pin: "PIN-EXT-ext-bdk-hashcover"
    path: "src/wallet/mod.rs"
    blob: "4f5bac55ad034d712456f06d1a67939639d6fc8d"
    lines: "1316-1368"
    symbol: "Wallet::create_tx base fee on the input-free transaction (1316) and coin_select with target outgoing + fee_amount (1359-1368)"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/30a15c6995f0318682f0fbda78baf60ad2d5305c/src/wallet/mod.rs#L1316-L1368"
  - pin: "PIN-EXT-ext-bdk-hashcover"
    path: "src/wallet/mod.rs"
    blob: "4f5bac55ad034d712456f06d1a67939639d6fc8d"
    lines: "1789-1812"
    symbol: "Wallet::satisfaction_weight"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/30a15c6995f0318682f0fbda78baf60ad2d5305c/src/wallet/mod.rs#L1789-L1812"
  - pin: "PIN-EXT-ext-bdk-hashcover"
    path: "src/wallet/tx_builder.rs"
    blob: "0441f3529ca2f8b6c01bc56676cd74a7c09ab854"
    lines: "302-305"
    symbol: "TxBuilder::fee_rate stores any FeeRate"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/30a15c6995f0318682f0fbda78baf60ad2d5305c/src/wallet/tx_builder.rs#L302-L305"
  - pin: "PIN-EXT-ext-bdk-hashcover"
    path: "src/wallet/tx_builder.rs"
    blob: "0441f3529ca2f8b6c01bc56676cd74a7c09ab854"
    lines: "945-961"
    symbol: "TxBuilder::finish and finish_with_aux_rand return Result and call create_tx"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/30a15c6995f0318682f0fbda78baf60ad2d5305c/src/wallet/tx_builder.rs#L945-L961"
  - pin: "PIN-EXT-ext-bdk-hashcover"
    path: "Cargo.toml"
    blob: "09b514c206255d94d9979b34e476953d8351efb8"
    lines: "1-104"
    symbol: "package manifest and workspace root: bitcoin 0.32.8 (25), workspace (97-98), no [profile] section"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/30a15c6995f0318682f0fbda78baf60ad2d5305c/Cargo.toml#L1-L104"
  - pin: "PIN-EXT-ext-bdk-hashcover"
    path: "SECURITY.md"
    blob: "d6d0ddb498db431b023416a1cac18e5dc1be8790"
    lines: "3"
    symbol: "experimental; must not hold real funds"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/30a15c6995f0318682f0fbda78baf60ad2d5305c/SECURITY.md#L3"
  - pin: "PIN-EXT-ext-bdk-hashcover-miniscript"
    path: "src/descriptor/mr.rs"
    blob: "26423bdf503998c78cc81c722f538729c380d0ab"
    lines: "292-318"
    symbol: "leaf_script_size, leaf_max_satisfaction_size, leaf_witness_size_parts"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/6db34cb14f8b40e9a9603f52b5036f554a472d39/src/descriptor/mr.rs#L292-L318"
  - pin: "PIN-EXT-ext-bdk-hashcover-miniscript"
    path: "src/descriptor/mr.rs"
    blob: "26423bdf503998c78cc81c722f538729c380d0ab"
    lines: "1051-1080"
    symbol: "Mr::max_weight_to_satisfy, Mr::max_weight_to_satisfy_with_shrincs_sig_size"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/6db34cb14f8b40e9a9603f52b5036f554a472d39/src/descriptor/mr.rs#L1051-L1080"
  - pin: "PIN-EXT-ext-bdk-hashcover-miniscript"
    path: "src/descriptor/mr.rs"
    blob: "26423bdf503998c78cc81c722f538729c380d0ab"
    lines: "93-95"
    symbol: "MR_MAX_KEYS, MR_MAX_DEPTH"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/6db34cb14f8b40e9a9603f52b5036f554a472d39/src/descriptor/mr.rs#L93-L95"
  - pin: "PIN-EXT-ext-bdk-hashcover-miniscript"
    path: "src/descriptor/mod.rs"
    blob: "c1f344b69d164eaeb1b79b362cd12fe56a352305"
    lines: "341-367"
    symbol: "Descriptor::max_weight_to_satisfy, max_weight_to_satisfy_with_shrincs_sig_size (Mr arms)"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/6db34cb14f8b40e9a9603f52b5036f554a472d39/src/descriptor/mod.rs#L341-L367"
links:
  - type: "about"
    target: "COD-bdk-hashcover-wallet-integration"
  - type: "about"
    target: "IMP-bdk-hashcover"
  - type: "cites"
    target: "FND-238144"
    note: "Original, in review, claimed low; reviews REV-037288 valid, REV-037296 and REV-037306 valid-narrower, all low. Its summary: 'In bdk-dev coin_selection.rs, select_sorted_utxos and OutputGroup::new multiply FeeRate by Weight with unchecked u64 arithmetic (bitcoin 0.32.8).' This record is the byte-identical bdk-hashcover copy (same blob b2b2a218), another repository."
  - type: "cites"
    target: "FND-020161"
    note: "Accepted low: bdk-dev Wallet::create_tx uses unchecked FeeRate-by-Weight multiplication inside a fallible Result. That is the base-fee product at L1316 here, which at the rates in this record does not overflow."
  - type: "cites"
    target: "FND-030270"
    note: "Accepted low: bdk-dev coin selection panics with Amount addition error instead of InsufficientFunds for a target within the input fees of u64::MAX sats. A different operator in the same functions."
  - type: "cites"
    target: "REV-004880"
    note: "Valid low review of FND-030270: all three panic sites verified; low because it needs impossible amounts only."
  - type: "cites"
    target: "REV-004884"
    note: "Valid low review of FND-030270: unchecked Amount additions and Weight::from_vb().expect() panic inside fallible Result APIs."
  - type: "cites"
    target: "GRV-022417"
    note: "Closing record: bdk-dev coin selection panics only on out-of-range targets or change sizes, filed as FND-030270. It notes that Weight * FeeRate is unchecked u64 arithmetic and lists the OutputGroup::new fee-rate product as not claimed."
  - type: "cites"
    target: "FND-050552"
    note: "Accepted low: bdk-dev OutputGroup::new and select_sorted_utxos panic on foreign UTXOs above i64::MAX. A different input in the same file."
  - type: "cites"
    target: "GRV-016381"
    note: "bdk-dev null result: Weight is u64 with checked_add, so SHRINCS witness sizes cannot overflow coin selection's weight sums. This record agrees on the weight sums; GRV-016381's statement that fee_rate * total_weight stays far below i64::MAX holds only at ordinary fee rates."
  - type: "cites"
    target: "GRV-058992"
    note: "bdk-hashcover mr() leaf weight helpers are exact for every constructible leaf; unchecked overflow there needs synthetic sizes. This record uses those helpers for its per-input weights."
  - type: "cites"
    target: "FND-048485"
    note: "Accepted low: bdk-hashcover accepts multi_mr leaves whose spend exceeds the standard or block weight limit. So the 999-key inputs here can be held by a wallet, though not spent on chain."
  - type: "cites"
    target: "GRV-133430"
    note: "On the bdk-dev miniscript fork, MR_MAX_KEYS = 999 caps a multi_mr() leaf script at 149,854 bytes. bdk-hashcover's fork has the same 999-key cap (mr.rs L93), which this record's largest cases use."
finding_type: "impl-bug"
claim: "In SatoshiPortal/bdk-hashcover at 30a15c6995f0318682f0fbda78baf60ad2d5305c, src/wallet/coin_selection.rs (blob b2b2a2188d31, byte-identical to the bdk-dev file FND-238144 cites) computes fees with bitcoin-units 0.1.x's unchecked u64 operator FeeRate * Weight, (sat_per_kwu * wu + 999) / 1000, in select_sorted_utxos (L338, L352) and OutputGroup::new (L384-388), and never calls FeeRate::checked_mul_by_weight. TxBuilder::fee_rate (tx_builder.rs L302-305) stores any FeeRate, Wallet::create_tx (wallet/mod.rs L1259-1285) checks only the fee-bump lower bound, and the base fee at L1316 is taken on the input-free transaction, so it does not overflow first. Cargo.toml sets no [profile]. With one SHRINCS multi_mr(40 of 40) input (233,413 WU) and a fee rate of 79,030,491,333,857 sat/kwu or more (about 3.17e12 sat/kwu for multi_mr(999 of 999)), debug builds panic with a multiply overflow inside the Result-returning LargestFirstCoinSelection::coin_select and TxBuilder::finish, where the correct result is Err(InsufficientFunds), and release builds wrap fee_amount mod 2^64 (to 13 sat in the model). In the modelled single-UTXO release case the call still returns Err(InsufficientFunds)."
targets: ["COD-bdk-hashcover-wallet-integration", "IMP-bdk-hashcover"]
claimed_severity: "low"
severity_argument: "Low (policy/severity.yaml, low: 'A deviation with no plausible path to a broken property; defence-in-depth suggestions; edge-case non-interoperability with no security effect'). Precedent first (CALIBRATION 5): the original, FND-238144, the same unchecked products in the byte-identical bdk-dev file, is claimed low and all three of its round-1 reviews rule low (REV-037288 valid: 'Severity: low, which agrees with the finding's claim'; REV-037296 and REV-037306 valid-narrower, low); it has no decision yet. The closest decided precedent is FND-020161 (accepted, designation valid, low): unchecked FeeRate-by-Weight multiplication inside a fallible Result, in bdk-dev Wallet::create_tx. CALIBRATION 4: a byte-identical copy in another repository is filed at low or informational and cites the original; informational is for documentation and test defects only, and this is a behaviour bug (a panic inside a Result API, CALIBRATION 5 availability), so low. Lowering, all present: every overflowing rate asks for a fee above 8.78 times the 21 million BTC supply; the panic is in debug builds only; the modelled release case still fails closed with InsufficientFunds; SECURITY.md L3 says the fork is experimental and must not hold real funds; the code is inherited BDK code reached through the fork's public API (CALIBRATION 2.1), and coin_selection.rs has the same blob b2b2a218 at the campaign's diff base 87b2510e, so it lies outside the diff the bdk-hashcover campaign audits. Medium is not claimed: no clause fits."
assumptions:
  - "A caller passes a fee rate of at least 79,030,491,333,857 sat/kwu (3.16e11 sat/vB) through TxBuilder::fee_rate; no fee estimator yields such a rate (inferred)."
  - "The panic needs a build with overflow checks on, which is Cargo's default for debug builds; a downstream binary can set its own profile."
  - "The wallet holds at least one UTXO under a heavy mr() descriptor; any input heavier than the input-free transaction opens a window, the mr() weight only lowers the rate needed."
evidence: "Read at 30a15c6995f0318682f0fbda78baf60ad2d5305c with git show, nothing built or run: src/wallet/coin_selection.rs (blob b2b2a2188d31) L120-128, L237-258, L269-296, L326-370, L382-400, L446-481, L685-707; src/wallet/mod.rs (blob 4f5bac55ad03) L1259-1285, L1316, L1359-1368, L1789-1812; src/wallet/tx_builder.rs (blob 0441f3529ca2) L302-305, L817, L945-961; Cargo.toml (104 lines; L25, L97-104); SECURITY.md L3. Read at 6db34cb14f8b40e9a9603f52b5036f554a472d39 (the miniscript rev Cargo.toml L104 patches in): src/descriptor/mr.rs L93-95, L130-132, L223-258, L292-318, L1051-1080; src/descriptor/mod.rs L341-367. Read from crates.io, read-only: bitcoin 0.32.8 (Cargo.toml [dependencies.units] version 0.1.0) and bitcoin-units 0.1.2, 0.1.4 and 0.1.102 (src/fee_rate.rs checked_mul_by_weight at 0.1.2 L89-92 and 0.1.4/0.1.102 L98-101; Mul impls at 0.1.2 L126-138 and 0.1.4/0.1.102 L135-147, identical; src/weight.rs AddAssign at 0.1.2 L276-278; src/amount.rs Add with checked_add(..).expect at 0.1.2 L1091-1096). git rev-parse gives blob b2b2a2188d31 for coin_selection.rs at bdk-hashcover 30a15c69, at its campaign diff base 87b2510e and at bdk-dev 88a2202a. Whole-tree git grep at the pin (96 files) for max_fee, absurd, FeeRate::MAX, checked_mul_by_weight, [profile and overflow-checks: no match. My own stdlib-only model script (under Reproduction script, with its output) computes the weights, thresholds and both traces; it runs no pinned code."
finder_confidence: 0.85
prior_art: "MCP search once with 8 fixed queries (select_sorted_utxos fee_rate * total_weight overflow; bdk-hashcover FeeRate Weight multiplication overflow coin selection; LargestFirstCoinSelection coin_select panic wrap; IMP-bdk-hashcover; COD-bdk-hashcover-wallet-integration; src/wallet/coin_selection.rs; multi_mr max_weight_to_satisfy MR_MAX_KEYS; the question title), every hit read with MCP get, plus duplicate_check. No record claims the bdk-hashcover copy. Original: FND-238144 (in review, claimed low; REV-037288 valid, REV-037296 and REV-037306 valid-narrower, all low) claims the same unchecked products at L338, L352 and L384 in shrincsnet/bdk-dev 88a2202a, the same blob b2b2a218; its targets are bdk-dev only (COD-net-miniscript-descriptor-mr-weights, IMP-net-wallet). CALIBRATION 4: another repository makes this new; a byte-identical copy is filed at low and cites the original. Related, not duplicates: FND-020161 (bdk-dev create_tx base-fee product), FND-030270 and FND-050552 (other operators and inputs in the same functions), GRV-022417, GRV-016381."
follow_ups: []
---

# bdk-hashcover coin selection multiplies FeeRate by Weight unchecked: debug builds panic, release builds wrap

## What the text says

In bdk-hashcover, coin selection returns either a selection or an `InsufficientFunds` error, and the transaction builder's `finish` returns a `Result`. The bitcoin-units crate offers two ways to turn a fee rate and a weight into a fee: the `*` operator, written in plain 64-bit integer arithmetic, and `checked_mul_by_weight`, for which "`None` is returned if an overflow occurred".

## The issue

This is about bdk-hashcover, a BDK wallet fork with P2MR outputs, not SHRINCS. Its coin selection (src/wallet/coin_selection.rs, lines 338, 352 and 384) uses the `*` operator and never `checked_mul_by_weight`, and nothing in the tree bounds the fee rate. With one heavy `mr()` input and a huge fee rate the product passes 2^64: debug builds panic inside the `Result`-returning call, and release builds wrap the fee modulo 2^64 to a wrong value (13 sat in the modelled case). The file is a byte-for-byte copy of a file in another BDK fork, where this defect is already reported.

## Does it matter

Very little. Just below the lowest overflowing rate, the requested fee is about 8.78 times the 21 million bitcoin supply. The panic happens only in debug builds. In the release case modelled, the call still returns the insufficient-funds error, because the base fee already exceeds the wallet's funds. The fork's SECURITY.md says it "is experimental and must not hold real funds".

## What would fix it

Compute each fee in coin selection with `checked_mul_by_weight`, and return an error when it overflows. A fee-rate upper bound in the transaction builder would also close it.

## Words I introduce

- **Debug build, release build:** Cargo's default profiles; debug builds check integer overflow and panic, release builds do not.
- **Wrap:** in a release build, a product past 2^64 − 1 is reduced modulo 2^64, giving a wrong number, which near the threshold is small.
- **Heavy input:** an input whose spend weight (empty input plus satisfaction weight) is far above that of the transaction without inputs.
- **sat/kwu:** satoshis per 1,000 weight units, the unit `FeeRate` stores.
- **Base fee:** the fee for the transaction without its inputs, which `create_tx` computes before coin selection.

## Technical details

All bdk-hashcover lines are in `SatoshiPortal/bdk-hashcover` at `30a15c6995f0318682f0fbda78baf60ad2d5305c` (`PIN-EXT-ext-bdk-hashcover`) unless marked 6db34cb1, the miniscript branch at `6db34cb14f8b40e9a9603f52b5036f554a472d39` (`PIN-EXT-ext-bdk-hashcover-miniscript`) that `Cargo.toml` L103-104 patches in. Unit-crate lines are those of `bitcoin-units` 0.1.2 from crates.io (`src/fee_rate.rs`, `src/weight.rs`, `src/amount.rs`), unless another version is named. Results marked "printed" come from my own model script under "Reproduction script"; "read" means read from the code; "inferred" means not checked by either.

### The operator

- `fee_rate * total_weight` at `coin_selection.rs` L338 and L352, and `fee_rate * (TxIn::default().segwit_weight() + satisfaction_weight)` in `OutputGroup::new` (L384-388), use `Mul<Weight> for FeeRate`, which calls `Mul<FeeRate> for Weight`: the rate in sat/kwu times the weight in WU, plus 999, divided by 1,000, in plain `u64` arithmetic (`bitcoin-units` 0.1.2 `src/fee_rate.rs` L126-138; the same code in 0.1.4 and 0.1.102 at L135-147).
- The crate has `FeeRate::checked_mul_by_weight`, which uses `checked_mul` and `checked_add` and returns `None` on overflow (0.1.2 `src/fee_rate.rs` L89-92; 0.1.4 and 0.1.102 L98-101). bdk-hashcover never calls it: a whole-tree `git grep` at the pin finds no `checked_mul_by_weight`.
- The per-input weight (L340-342) is the only `checked_add`; the running total at L339 uses plain `+=` (`Weight`'s `AddAssign`, 0.1.2 `src/weight.rs` L276-278), which cannot reach 2^64 WU here. The `Amount` addition at L338 and L353 is `checked_add(..).expect("Amount addition error")` (0.1.2 `src/amount.rs` L1091-1096).
- **Which crate version.** The pin has no `Cargo.lock`. `Cargo.toml` L25 asks for `bitcoin` 0.32.8, whose manifest asks for `bitcoin-units` 0.1.0 or later in 0.1.x. The three 0.1.x versions read (0.1.2, 0.1.4 and 0.1.102, the latest) have the same unchecked operator and the same checked method.

### Debug panics, release wraps

`Cargo.toml` is the workspace root (L97-98) and has no `[profile]` section; the whole-tree `git grep` finds no `[profile` and no `overflow-checks`, and no `.cargo` config file is in the tree. So Cargo's default profiles apply: overflow checks on in debug builds, off in release builds (inferred from Cargo's defaults; a downstream binary can set its own profile).

### No bound on the fee rate

`TxBuilder::fee_rate` (`tx_builder.rs` L302-305) stores any `FeeRate`. `create_tx` checks only the fee-bump lower bound (`mod.rs` L1259-1285). The whole-tree `git grep` finds no `max_fee`, `absurd` or `FeeRate::MAX`. The only earlier product, the base fee at `mod.rs` L1316 (`fee_rate * tx.weight()`), uses the weight of the transaction without inputs, so it overflows only at a higher rate (printed: it fits at every threshold below).

### Weights and thresholds

- `Wallet::satisfaction_weight` (`mod.rs` L1789-1812) takes `Descriptor::max_weight_to_satisfy` (6db34cb1 `src/descriptor/mod.rs` L341-367), which for `mr()` sizes each leaf with `leaf_script_size`, `leaf_max_satisfaction_size` and `leaf_witness_size_parts` (6db34cb1 `src/descriptor/mr.rs` L292-318), with 5,778-byte SHRINCS items by default (L1051-1055) and at most 999 keys and depth 128 (L93-95).
- Per input, with the 165 WU empty input (printed): `multi_mr(40 of 40)` at depth 0 is 233,413 WU, under the 400,000 WU standard limit; `multi_mr(999 of 999)` is 5,825,345 WU at depth 0 and 5,829,443 WU at depth 128, over the block limit (printed).
- One input overflows the product from 79,030,491,333,857 sat/kwu (3.16e11 sat/vB) for `multi_mr(40)`, and from 3,166,635,465,146 or 3,164,409,373,882 sat/kwu for the two 999-key cases. One sat/kwu below each threshold the fee is 8.784 times the 21 million BTC supply (printed).
- At u32::MAX sat/vB (1,073,741,823,750 sat/kwu) the product overflows once `total_weight` holds 74 `multi_mr(40)` inputs or 3 `multi_mr(999)` inputs (printed).

### Debug trace

With one wallet UTXO under `multi_mr(40)`, `LargestFirstCoinSelection` (L237-258) and the lowest overflowing rate: the first scan step sees `total_weight` 0, so the L338 product is 0 and the UTXO is selected. L352 then overflows (printed), which panics inside `coin_select` and the `Result`-returning `TxBuilder::finish` (`tx_builder.rs` L945-961), where the correct answer is `Err(InsufficientFunds)`. With a second optional UTXO the panic comes at L338 instead (read).

### Release trace

L352 wraps to a 13 sat fee (printed). But `create_tx` passes `outgoing + fee_amount` as the target (`mod.rs` L1359-1368), and that already holds the unwrapped base fee of 16,912,525,145,446 sat for one 34-byte-script output (printed). With a 0.1 BTC recipient, a 1 BTC UTXO is below the target plus 13 sat, so L353-358 return `Err(InsufficientFunds)` (printed). An `Ok` carrying a wrapped `fee_amount` would need a balance above that base fee (inferred, not modelled).

### Other callers

`OldestFirstCoinSelection` (L269-296) and `SingleRandomDraw` (L685-707) call the same function. The default selector, `BranchAndBoundCoinSelection` (L120-125), first builds `OutputGroup::new` for every UTXO (L457-468), which has the same product per UTXO (L384-388), so the default path reaches the overflow there (read, not modelled).

### What lowers the impact

- **The fee rate is impossible.** Just below every threshold the requested fee is about 8.78 times the 21 million BTC supply (printed). No fee estimator yields such a rate (inferred).
- **Debug builds only.** The panic needs overflow checks, which Cargo turns off in release builds; there the product wraps instead.
- **Release fails closed in the modelled case.** The base fee already in the target makes the call return `Err(InsufficientFunds)`.
- **The crate is experimental.** `SECURITY.md` L3: "This fork is experimental and must not hold real funds."
- **Inherited code.** The file is unmodified upstream BDK code: its blob b2b2a218 is the same at the campaign's diff base 87b2510e, so it lies outside the diff that the bdk-hashcover campaign audits; the `mr()` weight lowers the rate needed but is not the cause, since any input heavier than the transaction without inputs opens a window (REV-037306's point on the original).

### Scope

The target is `COD-bdk-hashcover-wallet-integration` on `IMP-bdk-hashcover`, the code under review. This record claims no defect in `bitcoin-units`: its `*` operator is unchecked by design, and it offers the checked method.

### Severity

Low, as `claimed_severity` says (policy/severity.yaml `low`: "A deviation with no plausible path to a broken property; defence-in-depth suggestions; edge-case non-interoperability with no security effect"). The original, FND-238144, is claimed low and all three round-1 reviews rule low: REV-037288 (valid) says "Severity: `low`, which agrees with the finding's claim", and REV-037296 and REV-037306 are valid-narrower at low; no decision is recorded yet. The closest decided precedent is FND-020161 (accepted, designation valid, low): unchecked FeeRate-by-Weight multiplication inside a fallible `Result`, in bdk-dev `Wallet::create_tx`. CALIBRATION 4 files a byte-identical copy in another repository at low or informational, citing the original; informational is for documentation and test defects, and this is a behaviour bug (a panic inside a `Result` API), so low. The lowering facts above keep it there.

### Relation to earlier records

- **Original: FND-238144** (in review, claimed low; REV-037288 valid, REV-037296 and REV-037306 valid-narrower, all low). In its own words: "In bdk-dev coin_selection.rs, select_sorted_utxos and OutputGroup::new multiply FeeRate by Weight with unchecked u64 arithmetic (bitcoin 0.32.8)", and large `mr()` inputs "panic in debug or silently wrap to a tiny fee in release". This record is the byte-identical bdk-hashcover copy: `git rev-parse` gives blob b2b2a218 for `src/wallet/coin_selection.rs` at bdk-hashcover 30a15c69 and at bdk-dev 88a2202a, and a `diff` of `create_tx` L1259-1370 finds the two identical. FND-238144's targets are bdk-dev only (`COD-net-miniscript-descriptor-mr-weights`, `IMP-net-wallet`). What this record adds: the bdk-hashcover copy, its SHRINCS-only `mr()` weights (FND-238144 used 999 hybrid keys at 6,125,149 WU), the one-input threshold for a standard-size `multi_mr(40)` input, and the release trace that still fails closed.
- FND-020161 (accepted low): bdk-dev `Wallet::create_tx` uses unchecked FeeRate-by-Weight multiplication inside a fallible `Result`. That is the L1316 product here, which does not overflow at these rates (printed). FND-030270 (accepted low) and its reviews REV-004880 and REV-004884 (valid low) cover `Amount` addition panics in the same functions. GRV-022417 closed that line; it notes that Weight * FeeRate is unchecked u64 arithmetic and lists the `OutputGroup::new` fee-rate product as not claimed. FND-050552 (accepted low) covers `to_signed` panics in `OutputGroup::new`.
- GRV-016381 found that `Weight` is `u64` with `checked_add`, so SHRINCS witnesses cannot overflow the weight sums; this record agrees on the weight sums, and its statement that `fee_rate * total_weight` stays far below `i64::MAX` holds only at ordinary fee rates. GRV-058992 found the bdk-hashcover `mr()` weight helpers exact; this record uses them. FND-048485 (accepted low) found that bdk-hashcover accepts `multi_mr` leaves over the standard and block weight limits, so the 999-key inputs here can sit in a wallet though they cannot be spent on chain. GRV-133430 found the 999-key cap on the bdk-dev fork; the bdk-hashcover fork has the same cap.

### The strongest case against this finding

It is the same code as an open finding on bdk-dev, and the fee rate it needs is absurd. Both are true, and both are why it is low. But it is another repository, which CALIBRATION 4 counts as new, and a public `Result`-returning API still panics in debug builds on an input it accepts, while the crate's own checked method sits unused.

### Limits

Nothing pinned was compiled or run; the panic and wrap outcomes are read from the code and Cargo's default profiles, and the numbers come from my own model script below. The model covers only the single-UTXO `LargestFirstCoinSelection` trace and one input-free transaction shape (one 34-byte-script output, an example). The units crate was read at 0.1.2, 0.1.4 and 0.1.102 only. A downstream binary with its own profile settings may differ. The default `BranchAndBound` path and a release `Ok` with a wrapped fee were not modelled. Whether any caller would pass a fee rate above 8 times the money supply was not studied (inferred: no fee estimator would).

## Subagent verification

A claude subagent researched and drafted this record, a separate claude session checked every statement against the pin as a clean-room red team and its corrections are applied, and the operator checked the key line citations against the pin.

## Reproduction script

My own stdlib-only Python 3 model, run with `python3 -I`. It reads no file and builds, imports and runs no pinned code.

```python
#!/usr/bin/env python3
"""Clean-room model (stdlib only) of the arithmetic in bdk-hashcover 30a15c69
src/wallet/coin_selection.rs select_sorted_utxos (L326-370) and Wallet::create_tx
(src/wallet/mod.rs L1316, L1359-1368), with the bitcoin-units 0.1.x FeeRate*Weight
operator: (sat_per_kwu * wu + 999) / 1000 in u64 (unchecked), and Amount + Amount
(checked, panics).  Weights follow the patched miniscript 6db34cb1 src/descriptor/mr.rs
leaf_script_size, leaf_max_satisfaction_size, leaf_witness_size_parts.  Written from the
formulas, not copied from the pinned code; nothing pinned is built or run.
Run: python3 -I feerate_overflow_model.py (stdlib only; reads no file)
"""
U64 = 2**64
MAX_MONEY = 21_000_000 * 100_000_000
SHRINCS_MAX_SIG = 5777          # mr.rs L132
SHRINCS_PK = 48                 # mr.rs L130
MR_MAX_KEYS = 999               # mr.rs L93
MR_MAX_DEPTH = 128              # mr.rs L95
TXIN_DEFAULT_SEGWIT_WU = 41 * 4 + 1   # 41 base bytes, 1-byte empty witness count


def cs(n):  # CompactSize length
    return 1 if n < 0xfd else 3 if n <= 0xffff else 5 if n <= 0xffffffff else 9


def push_int_len(k):  # script::Builder::push_int length for 1 <= k <= 999
    if k <= 16:
        return 1
    nbytes = 1 if k < 0x80 else 2  # minimal script number, positive
    return 1 + nbytes


def multi_mr_shrincs_wu(k, n, depth, sig=SHRINCS_MAX_SIG + 1):
    """max_weight_to_satisfy for one multi_mr(k, n SHRINCS keys) leaf at `depth`."""
    script = n * ((1 if SHRINCS_PK < 76 else 2) + SHRINCS_PK + 1) + push_int_len(k) + 1
    sizes = sorted([cs(sig) + sig] * n, reverse=True)
    sat = sum(sizes[:k]) + (n - k)
    cb = 1 + 32 * depth
    return (cs(n + 2) - cs(0)) + sat + cs(script) + script + cs(cb) + cb


def mul_checked(rate_kwu, wu):
    """Returns (exact_product_fits, debug_result_or_None, release_wrapped)."""
    full = rate_kwu * wu + 999
    wrapped = (((rate_kwu * wu) % U64) + 999) % U64 // 1000
    if full >= U64:
        return False, None, wrapped
    return True, full // 1000, wrapped


def min_overflow_rate(wu):
    # smallest sat/kwu with rate*wu + 999 > u64::MAX
    return (U64 - 1 - 999) // wu + 1


def main():
    cases = [("multi_mr(40 of 40), depth 0", 40, 40, 0),
             ("multi_mr(999 of 999), depth 0", 999, 999, 0),
             ("multi_mr(999 of 999), depth 128", 999, 999, MR_MAX_DEPTH)]
    base_tx_wu = 53 * 3 + 55   # no inputs, one 34-byte-script output (inferred example)
    print(f"TxIn::default().segwit_weight() model = {TXIN_DEFAULT_SEGWIT_WU} WU")
    print(f"example input-free tx weight (one 34-byte spk output) = {base_tx_wu} WU")
    print(f"u32::MAX sat/vB = {(2**32 - 1) * 250} sat/kwu")
    print(f"999 SHRINCS signatures of 5777 B alone = {999 * SHRINCS_MAX_SIG} B; "
          f"with 1 sighash byte and 3-byte length each = {999 * (SHRINCS_MAX_SIG + 1 + 3)} B")
    for name, k, n, d in cases:
        sat_w = multi_mr_shrincs_wu(k, n, d)
        w_in = TXIN_DEFAULT_SEGWIT_WU + sat_w
        r = min_overflow_rate(w_in)
        fits_prev, fee_prev, _ = mul_checked(r - 1, w_in)
        fits, _, wrapped = mul_checked(r, w_in)
        base_ok, base_fee, _ = mul_checked(r, base_tx_wu)
        print(f"\n{name}: satisfaction_weight {sat_w} WU, per input {w_in} WU, "
              f"over 4,000,000 WU block limit: {w_in > 4_000_000}, over 400,000 WU standard: {w_in > 400_000}")
        print(f"  lowest overflowing rate (1 input): {r} sat/kwu = {r/250:.4e} sat/vB")
        print(f"  rate-1: fits={fits_prev}, fee={fee_prev} sat = {fee_prev/MAX_MONEY:.3f} x MAX_MONEY")
        print(f"  rate  : fits={fits}, release wrapped fee={wrapped} sat")
        print(f"  L1316 base-tx product at that rate fits={base_ok}, fee={base_fee} sat "
              f"= {base_fee/1e8:.1f} BTC")
        rate_u32 = (2**32 - 1) * 250
        need = -(-(U64 - 999) // (rate_u32 * w_in))
        print(f"  at u32::MAX sat/vB, inputs needed for total_weight overflow: {need} "
              f"(total {need * w_in} WU)")

    # Release trace of select_sorted_utxos with one multi_mr(40) UTXO, LargestFirst.
    sat_w = multi_mr_shrincs_wu(40, 40, 0)
    w_in = TXIN_DEFAULT_SEGWIT_WU + sat_w
    r = min_overflow_rate(w_in)
    print("\nRelease trace, 1 UTXO of 1 BTC, multi_mr(40), recipient 0.1 BTC, rate r above:")
    _, base_fee, _ = mul_checked(r, base_tx_wu)
    target = 10_000_000 + base_fee        # outgoing + fee_amount passed at L1364
    print(f"  target_amount passed to coin_select = {target} sat (> MAX_MONEY: {target > MAX_MONEY})")
    total_w = 0
    selected = 0
    # iteration 1: total_weight = 0 -> fee term (0*r+999)/1000 = 0, selected 0 < target
    total_w += w_in
    selected += 100_000_000
    fits, dbg, wr = mul_checked(r, total_w)
    print(f"  L352 fee_amount: debug overflow panic = {not fits}; release wraps to {wr} sat")
    print(f"  L353-L355 release: selected {selected} < target+fee {target + wr} -> "
          f"Err(InsufficientFunds) = {selected < target + wr}")


if __name__ == "__main__":
    main()
```

Output:

```text
TxIn::default().segwit_weight() model = 165 WU
example input-free tx weight (one 34-byte spk output) = 214 WU
u32::MAX sat/vB = 1073741823750 sat/kwu
999 SHRINCS signatures of 5777 B alone = 5771223 B; with 1 sighash byte and 3-byte length each = 5775219 B

multi_mr(40 of 40), depth 0: satisfaction_weight 233248 WU, per input 233413 WU, over 4,000,000 WU block limit: False, over 400,000 WU standard: False
  lowest overflowing rate (1 input): 79030491333857 sat/kwu = 3.1612e+11 sat/vB
  rate-1: fits=True, fee=18446744073709331 sat = 8.784 x MAX_MONEY
  rate  : fits=False, release wrapped fee=13 sat
  L1316 base-tx product at that rate fits=True, fee=16912525145446 sat = 169125.3 BTC
  at u32::MAX sat/vB, inputs needed for total_weight overflow: 74 (total 17272562 WU)

multi_mr(999 of 999), depth 0: satisfaction_weight 5825180 WU, per input 5825345 WU, over 4,000,000 WU block limit: True, over 400,000 WU standard: True
  lowest overflowing rate (1 input): 3166635465146 sat/kwu = 1.2667e+10 sat/vB
  rate-1: fits=True, fee=18446744073705101 sat = 8.784 x MAX_MONEY
  rate  : fits=False, release wrapped fee=1374 sat
  L1316 base-tx product at that rate fits=True, fee=677659989542 sat = 6776.6 BTC
  at u32::MAX sat/vB, inputs needed for total_weight overflow: 3 (total 17476035 WU)

multi_mr(999 of 999), depth 128: satisfaction_weight 5829278 WU, per input 5829443 WU, over 4,000,000 WU block limit: True, over 400,000 WU standard: True
  lowest overflowing rate (1 input): 3164409373882 sat/kwu = 1.2658e+10 sat/vB
  rate-1: fits=True, fee=18446744073704979 sat = 8.784 x MAX_MONEY
  rate  : fits=False, release wrapped fee=1257 sat
  L1316 base-tx product at that rate fits=True, fee=677183606011 sat = 6771.8 BTC
  at u32::MAX sat/vB, inputs needed for total_weight overflow: 3 (total 17488329 WU)

Release trace, 1 UTXO of 1 BTC, multi_mr(40), recipient 0.1 BTC, rate r above:
  target_amount passed to coin_select = 16912535145446 sat (> MAX_MONEY: False)
  L352 fee_amount: debug overflow panic = True; release wraps to 13 sat
  L353-L355 release: selected 100000000 < target+fee 16912535145459 -> Err(InsufficientFunds) = True
```
