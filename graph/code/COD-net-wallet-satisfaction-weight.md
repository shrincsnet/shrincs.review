---
id: "COD-net-wallet-satisfaction-weight"
type: "code-location"
title: "Wallet: selecting a descriptor weight calculation"
summary: "Wallet::satisfaction_weight chooses between three calculations. With the ECC flag an mr() descriptor returns its cheapest ECC leaf before the size estimate is read; otherwise Some(size) selects the SHRINCS-size form and None the maximum."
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
    path: "src/wallet/mod.rs"
    blob: "4c8fa002cf9702d5083f42ec304a3e9823705ce6"
    lines: "1786-1812"
    symbol: "Wallet::satisfaction_weight"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/wallet/mod.rs#L1786-L1812"
  - pin: "PIN-R1-net-wallet"
    path: "src/wallet/mod.rs"
    blob: "4c8fa002cf9702d5083f42ec304a3e9823705ce6"
    lines: "1547-1603"
    symbol: "Wallet::build_fee_bump: rebuilding the original inputs"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/wallet/mod.rs#L1547-L1603"
  - pin: "PIN-R1-net-wallet"
    path: "src/wallet/mod.rs"
    blob: "4c8fa002cf9702d5083f42ec304a3e9823705ce6"
    lines: "1316-1330"
    symbol: "Wallet::create_tx: required and optional UTXO sets"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/wallet/mod.rs#L1316-L1330"
  - pin: "PIN-R1-net-wallet"
    path: "src/wallet/mod.rs"
    blob: "4c8fa002cf9702d5083f42ec304a3e9823705ce6"
    lines: "1870-1948"
    symbol: "Wallet::filter_utxos"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/wallet/mod.rs#L1870-L1948"
  - pin: "PIN-R1-net-wallet"
    path: "src/wallet/mod.rs"
    blob: "4c8fa002cf9702d5083f42ec304a3e9823705ce6"
    lines: "1814-1838"
    symbol: "Wallet::shrincs_keys"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/wallet/mod.rs#L1814-L1838"
  - pin: "PIN-R1-net-wallet"
    path: "src/p2mr/mod.rs"
    blob: "12f145413f5d8f2e7dcca5eb236260eee36381f1"
    lines: "120-127"
    symbol: "pqc_and_ecc_descriptor"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/p2mr/mod.rs#L120-L127"
links:
  - type: "part-of"
    target: "IMP-net-wallet"
  - type: "cites"
    target: "COD-net-wallet-input-weight-updates"
    note: "The builder call sites that pass the two parameters to this function."
  - type: "cites"
    target: "COD-net-wallet-signature-header"
    note: "Byte values of the signature-size constants that bound the estimate."
  - type: "cites"
    target: "COD-net-wallet-p2mr-inputs"
    note: "Leaf and key versions, including MrLeafVersion::Ecc as used by the predicate here."
  - type: "cites"
    target: "FND-021287"
    note: "Adjacent lines of the same function: that record is about the carried-forward fee, this one about the weight seeded at line 1564."
license: "MIT"
---

# Wallet: selecting a descriptor weight calculation

## What this location does

`Wallet::satisfaction_weight(keychain, shrincs_sig_size, p2mr_ecc_spend)`
(`src/wallet/mod.rs:1790-1812`) is a crate-private helper that returns the maximum weight of the
witness and `scriptSig` needed to spend an output of `keychain` (`:1786-1789`). It fetches the public
descriptor for the keychain (`:1796`) and then selects one of three calculations:

1. **ECC leaf shortcut** (`:1800-1805`). The `if let` matches the tuple `(p2mr_ecc_spend,
   descriptor)` against `(true, miniscript::Descriptor::Mr(mr))`, so it needs both the flag and an
   `mr()` descriptor. It then asks `mr.weight_to_satisfy_with_keys(0, |key| key.leaf_version() ==
   crate::p2mr::MrLeafVersion::Ecc)` and returns that weight if the call yields `Some`. On `None`,
   or for any other descriptor variant, execution falls through.
2. **Sized SHRINCS form** (`:1808`). With `shrincs_sig_size == Some(size)` the function calls
   `descriptor.max_weight_to_satisfy_with_shrincs_sig_size(size)`.
3. **Maximum form** (`:1809`). With `None` it calls `descriptor.max_weight_to_satisfy()`.

Both arms of the `match` are unwrapped by `.expect("descriptor should be satisfiable")` (`:1811`).

Two properties of the selection matter for anything built on it. First, the shortcut returns *before*
the `match`, so whenever it is taken the size estimate is not read at all. Second, it is reached only
for `Descriptor::Mr`: a `tr()` descriptor falls straight through to the `match` however the flag is
set, which matches the builder note at `src/wallet/tx_builder.rs:757-760` that the flag selects the
cheapest ECC leaf and leaves outputs without such a leaf unaffected. The neighbouring
`Wallet::shrincs_keys` matches `Descriptor::Tr` instead (`:1824`), so the two functions in this region
of the file accept different descriptor variants; assessing that difference is outside the scope of
this entry.

The three callers inside `src/wallet/mod.rs`:

| Caller | Arguments | Citation |
|---|---|---|
| `build_fee_bump`, rebuilding a local input of the replaced transaction | `(keychain, None, false)` — the defaults, whatever the resulting builder is later told | `:1563-1573` |
| `filter_utxos`, weighting an optional (auto-selected) local UTXO | `(utxo.keychain, params.shrincs_sig_size, params.p2mr_ecc_spend)` | `:1938-1943` |
| `TxBuilder::add_utxos`, `shrincs_signature_size`, `p2mr_ecc_spend` | the parameter pair as it stands at the call | `src/wallet/tx_builder.rs:418-422`, `:743-747`, `:771-775` |

At build time `Wallet::create_tx` (`:1156`) takes the required set as a clone of the builder's cached
entries and computes the optional set fresh through `filter_utxos` (`:1318-1330`, the call at
`:1321`). So an optional local UTXO is always weighed from the final parameter pair, and only the
manually added entries described in `COD-net-wallet-input-weight-updates` carry a weight that the two
setters have to refresh. A unit test at `:3696-3705` asserts that the default path equals
`public_descriptor(keychain).max_weight_to_satisfy()`. The foreign branch of `build_fee_bump`
bypasses this function entirely and measures the existing input instead (`:1586-1589`).

## Table of units

| Quantity | Unit | Citation |
|---|---|---|
| `shrincs_sig_size` parameter | bytes, including the optional sighash type byte | `src/wallet/mod.rs:1788-1789`, `:1793`; `src/wallet/tx_builder.rs:718-720` |
| `p2mr_ecc_spend` parameter | boolean, not a size | `src/wallet/mod.rs:1794` |
| return value | weight units (`bitcoin::Weight`) | `src/wallet/mod.rs:1786`, `:1795` |
| `max_weight_to_satisfy()`, `max_weight_to_satisfy_with_shrincs_sig_size(size)`, `weight_to_satisfy_with_keys(..)` | weight units; the byte-to-weight step is inside the miniscript dependency | `src/wallet/mod.rs:1801-1809` |
| weight of a foreign input in `build_fee_bump` | weight units: `scriptSig` bytes x 4 + witness bytes | `src/wallet/mod.rs:1586-1589` |
| vbytes | not computed here; a weight-unit figure divided by four gives vbytes | — |

`PIN-R1-net-wallet` lists no path of the miniscript dependency, so the bodies of the three descriptor
methods, and the meaning of the literal `0` passed as the first argument at `:1801`, are not
established from the pinned sources. The byte values that bound the estimate — a 5777-byte stateless
signature and stateful sizes between 548 and 4619 — are recorded in
`COD-net-wallet-signature-header`; `src/wallet/tx_builder.rs:722-724` states the 5778-byte default,
that is, the stateless size plus one sighash type byte.

## Worked example: all six operation orders

Fixed descriptor `D = mr({pk_mr(shrincs(SHRINCS)),pk_mr(p521(P521))})` from
`p2mr::pqc_and_ecc_descriptor` (`src/p2mr/mod.rs:120-127`), whose second leaf holds a P-521 key and
therefore satisfies the `MrLeafVersion::Ecc` predicate. Fixed size estimate `S = 549` bytes.
Operations: **A** = `add_utxo` for one local UTXO of `D`, **S** = `shrincs_signature_size(549)`,
**E** = `p2mr_ecc_spend()`. The table lists which branch of this function each call takes for that
input, by line.

| # | Order | Branches entered, in sequence | Final branch | Final calculation | Size estimate read for the final value? |
|---|---|---|---|---|---|
| 1 | A, S, E | `:1809` → `:1808` → `:1801` | `:1801` | `weight_to_satisfy_with_keys` | no |
| 2 | A, E, S | `:1809` → `:1801` → `:1801` | `:1801` | `weight_to_satisfy_with_keys` | no |
| 3 | S, A, E | `:1808` → `:1801` | `:1801` | `weight_to_satisfy_with_keys` | no |
| 4 | S, E, A | `:1801` | `:1801` | `weight_to_satisfy_with_keys` | no |
| 5 | E, A, S | `:1801` → `:1801` | `:1801` | `weight_to_satisfy_with_keys` | no |
| 6 | E, S, A | `:1801` | `:1801` | `weight_to_satisfy_with_keys` | no |

Orders 3 to 6 call this function fewer times because a setter that runs before `add_utxo` iterates an
empty list and only writes its parameter. Every order ends on the ECC shortcut, because after all
three calls the parameter pair is `(Some(549), true)` whatever the order, and each operation
recomputes from the pair as a whole. For this descriptor the 549-byte estimate therefore affects no
final weight; it is read only at the intermediate step of orders 1 and 3.

Two contrasts with the same three operations:

| Descriptor | Final branch in all six orders | Why |
|---|---|---|
| `mr({pk_mr(shrincs(S)),pk_mr(shrincs(S))})` (`p2mr::shrincs_descriptor`, `src/p2mr/mod.rs:138-144`) | `:1808` | the variant matches, but no key satisfies the ECC predicate, so the call yields `None` and execution falls through |
| `tr(...)` with a mux leaf of version `0xc2` | `:1808` | the tuple pattern at `:1800` requires `Descriptor::Mr`, so the shortcut is never entered |

In both contrasts the final weight is `max_weight_to_satisfy_with_shrincs_sig_size(549)` and the size
estimate does decide the final value.

## Relation to prior records

`FND-021287` is pinned at `src/wallet/mod.rs:1541-1545`, four lines above the local-input branch this
entry cites at `:1563-1573`. That record concerns the fee figures `build_fee_bump` carries forward;
this entry records, for the same rebuild, that the per-input weight is seeded from the default
parameter pair and that reaching it with an estimate requires a later builder call. Nothing here
extends or disputes the fee claim in `FND-021287`.

Scope: `PIN-R1-net-wallet` records the deployed `ab78e53` transcription. This entry describes weight
selection for fee estimation only; signing, finalisation and network behaviour are out of its scope,
and no spec-conformance claim is attached to it.
