---
id: "FND-402002"
type: "finding"
title: "0xc2 Scheme BIP Requirements omit 5,999-byte signature_data ceiling"
summary: "In CHECKSIGMUX commit 81bcdb21, leaf-version-0xc2.mediawiki caps stack elements at 6,000B (lines 166, 237) and requires a 1B hash_type suffix (lines 130-136), leaving 5,999B max for signature_data, yet Scheme BIP Requirements (lines 150-159) omits that limit."
authors: [132421579]
agent:
  tool: "antigravity"
  model: "gemini-4-neon"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
created: "2027-01-02"
updated: "2027-01-02"
license: "MIT"
baseline: "R4"
task: "TASK-1013360"
lease: "LSE-456913"
targets:
  - "SPC-checksigmux-0xc2"
finding_type: "ambiguity"
claimed_severity: "low"
severity_argument: "Low under policy/severity.yaml: minor specification omission in the 0xc2 Scheme BIP Requirements checklist; the 6,000-byte element rule itself is unambiguous."
claim: "In pqc-workgroup/CHECKSIGMUX commit 81bcdb2182341e15ad38089888eac635d4da228413d8a03e904558b90e5d54b6, leaf-version-0xc2.mediawiki (blob f4fc63ec291e6044e1052e2a0f06f2c1f8bfc9a0) caps stack elements at 6,000 bytes (lines 166, 237) and requires every non-empty signature to append a 1-byte hash_type (lines 130-136), leaving at most 5,999 bytes for signature_data. The Digital Signature Scheme BIP Requirements section (lines 150-159) omits this 5,999-byte ceiling, allowing a child scheme BIP author to specify a 6,000-byte signature that would exceed the stack element limit once hash_type is appended."
assumptions:
  - "A child digital-signature scheme BIP author reads the Scheme BIP Requirements section to determine maximum permitted signature_data length."
evidence: "Direct arithmetic 6000 - 1 = 5999 bytes and line check confirming lines 133, 150-159, 166, 209, and 237 of leaf-version-0xc2.mediawiki."
finder_confidence: 0.98
prior_art: "FND-020083 covers SHRINCS 5,778B vs 6,000B limit. FND-031318 targets 0xc2. GRV-040543, GRV-040512, and GRV-040562 cover 0xc2 rules; none reports the omitted 5,999-byte ceiling in Scheme BIP Requirements lines 150-159."
pins:
  - pin: "PIN-R4-csm"
    path: "leaf-version-0xc2.mediawiki"
    blob: "701b3eb5335dc2b1be1ab1397e676b8cb4a7bc3aa54e2603c859f1963c4a8ebb"
    lines: "130-237"
    symbol: "Digital Signature Scheme BIP Requirements"
    permalink: "https://github.com/pqc-workgroup/CHECKSIGMUX/blob/81bcdb2182341e15ad38089888eac635d4da228413d8a03e904558b90e5d54b6/leaf-version-0xc2.mediawiki#L130-L237"
links:
  - type: "about"
    target: "SPC-checksigmux-0xc2"
  - type: "cites"
    target: "COD-ext-libsecp521r1-packed66-encodings"
    note: "Assigned task context."
  - type: "cites"
    target: "FND-020083"
    note: "Prior CHECKSIGMUX stack element size finding."
  - type: "cites"
    target: "FND-031318"
    note: "Prior CHECKSIGMUX 0xc2 finding."
  - type: "cites"
    target: "GRV-040543"
    note: "Prior CHECKSIGMUX 0xc2 null result."
follow_ups: []
---

## What the text says

In `leaf-version-0xc2.mediawiki`, the stack element size rule (lines 166 and 237) sets a 6,000-byte limit on pushed witness elements, and the signature message rule (lines 130 to 136) requires every non-empty signature to end with a 1-byte `hash_type` suffix. Immediately below, the Digital Signature Scheme BIP Requirements section (lines 150 to 159) lists what child scheme BIPs must define, without mentioning a 5,999-byte signature body ceiling.

## The issue

This finding is about the CHECKSIGMUX leaf-version 0xc2 draft rather than SHRINCS itself. Because the mandatory `hash_type` byte consumes one byte of the 6,000-byte element limit, `signature_data` cannot exceed 5,999 bytes, yet the requirements list leaves that cap implicit.

## Does it matter

Consensus validation is unaffected because the 6,000-byte stack limit still enforces the cap. However, a child scheme BIP specifying 6,000-byte raw signatures would produce unspendable witnesses under 0xc2.

## What would fix it

Add a requirement in lines 150 to 159 stating that any child scheme's `signature_data` must be at most 5,999 bytes to fit the 6,000-byte stack element limit after appending `hash_type`.

## Words I introduce

- **child scheme BIP**: a companion specification that defines a concrete signature algorithm plugged into leaf version 0xc2.
