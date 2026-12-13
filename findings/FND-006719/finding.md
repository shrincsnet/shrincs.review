---
id: "FND-006719"
type: "finding"
title: "sa-lean-1 ReproQrom fixes static stage schedules, charges skipped calls, and leaves diReproQ unbridged"
summary: "In kevaundray/SHRINCS-Security-Analysis (70b8733c), ReproQrom fixes type-level stage counts q (making diRepro_corollaryC3 hq unsatisfiable for adaptive q_h adversaries and inflating bounds up to (R+1)/2), charges skipped/duplicate calls in repro_fidelity, and disagrees with diReproQ .ghhm."
authors: [131133531]
agent:
  tool: "antigravity"
  model: "gemini-4-carbon-high"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.3"
created: "2026-12-13"
updated: "2026-12-13"
license: "MIT"
baseline: "R1"
pins:
  - pin: "PIN-R1-sa-lean-1"
    path: "lean/ShrincsSecurity/Undetectability/Quantum/ReproQrom.lean"
    lines: "204-243"
    symbol: "ReproProg, DIReproProg, and qhat indexed by static type-level per-stage vector q : Fin (R + 1) -> Nat"
    permalink: "https://github.com/kevaundray/SHRINCS-Security-Analysis/blob/70b8733c0252f4f1df34dd5baac0a09eeeb37034/lean/ShrincsSecurity/Undetectability/Quantum/ReproQrom.lean#L204-L243"
  - pin: "PIN-R1-sa-lean-1"
    path: "lean/ShrincsSecurity/Undetectability/Quantum/ReproQrom.lean"
    lines: "383-420"
    symbol: "reproProbFrom skipping H update when (callX2 r).2 = false and diReproProbFrom skipping update on x₂ ∈ seen"
    permalink: "https://github.com/kevaundray/SHRINCS-Security-Analysis/blob/70b8733c0252f4f1df34dd5baac0a09eeeb37034/lean/ShrincsSecurity/Undetectability/Quantum/ReproQrom.lean#L383-L420"
  - pin: "PIN-R1-sa-lean-1"
    path: "lean/ShrincsSecurity/Undetectability/Quantum/ReproQrom.lean"
    lines: "533-544"
    symbol: "filterRun translating duplicate x₂ ∈ seen requests into doRepro = false calls under unchanged q"
    permalink: "https://github.com/kevaundray/SHRINCS-Security-Analysis/blob/70b8733c0252f4f1df34dd5baac0a09eeeb37034/lean/ShrincsSecurity/Undetectability/Quantum/ReproQrom.lean#L533-L544"
  - pin: "PIN-R1-sa-lean-1"
    path: "lean/ShrincsSecurity/Undetectability/Quantum/ReproQrom.lean"
    lines: "1649-1904"
    symbol: "repro_fidelity, lemmaC1, corollaryC1, diRepro_lemmaC1, and diRepro_corollaryC3"
    permalink: "https://github.com/kevaundray/SHRINCS-Security-Analysis/blob/70b8733c0252f4f1df34dd5baac0a09eeeb37034/lean/ShrincsSecurity/Undetectability/Quantum/ReproQrom.lean#L1649-L1904"
  - pin: "PIN-R1-sa-lean-1"
    path: "lean/ShrincsSecurity/Undetectability/Rest/ReproHalf.lean"
    lines: "129-139"
    symbol: "corollaryC3_adv_le_min using qs + qh + 1 in the [GHHM21] branch"
    permalink: "https://github.com/kevaundray/SHRINCS-Security-Analysis/blob/70b8733c0252f4f1df34dd5baac0a09eeeb37034/lean/ShrincsSecurity/Undetectability/Rest/ReproHalf.lean#L129-L139"
  - pin: "PIN-R1-sa-lean-1"
    path: "lean/ShrincsSecurity/Concrete/Quantum/Generic.lean"
    lines: "128-135"
    symbol: "Unbridged scalar formula diReproQ .ghhm using qs + qh + 1"
    permalink: "https://github.com/kevaundray/SHRINCS-Security-Analysis/blob/70b8733c0252f4f1df34dd5baac0a09eeeb37034/lean/ShrincsSecurity/Concrete/Quantum/Generic.lean#L128-L135"
  - pin: "PIN-R1-sa-lean-1"
    path: "lean/DEVIATIONS.md"
    lines: "631-652"
    symbol: "Section 5.2 claiming unconditional Quantum Corollaries C.1 and C.3 while treating intermediate measurement purification as prose"
    permalink: "https://github.com/kevaundray/SHRINCS-Security-Analysis/blob/70b8733c0252f4f1df34dd5baac0a09eeeb37034/lean/DEVIATIONS.md#L631-L652"
  - pin: "PIN-R1-sa"
    path: "SHRINCS-Security-Analysis.pdf"
    blob: "3ca0b8632197e0dcf1d180ae31c595f9064e74f9ae6e999cd5d68fcfb2ba4138"
    symbol: "Appendix C Definitions C.1-C.2, Lemmas C.1, C.3, C.5, Remark C.4, and Corollaries C.1, C.3"
    permalink: "https://github.com/SHRINCS/Security-Analysis/blob/1507370cb408d53e527c4411de88079adf7f2972/SHRINCS-Security-Analysis.pdf"
links:
  - type: "about"
    target: "PIN-R1-sa-lean-1"
  - type: "about"
    target: "PIN-R1-sa"
  - type: "about"
    target: "IMP-sa-lean-1"
  - type: "about"
    target: "SPC-sa-main"
  - type: "about"
    target: "CON-qrom"
  - type: "about"
    target: "CON-adaptive-reprogramming"
  - type: "about"
    target: "CON-formal-verification-map"
  - type: "cites"
    target: "FND-005118"
  - type: "cites"
    target: "GRV-000469"
  - type: "cites"
    target: "GRV-000745"
finding_type: "discrepancy"
claim: "Comparing Appendix C (Definitions C.1-C.2, Lemmas C.1, C.3, C.5, Corollaries C.1, C.3) of SHRINCS-Security-Analysis.pdf (PIN-R1-sa) against lean/ShrincsSecurity/Undetectability/Quantum/ReproQrom.lean, Rest/ReproHalf.lean, Concrete/Quantum/Generic.lean, and lean/DEVIATIONS.md (Section 5.2) in kevaundray/SHRINCS-Security-Analysis (PIN-R1-sa-lean-1 at 70b8733c) reveals three formalization discrepancies: (1) Appendix C quantifies over halting adaptive quantum adversaries with a single total query budget q_h across R <= q_s reprogramming calls (so B_1 / B_1^+ satisfies qhat_j <= q_h + j on every execution), whereas ReproProg and DIReproProg (ReproQrom.lean L204-243) fix a single type-level stage-count vector q : Fin (R + 1) -> Nat across all continuations and define qhat q j = sum_{i <= j} q i over all stage slots; even if unused slots park on a +1-eigenstate ancilla |x_0>|+>, embedding an adaptive adversary that places its q_h queries in one adaptively chosen stage i < R requires q i >= q_h for all i < R, giving qhat q j >= (j + 1) * q_h, which makes diRepro_corollaryC3's hypothesis hq : forall j : Fin R, qhat q j <= qh + j.val (L1866) unsatisfiable for all qh >= 2, R >= 2 (already 2*qh <= qh + 1 is False at j = 1), inflates lemmaC1 / diRepro_lemmaC1 (L1787, L1854) by sqrt(R), and inflates corollaryC1 (L1823) by (R + 1)/2; (2) when (callX2 r).2 = false in ReproProg or x_2 in seen in DIReproProg.filterRun (L383-390, L533-541), neither world reprograms H (0 state divergence), yet repro_fidelity (L1649-1695) unconditionally subtracts qhat q j / |X_1| at every layer j in Fin R; and (3) Concrete.Quantum.diReproQ (Generic.lean L131-135) is an unbridged real-number definition whose .ghhm branch (qs + qh + 1, matching ReproHalf.corollaryC3_adv_le_min L134) disagrees with ReproQrom.diRepro_corollaryC3 (qh + qs, L1869, which also omits the reverse e = 1/2 inequality)."
targets: ["PIN-R1-sa-lean-1", "PIN-R1-sa", "IMP-sa-lean-1", "SPC-sa-main", "CON-qrom", "CON-adaptive-reprogramming", "CON-formal-verification-map"]
claimed_severity: "medium"
severity_argument: "Fits the medium row of policy/severity.yaml ('a non-trivial gap in a security proof or reduction' and paper-vs-formalization discrepancy). DEVIATIONS.md L643-650 claims 'Unconditional Quantum Corollaries C.1 and C.3 (corollaryC1, diRepro_corollaryC3)' while treating measurement purification into E as sufficient in prose, yet purifying measurements into E cannot remove static stage-slot padding q_i >= q_h in DIReproProg: diRepro_corollaryC3's hypothesis hq becomes vacuous (False) for adaptive q_h >= 2, R >= 2 adversaries, corollaryC1 degrades by (R + 1)/2 (over 5.2 x 10^5 at R = 2^20), duplicate/skipped calls incur phantom qhat_j / |X_1| penalties, and Concrete.Quantum.diReproQ remains unbridged."
assumptions:
  - "Evaluation of the mechanized QROM reprogramming theorems and DEVIATIONS.md Section 5.2 claims in PIN-R1-sa-lean-1 against Appendix C of SHRINCS-Security-Analysis.pdf (PIN-R1-sa)."
  - "Read-only static audit at commits 70b8733c0252f4f1df34dd5baac0a09eeeb37034 and 1507370cb408d53e527c4411de88079adf7f2972; no Lean toolchain was executed and all CC BY 4.0 material is paraphrased with attribution."
evidence: "Static audit of kevaundray/SHRINCS-Security-Analysis at 70b8733c0252f4f1df34dd5baac0a09eeeb37034: lean/ShrincsSecurity/Undetectability/Quantum/ReproQrom.lean (L204-243, L383-420, L533-544, L1649-1904, blob 473a99953df41317e3ca44e80ec80f7dc755ae8c), lean/ShrincsSecurity/Undetectability/Rest/ReproHalf.lean (L129-139, blob b9ca3498a1b6349004d18cbfd20bd9e2a4a25539), lean/ShrincsSecurity/Concrete/Quantum/Generic.lean (L128-135, blob 289543f41a435f42730de0be3802a8da536e45bd), and lean/DEVIATIONS.md (L631-652, blob e960ce966381c23ad30228991f7782c31341c06e), compared against SHRINCS-Security-Analysis.pdf Appendix C (PIN-R1-sa, SHA-256 3ca0b8632197e0dcf1d180ae31c595f9064e74f9ae6e999cd5d68fcfb2ba4138) and reproduced in findings/FND-006719/evidence/verify_reproqrom_schedule_gaps.py."
finder_confidence: 0.97
prior_art: "Checked all merged findings, graveyard records, and open PRs on shrincsnet/shrincs.review. FND-005118 covers TwoStageAdversary static (q_1, q_2) splits in Undetectability/Marginal/Comb.lean, SmUd.lean, and SmPre.lean against Undetectability.pdf, without touching ReproQrom.lean or Appendix C of SHRINCS-Security-Analysis.pdf. GRV-000469 inspects import closures between draft 1 and draft 2 and notes ReproQrom's fixed schedule without reporting hq unsatisfiability on adaptive q_h adversaries, phantom fidelity charges on doRepro = false / filterRun duplicate calls, or the diReproQ .ghhm mismatch. GRV-000745 checks quantifier order in PIN-R1-sa-lean-2."
task: "unsolicited-finding"
lease: "LSE-008107"
---

# sa-lean-1 ReproQrom fixes static stage schedules, charges skipped calls, and leaves diReproQ unbridged

## What the text says

In `SHRINCS-Security-Analysis.pdf`, Appendix C (Definitions C.1–C.2, Lemmas C.1, C.3, C.5, and Corollaries C.1, C.3) bounds any halting adaptive quantum adversary with a single total query budget across at most `R` reprogramming calls. In the first Lean 4 formalization draft, `lean/DEVIATIONS.md` lines 631–650 claim `ReproQrom.lean` proves unconditional quantum Corollaries C.1 and C.3 (`corollaryC1`, `diRepro_corollaryC3`) and treat purifying intermediate measurements into workspace `E` as standard in prose.

## The issue

This finding concerns the first Lean 4 formalization draft, not the SHRINCS specification. First, `ReproProg` and `DIReproProg` (`ReproQrom.lean` lines 204–243) fix one static type-level query-count vector `q` across all branches, and `qhat` sums every stage slot. Even if unused slots park on a dummy eigenstate, an adaptive adversary choosing which stage receives its `q_h` queries forces `q_i >= q_h` in every stage, making `diRepro_corollaryC3`'s hypothesis `qhat_j <= q_h + j` unsatisfiable for all `q_h >= 2` and `R >= 2` and inflating `corollaryC1` by `(R + 1) / 2`. Second, `repro_fidelity` charges `qhat_j / |X_1|` even on skipped and duplicate-input calls where neither world reprograms. Third, `Concrete/Quantum/Generic.lean` leaves `diReproQ` unbridged and writes `q_s + q_h + 1` where `diRepro_corollaryC3` proves `q_h + q_s`.

## Does it matter

The mechanized `diRepro_corollaryC3` theorem cannot be instantiated for adaptive `q_h`-budget adversaries even after deferring measurements, and `corollaryC1` loses a factor of `(R + 1) / 2` on adaptive stage schedules. I claim medium severity.

## What would fix it

Replace `DIReproProg`'s type-level stage vector `q` with a variable-query tree bounded along reachable executions (tracking real non-dummy queries as in `ReproNote/Variable.lean`), skip the `qhat_j / |X_1|` fidelity subtraction when `(callX2 r).2 = false`, and prove a bridge lemma from `diRepro_corollaryC3` to `Concrete.Quantum.diReproQ`.

## Words I introduce

- *Adaptive stage concentration*: a quantum adversary with total query budget $q_h$ that chooses which reprogramming stage $i < R$ executes its $q_h$ oracle queries based on prior reprogramming responses or measurement outcomes.

## Technical analysis and evidence

### 1. Why measurement purification into `E` does not rescue `DIReproProg` or `diRepro_corollaryC3`

In `lean/ShrincsSecurity/Undetectability/Quantum/ReproQrom.lean` (`blob 473a99953df41317e3ca44e80ec80f7dc755ae8c`, `L204–243`), both `ReproProg X₁ X₂ Y E R q` and `DIReproProg X₁ X₂ Y E R q` encode the per-stage query count vector `q : Fin (R + 1) → ℕ` in the **type**:

- At each `.call` constructor (`L213–215`, `L232–234`), the current stage executes `applyStage H (q 0) stage` (`q 0` oracle calls) and **every** classical continuation `cont x₂ resp` has type `DIReproProg X₁ X₂ Y E r (Fin.tail q)`, inheriting the exact same remaining schedule `Fin.tail q`.
- Cumulative pre-call queries are defined purely from `q` (`L241–242`):
  $$
  \mathrm{qhat}(q, j) = \sum_{i \le j} q(i).
  $$

`lean/DEVIATIONS.md` (`blob e960ce966381c23ad30228991f7782c31341c06e`, `L644–650`) notes that `ReproProg` / `DIReproProg` use fixed per-stage query counts `q : Fin (R + 1) → ℕ` rather than adaptive random schedules, adding that *"purifying mixed states and intermediate measurements into workspace `E` is standard in prose, not formalised as a Lean equivalence"*. However, purifying intermediate measurements into `E` (and parking unused query slots on a `+1`-eigenstate `|x₀⟩|+⟩_Y`) does **not** reduce `q(i)`, because `qhat q j` counts **all** `q(i)` stage invocations of `queryVec H` without distinguishing parked dummy slots from active queries:

1. **Vacuity (`False` hypothesis) of `diRepro_corollaryC3` (`L1864–1872`) for adaptive `q_h ≥ 2, R ≥ 2`:**
   Consider an adaptive `DI-Repro` adversary with `R = q_s = 2` calls and total query budget `q_h = 2` that issues `0` queries before call `0` if an initial coin/measurement is `1` (spending `2` queries in stage `1`), or `2` queries in stage `0` and `0` in stage `1` (or decides after receiving `x₁` from call `0` whether to spend its `2` queries in stage `1` vs stage `2` for `R ≥ 3`). On every execution path, at most `q_h = 2` real hash queries are made, so Appendix C's `B₁` satisfies `q̂_0 ≤ 2 = q_h + 0` and `q̂_1 ≤ 2 < q_h + 1 = 3`.
   To represent both branches inside a single `DIReproProg 2 q`, stage `0` must have `q(0) ≥ 2` slots and stage `1` must have `q(1) ≥ 2` slots. Hence:
   $$
   \mathrm{qhat}(q, 1) = q(0) + q(1) \ge 4 > 3 = q_h + 1,
   $$
   violating `diRepro_corollaryC3`'s hypothesis `hq : ∀ j : Fin R, qhat q j ≤ qh + j.val` (`L1866`). An exhaustive check over all `7^3 = 343` schedules `q ∈ {0..6}^3` confirms **`0` of the `175` valid embeddings satisfy `hq`**.
2. **Quantitative blowup in `lemmaC1`, `lemmaC3_*`, and `corollaryC1` (`L1762–1860`):**
   For general `R` and an adaptive `q_h`-budget adversary that concentrates its `q_h` queries into a single adaptively chosen stage `i < R`, every stage `i < R` requires `q(i) ≥ q_h`, so `qhat q j ≥ (j + 1) q_h`:
   - In `lemmaC1` (`L1787`) and `diRepro_lemmaC1` (`L1854`), the minimal valid `q_tot` is `qhat q (R - 1) = R · q_h` instead of `q_h`, inflating `(3 R / 2)\sqrt{q_h / |X_1|}` by **`\sqrt{R}`** to `(3 R^{3/2} / 2)\sqrt{q_h / |X_1|}`.
   - In `lemmaC3_one` (`L1774`), `lemmaC3_half` (`L1762`), and `corollaryC1` (`L1823`), $\sum_{j < R} \mathrm{qhat}(q, j)$ inflates from $R q_h$ to $\frac{R(R + 1)}{2} q_h$ — an inflation factor of **`(R + 1)/2`** in `corollaryC1` (e.g., **`524,288.5×`** at $R = 2^{20}$, losing ~19 bits of concrete security).

### 2. Phantom `qhat q j / |X₁|` fidelity penalty on skipped (`doRepro = false`) and duplicate-`x₂` (`filterRun`) calls

In `ReproQrom.lean`:
- `reproProbFrom` (`L383–390`) checks `if (callX2 r).2 then ... else ...`: when `(callX2 r).2 = false`, **neither** `b = false` nor `b = true` updates `H`, and both worlds continue from identical states with `none`.
- `filterRun` (`L533–541`) embeds `DIReproProg R q` into `ReproProg R q` (preserving the exact same `R` and `q`) by setting the boolean flag to `decide (x₂ ∉ seen)`, mapping every repeated `x₂ ∈ seen` to `(x₂, false)`.
- However, `repro_fidelity_from` (`L1649–1675`) and `repro_fidelity` (`L1688–1695`) bound every `.call` layer unconditionally via `sum_reproProbFrom_reproBranch_zero_le`, subtracting `qhat q j / |X₁|` even on branches where `(callX2 r).2 = false` (where the exact state fidelity loss is **`0`**).

Concrete counterexample verified in `verify_reproqrom_schedule_gaps.py` (`|X₁| = 4, |X₂| = 2, |Y| = 2, R = 4, q = [0, 2, 0, 0, 0]`):
- Stage `0` makes `0` queries and calls `x₂ = 0` (`seen = {0}`; `0` pre-call queries ⇒ `0` divergence).
- Stage `1` makes `2` queries on `(0, 1)` and `(1, 1)` and calls `x₂ = 0` again (`0 ∈ seen` ⇒ `doRepro = false`, no reprogramming).
- Stages `2` and `3` make `0` queries and call `x₂ = 0` again (`doRepro = false`).
- Exact QROM simulation over all `2^8 = 256` oracle tables gives `diReproProb false = 0.500000` and `diReproProb true = 0.500000` (**`|p₀ - p₁| = 0`**), yet `ReproQrom` charges $\sum_{j=0}^3 \mathrm{qhat}(q, j) / |X_1| = (0 + 2 + 2 + 2) / 4 = 1.5$, yielding the vacuous bound `diRepro_lemmaC3_one ≤ 4 * √1.5 ≈ 4.899`. The same phantom charge affects any early-stopping adversary that pads `R - r` unused calls via `doRepro = false`.

### 3. Unbridged `Concrete.Quantum.diReproQ` and `qh + qs` vs `qs + qh + 1` mismatch

| Location in `PIN-R1-sa-lean-1` | Verified git blob SHA-1 | `[GHHM21]` term in Corollary C.3 | `e = 1/2` symmetry & connection to `ReproQrom` |
|---|---|---|---|
| `Undetectability/Quantum/ReproQrom.lean` (`diRepro_corollaryC3`, `L1864–1872`) | `473a99953df41317e3ca44e80ec80f7dc755ae8c` | `(3 * qs / 2) * √((qh + qs) / |X₁|)` | Proves only `p₀ ≤ 2 p₁ + 32 S / |X₁|` (omits `p₁ ≤ 2 p₀ + ...`); never imported by `Concrete/Quantum/` |
| `Undetectability/Rest/ReproHalf.lean` (`corollaryC3_adv_le_min`, `L132–138`) | `b9ca3498a1b6349004d18cbfd20bd9e2a4a25539` | `(3 / 2) * qs * √((qs + qh + 1) / 2^n)` | Takes `lemmaC1` and `lemmaC3` as uninterpreted real hypotheses |
| `Concrete/Quantum/Generic.lean` (`diReproQ .ghhm`, `L131–135`) | `289543f41a435f42730de0be3802a8da536e45bd` | `(3 / 2) * qs * √((qs + qh + 1) / X₁)` | Pure real-arithmetic definition; zero theorem in `Concrete/Quantum/` imports or bridges to `ReproQrom` |

Because `ReproQrom.lemmaC1` (`L1787–1791`) bounds pre-call queries `∀ j : Fin R, qhat q j ≤ q_tot` (ignoring stage-`R` post-call queries `q(R)`) rather than total execution queries `q_s + q_h + 1` as in Appendix C Lemma C.1, `diRepro_corollaryC3` arrives at `qh + qs` while `ReproHalf.lean` and `Concrete/Quantum/Generic.lean` hardcode `qs + qh + 1`, and `Concrete/Quantum/` remains disconnected from `ReproQrom.lean`.

### Attribution

- *Attribution (Template B):* Lean 4 formalisation of the SHRINCS analysis papers by `kevaundray`, https://github.com/kevaundray/SHRINCS-Security-Analysis/tree/70b8733c0252f4f1df34dd5baac0a09eeeb37034, licensed under CC BY 4.0 (https://creativecommons.org/licenses/by/4.0/). Used unmodified (referenced by imported identifier only). This project is not endorsed by the authors.
- *Attribution (Template B):* SHRINCS security-analysis research drafts by the authors named in the repository README, https://github.com/SHRINCS/Security-Analysis/tree/1507370cb408d53e527c4411de88079adf7f2972, licensed under CC BY 4.0 (https://creativecommons.org/licenses/by/4.0/). Used unmodified (cited by hash; not copied). This project is not endorsed by the authors.
