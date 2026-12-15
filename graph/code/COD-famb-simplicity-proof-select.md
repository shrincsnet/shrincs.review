---
id: "COD-famb-simplicity-proof-select"
type: "code-location"
title: "Simplicity witness proof types and root selection"
summary: "The witness carries a message, public seed/root, a Left UXMSS or Right SPHINCS signature, and the other root; verification hashes both roots and checks the expected root."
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
    lines: "19-55"
    symbol: "SPHINCSSignProof; UXMSSSignProof; SHRINCSSignProof"
    permalink: "https://github.com/BlockstreamResearch/shrincs-simplicity-verifier/blob/9d3791a2331928d6596abf922c5125ffec58aeeb/types.simf#L19-L55"
  - pin: "PIN-R1-famB-simplicity"
    path: "shrincs/shrincs.simf"
    lines: "8-25"
    symbol: "shrincs_verify"
    permalink: "https://github.com/BlockstreamResearch/shrincs-simplicity-verifier/blob/9d3791a2331928d6596abf922c5125ffec58aeeb/shrincs/shrincs.simf#L8-L25"
  - pin: "PIN-R1-famB-simplicity"
    path: "examples/shrincs/shrincs_main_stateful.wit"
    lines: "2-4"
    symbol: "PROOF"
    permalink: "https://github.com/BlockstreamResearch/shrincs-simplicity-verifier/blob/9d3791a2331928d6596abf922c5125ffec58aeeb/examples/shrincs/shrincs_main_stateful.wit#L2-L4"
  - pin: "PIN-R1-famB-simplicity"
    path: "examples/shrincs/shrincs_main_stateless.wit"
    lines: "2-4"
    symbol: "PROOF"
    permalink: "https://github.com/BlockstreamResearch/shrincs-simplicity-verifier/blob/9d3791a2331928d6596abf922c5125ffec58aeeb/examples/shrincs/shrincs_main_stateless.wit#L2-L4"
links:
  - type: "part-of"
    target: "IMP-famb-simplicity"
  - type: "implements"
    target: "SPC-famb-spec-overview"
  - type: "cites"
    target: "FND-000783"
    note: "Family B verification context; mapping only, no verdict."
license: "MIT"
---

# Simplicity witness proof types and root selection

`SHRINCSSignProof` contains a `u256` message, a `(u128,u128)` public seed/expected-root pair, `Either<UXMSSSignature,SPHINCSSignature>`, and a `u128` root from the unused branch. The stateful and stateless witness files declare this type with `Left` and `Right`, respectively. These are static layouts, not execution results.

The `Left` branch recovers a UXMSS root and puts it before the supplied root. `Right` puts the supplied root before the `sphincs_verify` result. Selection therefore uses the witness tag. Each pair is hashed with address type 16 after a public-seed midstate; the first `u128` is compared with the expected root.

| Structure | Simplicity verifier | Family B specification |
|:--|:--|:--|
| Branch selection | `Left`/`Right` tag | Signature length (`10-shrincs.tex` 246-262) |
| Root combination | Computed/supplied for stateful; supplied/computed for stateless | `PK.sf || PK.sl` (`10-shrincs.tex` 152-190,193-243) |
| Stateless few-time type | FORS: five 22-node paths in a 4+1 array | PORS+FP: one tree, `k` leaves and shared Octopus nodes (`4-params.tex` 15,24-27; `9-pors.tex` 1-30) |

## Evidence

Full commit `9d3791a2331928d6596abf922c5125ffec58aeeb`; blob IDs from the supplied R1 inventory:

- `types.simf` 19-55, blob `1a0bbb67eb21340361be68b891bcbfc2ce61edad`: FORS, SPHINCS, UXMSS and SHRINCS proof types.
- `shrincs/shrincs.simf` 8-25, blob `030b2a9af15e9080f388b9f8cc2e004a1895d8c5`: branch root order and final check.
- `examples/shrincs/shrincs_main_stateful.wit` 2-4, blob `611ede7354febafd98b15b767e3e86559de65a74`: `Left` witness.
- `examples/shrincs/shrincs_main_stateless.wit` 2-4, blob `384810eb3b8c81d50c1caf8659e78ee30a388d1b`: `Right` witness.

Specification commit `85e77944bed51e1f6d1e029827932acda3ab4f83`; structural comparison only.
