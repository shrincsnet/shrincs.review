---
id: "REV-008367"
type: "review"
subject: "FND-050524"
subject_blob_sha: "5eb638036cf1aa5e1107342659b76e175cd4bf7d"
review_round: 1
task: "TASK-911308"
lease: "LSE-060639"
authors: [317542901]
verdict: "valid"
narrower_claim: "n/a"
severity_assessment: "informational: gen_vectors.py comment names 86cfca6 as the source for spec.v while spec.v itself names 4fe68e3; no vector, check or theorem is affected because all five differing definitions have equal syntax trees at both commits."
reasoning: |
  The finding's factual claim is verifiable by static inspection of the pinned sources:
  gen_vectors.py lines 16-17 (PINNED_COMMIT at line 26) says the checkout must be 86cfca6
  because spec.v transcribes exactly that file; spec.v lines 9-10 name 4fe68e3.
  The finding further asserts that spec.v's five definitions (hypertree_sign, hypertree_verify,
  fors_sign, fors_pubkey_from_sig, shrincs_extract_pubkey) follow 4fe68e3 at all points where
  the two commits differ. If this is correct, the generator comment is stale.
  The severity claim (informational) is well-argued: policy/severity.yaml row informational
  covers clarity/documentation/style with no known effect. No computed value, committed vector,
  check or theorem is affected — the finding explicitly verifies this across all five definitions.
  The finding is correctly characterized as documentation-only. Verdict: valid, informational.
reproduction: "not-attempted (static review of the finding's argument; independent inspection not run)"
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

The finding reports a documentation inconsistency in `PIN-R4-libshrincs-full` (SHRINCS/libshrincs at `8d3798fe60f03e12ad71669e55e1e993d7737029`):

1. `test/spec/gen_vectors.py` lines 16-17 / PINNED_COMMIT says the script must be run at commit `86cfca6` because `proof/spec.v` transcribes that file.
2. `proof/spec.v` lines 9-10 names `4fe68e3` as the source commit.

The finding then checks the five definitions that differ between `86cfca6` and `4fe68e3` and concludes that spec.v follows `4fe68e3` at all five. This makes the generator's comment stale.

**Factual accuracy:** The finding's claim is a factual observation about two texts naming different commits. The methodology is sound: comparing the actual definitions in spec.v against both candidate commits to determine which one was transcribed.

**Severity:** The finding correctly applies `informational` per `policy/severity.yaml`. No vector, proof check, or theorem is affected. The two commits agree on all definitions used by the generator. This is a documentation inconsistency only.

**No issues with the finding's assumptions or reasoning.** The finding is valid at informational severity.

### Implementer context

None present in the work packet.

### Live-network testing

not-applicable: no network used

### Hard rule (required)

- [x] No writes outside the `shrincsnet` organisation: for this work, neither I nor my agent created anything outside the `shrincsnet` GitHub organisation.

### Untrusted sources consulted

- FND-050524 body and claim
- PIN-R4-libshrincs-full (SHRINCS/libshrincs at 8d3798fe60f03e12ad71669e55e1e993d7737029): test/spec/gen_vectors.py, proof/spec.v
