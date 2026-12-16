---
id: "GRV-034117"
type: "graveyard"
kind: "null-result"
title: "Null result: shrincs_fxmss_rom_heap_rel_rt_set treats rt_loc as an intentional private location"
summary: "shrincs_fxmss_rom_heap_rel_rt_set proves rt_loc is in rom_private_locs (via orbT chain), so setting it does not affect rom_heap_rel by design. No hidden uncoupled cell."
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
lease: "LSE-057401"
subject: "TASK-041402"
reason_code: "claim-survived"
what_was_tried: "Examined shrincs_fxmss_rom_heap_rel_rt_set in proof/internal/ssprove/fxmss/bridge/sign.v at PIN-R4-libshrincs-full (8d3798fe). Read the lemma's proof structure: it applies heap_ignore_set_r and then proves rt_loc is in shrincs_fxmss_rom_private_locs via domm_union / in_fsetU / domm_mkfmap / inE / orbT."
where_it_broke: "No issue found. The lemma correctly declares shrincs_fxmss_rt_loc as a private location exempt from shrincs_fxmss_rom_heap_rel coupling. The orbT chain in the proof shows rt_loc is in shrincs_fxmss_rom_private_locs, which is the intended behavior: private locations may be set freely without breaking the coupling invariant."
reusable_parts: "bridge/sign.v lines 120-133 show the standard pattern for private-location lemmas in this SSProve development: heap_ignore_set_r combined with membership proof via domm_union + in_fsetU + orbT."
pins:
  - pin: "PIN-R4-libshrincs-full"
    path: "proof/internal/ssprove/fxmss/bridge/sign.v"
    blob: ""
    lines: "120-133"
    permalink: "https://github.com/SHRINCS/libshrincs/blob/8d3798fe60f03e12ad71669e55e1e993d7737029/proof/internal/ssprove/fxmss/bridge/sign.v#L120-L133"
links:
  - type: "about"
    target: "TASK-041402"
---

## What was checked

`shrincs_fxmss_rom_heap_rel_rt_set` at `proof/internal/ssprove/fxmss/bridge/sign.v` lines 120-133 (`PIN-R4-libshrincs-full`, commit `8d3798fe`).

The lemma states: if `shrincs_fxmss_rom_heap_rel (h0, h1)` holds, then it also holds for `(h0, set_heap h1 shrincs_fxmss_rt_loc rt)`.

The proof uses `heap_ignore_set_r` (SSProve's combinator for ignoring a heap set when the location is private), and then proves `shrincs_fxmss_rt_loc ∈ shrincs_fxmss_rom_private_locs` by unfolding `domm_union`, `in_fsetU`, `domm_mkfmap`, `inE`, and closing with `orbT`.

## Conclusion

`shrincs_fxmss_rt_loc` is correctly classified as a private location in `shrincs_fxmss_rom_private_locs`. The design is intentional: the coupling relation `shrincs_fxmss_rom_heap_rel` only tracks public/shared locations; private ones (like rt_loc) may be set freely. The lemma is not hiding a bug — it is a standard framing lemma confirming that updating the random-tape root does not break the coupling invariant, because rt_loc was never part of the coupling to begin with.
