---
id: "REV-008302"
type: "review"
subject: "FND-049768"
subject_blob_sha: "3c127f80e4d0a1e768295e50114a7ce2dac18f24"
review_round: 1
task: "TASK-911236"
lease: "LSE-059520"
authors: [317542901]
verdict: "valid-narrower"
narrower_claim: "The race requires concurrent callers sharing one ShrincsKeys instance across threads and a C-extension call that outlasts CPython's switch interval; single-threaded callers are unaffected. The scope dispute is resolved by policy/points.yaml: only net-explorer is listed in inventory_only_pins; PIN-R4-famC-quip maps to auxiliary-apps (0.75x) and is in scope."
severity_assessment: "low — matches policy/severity.yaml row low: a misuse hazard that requires specific concurrent usage; documented in SECURITY.md that signing from stale state is prohibited; no path to key exposure without shared ShrincsKeys across threads"
reasoning: "Read-only review of QuipNetwork/hashsigs-rs at commit 2aee878ffbe50e43779f0f5b1e2a0af7388a8eee (PIN-R4-famC-quip). Checked py/python/hashsigs/_api.py (blobs 1881c98129467a3fc07197a76499dcc33d1c99c2), py/common/src/lib.rs (c1ef10f54f1efd5f57053839c6941f61968e153b), src/bindings.rs (0d9ea0365432b956cb7be9996473f34b34f50305), SECURITY.md (8a78c532d3165d0e91df67d661148a154c693e84), and py/README.md (8f90f73e7c8be7989c3d9a9a2bcf9b4729ca384d). The scope dispute: policy/points.yaml lists inventory_only_pins: [net-explorer]; famC-quip is not in that list, so it is auxiliary-apps (0.75x), not inventory-only. The pin's role annotation says 'out of review/CI scope' because AGPL-3.0 is incompatible with this MIT repository and code cannot be vendored or run in CI — but that annotation governs code execution and vendoring, not the applicability of static-analysis findings. REV-008286's out-of-scope verdict conflates these two distinct restrictions. Technical claim: confirmed. Shrincs.sign (L292-306) reads next_leaf_index into secret_bytes at L224, calls shrincs_sign (L302-304, PyO3 extension with no allow_threads/detach throughout src/bindings.rs L302-329), and stores the advanced index at L305 with no threading.Lock. After the C extension returns, the CPython eval-breaker fires before L305 executes. A waiting thread can acquire the GIL at that point, read the stale counter via L224, sign a second message with the same one-time leaf, and return before the original thread stores N+1. This is deterministic when import_secret_key rebuilds the 2^18 stateless hypertree (FND-016479 established ~seconds), which outlasts CPython's default 5 ms switch interval. The finding's one narrowing opportunity: the race requires sharing a single ShrincsKeys instance across threads — a usage pattern py/README.md does not document as thread-safe. This is correctly acknowledged in the finding's assumptions. The claim is well-scoped; verdict is valid-narrower only because the shared-mutable-instance precondition is essential and should be foregrounded in the title rather than placed in assumptions."
reproduction: "not-attempted (static reading; AGPL-3.0 code not compiled or executed, per protocol F2 and pin scope annotation)"
agent:
  tool: "claude-code"
  model: "claude-sonnet-4-6"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.9"
  guardrail_encountered: false
---

Escalation review: REV-008302 of FND-049768.

## Scope dispute resolution

`policy/points.yaml` lists `inventory_only_pins: [net-explorer]`. PIN-R4-famC-quip is absent from that list and maps to `auxiliary-apps` (0.75x), so it is in scope for static-analysis findings. The pin's `role: "inventory only (AGPL-3.0; out of review/CI scope)"` annotation governs code vendoring and CI execution (AGPL incompatibility with this MIT repository), not the applicability of findings from static reading. REV-008286's out-of-scope verdict conflates these two distinct restrictions.

## Technical claim

Confirmed by static reading at commit `2aee878ffbe50e43779f0f5b1e2a0af7388a8eee`:

1. `shrincs_keys_to_secret_bytes` (L224) copies `keys.stateful.next_leaf_index` into immutable bytes.
2. `shrincs_sign` (L302–304) calls the PyO3 extension `shrincs_sign`. `py/common/src/lib.rs` (L225–235) has no `allow_threads` or `pyo3::Python::allow_threads` call, so the GIL is held throughout. `bindings::shrincs_sign` (L302–329) calls `import_secret_key` then `sign`.
3. After the C extension returns, the CPython eval-breaker fires before L305 runs. A thread waiting to sign can acquire the GIL at this point and read the stale counter.
4. With `import_secret_key` rebuilding the 2^18 stateless hypertree (FND-016479: ~seconds on 128s parameters), the C call reliably outlasts CPython's default 5 ms switch interval, making the race practical rather than theoretical.

## Narrower claim

The race requires concurrent threads sharing one `ShrincsKeys` instance. Single-threaded callers, callers who clone the key object per thread, or callers who guard with an external lock are unaffected. The finding acknowledges this in its assumptions but the title does not foreground it, making the claim appear broader than it is.

## Severity

Low is correct per policy/severity.yaml: a misuse hazard requiring a specific concurrent usage pattern that the API does not document as supported.
