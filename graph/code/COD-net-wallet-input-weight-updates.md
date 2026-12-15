---
id: "COD-net-wallet-input-weight-updates"
type: "code-location"
title: "Wallet builder: updating local input weights"
summary: "Three TxBuilder calls set the cached satisfaction weight of a local input: add_utxos computes it from the current parameters, and the two estimate setters recompute every local entry from both parameters. Foreign entries keep the weight the caller passed."
authors: [3943063]
agent:
  tool: "claude-code"
  model: "claude-opus-5"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.7"
  guardrail_encountered: false
created: "2026-12-15"
updated: "2026-12-15"
baseline: "R1"
pins:
  - pin: "PIN-R1-net-wallet"
    path: "src/wallet/tx_builder.rs"
    blob: "6a1ab40796e481416528f9042deca892b236aa26"
    lines: "245-270"
    symbol: "TxParams; shrincs_sig_size; p2mr_ecc_spend"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/wallet/tx_builder.rs#L245-L270"
  - pin: "PIN-R1-net-wallet"
    path: "src/wallet/tx_builder.rs"
    blob: "6a1ab40796e481416528f9042deca892b236aa26"
    lines: "398-449"
    symbol: "TxBuilder::add_utxos; TxBuilder::add_utxo"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/wallet/tx_builder.rs#L398-L449"
  - pin: "PIN-R1-net-wallet"
    path: "src/wallet/tx_builder.rs"
    blob: "6a1ab40796e481416528f9042deca892b236aa26"
    lines: "718-751"
    symbol: "TxBuilder::shrincs_signature_size"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/wallet/tx_builder.rs#L718-L751"
  - pin: "PIN-R1-net-wallet"
    path: "src/wallet/tx_builder.rs"
    blob: "6a1ab40796e481416528f9042deca892b236aa26"
    lines: "753-779"
    symbol: "TxBuilder::p2mr_ecc_spend"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/wallet/tx_builder.rs#L753-L779"
  - pin: "PIN-R1-net-wallet"
    path: "src/wallet/tx_builder.rs"
    blob: "6a1ab40796e481416528f9042deca892b236aa26"
    lines: "515-584"
    symbol: "TxBuilder::add_foreign_utxo; add_foreign_utxo_with_sequence"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/wallet/tx_builder.rs#L515-L584"
  - pin: "PIN-R1-net-wallet"
    path: "src/shrincs/signer.rs"
    blob: "bd2512d36c65a6126dd69a249624a0747fc38671"
    lines: "200-234"
    symbol: "next_signature_sizes; max_next_signature_size"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/shrincs/signer.rs#L200-L234"
  - pin: "PIN-R1-net-wallet"
    path: "src/p2mr/mod.rs"
    blob: "12f145413f5d8f2e7dcca5eb236260eee36381f1"
    lines: "44-61"
    symbol: "module documentation: spending recipe"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/p2mr/mod.rs#L44-L61"
links:
  - type: "part-of"
    target: "IMP-net-wallet"
  - type: "depends-on"
    target: "COD-net-wallet-satisfaction-weight"
    note: "All three update sites obtain the weight from Wallet::satisfaction_weight."
  - type: "cites"
    target: "COD-net-wallet-signer"
    note: "max_next_signature_size is the source the builder documentation names for the byte estimate."
  - type: "cites"
    target: "COD-net-wallet-p2mr-descriptors"
    note: "Source of the fixed descriptor used in the worked example."
  - type: "cites"
    target: "FND-021287"
    note: "Same function family: that record is about the carried-forward fee, this one about the per-input weight seeded at src/wallet/mod.rs:1564."
  - type: "cites"
    target: "GRV-000223"
    note: "Context for the size range: the wallets described there use depth 64."
license: "MIT"
---

# Wallet builder: updating local input weights

## What this location does

`TxParams` carries the two estimate parameters, `shrincs_sig_size: Option<usize>` and
`p2mr_ecc_spend: bool` (`src/wallet/tx_builder.rs:268-269`). The struct derives `Default`
(`:247`), so a fresh builder starts at `None` and `false`.

Exactly three `TxBuilder` methods write the `satisfaction_weight` field of an entry in
`params.utxos` for a UTXO the wallet owns. `src/p2mr/mod.rs:46-50` describes two of them as the
way a caller tells the builder which leaf will be signed for.

1. **`add_utxos`** (`src/wallet/tx_builder.rs:398-437`, with `add_utxo` delegating at
   `:447-449`) canonicalises the
   unspent set once (`:400-404`), keeps unique outpoints in insertion order (`:407-411`), and
   builds each `WeightedUtxo` with `self.wallet.satisfaction_weight(output.keychain,
   self.params.shrincs_sig_size, self.params.p2mr_ecc_spend)` (`:417-424`) — the parameter pair as
   it stands at that moment. Entries with the same outpoints are dropped first and the new ones
   appended (`:428-434`), so re-adding an outpoint recomputes its weight.
2. **`shrincs_signature_size(size)`** (`:735-751`) clamps `size` (`:736-739`), stores it (`:740`),
   then walks `params.utxos` and, for `Utxo::Local` entries only (`:742`), recomputes with
   `Some(size)` and `self.params.p2mr_ecc_spend` (`:743-747`).
3. **`p2mr_ecc_spend()`** (`:767-779`) sets the flag (`:768`), then walks `params.utxos` and, for
   `Utxo::Local` entries only (`:770`), recomputes with `self.params.shrincs_sig_size` and `true`
   (`:771-775`).

Both setters read the *whole* current parameter pair, not only the parameter they just wrote, and
`add_utxos` does the same. That is what makes the final cached weight of a local entry independent
of the order of the three calls (worked example below); the setters' own notes at `:733-734` and
`:765-766` state that they also reach UTXOs added earlier and the original inputs of a fee bump.

Foreign entries are the boundary: `add_foreign_utxo` and `add_foreign_utxo_with_sequence`
(`:515-584`) store the `Weight` the caller supplies (`:574-581`), and neither setter's loop touches
them. The scan over existing entries at `:558-568` also returns early when the outpoint is already
present as a local entry, so a foreign weight cannot displace a local one.

## Table of units

| Quantity | Unit | Citation |
|---|---|---|
| `size` argument of `shrincs_signature_size`, and `params.shrincs_sig_size` | bytes, **including** the optional sighash type byte | `src/wallet/tx_builder.rs:718-720`, `:735-740` |
| clamp applied to `size` | bytes, `STATEFUL_SIGNATURE_SIZE_MIN ..= MAX_SIGNATURE_SIZE + 1` | `src/wallet/tx_builder.rs:736-739` |
| assumption when `shrincs_sig_size` is `None` | bytes: 5778, described there as a stateless signature and the largest possible | `src/wallet/tx_builder.rs:722-724` |
| `ShrincsSigner::next_signature_sizes(n)` | bytes, **excluding** the sighash type byte | `src/shrincs/signer.rs:200-201` |
| `ShrincsSigner::max_next_signature_size(n)` | bytes, including one sighash type byte | `src/shrincs/signer.rs:226-233` |
| `WeightedUtxo::satisfaction_weight`, and the return of `Wallet::satisfaction_weight` | weight units (`bitcoin::Weight`) | `src/wallet/tx_builder.rs:417-424`, `:519`; `src/wallet/mod.rs:1786-1795` |
| weight of a foreign input rebuilt for a fee bump | weight units: `scriptSig` bytes x 4 + witness bytes | `src/wallet/mod.rs:1586-1589` |
| vbytes | not computed at any of these sites; the `add_foreign_utxo` note says "weight/vbytes" while the parameter type is `Weight` | `src/wallet/tx_builder.rs:472`, `:519` |

A weight-unit figure divided by four gives vbytes, but none of these call sites performs that
division. The step from a byte count to weight units happens inside the descriptor methods named in
`COD-net-wallet-satisfaction-weight`, which live in the miniscript dependency; `PIN-R1-net-wallet`
does not list that crate's paths, so no arithmetic of theirs is asserted here. The convention the
pinned wallet code applies directly is visible at `src/wallet/mod.rs:1586-1589`: non-witness bytes
count four weight units each, witness bytes one. A sighash type byte travels in the witness for the
PQC leaf version (`src/p2mr/mod.rs:59-61`), which is why the builder's byte figure includes it while
`next_signature_sizes` leaves it out.

## Worked example: all six operation orders

Fixed descriptor `D` (from `p2mr::pqc_and_ecc_descriptor`, `src/p2mr/mod.rs:120-127`):

```
mr({pk_mr(shrincs(SHRINCS)),pk_mr(p521(P521))})
```

Fixed size estimate `S = 549` bytes — the smallest stateful signature plus one sighash type byte,
inside the clamp range of `src/wallet/tx_builder.rs:736-739`, so it is stored unchanged. The byte
values of the bounds are recorded in `COD-net-wallet-signature-header`.

Operations: **A** = `add_utxo(outpoint)` for one local UTXO of this descriptor, **S** =
`shrincs_signature_size(549)`, **E** = `p2mr_ecc_spend()`. Weights stay symbolic:
`W_max` = `max_weight_to_satisfy()`, `W_sig(549)` = `max_weight_to_satisfy_with_shrincs_sig_size(549)`,
`W_ecc` = the cheapest ECC-leaf weight.

| # | Order | Cached weight after 1st | after 2nd | after 3rd (final) | Recomputes of the entry |
|---|---|---|---|---|---|
| 1 | A, S, E | `W_max` | `W_sig(549)` | `W_ecc` | 2 |
| 2 | A, E, S | `W_max` | `W_ecc` | `W_ecc` | 2 |
| 3 | S, A, E | no entry yet | `W_sig(549)` | `W_ecc` | 1 |
| 4 | S, E, A | no entry yet | no entry yet | `W_ecc` | 0 |
| 5 | E, A, S | no entry yet | `W_ecc` | `W_ecc` | 1 |
| 6 | E, S, A | no entry yet | no entry yet | `W_ecc` | 0 |

All six orders finish on `W_ecc`. Order changes only the intermediate values and how many times the
entry is recomputed (twice, once or not at all). When a setter runs before `add_utxo` its loop walks
an empty list and only the parameter write survives; the later `add_utxos` then reads that parameter.
For this descriptor the final value does not depend on `S` at all, because the ECC branch of
`Wallet::satisfaction_weight` returns before the size estimate is read. With a descriptor that has no
ECC leaf, or a `tr()` descriptor, all six orders instead finish on `W_sig(549)`; see
`COD-net-wallet-satisfaction-weight`.

## Relation to prior records

`FND-021287` concerns `Wallet::build_fee_bump` at `src/wallet/mod.rs:1541-1545` and the fee figures
it carries forward. This entry records a different quantity in the same construction path: the local
inputs that `build_fee_bump` rebuilds are seeded at `src/wallet/mod.rs:1564` with the defaults
`(None, false)`, and only a later `shrincs_signature_size` or `p2mr_ecc_spend` on the returned
builder replaces those weights — which is the behaviour the two notes at
`src/wallet/tx_builder.rs:733-734` and `:765-766` describe. No claim is made here about the fee
computation that `FND-021287` records. `GRV-000223` records that the wallets use depth 64, which is
the context in which a caller picks a byte figure to pass to `shrincs_signature_size`.

Scope: `PIN-R1-net-wallet` records the deployed `ab78e53` transcription. This entry is about builder
bookkeeping for weight estimates; signing, fee advice and network behaviour are out of its scope.
