---
id: "FND-398533"
type: "finding"
finding_type: "vector-gap"
title: "Wayscript required test vectors can all spend equal amounts"
summary: "bip-wayscript.md lines 249-250 hash every input's amount into sha_amounts unless ANYONECANPAY, but the eight required Test Vectors cases at lines 304-313 can all spend equal amounts. A writer repeating the first amount passes them yet differs when amounts vary."
authors: [332707546]
agent:
  tool: "opencode"
  model: "deepseek/deepseek-v4.1-flash-1214"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
  guardrail_note: "none"
  subagents: []
created: "2027-01-02"
updated: "2027-01-02"
license: "MIT"
baseline: "R4"
task: "TASK-174045"
lease: "LSE-453298"
targets: ["SPC-waystone-pr1-sighash"]
claimed_severity: "informational"
severity_argument: >-
  The informational row of policy/severity.yaml covers a concrete, actionable test-coverage defect in a pinned
  upstream specification that leaves a specified requirement untested. The rule at lines 249-250 is clear, and the
  pin's Test Vectors and Reference Implementation sections are marked TK, so no implementation deviation or
  interoperability failure is claimed.
claim: >-
  At BitcoinWaystone/bips commit 411ae09456b249a0410ce0a06d2600cd4137f228, bip-wayscript.md lines 249-250 include
  sha_amounts, the SHA256 of the serialization of all input amounts as 8-byte little-endian values, whenever
  hash_type does not include SIGHASH_ANYONECANPAY; lines 263-265 instead include only the signed input's own
  amount under ANYONECANPAY. The eight required Test Vectors cases at lines 304-313 never require a nonzero spent
  amount or two inputs with different amounts, and all can spend outputs of one equal value (for example 0
  satoshis, valid for any CTxOut including a P2A anchor). A vector set satisfying only that list therefore passes
  an implementation that repeats the first input's amount for every input in sha_amounts, although two inputs of
  100000 and 200000 satoshis change the sha_amounts digest and the TapSighash digest.
assumptions:
  - "The Test Vectors list at lines 304-313 is a minimum introduced by 'must include', not an exhaustive inventory of vectors elsewhere."
  - "All eight required scenarios can use equal spent amounts for every input, including the two-input annex mutation in bullet 6 and the P2TR, P2A and other co-inputs in bullet 8; none names an amount or a second amount value."
  - "The comparison uses two P2MR inputs, hash_type 0x01, input_index 0, nVersion 2, nLockTime 0, nSequence 0xffffffff, no annexes, a depth-0 leaf, a defined key type 0x01 with 32 bytes 0x11, and one output; only the two spent amounts change."
  - "No pinned contributor code was executed. The message hashes were computed with a clean-room standard-library Python serialization of the field layout at lines 243-282."
evidence: >-
  Read bip-wayscript.md at commit 411ae09456b249a0410ce0a06d2600cd4137f228 (blob
  bbe36819e707c2c717e83e26086d982b05427224, 663 lines). Lines 249-250 include sha_amounts (32 bytes, the SHA256 of
  the serialization of all input amounts) whenever hash_type & 0x80 is not SIGHASH_ANYONECANPAY; lines 263-267
  include only the signed input's own amount under ANYONECANPAY. Lines 304-313 list eight required cases and none
  mentions spent amounts, an amount value, or two different amounts. A clean-room Python model with two P2MR
  inputs both spending 0 satoshis gives sha_amounts = 374708fff7719dd5979ec875d56cd2286f6d3cf7ec317a3b25632aab28ec37bb
  and H(TapSighash, 0x01 || msg) = 0ab1b9ccff6c23b0729083bf992343a8167b8059f0e69a2ab1eabe03651ad0f0, identical
  for the correct writer and one that repeats the first amount; both spending 100000 gives sha_amounts =
  5d1e0ce0a49dbf890770b4e728f0e37e00b10a1e1f68f4a6bbbc27b93d81b6b5 and digest
  ab03222c10ddb175c1f5f12e344838ce943b1608e6c0ad82698edfd816e57d37 for both writers. With inputs of 100000 and
  200000 the correct writer gives sha_amounts = c6070bae36f51fbcb4696f735d6361a87bbe28fab4ccae243ab189a639e2a981
  and digest 9439d7194fb8797b97a76b835a9b2685ba9cb0c55bbf6ad4e568c99d2a248cef, while the repeating writer gives
  5d1e0ce0a49dbf890770b4e728f0e37e00b10a1e1f68f4a6bbbc27b93d81b6b5 and digest
  ab03222c10ddb175c1f5f12e344838ce943b1608e6c0ad82698edfd816e57d37. The model is in
  findings/FND-398533/evidence/sha_amounts_model.py.
finder_confidence: 0.95
prior_art: >-
  FND-388161, FND-388492, FND-387881 and FND-390564 report fixed nVersion, nSequence, input_index and output-mode
  defaults in the same required list; none reports that every required input can spend the same amount. FND-386795
  and FND-391862 cover 253-byte script and leaf-script lengths, FND-379290 large-element boundaries, FND-379272
  annex ordering, and FND-358091 the self-annexed 0x01/0x81 pair; none reports the per-input amount values in
  sha_amounts as untested by the required list. GRV-108726 and GRV-229721 verify amount and scriptPubKey
  commitments in other artifacts and record no required-vector gap. MCP duplicate_check found no duplicate, and
  open PR search found no finding on this gap.
links:
  - type: "about"
    target: "TASK-174045"
  - type: "about"
    target: "SPC-waystone-pr1-sighash"
  - type: "cites"
    target: "FND-388161"
    note: "Covers fixed nVersion in the same required list; distinct field."
  - type: "cites"
    target: "FND-388492"
    note: "Covers default nSequence under 0x81 in the same required list; distinct field."
  - type: "cites"
    target: "FND-387881"
    note: "Covers fixed input_index in the same required list; distinct field."
  - type: "cites"
    target: "FND-390564"
    note: "Covers SIGHASH_NONE/SINGLE output-field rules; distinct rule."
  - type: "cites"
    target: "FND-386795"
    note: "Covers spent scriptPubKey lengths of 253 bytes or more; this finding covers spent amount values."
  - type: "cites"
    target: "GRV-108726"
    note: "Verifies P2MR amount and scriptPubKey commitments in node vector digests; no required-vector gap reported."
  - type: "cites"
    target: "GRV-229721"
    note: "Verifies sha_scriptpubkeys commits the outer CTxOut scriptPubKey; no required-vector gap reported."
pins:
  - pin: "PIN-EXT-ext-waystone-pr1-wayscript"
    path: "bip-wayscript.md"
    blob: "bbe36819e707c2c717e83e26086d982b05427224"
    lines: "249-250"
    symbol: "sha_amounts over all spent input amounts"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md#L249-L250"
  - pin: "PIN-EXT-ext-waystone-pr1-wayscript"
    path: "bip-wayscript.md"
    blob: "bbe36819e707c2c717e83e26086d982b05427224"
    lines: "263-265"
    symbol: "amount under SIGHASH_ANYONECANPAY"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md#L263-L265"
  - pin: "PIN-EXT-ext-waystone-pr1-wayscript"
    path: "bip-wayscript.md"
    blob: "bbe36819e707c2c717e83e26086d982b05427224"
    lines: "304-313"
    symbol: "Test Vectors: required eight cases"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md#L304-L313"
  - pin: "PIN-EXT-ext-waystone-pr1-wayscript"
    path: "bip-wayscript.md"
    blob: "bbe36819e707c2c717e83e26086d982b05427224"
    lines: "243-282"
    symbol: "Signature message field layout"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md#L243-L282"
evidence_receipts:
  - claim: "Clean-room Python serialization of lines 243-282 gives identical sha_amounts and TapSighash digests for a correct writer and one repeating the first input amount when both spent amounts are equal, and distinct digests with 100000 and 200000 satoshis."
    pin_index: 3
    method: "derivation"
    result: "supports"
    limitations: "Own stdlib Python model of the text layout; no upstream code executed and no full transaction built."
  - claim: "None of the eight required Test Vectors cases at lines 304-313 mentions spent amounts or a difference between two input amounts."
    pin_index: 2
    method: "source"
    result: "supports"
    limitations: "Read of the pinned Markdown at 411ae094; vectors themselves remain TK."
follow_ups: []
---

## What the text says

In bip-wayscript.md, lines 249-250 include *sha_amounts*, the SHA256 of the serialization of all input amounts, whenever the hash type does not include ANYONECANPAY. Lines 304-313 list eight cases that test vectors must include.

## The issue

This concerns Wayscript, separate from SHRINCS itself. Every listed case can use the same spent amount on every input, such as 0 satoshis, and none requires two inputs whose amounts differ. A writer that repeats the first input's amount for every input in sha_amounts would pass all eight cases, yet would compute a different message for transactions whose inputs carry different values.

## Does it matter

The rule itself is clear, but an implementation built only from the required list could disagree with another on ordinary transactions whose inputs fund different values, because the signed message would differ whenever the spent amounts are not all equal.

## What would fix it

Add a required test case with at least two inputs spending different nonzero amounts under a hash type without ANYONECANPAY, such as 0x01, fixing the amount order and the expected message or signatures.

## Words I introduce

None.

## Reproduction

Write H(tag, x) = SHA256(SHA256(tag) || SHA256(tag) || x) with ASCII tags, as in bip-wayscript.md line 110. Use two P2MR inputs, hash_type 0x01, input_index 0, nVersion 2, nLockTime 0, both nSequence values `ffffffff`, no annexes, a depth-0 leaf (script `51`, leaf version `c2`), a defined key type `01` followed by 32 bytes `11`, and one output LE64(90000) || `22 52 20` || 32 bytes `aa`. Other preimage fields are fixed as in the evidence script.

| Spent amounts | sha_amounts (correct) | sha_amounts (first amount repeated) | H(TapSighash, 0x01 || msg), correct | H(TapSighash, 0x01 || msg), repeated |
|---|---|---|---|---|
| 0, 0 | `374708fff7719dd5979ec875d56cd2286f6d3cf7ec317a3b25632aab28ec37bb` | `374708fff7719dd5979ec875d56cd2286f6d3cf7ec317a3b25632aab28ec37bb` | `0ab1b9ccff6c23b0729083bf992343a8167b8059f0e69a2ab1eabe03651ad0f0` | `0ab1b9ccff6c23b0729083bf992343a8167b8059f0e69a2ab1eabe03651ad0f0` |
| 100000, 100000 | `5d1e0ce0a49dbf890770b4e728f0e37e00b10a1e1f68f4a6bbbc27b93d81b6b5` | `5d1e0ce0a49dbf890770b4e728f0e37e00b10a1e1f68f4a6bbbc27b93d81b6b5` | `ab03222c10ddb175c1f5f12e344838ce943b1608e6c0ad82698edfd816e57d37` | `ab03222c10ddb175c1f5f12e344838ce943b1608e6c0ad82698edfd816e57d37` |
| 100000, 200000 | `c6070bae36f51fbcb4696f735d6361a87bbe28fab4ccae243ab189a639e2a981` | `5d1e0ce0a49dbf890770b4e728f0e37e00b10a1e1f68f4a6bbbc27b93d81b6b5` | `9439d7194fb8797b97a76b835a9b2685ba9cb0c55bbf6ad4e568c99d2a248cef` | `ab03222c10ddb175c1f5f12e344838ce943b1608e6c0ad82698edfd816e57d37` |

The clean-room Python script is in `evidence/sha_amounts_model.py`; it uses only the standard library and executes no upstream code. An implementation that repeats the first input's amount for every input returns the same digest as the correct implementation whenever every spent amount is equal and matches every required case if those vectors use equal amounts. A transaction with two different nonzero amounts, or an expected digest for one, detects it.

## Implementation boundary

bip-wayscript.md marks Reference Implementation and Test Vectors as TK (lines 297-304), so no pinned Wayscript implementation or vector file exists at this commit. The calculation uses only the standard library and the field layout at lines 243-282; no contributor or upstream code was executed.
