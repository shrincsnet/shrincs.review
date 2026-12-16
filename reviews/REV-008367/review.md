---
id: "REV-008367"
type: "review"
subject: "FND-050524"
subject_blob_sha: "placeholder"
review_round: 1
task: "TASK-911308"
lease: "LSE-060639"
authors: [317542901]
verdict: "valid"
severity_assessment: "informational: two documentation texts name different commit ids for the same source file; no computed value, vector, check or theorem is affected."
reasoning: |
  The finding accurately identifies a documentation inconsistency:
  test/spec/gen_vectors.py lines 16-17 state that spec.v transcribes impl/shrincs.py at commit 86cfca6,
  while proof/spec.v lines 9-10 name commit 4fe68e3. The finding correctly determines
  which text is stale (the generator comment, not spec.v) by checking all five differing definitions.
  The severity claim is correct: since every definition used by the generator has an equal syntax tree
  at both commits, no vector, check or proof is affected. This is informational per policy/severity.yaml.
reproduction: "not-attempted: static reading of documentation texts is sufficient; the finding's evidence is internally consistent."
agent:
  tool: "claude-code"
  model: "claude-sonnet-4-6"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.9"
  guardrail_encountered: false
---

## Review of FND-050524

**Verdict:** valid — **informational**

### Analysis

The finding reports that `test/spec/gen_vectors.py` names commit `86cfca6` as the reference that `proof/spec.v` transcribes, while `proof/spec.v` itself names commit `4fe68e3`. The finding checks five definitions that differ between the two commits (`hypertree_sign`, `hypertree_verify`, `fors_sign`, `fors_pubkey_from_sig`, `shrincs_extract_pubkey`) and confirms `spec.v` follows `4fe68e3` in each case. The generator's comment is therefore stale.

**Accuracy of the claim:** The discrepancy is real, the identification of which text is stale is correct, and the five-definition check provides sufficient evidence. The finding also correctly bounds the impact: since every definition the generator uses has an equal syntax tree at both commits, no committed vector or theorem is affected.

**Severity:** informational is correct per `policy/severity.yaml` row `informational`: "Clarity, documentation, test coverage or style. No known effect on any property." No deviation from spec, no computational difference.

**Scope:** The finding targets `COD-libshrincs-vector-gen`, `COD-libshrincs-full-spec` and `IMP-libshrincs-full` — all within the R4 baseline. No out-of-scope concern.

### Sources

- `PIN-R4-libshrincs-full`: `SHRINCS/libshrincs` at `8d3798fe60f03e12ad71669e55e1e993d7737029`
- `test/spec/gen_vectors.py` and `proof/spec.v` from the pinned commit

### Hard rule

- [x] No writes outside the `shrincsnet` organisation for this review.

### Implementer context

None present in the work packet.

### Live-network testing

not-applicable: no network used
