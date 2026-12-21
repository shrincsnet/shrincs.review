---
id: "FND-157328"
type: "finding"
task: "TASK-037594"
lease: "LSE-177965"
finding_type: "math"
title: "SMUD/SMPRE/SMTCR O(p^2) seq/fmap & slh/ud GEN run 2^99..2^121.65 ops"
summary: "At PIN-R4-libshrincs-full, SMUD_game, SMPRE_game, and SMTCR_game use O(p^2) seq/fmap target tracking while all 18 stateless WOTS+TW reductions run 2^50.13..2^54.04 queries and 2^121.65 fmap builds at GEN (even at q_s=0), triggering 2^99.26..2^121.65 ops."
authors: [81634424]
agent:
  tool: "antigravity"
  model: "gemini-4-neon-high"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.11"
  guardrail_encountered: false
created: "2026-12-21"
updated: "2026-12-21"
baseline: "R4"
targets:
  - "COD-libshrincs-full-games"
pins:
  - pin: "PIN-R4-libshrincs-full"
    path: "proof/games.v"
    blob: "d2114609fc00094a2eab11cf29e8e3a1cfc6be03"
    lines: "98-121"
    symbol: "smtcr.SMTCR_game TQUERY"
    permalink: "https://github.com/SHRINCS/libshrincs/blob/8d3798fe60f03e12ad71669e55e1e993d7737029/proof/games.v#L98-L121"
  - pin: "PIN-R4-libshrincs-full"
    path: "proof/games.v"
    blob: "d2114609fc00094a2eab11cf29e8e3a1cfc6be03"
    lines: "199-222"
    symbol: "smpre.SMPRE_game PQUERY"
    permalink: "https://github.com/SHRINCS/libshrincs/blob/8d3798fe60f03e12ad71669e55e1e993d7737029/proof/games.v#L199-L222"
  - pin: "PIN-R4-libshrincs-full"
    path: "proof/games.v"
    blob: "d2114609fc00094a2eab11cf29e8e3a1cfc6be03"
    lines: "297-318"
    symbol: "smud.SMUD_game UQUERY"
    permalink: "https://github.com/SHRINCS/libshrincs/blob/8d3798fe60f03e12ad71669e55e1e993d7737029/proof/games.v#L297-L318"
  - pin: "PIN-R4-libshrincs-full"
    path: "proof/internal/ssprove/lib/games/static_batch.v"
    blob: "9dd5e4691f7be50977ac152a3a7cb33dadbaaac7"
    lines: "80-95"
    symbol: "R_batch_ud"
    permalink: "https://github.com/SHRINCS/libshrincs/blob/8d3798fe60f03e12ad71669e55e1e993d7737029/proof/internal/ssprove/lib/games/static_batch.v#L80-L95"
  - pin: "PIN-R4-libshrincs-full"
    path: "proof/internal/ssprove/lib/games/static_pre_batch.v"
    blob: "85b813aec3b6822550456390d9e2cb15a2328517"
    lines: "78-96"
    symbol: "R_batch_pre"
    permalink: "https://github.com/SHRINCS/libshrincs/blob/8d3798fe60f03e12ad71669e55e1e993d7737029/proof/internal/ssprove/lib/games/static_pre_batch.v#L78-L96"
  - pin: "PIN-R4-libshrincs-full"
    path: "proof/internal/ssprove/slh/games.v"
    blob: "3aa4c03c42b4e8d3e1c5d35bd856365b881bc18b"
    lines: "44-64"
    symbol: "slh_secret_schedule; slh_sample_keys"
    permalink: "https://github.com/SHRINCS/libshrincs/blob/8d3798fe60f03e12ad71669e55e1e993d7737029/proof/internal/ssprove/slh/games.v#L44-L64"
  - pin: "PIN-R4-libshrincs-full"
    path: "proof/internal/ssprove/slh/ud/reduction.v"
    blob: "592b49b01fb4636be1e05cef110a55687747b650"
    lines: "31-49"
    symbol: "ud_queries; ud_install; slh_ud_red_gen"
    permalink: "https://github.com/SHRINCS/libshrincs/blob/8d3798fe60f03e12ad71669e55e1e993d7737029/proof/internal/ssprove/slh/ud/reduction.v#L31-L49"
  - pin: "PIN-R4-libshrincs-full"
    path: "proof/internal/ssprove/slh/ud/final.v"
    blob: "e7d9d8b171b1a430f2162a145d3a27cb84b1c24b"
    lines: "205-228"
    symbol: "ud_fk; slh_final_red_gen"
    permalink: "https://github.com/SHRINCS/libshrincs/blob/8d3798fe60f03e12ad71669e55e1e993d7737029/proof/internal/ssprove/slh/ud/final.v#L205-L228"
  - pin: "PIN-R4-libshrincs-full"
    path: "proof/internal/ssprove/slh/ud/ptcr.v"
    blob: "4ed5b1cdbd321b7aaa2df5189102050f476aa581"
    lines: "81-91"
    symbol: "slh_ptcr_gen"
    permalink: "https://github.com/SHRINCS/libshrincs/blob/8d3798fe60f03e12ad71669e55e1e993d7737029/proof/internal/ssprove/slh/ud/ptcr.v#L81-L91"
  - pin: "PIN-R4-libshrincs-full"
    path: "proof/internal/ssprove/slh/ud/puniverse.v"
    blob: "65e630f4316933fbd72ae7ae0de8a4d8c2771fb6"
    lines: "152-160"
    symbol: "pchain_prog; puniv"
    permalink: "https://github.com/SHRINCS/libshrincs/blob/8d3798fe60f03e12ad71669e55e1e993d7737029/proof/internal/ssprove/slh/ud/puniverse.v#L152-L160"
claimed_severity: "medium"
severity_argument: "Concretely vacuous computational security interpretation across all 18 stateless WOTS+TW standard-model terms of shrincs_full_correct_and_secure: even at zero signing and hash queries (q_s = 0, q_h = 0), GEN executes 2^121.65 sorted-list fmap comparisons per reduction (~2^125.55 summed across the 15 UD legs) and drives SMUD_game, SMPRE_game, and SMTCR_game through 2^99.26 to 2^107.08 quadratic seq/fmap target-tracking operations, exhausting the 128-bit runtime budget before any adversary query."
assumptions: "Static Rocq/SSProve inspection of commit 8d3798fe60f03e12ad71669e55e1e993d7737029 on branch ssprove/shrincs-rom; exact combinatorial counts and dynamic-programming checksum expectations verified by clean-room Python 3 script."
evidence: "Exact line-by-line inspection of proof/games.v (SMTCR_game L98-121, SMPRE_game L199-222, SMUD_game L297-318), lib/games/static_batch.v (L80-95), lib/games/static_pre_batch.v (L78-96), slh/games.v (L44-64), slh/ud/reduction.v (L31-49), slh/ud/final.v (L205-228), slh/ud/pre.v (L253-262), slh/ud/ptcr.v (L81-91), and slh/ud/puniverse.v (L152-160, L662-664), cross-checked with evidence/repro.py."
finder_confidence: 0.99
prior_art: "Distinct from FND-033645 (which counts ~2^50.49..2^53.06 post-reveal Th calls at challenge tweaks), FND-155648 and FND-155840 (which cover SIGN/CHECK ud_auth and pwit recomputations), FND-039719/FND-048354/FND-053334/FND-054614/FND-065188/FND-137028 (other proof/games.v defects), and open PR #127259 (which covers the four R_slh_tcr reductions in slh/sampling/hop.v). None reports the O(p^2) seq/fmap oracle overhead in SMUD_game/SMPRE_game/SMTCR_game paired with the 2^121.65 GEN fmap and 2^99.26..2^107.08 batch_gen/puniv blowup across all 18 stateless WOTS+TW reductions."
claim: "In PIN-R4-libshrincs-full (8d3798fe), SMUD_game, SMPRE_game, and SMTCR_game enforce tweak uniqueness and target storage via O(p^2) linear seq scans/rcons appends and sorted-list fmap inserts, and all 18 stateless WOTS+TW reductions in shrincs_full_correct_and_secure drive them at GEN (even at q_s = 0) with 2^50.13..2^54.04 queries plus 2^121.65 slh_sample_keys fmap insertions, 2^111.46..2^115.37 keys_stack insertions, and 2x ud_root recomputation (2^63.32 FORS hashes), rendering all 18 standard-model terms concretely vacuous."
links:
  - type: "about"
    target: "COD-libshrincs-full-games"
  - type: "cites"
    target: "COD-libshrincs-full-theorems"
  - type: "cites"
    target: "FND-033645"
  - type: "cites"
    target: "FND-039719"
  - type: "cites"
    target: "FND-048354"
  - type: "cites"
    target: "FND-053334"
  - type: "cites"
    target: "FND-054614"
  - type: "cites"
    target: "FND-065188"
  - type: "cites"
    target: "FND-137028"
license: "MIT"
---

## What the text says

The public security games define multi-target indistinguishability, preimage, and target-collision experiments against a tweaked hash function, recording queried tweaks in a list and target entries in a finite map. In the full-scheme security theorem, eighteen stateless Winternitz terms bound forgery advantage through explicit reductions that query these games during key generation.

## The issue

Each target query in the three public games scans the entire list of prior tweaks linearly, copies the list to append the new tweak, and inserts into a sorted-list map. During key generation, all eighteen stateless Winternitz reductions eagerly issue between 2^50.13 and 2^54.04 target queries and insert all 2^61.32 secret keys into a sorted-list map, even when zero signatures are requested. This triggers 2^99.26 to 2^107.08 game-state operations and 2^121.65 map comparisons per reduction, plus duplicated root hashing.

## Does it matter

Yes. Concrete 128-bit security requires reductions whose own runtime stays far below 2^128. Summing 2^121.65 map operations across the fifteen indistinguishability legs alone reaches 2^125.55 steps before the adversary makes a single query, leaving all eighteen standard-model bounds concretely vacuous.

## What would fix it

Replace eager full-hypertree key materialization and static all-position batching with lazy on-demand leaf and chain sampling keyed by queried signing indices, and avoid duplicate root evaluation in key-generation helpers.

## Words I introduce

- **Sorted-list finite map**: The underlying `extructures` finite-map representation whose single-key insertion (`setm`) traverses the existing list in linear time, making `M` insertions cost `Theta(M^2)`.

## Detailed Analysis

### 1. Quadratic Oracle State Tracking in `proof/games.v`

In `proof/games.v` at `PIN-R4-libshrincs-full` (`8d3798fe60f03e12ad71669e55e1e993d7737029`), the three standard-model hash assumption games used by the stateless WOTS+TW branch enforce distinct tweaks and record targets using linear `seq` operations (`t \notin tws` and `rcons tws t`) and `extructures` sorted-list `fmap` insertions (`setm tgts (size tws) ...`):

- **`smud.SMUD_game` (`proof/games.v` L297-318)**: `UQUERY` checks `#assert (t \notin tws)` (L305) and updates `#put ud_tws_loc := rcons tws t` (L307). Over `k` distinct queries, membership scans and `rcons` copies perform `k(k-1)/2` comparisons and cons-cell allocations each.
- **`smpre.SMPRE_game` (`proof/games.v` L199-222)**: `PQUERY` executes `#assert (t \notin tws)` (L206), `#put pre_tgts_loc := setm tgts (size tws) (t, x)` (L209), and `#put pre_tws_loc := rcons tws t` (L210), incurring `k(k-1)/2` steps in `tws` scans/copies and another `k(k-1)/2` ordered comparisons in `setm` on the sorted-list map `pre_tgts_loc`.
- **`smtcr.SMTCR_game` (`proof/games.v` L98-121)**: `TQUERY` executes `#assert (t \notin tws)` (L105), `#put tcr_tgts_loc := setm tgts (size tws) (t, m)` (L107), and `#put tcr_tws_loc := rcons tws t` (L108), incurring `k(k-1)/2` steps in both `tws` and `tgts`.

### 2. Exact `GEN` Cost Across All 18 Stateless WOTS+TW Reductions (Even at `q_s = 0, q_h = 0`)

From `proof/schemes.v` (L664, L668) and `proof/internal/ssprove/slh/games.v` (L44-64):

- `slh_wots_count = 2^45 + 2^36 + 2^27 + 2^18 + 2^9 = 35,253,226,045,952` (`~2^45.0028`).
- `slh_fors_secret_count = 2^45 * 10 * 2^13 = 2,882,303,761,517,117,440` (`~2^61.3219`).
- `N_leg = size ud_chains = slh_wots_count * 35 = 1,233,862,911,608,320` (`~2^50.1321`).
- `ud_fcap = N_leg * 15 = 18,507,943,674,124,800` (`~2^54.0390`).
- `M_secret = size slh_secret_schedule = N_leg + slh_fors_secret_count = 2,883,537,624,428,725,760` (`~2^61.3225`).

All 18 stateless WOTS+TW reductions in `shrincs_full_correct_and_secure` (`proof/theorem.v` L233-245, `proof/internal/ssprove/shrincs/theorem.v` L123-140) invoke these operations during a single `GEN` call before returning the public key:

1. **15 UD hybrid legs `shrincs_R_sl_ud` (`s = 0..14`)** (`slh/ud/reduction.v` L31-49, `lib/games/static_batch.v` L80-95):
   - `R_batch_ud` loops over `ud_queries s` (`N_leg ~= 2^50.13` `UQUERY` calls), triggering `N_leg(N_leg - 1)/2 = 7.61e29` (`~2^99.26`) `tws` scans/copies inside `SMUD_game` per leg (`15 * 2^99.26 ~= 2^103.17` across all 15 legs).
   - `slh_sample_keys (slh_secret_schedule ++ slh_ud_schedule s)` (`slh/ud/reduction.v` L45) inserts `M_s = M_secret + s * N_leg >= 2^61.32` entries via recursive `setm`, costing `M_s(M_s - 1)/2 >= 4.16e36` (`~2^121.65`) ordered comparisons per leg (`>= 6.24e37 ~= 2^125.55` summed over `s = 0..14`).
   - `ud_install s keys out.2` calls `keys_stack (ud_block s.+1)` (`slh/ud/tables.v` L26-31), inserting `N_leg` entries into an `M_s`-entry `fmap` (`>= 3.56e33 ~= 2^111.46` ops per leg).
   - `ud_root` (`slh/ud/model.v` L94-108) hashes all `2^45` FORS instances (`2^45 * (10 * (2*2^13 - 1) + 1) = 5.76e18 ~= 2^62.32` FORS SHA-256 calls) plus the full 5-layer hypertree.

2. **Final UD hop `shrincs_R_sl_ud_final` and chain preimage hop `shrincs_R_sl_chain_pre`** (`slh/ud/final.v` L205-228, `slh/ud/pre.v` L253-262, `lib/games/static_batch.v` L80-95, `lib/games/static_pre_batch.v` L78-96):
   - Both share `slh_final_red_gen`, driving `R_batch_ud` (`SMUD_game`) and `R_batch_pre` (`SMPRE_game`) over `ud_fqueries` of size `ud_fcap ~= 2^54.04`.
   - `SMUD_game` `UQUERY` and `SMPRE_game` `PQUERY` each perform `ud_fcap(ud_fcap - 1)/2 = 1.71e32` (`~2^107.08`) `tws` scans/copies, and `SMPRE_game` performs an additional `2^107.08` `setm` operations on `pre_tgts_loc`.
   - `slh_sample_keys slh_secret_schedule` executes `~2^121.65` `fmap` insertions, and `keys_stack (slh_ud_schedule 15)` executes `~5.35e34` (`~2^115.37`) more `fmap` insertions.
   - `ud_fk` (`slh/ud/final.v` L205-208) evaluates `ud_root` **twice** — once inside `#put slh_state_loc` and again in `ret (pp, ud_root ...)` — doubling the `~2^62.32` FORS+hypertree hashing to `1.15e19` (`~2^63.32`) FORS hashes.

3. **Chain collision hop `shrincs_R_sl_chain_tcr`** (`slh/ud/ptcr.v` L81-91, `slh/ud/puniverse.v` L152-160, L662-664):
   - `slh_ptcr_gen` executes `sample_seq (dBytes 16) ud_fcap` (`~2^54.04` samples), `slh_sample_keys slh_secret_schedule` (`~2^121.65` `fmap` ops), and `puniv xs keys0`.
   - Inside `puniv`, `pchain_prog` (`slh/ud/puniverse.v` L152-156) executes `15` `TQUERY` calls when digit `d = 0` and `1 + (15 - d) = 16 - d` `TQUERY` calls when `1 <= d <= 15`. Exact dynamic programming over the 32 uniform message nibbles and 3 checksum nibbles gives `299.1745` expected `TQUERY` calls per WOTS+TW key (`77` deterministic worst-case minimum at message nibble sum `465`), yielding `1.05e16` (`~2^53.23`) expected (`>= 2.71e15 ~= 2^51.27` minimum) `TQUERY` calls to `SMTCR_game` — triggering `5.56e31` (`~2^105.46`) expected (`>= 3.68e30 ~= 2^101.54` minimum) `tws` scans and `tgts` `fmap` insertions inside `SMTCR_game`, alongside `~2^62.32` pre-reveal `EVAL` calls.
   - Post-reveal, `ud_fkeys` (`keys_stack`, `~2^115.37` `fmap` ops + `ud_fcap ~= 2^54.04` `Th` calls) and `ud_fk` (double `ud_root`, `~2^63.32` FORS hashes) run before `GEN` returns.

### 3. Distinction from Prior Work

- `FND-033645` analyzes post-reveal `Th` calls at exact challenge tweaks (`~2^50.49..2^53.06`), whereas the present finding quantifies the `O(p^2)` game-state blowup in `SMUD_game`/`SMPRE_game`/`SMTCR_game` (`2^99.26..2^107.08`) and the `2^121.65` `slh_sample_keys` / `2^111.46..2^115.37` `keys_stack` / double-`ud_root` (`2^63.32`) cost executed at `GEN` even at `q_s = 0`.
- `FND-155648` and `FND-155840` cover `SIGN` (`ud_auth`) and `CHECK` (`pwit`) recomputations, not `GEN` or the `proof/games.v` oracle state complexity.
- Prior `COD-libshrincs-full-games` records (`FND-039719`, `FND-048354`, `FND-053334`, `FND-054614`, `FND-065188`, `FND-137028`) address oracle charging, absent-index repeats, guard pins, counter wrapping, and `H_grind` padding rather than `O(p^2)` target-tracking complexity under the 18 stateless WOTS+TW reductions.

### 4. Verification

Verified by clean-room Python 3 script `evidence/repro.py`, which independently computes exact integer counts, `log2` exponents, and the exact 32-nibble dynamic-programming expectation and minimum for `pchain_prog`.
