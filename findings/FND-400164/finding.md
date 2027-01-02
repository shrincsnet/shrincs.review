---
id: "FND-400164"
type: "finding"
title: "OpenSSL ecp_nistp521_group_set_curve ignores BN_bin2bn OOM NULL returns"
summary: "In openssl/openssl commit ab056904, crypto/ec/ecp_nistp521.c lines 1726-1729 ignore the return values of three BN_bin2bn calls and compare curve_p, curve_a, and curve_b via BN_cmp without checking for NULL, risking erroneous comparisons or crashes under allocation failure."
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
task: "TASK-175681"
lease: "LSE-454968"
targets:
  - "COD-ext-openssl-ecc-p521"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Low under policy/severity.yaml: unchecked allocation failure paths inside
  curve initialization that manifest only under OOM conditions, not on normal
  P-521 group setup.
claim: >-
  In openssl/openssl commit ab056904134ab9f6e6b624426531e3331ce46e5e,
  crypto/ec/ecp_nistp521.c (blob c624295e90aa303dab9383daba0934a2cff0c019)
  lines 1720-1732 allocate `curve_p`, `curve_a`, and `curve_b` via `BN_CTX_get`
  and check only `curve_b == NULL`. Lines 1726-1728 then invoke `BN_bin2bn`
  three times to load `nistp521_curve_params[0..2]` without checking whether any
  call returns `NULL` on limb-buffer allocation failure. Under OOM, `BN_cmp` at
  line 1729 compares a partially initialized or unchanged `BIGNUM` against the
  caller parameters and reports `EC_R_WRONG_CURVE_PARAMETERS` instead of a
  memory allocation error (and cannot distinguish OOM from bad curve params).
assumptions:
  - "Memory allocation inside BN_bin2bn fails while initializing a P-521 EC_GROUP."
evidence: >-
  Direct inspection of crypto/ec/ecp_nistp521.c lines 1720-1732 confirms the
  three BN_bin2bn return values are discarded before BN_cmp runs at line 1729.
  Only the earlier BN_CTX_get result (curve_b == NULL) is checked at line 1724.
finder_confidence: 0.97
prior_art: >-
  FND-075165 covers batch_mul dropping bit 521 of g_scalar in ecp_nistp521.c.
  FND-091718 covers mixed=0 EC_POINT_mul overflow in felem_square. Neither
  reports the discarded BN_bin2bn return values in group_set_curve.
pins:
  - pin: "PIN-EXT-ext-openssl-ecc"
    path: "crypto/ec/ecp_nistp521.c"
    blob: "c624295e90aa303dab9383daba0934a2cff0c019"
    lines: "1705-1741"
    symbol: "ossl_ec_GFp_nistp521_group_set_curve"
    permalink: "https://github.com/openssl/openssl/blob/ab056904134ab9f6e6b624426531e3331ce46e5e/crypto/ec/ecp_nistp521.c#L1705-L1741"
links:
  - type: "about"
    target: "COD-ext-openssl-ecc-p521"
  - type: "cites"
    target: "FND-075165"
    note: "Prior OpenSSL ecp_nistp521.c finding."
  - type: "cites"
    target: "FND-091718"
    note: "Prior OpenSSL P-521 arithmetic finding."
  - type: "cites"
    target: "SPC-waystone-pr1-hybrid-combiner"
    note: "Assigned task context on ECC library audit."
follow_ups: []
---

## What the text says

In `crypto/ec/ecp_nistp521.c` (lines 1705 to 1741), `ossl_ec_GFp_nistp521_group_set_curve` fetches three temporary bignums from the context, populates them from `nistp521_curve_params` with `BN_bin2bn`, and checks that they match the supplied curve parameters using `BN_cmp`.

## The issue

This finding is about OpenSSL rather than SHRINCS itself. After verifying that `curve_b` is non-null, lines 1726 to 1728 discard the return values of all three `BN_bin2bn` calls. If internal buffer allocation fails inside `BN_bin2bn`, it returns null, yet execution proceeds directly into `BN_cmp` on line 1729.

## Does it matter

Normal P-521 group initialization succeeds, so there is no impact when memory is available. Under allocation failure, the function masks the out-of-memory condition and reports `EC_R_WRONG_CURVE_PARAMETERS` instead of propagating an allocation error cleanly.

## What would fix it

Check all three `BN_bin2bn` return values for null before calling `BN_cmp`, jumping to the error label when allocation fails.

## Words I introduce

- **out-of-memory path**: the error branch taken when a heap allocation inside a bignum helper returns null.
