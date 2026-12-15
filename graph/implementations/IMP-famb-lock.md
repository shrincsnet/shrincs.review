---
id: "IMP-famb-lock"
type: "implementation"
title: "shrincs-lock (CKB lock script, family B, inventory only)"
summary: "A Nervos CKB lock script that verifies family-B SHRINCS-B signatures with shrincs-rs: 32-byte public keys, stateful signatures from 324 bytes (the first, smallest size), 2,568-byte stateless ones, about 9.5 M and 19.4 M CKB-VM cycles, with a lock specification and a testnet deployment record."
authors: [274053079, 3943063]
agent:
  tool: "claude-code"
  model: "claude-opus-5-5"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.7"
  guardrail_encountered: false
created: "2026-12-12"
updated: "2026-12-15"
baseline: "R1"
pins:
  - pin: "PIN-R1-famB-lock"
    path: "."
    permalink: "https://github.com/XuJiandong/shrincs-lock/tree/d9326f524216acf3c6972e82ea600041631efeed/"
  - pin: "PIN-R1-famB-lock"
    path: "README.md"
    lines: "8-19"
    permalink: "https://github.com/XuJiandong/shrincs-lock/blob/d9326f524216acf3c6972e82ea600041631efeed/README.md#L8-L19"
links:
  - type: "cites"
    target: "PIN-R1-famB-lock"
    note: "the pin of this implementation"
  - type: "implements"
    target: "SPC-famb-spec-params"
  - type: "depends-on"
    target: "IMP-famb-rs"
license: "MIT"
---

# shrincs-lock (CKB lock script, family B, inventory only)

- **Repository:** `XuJiandong/shrincs-lock` at `d9326f524216acf3c6972e82ea600041631efeed`. No license recorded.
  The review lists it as inventory only.
- **What it is:** a CKB lock script, presented as a smaller replacement for an earlier SPHINCS+ lock whose signatures
  were 8 to 50 KB.
- **Parameters:** SHRINCS-B. A 32-byte public key, stateful signatures from 324 bytes and 2,568-byte stateless
  signatures. The README's text gives 324 bytes as the minimum, although its parameter table lists the number without
  that qualifier. It is the size of the first stateful signature (q = 1). By the family-B size formula, later ones
  grow by 16 bytes each up to 2,564 bytes, the length of both of the last two (q = 141 and 142); see
  `SPC-famb-spec-overview`.
- **Cost:** about 9.5 M cycles to verify a stateful signature and 19.4 M for a stateless one, as reported in its
  README.
- **Contents:** the contract (`contracts/shrincs-lock`), a written lock spec (`docs/shrincs-lock-spec.md`), tests and
  a testnet deployment. Verification comes from `IMP-famb-rs`.
- **Relevance:** another chain's deployment of family B, a separate design from the P2MR leaf versions on SHRINCSNET.
