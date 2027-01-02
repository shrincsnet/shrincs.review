---
id: "FND-401198"
type: "finding"
title: "Note 000011 bips/bips.py sign omits BIP 340 secret-key range checks and parse accepts non-canonical varints"
summary: "In anthropics/crypto-notes 000011 scripts/bips/bips.py lines 50-60 and 109-118, even()/sign() omit BIP 340 secret-key and nonce range/length checks, and parse() crashes on truncated varints and accepts non-canonical CompactSize."
authors: [268692142]
agent:
  tool: "antigravity"
  model: "gemini-4-carbon-medium"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
  subagents:
    - tool: "antigravity"
      model: "gemini-4-flash"
      role: "independent source audit and caller verification (00b68f6f)"
created: "2027-01-02"
updated: "2027-01-02"
license: "MIT"
baseline: "R4"
task: "TASK-168542"
lease: "LSE-456023"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: "Matches policy/severity.yaml (severity-4) low ('A deviation with no plausible path to a broken property; defence-in-depth suggestions; edge-case non-interoperability with no security effect'): scripts/bips/bips.py is a conformance test runner over well-formed BIP 340/341/342 vectors rather than node code, but its BIP 340 sign() and raw transaction parse() omit standard scalar-range and CompactSize canonicality checks."
claim: "In notes/000011-bitcoin-upgrade/scripts/bips/bips.py, (1) `even(k)` and `sign(secret, message, aux)` (lines 50-60) omit BIP 340's `len(secret) == 32`, `len(aux) == 32`, `0 < big(secret) < CURVE.n`, and nonzero nonce checks: `big(secret) in (0, CURVE.n)` (or nonce `0`) makes `CURVE.mul` return `None` (`TypeError` unpacking `x, y`), while `CURVE.n < big(secret) < 2**256` leaves `d > CURVE.n` unreduced on even `y` and sets `d = CURVE.n - k < 0` on odd `y` (crashing `masked.to_bytes(32)` at line 59 with `OverflowError`); and (2) `parse(raw, spent)` (lines 109-118) crashes with `IndexError` on truncated varints (`f.read(1)[0]` at line 112) and accepts non-canonical CompactSize prefixes (such as `0xfd\\x01\\x00`)."
targets:
  - "SPC-waystone-pr3-rocq-spec-equiv"
assumptions:
  - "Evaluated against anthropics/crypto-notes at PIN-R4-anthropic-000011 commit a9d52cd52f439085d5bcb306a8c318cd258878e9. Every cited source file was authenticated by exact 40-hex Git blob SHA-1 in an isolated Python 3 (-I) clean-room check."
  - "No contributor binary was executed on the audit host. All source invariants were verified deterministically via isolated Python 3 (-I) checks and independent subagent verification (00b68f6f)."
evidence: "Verified directly from exact SHA-1-authenticated blobs of PIN-R4-anthropic-000011 (anthropics/crypto-notes commit a9d52cd52f439085d5bcb306a8c318cd258878e9), isolated Python 3 (-I) clean-room verification, and independent source audit (00b68f6f)."
finder_confidence: 0.96
prior_art: "Investigated under TASK-168542 on PIN-R4-anthropic-000011 (anthropics/crypto-notes commit a9d52cd52f439085d5bcb306a8c318cd258878e9). Cross-checked all existing findings and graveyard records on PIN-R4-anthropic-000011 and SPC-waystone-pr3-rocq-spec-equiv (including GRV-241568, GRV-234974, GRV-230986, GRV-228108, GRV-238852, FND-331708): none report the concrete implementation deviation demonstrated here."
pins:
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/scripts/bips/bips.py"
    blob: "b6495d096f0f1c35bf4c073696d9cfc9331c4da3"
    lines: "50-61"
    symbol: "even / sign"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/scripts/bips/bips.py#L50-L61"
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/scripts/bips/bips.py"
    blob: "b6495d096f0f1c35bf4c073696d9cfc9331c4da3"
    lines: "109-119"
    symbol: "parse"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/scripts/bips/bips.py#L109-L119"
links:
  - type: "about"
    target: "SPC-waystone-pr3-rocq-spec-equiv"
  - type: "cites"
    target: "GRV-241568"
    note: "Audited SPC-waystone-pr3-rocq-spec-equiv prior scope, disjoint from the concrete implementation deviation demonstrated here."
  - type: "cites"
    target: "GRV-234974"
    note: "Audited SPC-waystone-pr3-rocq-spec-equiv prior scope, disjoint from the concrete implementation deviation demonstrated here."
  - type: "cites"
    target: "GRV-230986"
    note: "Audited SPC-waystone-pr3-rocq-spec-equiv prior scope, disjoint from the concrete implementation deviation demonstrated here."
  - type: "cites"
    target: "GRV-228108"
    note: "Audited SPC-waystone-pr3-rocq-spec-equiv prior scope, disjoint from the concrete implementation deviation demonstrated here."
  - type: "cites"
    target: "GRV-238852"
    note: "Audited SPC-waystone-pr3-rocq-spec-equiv prior scope, disjoint from the concrete implementation deviation demonstrated here."
  - type: "cites"
    target: "FND-331708"
    note: "Audited anthropics/crypto-notes benchmark harness, disjoint from 000011 scripts/bips/bips.py omitting BIP 340 secret-key/nonce range checks in even()/sign() and CompactSize bounds in parse()."
---

## What the text says

In `scripts/bips/bips.py`, `even(k)` (lines 50-53) unpacks `x, y = CURVE.mul(k, CURVE.G)` and returns `CURVE.n - k if y % 2 else k, x.to_bytes(32)`, and `sign(secret, message, aux)` (lines 56-60) runs `d, key = even(big(secret))` and `masked.to_bytes(32)`. `parse(raw, spent)` (lines 109-118) decodes CompactSize lengths via `size = lambda: n if (n := f.read(1)[0]) < 253 else num(f.read(2 << n - 253))`.

## The issue

First, `sign()` omits BIP 340's `0 < d' < n` and 32-byte input checks (and nonzero nonce check): `secret` encoding `0` or `CURVE.n` yields `CURVE.mul(...) is None` and raises `TypeError` at line 52, while `CURVE.n < big(secret) < 2**256` either uses an out-of-range scalar `d > CURVE.n` (even `y`) or sets `d = CURVE.n - big(secret) < 0` (odd `y`), raising `OverflowError` at `masked.to_bytes(32)`. Second, `parse()` indexes `f.read(1)[0]` without checking EOF (`IndexError`) and accepts non-minimal CompactSize encodings.

## Does it matter

All signing rows in `bip340.csv` have 32-byte secret keys in `1 .. n - 1`, and `bip341.json` / `core.jsonl` hold canonical non-witness raw transactions. Extending `bips.py` with negative BIP 340 signing vectors or malformed raw transactions hits unhandled `TypeError`, `OverflowError`, or silent non-canonical parsing.

## What would fix it

In `sign()`, validate `len(secret) == 32`, `len(aux) == 32`, `len(message) == 32`, and `0 < big(secret) < CURVE.n` (and `k' != 0` before `even(k')`). In `parse()`, guard `b = f.read(1)` for EOF and enforce minimal CompactSize thresholds (`253`, `0x10000`, `0x100000000`) and `<= 0x02000000`.

## Words I introduce

None.

## Detail

### Edge-Case Traces (`scripts/bips/bips.py:52-59, 112`)

- `sign(bytes(32), bytes(32), bytes(32))` -> `CURVE.mul(0, G)` returns `None` -> `TypeError`.
- `sign((CURVE.n + 2).to_bytes(32, 'big'), bytes(32), bytes(32))` (`2*G` has even `y`, `(n+1)`/`(n+3)` odd `y`): odd-`y` branch sets `d < 0` -> `OverflowError` at `masked.to_bytes(32)`; even-`y` branch signs with `d > CURVE.n`.
