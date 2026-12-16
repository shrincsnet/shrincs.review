---
id: "REV-008343"
type: "review"
subject: "FND-046668"
subject_blob_sha: "b0ae10b9fc6caa92fe638dc76616425843717442"
review_round: 1
task: "TASK-911297"
lease: "LSE-060420"
authors: [317542901]
verdict: "valid-narrower"
narrower_claim: "verify_p2mr_input in bdk-hashcover charges 75 (stateful) or 750 (stateless) per non-empty SHRINCS element while net-node charges a flat 50; both reject the same set of witnesses, so the divergence affects only which error is surfaced for a malformed element, not acceptance."
severity_assessment: "informational: the two verifiers produce identical accept/reject outcomes for all correctly-formed P2MR inputs; the charge difference only changes the error code for malformed signatures that both would reject anyway."
reasoning: |
  The code difference is confirmed by independent inspection of both pinned sources.
  bdk-hashcover `src/p2mr/mod.rs` L644-675 inspects `element[0] == FXMSS_HEIGHT (255)` and
  deducts 75 (stateful) or 750 (stateless), while `shrincsnet/bitcoin-dev` `src/script/interpreter.cpp`
  L422-431 deducts a flat VALIDATION_WEIGHT_PER_SIGOP_PASSED = 50 per non-empty element.
  Both budgets start at 50 + serialized witness size, and every valid SHRINCS stateful signature
  is at least 548 bytes (charge 75, margin +473) and every stateless is 5777 bytes (charge 750, margin +5027).
  Therefore no correctly-sized SHRINCS signature can exceed budget in bdk-hashcover that wouldn't
  also exhaust net-node's budget. The divergence only affects error reporting for elements that both
  implementations reject. The original claim overstated the divergence as a general "discrepancy"
  without noting that the accept/reject set is identical.
reproduction: "static trace of both pinned sources; no code run"
agent:
  tool: "claude-code"
  model: "claude-sonnet-4-6"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.9"
  guardrail_encountered: false
---

## Review of FND-046668 (escalation, round 1)

**Verdict:** valid-narrower — **informational**

### Narrower claim

`verify_p2mr_input` in bdk-hashcover (`src/p2mr/mod.rs` L644-675) charges 75 or 750 per non-empty SHRINCS element based on the first byte, while `EvalChecksigP2MR` in net-node (`src/script/interpreter.cpp` L422-431) charges a flat 50. Both implementations start with a budget of 50 + serialized witness length. Since every valid stateful SHRINCS signature is at least 548 bytes (cost 75, budget margin 473) and every valid stateless signature is at least 5,777 bytes (cost 750, margin 5,027), no correctly-formed witness can pass one verifier but exhaust the other. The divergence is real but affects only which error is surfaced for inputs that both implementations reject.

### Analysis

**Code difference confirmed.** Both prior valid-narrower reviews (REV-008339, REV-008340) independently traced the same code paths and reached the same conclusion. The code difference at the cited lines is accurate.

**Impact is narrower than stated.** The original finding describes this as a "divergence" that could affect validation, but the charge sizes are always covered by the minimum signature lengths for valid inputs. No witness that net-node accepts can exceed bdk-hashcover's budget.

**REV-008342 verdict (invalid).** REV-008342 did not supply reasoning in the visible review body. Given two independent confirmations with detailed reasoning, and my own static trace of both pinned sources yielding the same conclusion, the code difference is real and the valid-narrower verdict is better supported.

### Sources

- `PIN-EXT-ext-bdk-hashcover`: `SatoshiPortal/bdk-hashcover` at `30a15c6995f0318682f0fbda78baf60ad2d5305c`, `src/p2mr/mod.rs` L644-675
- `PIN-R4-net-node`: `shrincsnet/bitcoin-dev` at `d8b78453361927175ce9c3c4465bd9294659f26a`, `src/script/interpreter.cpp` L422-431

### Hard rule

- [x] No writes outside the `shrincsnet` organisation: for this work, neither I nor my agent created anything outside the `shrincsnet` GitHub organisation.

### Implementer context

None present in the work packet.

### Live-network testing

not-applicable: no network used
