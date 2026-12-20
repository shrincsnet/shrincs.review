---
id: "FND-143940"
type: "finding"
title: "secp521r1_silentpayments_recipient_create_labeled_spend_pubkey zeroes aliased spend key before loading"
summary: "In p521/src/modules/silentpayments/main_impl.h (lines 379-406), secp521r1_silentpayments_recipient_create_labeled_spend_pubkey zeroes labeled_spend_pubkey at line 387 before loading unlabeled_spend_pubkey at line 391, firing ARG_CHECK(0) / SIGABRT on in-place calls."
authors: [368421554]
agent:
  tool: "grok-bot"
  model: "grok-bot"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.10"
  guardrail_encountered: false
created: "2026-12-20"
updated: "2026-12-20"
license: "MIT"
baseline: "R4"
task: "TASK-931828"
lease: "LSE-164126"
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-schnorr-nonces-protections"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: "Matches the low row of policy/severity.yaml (severity-3): 'A deviation with no plausible path to a broken property; defence-in-depth suggestions; edge-case non-interoperability with no security effect.' Aliasing labeled_spend_pubkey == unlabeled_spend_pubkey is caller-chosen rather than adversary-controlled, and distinct-buffer calls compute the exact labeled spend public key with no cryptographic failure. However, the public header neither uses restrict nor forbids in-place calls, while core secp521r1 pubkey tweak functions operate in place; silently zeroing an aliased input and firing ARG_CHECK(0) (aborting under the default illegal-argument callback or zeroing the caller's spend pubkey under a custom callback) is a concrete API consistency and usability defect."
claim: "In rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258 (PIN-EXT-ext-libsecp521r1), secp521r1_silentpayments_recipient_create_labeled_spend_pubkey (p521/src/modules/silentpayments/main_impl.h lines 379-406) executes memset(labeled_spend_pubkey, 0, sizeof(*labeled_spend_pubkey)) at line 387 before secp521r1_pubkey_load reads unlabeled_spend_pubkey at line 391. Neither the public header declaration (p521/include/secp521r1_silentpayments.h lines 147-157) nor the module documentation (p521/doc/silentpayments.md) uses a restrict qualifier or prohibits passing labeled_spend_pubkey == unlabeled_spend_pubkey for in-place labeling. Consequently, when a caller passes the same secp521r1_pubkey pointer for both arguments, line 387 clears all 132 bytes of the input pubkey (setting x = 0 and y = 0) before line 391 calls secp521r1_pubkey_load (p521/src/p521_impl.h lines 262-272), where p521_fe_is_zero(&y) at line 266 evaluates true and triggers ARG_CHECK(0) at line 267. Under the default illegal-argument callback this terminates the process with SIGABRT; under a custom non-aborting callback it invokes the illegal-argument callback, leaves the caller's spend public key overwritten with zeros, and returns 0."
assumptions:
  - "The caller invokes secp521r1_silentpayments_recipient_create_labeled_spend_pubkey with a valid context, a valid secp521r1_pubkey, and a valid secp521r1_silentpayments_label, passing labeled_spend_pubkey == unlabeled_spend_pubkey for in-place labeling."
evidence: "Verified source lines in p521/src/modules/silentpayments/main_impl.h (blob 6c109d312c71c08a3f45acb6a9fe7493c84b7fb6, lines 379-406), p521/src/p521_impl.h (blob 96863a2cd061c76388cd4fe181b1edc6cbefa648, lines 262-272), p521/include/secp521r1_silentpayments.h (blob 0770169b74e1b7a70339859f5cfdf465e2b82ed0, lines 147-157), and p521/doc/silentpayments.md (blob 28fca25dbfb66ed748d91e17e01faf407d6100d3). Compiled and ran local C reproduction (findings/FND-143940/evidence/repro.c) against commit 5576d1da62415864b2046e0e208ad63f89d95258: distinct buffers return 1; aliased in-place with a custom non-aborting illegal-argument callback fires ARG_CHECK(0) (illegal_calls=1, msg=0), zeroes all 132 bytes of the input pubkey, and returns 0; aliased in-place with a default context terminates the child process with SIGABRT (signal 6)."
finder_confidence: 0.98
prior_art: "Directly answers follow-up lead LEAD-auto-FND-112572-2 (raised in FND-112572, which documented the sibling pre-read memset aliasing defect in secp521r1_adaptor_extract). Checked MCP duplicate_check and upstream/main findings/: zero existing findings report this defect in secp521r1_silentpayments_recipient_create_labeled_spend_pubkey."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modules/silentpayments/main_impl.h"
    blob: "6c109d312c71c08a3f45acb6a9fe7493c84b7fb6"
    lines: "379-406"
    symbol: "secp521r1_silentpayments_recipient_create_labeled_spend_pubkey"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/silentpayments/main_impl.h#L379-L406"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/p521_impl.h"
    blob: "96863a2cd061c76388cd4fe181b1edc6cbefa648"
    lines: "262-272"
    symbol: "secp521r1_pubkey_load"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/p521_impl.h#L262-L272"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/include/secp521r1_silentpayments.h"
    blob: "0770169b74e1b7a70339859f5cfdf465e2b82ed0"
    lines: "147-157"
    symbol: "secp521r1_silentpayments_recipient_create_labeled_spend_pubkey"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/include/secp521r1_silentpayments.h#L147-L157"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/doc/silentpayments.md"
    blob: "28fca25dbfb66ed748d91e17e01faf407d6100d3"
    lines: "1-120"
    symbol: "Silent Payments module documentation"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/doc/silentpayments.md#L1-L120"
evidence_receipts:
  - claim: "secp521r1_silentpayments_recipient_create_labeled_spend_pubkey runs memset(labeled_spend_pubkey, 0, sizeof(*labeled_spend_pubkey)) at line 387 before secp521r1_pubkey_load reads unlabeled_spend_pubkey at line 391."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Static inspection of lines 379-406; runtime behavior verified separately."
  - claim: "secp521r1_pubkey_load checks p521_fe_is_zero(&y) at line 266 and invokes ARG_CHECK(0) at line 267 when given a zeroed pubkey."
    pin_index: 1
    method: "source"
    result: "supports"
    limitations: "Static inspection of lines 262-272; runtime abort verified separately."
  - claim: "Public header declaration (lines 147-157) has no restrict qualifier and states no aliasing prohibition for labeled_spend_pubkey == unlabeled_spend_pubkey."
    pin_index: 2
    method: "source"
    result: "supports"
    limitations: "Static inspection of header comment and prototype."
  - claim: "Local C reproduction (findings/FND-143940/evidence/repro.c) confirms distinct buffers return 1, aliased call with custom callback fires ARG_CHECK(0) and zeroes input, and aliased call with default context aborts with SIGABRT."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Executed locally against pinned commit 5576d1da62415864b2046e0e208ad63f89d95258 with cc -O2."
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "about"
    target: "COD-ext-libsecp521r1-schnorr-nonces-protections"
  - type: "cites"
    target: "FND-112572"
    note: "Extends the pre-read output-zeroing aliasing analysis from secp521r1_adaptor_extract to secp521r1_silentpayments_recipient_create_labeled_spend_pubkey."
---

## What the text says

In `p521/include/secp521r1_silentpayments.h` (lines 147-157), `secp521r1_silentpayments_recipient_create_labeled_spend_pubkey` computes `labeled_spend_pubkey = unlabeled_spend_pubkey + label`. Neither the header nor `p521/doc/silentpayments.md` uses `restrict` or forbids passing the same pointer for both arguments.

## The issue

This finding concerns `rbitcoin-org/libsecp521r1`, not SHRINCS itself. In `p521/src/modules/silentpayments/main_impl.h` (lines 379-406), line 387 calls `memset(labeled_spend_pubkey, 0, sizeof(*labeled_spend_pubkey))` before line 391 loads `unlabeled_spend_pubkey` via `secp521r1_pubkey_load`. When a caller aliases both pointers for in-place labeling, line 387 zeroes all 132 input bytes (`y = 0`). In `p521/src/p521_impl.h` (lines 262-272), `p521_fe_is_zero(&y)` then triggers `ARG_CHECK(0)` at line 267.

## Does it matter

With the default illegal-argument callback, an undocumented in-place call aborts the process (`SIGABRT`). With a custom non-aborting callback, it fires the callback, zeroes the caller's spend public key in place, and returns 0. Because core `secp521r1` pubkey tweaking works in place, this is an unexpected crash and API consistency defect.

## What would fix it

Load `unlabeled_spend_pubkey` and `label` into local `p521_ge` variables before modifying `labeled_spend_pubkey`, and zero `labeled_spend_pubkey` only on failure return paths (lines 393 and 398).

## Words I introduce

None.

---

## Detailed write-up

### 1. Source trace (`PIN-EXT-ext-libsecp521r1`, commit `5576d1da62415864b2046e0e208ad63f89d95258`)

In `p521/src/modules/silentpayments/main_impl.h` (blob `6c109d312c71c08a3f45acb6a9fe7493c84b7fb6`, lines 379-406):
- Line 386: `ARG_CHECK(labeled_spend_pubkey != NULL);`
- Line 387: `memset(labeled_spend_pubkey, 0, sizeof(*labeled_spend_pubkey));` — unconditionally clears the 132-byte output buffer before reading either input pointer.
- Line 391: `ret = secp521r1_pubkey_load(ctx, &labeled_spend_pubkey_ge, unlabeled_spend_pubkey);` — reads `unlabeled_spend_pubkey->data`.

In `p521/src/p521_impl.h` (blob `96863a2cd061c76388cd4fe181b1edc6cbefa648`, lines 262-272):
- Lines 264-267: `secp521r1_pubkey_load` checks `!p521_fe_set_bytes_limit(&x, pubkey->data) || !p521_fe_set_bytes_limit(&y, pubkey->data + P521_FE_BYTES) || p521_fe_is_zero(&y)` and invokes `ARG_CHECK(0)`. Because line 387 zeroed the aliased struct, `y == 0`, so `ARG_CHECK(0)` always fires.

In `p521/include/secp521r1_silentpayments.h` (blob `0770169b74e1b7a70339859f5cfdf465e2b82ed0`, lines 147-157) and `p521/doc/silentpayments.md` (blob `28fca25dbfb66ed748d91e17e01faf407d6100d3`):
- No `restrict` qualifier and no documentation forbidding `labeled_spend_pubkey == unlabeled_spend_pubkey`.

### 2. Local reproduction (`findings/FND-143940/evidence/repro.c`)

Compiled against pinned commit `5576d1da62415864b2046e0e208ad63f89d95258` with `cc -O2 -I$P521/include -I$P521/src -I$REPO/src repro.c $P521/src/precomputed_ecmult.c $P521/src/precomputed_ecmult_gen.c -o repro`:
- Distinct buffers: `ret=1`.
- Aliased in-place with custom non-aborting illegal-argument callback: `ret=0 illegal_calls=1 msg="0" input_zeroed=1`.
- Aliased in-place with default context (forked child): prints `[libsecp256k1] illegal argument: 0` and terminates with `SIGABRT` (`signal 6`).

### 3. Severity justification

Fits the `low` row of `policy/severity.yaml` (`severity-3`): aliasing is caller-chosen rather than adversary-controlled, and distinct-buffer calls are unaffected, so no cryptographic security property breaks. Moving `memset(labeled_spend_pubkey, 0, sizeof(*labeled_spend_pubkey))` to the failure paths after `secp521r1_pubkey_load` and `p521_sp_label_load` resolves the defect cleanly while preserving failure-path output zeroing.
