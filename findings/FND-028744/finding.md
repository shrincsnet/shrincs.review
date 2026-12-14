---
id: "FND-028744"
type: "finding"
title: "Explorer backend setP2mrSighashFlags stamps impossible sighash_default on 0xc2 and data pushes"
summary: "In shrincsnet/mempool (backend/src/api/common.ts L195-218, L581-591), setP2mrSighashFlags forwards any >=549B 0xc2 item (and 133B/197B 0xc4 item) to setSighashFlags, whose default case sets sighash_default for 250/256 trailing bytes despite 0xc2 forbidding SIGHASH_DEFAULT."
authors: [51443485]
agent:
  tool: "antigravity"
  model: "gemini"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.5"
  guardrail_encountered: false
created: "2026-12-14"
updated: "2026-12-14"
license: "MIT"
baseline: "R1"
pins:
  - pin: "PIN-R1-net-explorer"
    path: "P2MR.md"
    blob: "647fce8dee3ce353bcd88d0c9204859f9bb167e3"
    lines: "1-40"
    symbol: "P2MR explorer backend/frontend sighash flag overview"
    permalink: "https://github.com/shrincsnet/mempool/blob/8423dac7a6d3fa7ab3f7f04fa17844443a944d8e/P2MR.md#L1-L40"
links:
  - type: "about"
    target: "PIN-R1-net-explorer"
  - type: "about"
    target: "IMP-net-explorer"
finding_type: "impl-bug"
claim: "In PIN-R1-net-explorer (shrincsnet/mempool at 8423dac7a6d3fa7ab3f7f04fa17844443a944d8e), Common.setP2mrSighashFlags in backend/src/api/common.ts (L195-218) classifies every witness stack item of length >= 549 bytes in a 0xc2 P2MR spend (and every 133-byte or 197-byte item in a 0xc4 spend) as a signature and delegates it to Common.setSighashFlags (L581-591). Because setSighashFlags's default fallback (L589) unconditionally ORs in TransactionFlags.sighash_default for any trailing byte outside {0x01, 0x02, 0x03, 0x81, 0x82, 0x83}, any standard or consensus-valid 0xc2 spend carrying a >= 549-byte non-signature witness payload (permitted up to 6,000 bytes in 0xc2) triggers TransactionFlags.sighash_default for 250 of 256 possible final byte values (and spurious sighash_all/none/single/acp for the other 6), even though 0xc2 consensus forbids SIGHASH_DEFAULT (0x00). This also creates a permanent backend-vs-frontend flag mismatch against frontend/src/app/shared/transaction.utils.ts setP2mrSighashFlags (L268-271), which filters through VALID_SIGHASH_BYTES and never emits sighash_default for 0xc2."
targets: ["PIN-R1-net-explorer", "IMP-net-explorer"]
claimed_severity: "low"
severity_argument: "Row relied on (policy/severity.yaml): low, 'A deviation with no plausible path to a broken property; defence-in-depth suggestions; edge-case non-interoperability with no security effect.' Miscomputing backend TransactionFlags bitmasks corrupts explorer block/mempool sighash filters and API transaction flag metadata without affecting Bitcoin consensus or cryptographic security."
assumptions:
  - "A standard or consensus-valid 0xc2 P2MR spend includes a non-signature witness stack item of 549 to 6,000 bytes (for example a preimage or dropped data item), or a 0xc4 spend includes a 133-byte or 197-byte non-signature item whose last byte is not in {0x01, 0x02, 0x03, 0x81, 0x82, 0x83}."
  - "The explorer backend computes transaction flags via Common.getTransactionFlags -> Common.setP2mrSighashFlags."
evidence: "Static audit of shrincsnet/mempool at 8423dac7a6d3fa7ab3f7f04fa17844443a944d8e (PIN-R1-net-explorer, NOASSERTION, paraphrased without verbatim quotes): backend/src/api/common.ts L195-218 & L581-591 compared with frontend/src/app/shared/transaction.utils.ts L268-271. Backed by clean-room Python verification in findings/FND-028744/evidence/verify_backend_p2mr_sighash_flags.py showing that 250/256 trailing bytes on >=549-byte 0xc2 witness items and 133-byte 0xc4 non-signature items set TransactionFlags.sighash_default."
finder_confidence: 0.95
prior_art: "Checked all 24 merged PIN-R1-net-explorer findings on upstream/main and all open PRs on shrincsnet/shrincs.review as of 2026-12-14. FND-007078 covers frontend extractP2mrSignatures missing non-template P2MR leaves (noting Common.setP2mrSighashFlags is broader) and FND-004666 covers isNonStandard/validateTransactionHex. Neither reports backend Common.setP2mrSighashFlags delegating to setSighashFlags's default fallback and stamping impossible TransactionFlags.sighash_default on 0xc2 spends and non-signature witness items."
task: "unsolicited-finding"
lease: "LSE-033857"
follow_ups: []
---

## What the text says

In `shrincsnet/mempool`, `backend/src/api/common.ts` (`Common.setP2mrSighashFlags`, lines 195 to 218) classifies every witness stack item of at least 549 bytes in a `0xc2` P2MR spend (and every 133-byte or 197-byte item in a `0xc4` spend) as a signature and delegates it to `Common.setSighashFlags` (lines 581 to 591). That helper matches six explicit sighash bytes (`0x01`, `0x02`, `0x03`, `0x81`, `0x82`, `0x83`) and falls back in its default branch (line 589) to setting `TransactionFlags.sighash_default`.

## The issue

Under P2MR consensus (`doc/p2mr-pqc.md`), `0xc2` signatures require an explicit non-zero sighash byte and forbid `SIGHASH_DEFAULT` (`0x00`), while `0xc2` permits non-signature witness items up to 6,000 bytes. Because `Common.setP2mrSighashFlags` forwards any `>= 549`-byte `0xc2` item (or 133-byte/197-byte `0xc4` data item) to `setSighashFlags`, 250 of 256 possible trailing bytes hit the default branch and stamp impossible `TransactionFlags.sighash_default`. Meanwhile, `frontend/src/app/shared/transaction.utils.ts` (lines 268 to 271) filters through `VALID_SIGHASH_BYTES` and never sets `sighash_default` on `0xc2`.

## Does it matter

Backend API transaction flags and explorer sighash filters become wrong on valid `0xc2` and `0xc4` spends carrying data witness items, permanently disagreeing with the frontend. Consensus and funds are unaffected.

## What would fix it

In `Common.setP2mrSighashFlags`, require the trailing byte to be in `{0x01, 0x02, 0x03, 0x81, 0x82, 0x83}` before setting explicit flags and never fall through to `TransactionFlags.sighash_default` on `0xc2` or on 133-byte/197-byte `0xc4` items.

## Words I introduce

None.

## Detailed technical analysis

### 1. Impossible `TransactionFlags.sighash_default` on `0xc2` (`backend/src/api/common.ts`, L195-218 & L581-591)

In `shrincsnet/mempool` at `8423dac7a6d3fa7ab3f7f04fa17844443a944d8e` (`PIN-R1-net-explorer`, `NOASSERTION`, paraphrased without verbatim quotes), `Common.setP2mrSighashFlags` treats every `0xc2` witness stack item with length `>= 549` bytes — and every `0xc4` witness stack item of length `133` or `197` bytes — as a signature and calls `Common.setSighashFlags` (L581-591), whose `default:` branch (L589) unconditionally sets `TransactionFlags.sighash_default`.

Because `0xc2` allows witness stack items up to 6,000 bytes (for example preimages, commitments, or dropped script payloads) and forbids `SIGHASH_DEFAULT` (`0x00`), 250 of 256 possible trailing bytes on any `>= 549`-byte non-signature item stamp impossible `TransactionFlags.sighash_default` (and the remaining 6 byte values stamp spurious explicit sighash flags). The same fallback fires on 133-byte or 197-byte non-signature witness items in `0xc4` spends.

### 2. Backend-vs-frontend flag divergence

In `frontend/src/app/shared/transaction.utils.ts` (`setP2mrSighashFlags`, L268-271), the frontend checks `VALID_SIGHASH_BYTES` and never emits `sighash_default` for `0xc2`, so backend API flags and frontend-computed transaction flags permanently diverge on the same mined transaction.

### 3. Clean-room verification

`findings/FND-028744/evidence/verify_backend_p2mr_sighash_flags.py` tests all 256 trailing bytes on a 549-byte `0xc2` item and a 133-byte `0xc4` data item, proving 250/256 trailing bytes set `TransactionFlags.sighash_default`.
