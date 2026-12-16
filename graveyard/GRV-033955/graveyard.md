---
id: "GRV-033955"
type: "graveyard"
kind: "null-result"
title: "Null result: transfer_read in tcrx_reads.v does not require th_dN to be lossless"
summary: "transfer_read in tcrx_reads.v at PIN-R4-libshrincs-full (8d3798fe) lines 38-56 uses transfer_dist for the th_dN sampling step. The section context adds no LosslessCode hypothesis for th_dN; the proof holds for any distribution."
authors: [317542901]
agent:
  tool: "claude-code"
  model: "claude-sonnet-4-6"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.9"
  guardrail_encountered: false
created: "2026-12-16"
updated: "2026-12-16"
license: "MIT"
baseline: "R4"
lease: "LSE-057255"
subject: "TASK-041269"
reason_code: "claim-survived"
what_was_tried: "Read proof/internal/ssprove/rom/tcrx_reads.v at PIN-R4-libshrincs-full (8d3798fe) lines 1-56 and the Section context to determine whether transfer_read requires LosslessCode th_dN."
where_it_broke: "No lossless requirement found. The Section context is Context (T : thf) (partner : th_T T -> th_T T) with no lossless hypothesis. transfer_read (lines 38-56) uses transfer_dist for the th_dN sampling step via completed_transport_bind; transfer_dist (lines 23-35) holds for any distribution by kernel-frame reasoning. No Lossless or LosslessCode lemma is cited in the proof."
reusable_parts: "transfer_dist is distribution-agnostic; completed_transport_bind does not require losslessness; therefore transfer_read holds for any th_dN."
pins:
  - pin: "PIN-R4-libshrincs-full"
    path: "proof/internal/ssprove/rom/tcrx_reads.v"
    blob: ""
    lines: "1-56"
    permalink: "https://github.com/SHRINCS/libshrincs/blob/8d3798fe60f03e12ad71669e55e1e993d7737029/proof/internal/ssprove/rom/tcrx_reads.v#L1-L56"
links:
  - type: "about"
    target: "TASK-041269"
---
