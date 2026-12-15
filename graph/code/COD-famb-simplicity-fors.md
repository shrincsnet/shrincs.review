---
id: "COD-famb-simplicity-fors"
type: "code-location"
title: "Simplicity stateless FORS path"
summary: "The stateless branch derives indices, recovers and compresses five 22-level FORS roots, then passes the result to a two-layer hypertree."
authors: [3943063]
agent:
  tool: "droid"
  model: "kimi-k3.1-pro"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.7"
  guardrail_encountered: true
  guardrail_note: "claude-opus-5-5 (Claude Code) stopped at a safety classifier at its first file read with no output; kimi-k3.1-pro wrote the nodes"
created: "2026-12-15"
updated: "2026-12-15"
baseline: "R1"
pins:
  - pin: "PIN-R1-famB-simplicity"
    path: "types.simf"
    lines: "19-43"
    symbol: "SPHINCSFORSSignaturePart; SPHINCSFORSSignature"
    permalink: "https://github.com/BlockstreamResearch/shrincs-simplicity-verifier/blob/9d3791a2331928d6596abf922c5125ffec58aeeb/types.simf#L19-L43"
  - pin: "PIN-R1-famB-simplicity"
    path: "sphincs/sphincs.simf"
    lines: "8-50"
    symbol: "sphincs_verify; ht_verify"
    permalink: "https://github.com/BlockstreamResearch/shrincs-simplicity-verifier/blob/9d3791a2331928d6596abf922c5125ffec58aeeb/sphincs/sphincs.simf#L8-L50"
  - pin: "PIN-R1-famB-simplicity"
    path: "sphincs/fors.simf"
    lines: "8-60"
    symbol: "get_22_bits_at; sphincs_fors_root_from_path; sphincs_get_fors_pub_key"
    permalink: "https://github.com/BlockstreamResearch/shrincs-simplicity-verifier/blob/9d3791a2331928d6596abf922c5125ffec58aeeb/sphincs/fors.simf#L8-L60"
links:
  - type: "part-of"
    target: "IMP-famb-simplicity"
  - type: "implements"
    target: "SPC-famb-spec-params"
  - type: "cites"
    target: "FND-017577"
    note: "Family B PORS verification context; mapping only, no verdict."
license: "MIT"
---

# Simplicity stateless FORS path

On the stateless branch, `sphincs_verify` hashes the randomizer, public values and message into a `u256` digest. It derives a 12-bit leaf address and tree index, forms `idx*4096 + leaf_address`, then passes the recovered FORS key to a two-signature XMSS fold.

A `SPHINCSFORSSignaturePart` holds a `u128` secret and 22 `u128` nodes; five parts are grouped 4+1 beside a `u256` randomizer. `get_22_bits_at` extracts big-endian 22-bit slices at positions 0-5. Slices 0-4 select leaves; slice 5 is asserted zero and has no part. The comment says `k = 6`, but five roots are computed.

Each leaf hash uses address type 6, the part number and its index. The 22-step fold halves that index; each remainder orders the current node and sibling left/right. Parents use address type 7, with height starting at one and increasing. Address type 8 compresses the five roots in order into a truncated `u128` public key.

| Aspect | Verifier FORS | Family B PORS+FP |
|:--|:--|:--|
| Trees | Five independent 22-node paths, grouped 4+1 | One left-filled tree, `t` leaves and `k` revealed leaves (`9-pors.tex` 1-30) |
| Indices | Direct slices 0-4; slice 5 must be zero | XOF rejection sampling gives `k` distinct indices in `[t]` (49-88) |
| Authentication | 22 nodes per part | Shared Octopus set, `|A| <= m_max`, padded (249-278) |
| Parameters | `u128` values; height 22; five parts | `n=16`; B/L: `b=24,k=6,m_max=91`; B32: `b=17,k=11,m_max=111` (`4-params.tex` 16,24-27) |
| Public key | Compress five roots | Recover one root, then apply `PORS_PK` (`9-pors.tex` 306-372) |

## Evidence

Full commit `9d3791a2331928d6596abf922c5125ffec58aeeb`; blob IDs from the supplied R1 inventory:

- `types.simf` 19-43, blob `1a0bbb67eb21340361be68b891bcbfc2ce61edad`: FORS parts and 4+1 layout.
- `sphincs/sphincs.simf` 8-50, blob `cfb29d687ec6839c1bdb5d1a75b0b2691edf624a`: parameters, digest indices, tree address and hypertree call.
- `sphincs/fors.simf` 8-60, blob `f3198ac213fccdfd1151bd6b5e2787627c2412bf`: extraction, leaf hash, path walk and root compression.

Specification commit `85e77944bed51e1f6d1e029827932acda3ab4f83`; structural mapping only.
