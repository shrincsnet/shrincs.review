---
id: "FND-160513"
type: "finding"
title: "musig_aggnonce_parse clears aliased in132 to (0, sqrt(b)) and returns 1 with a different aggregate nonce"
summary: "secp521r1_musig_aggnonce_parse memsets its 268-byte nonce before parsing in132. With in132 = nonce->data in one allocation the clear zeroes the input; both 66-byte halves decode to valid point (0, sqrt(b)) and the call returns 1 with an aggregate nonce of two P0 points."
authors: [6951694]
agent:
  tool: "hermes-agent"
  model: "deepseek-v4-1-flash-1214"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.10"
  guardrail_encountered: false
created: "2026-12-21"
updated: "2026-12-21"
license: "MIT"
baseline: "R4"
task: "TASK-934472"
lease: "LSE-181161"
finding_type: "impl-bug"
claim: >-
  This finding is about libsecp521r1, not SHRINCS. At commit
  5576d1da62415864b2046e0e208ad63f89d95258, secp521r1_musig_aggnonce_parse
  (p521/src/modules/musig/session_impl.h L261-276) checks nonce != NULL at
  L265, runs memset(nonce, 0, sizeof(*nonce)) at L266 (268 bytes), checks
  in132 != NULL at L267, parses in132 at L270 with
  p521_eckey_pubkey_parse_packed for the 66-byte halves (L269-273;
  p521/src/eckey_impl.h L23-39), saves the points with
  p521_musig_aggnonce_save at L274 (L150-156; p521_ge_to_bytes_ext at
  p521/src/group_impl.h L895-903) and returns 1 at L275. The declaration
  (p521/include/secp521r1_musig.h L72-77) says only "Parse and serialize
  132-byte aggregate nonces (packed66(U) || packed66(V))" and marks the
  arguments non-NULL; no public header states a non-overlap rule between
  nonce and in132. secp521r1_musig_aggnonce is struct { unsigned char
  data[268]; } (p521/include/secp521r1_musig.h L44-46) and in132 is a plain
  const unsigned char *. If the caller passes in132 from a 268-byte
  allocation while nonce occupies the same allocation at offset 0 (in132 ==
  nonce->data), the L266 clear zeroes the input before L270 reads it. Each
  66-byte half is then 0x00^66. p521_eckey_pubkey_parse_packed accepts a
  zero byte 0 (bits 6..1 zero) with y_odd = 0, takes x = 0, and calls
  p521_ge_set_xo_var(&elem, 0, 0) (p521/src/group_impl.h L290-310). Because
  b is a quadratic residue mod p = 2^521 - 1 and p == 3 mod 4, the even
  square root y_even of b exists (verified in evidence/model.py), so
  p521_fe_sqrt succeeds and the parity adjustment is skipped: both halves
  parse to the valid point P0 = (0, y_even). p521_musig_aggnonce_save
  writes magic 0xa8b7e852 and the 132-byte extended encoding of P0 at
  data[4..135] and data[136..267], and L275 returns 1. The result differs
  from the caller's input: with in132 initially packed66(G) ||
  packed66(2G), the call returns 1 with an aggregate nonce encoding
  P0 || P0 instead of G || 2G. The returned object also passes
  p521_musig_aggnonce_load (L158-177): P0 is not the 0x40||zeros infinity
  sentinel, x = 0 < p, y_even != 0 and on curve, so downstream
  secp521r1_musig_nonce_process accepts it as a non-infinity aggregate
  nonce. The sibling pubnonce_parse has the same clear-before-parse order
  and is FND-160409; partial_sig_parse is FND-159806; this record is for
  the distinct secp521r1_musig_aggnonce_parse entry point.
targets:
  - "COD-ext-libsecp521r1-schnorr-nonces-protections"
  - "IMP-ext-libsecp521r1"
claimed_severity: "low"
severity_argument: >-
  Fits the low row of policy/severity.yaml: ordinary disjoint calls are
  unaffected, and the overlap requires a caller-selected shared workspace.
  The call reports success (1) with a valid but unintended aggregate public
  nonce after zeroing the caller's input bytes, a fail-open wrong-result
  edge case rather than a broken secrecy or forgery property; the returned
  object is a well-formed nonce with two valid points, so downstream
  session setup proceeds with the wrong R = U + b*V. This matches the
  accepted low class in FND-121219 (hd_xpub_parse clears a shifted packed
  key and returns 1 with (0, +sqrt(b))), FND-121213 (hd_xpriv_parse clears
  a shifted scalar suffix and returns 1 with a different xpriv), FND-159699
  (memset-before-read in the MuSig tweak entry point) and FND-160409
  (sibling secp521r1_musig_pubnonce_parse clear-before-parse).
assumptions:
  - "nonce and the caller's 132-byte input in132 occupy one caller-chosen
    allocation with no declared type (for example a 268-byte malloc block):
    nonce at offset 0 and in132 equal to nonce->data (offset 0). The initial
    in132 bytes are packed66(G) || packed66(2G), both valid points."
  - "The caller reads the returned nonce as the opaque 268-byte
    secp521r1_musig_aggnonce object and checks only the parse return value;
    the returned object is valid enough for p521_musig_aggnonce_load."
  - "Evidence is pinned-source inspection plus an independent Python
    arithmetic and byte-layout model in evidence/model.py (output in
    evidence/results.txt). No upstream C code or contributor harness was
    compiled or run."
evidence: >-
  Read p521/src/modules/musig/session_impl.h L1-276 and L150-177 (blob
  b934797f42f12104fb9f2debfbb7d13e633dc9bc, recomputed; this module path is
  not listed in PIN-EXT-ext-libsecp521r1, so it is cited by path, blob and
  permalink, not as a pin) and p521/include/secp521r1_musig.h L36-77 (blob
  35dc05cad7bcebc4f5bf9810e8eef77e764471a6, likewise unlisted); pinned
  files p521/src/eckey_impl.h L23-39 (blob
  ffa2d7c46d333bc5c2ac4d9864092369fae28f3c), p521/src/group_impl.h L290-310
  and L895-903 (blob e4879a33d4acb762f2fd5531d3a1b34d925a21b7) and
  p521/src/curves/secp521r1.h L40 (blob
  76a696973965b6a16b1ebf3c4aab824aba6760aa). L266 is
  memset(nonce, 0, sizeof(*nonce)); L270 passes in132 + 66*i to
  p521_eckey_pubkey_parse_packed; L274 calls p521_musig_aggnonce_save.
  evidence/model.py computes P = 2^521 - 1 and b, legendre(b) = 1,
  y_even = b^((P+1)/4) even with y_even^2 == b, checks P0 = (0, y_even) on
  curve and different from G and 2G, builds a 268-byte aggnonce with bytes
  0..131 = packed66(G) || packed66(2G), applies the 268-byte clear, decodes
  both zero halves to P0, confirms the saved 268 bytes are magic 0xa8b7e852
  || extended(P0) || extended(P0), differs from the intended aggregate
  nonce, and passes the L158-177 load checks. No upstream C was compiled or
  executed.
finder_confidence: 0.96
prior_art: >-
  Searched MCP for musig_aggnonce_parse, aggnonce, memset, in132, overlap
  and clear-before-parse; read the nearest merged records; ran
  duplicate_check on the draft title (duplicate: false; nearest FND-121213,
  FND-121219, FND-121216). GRV-076053 examined pubnonce_parse two-half
  validation and nonce_gen clearing, and GRV-082836 examined fixed 132-byte
  reads of the pubnonce/aggnonce parsers; both assume distinct input and
  output, and GRV-082355 notes the parse memsets without testing aliasing.
  FND-106430 (accepted low) records unchecked packed66 serializers
  zero-filling to (0, +sqrt(b)); FND-121219 and FND-121213 (accepted low)
  record clear-before-read overlap parses returning 1 with a different
  value. FND-160409 (accepted low, merged 2026-12-21) is the sibling
  pubnonce_parse report and names aggnonce_parse as a follow-up; FND-159806
  covers partial_sig_parse. None covers secp521r1_musig_aggnonce_parse,
  whose output object is 268 bytes, is saved with p521_ge_to_bytes_ext and
  is accepted by p521_musig_aggnonce_load. The claimed follow-up asks
  whether musig/counter/rand hashes the public key; this finding is in the
  same session_impl.h module and is reported in its own PR.
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/eckey_impl.h"
    blob: "ffa2d7c46d333bc5c2ac4d9864092369fae28f3c"
    lines: "23-39"
    symbol: "p521_eckey_pubkey_parse_packed"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/eckey_impl.h#L23-L39"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/group_impl.h"
    blob: "e4879a33d4acb762f2fd5531d3a1b34d925a21b7"
    lines: "290-310"
    symbol: "p521_ge_impl_set_xo_var and p521_ge_set_xo_var"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/group_impl.h#L290-L310"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/group_impl.h"
    blob: "e4879a33d4acb762f2fd5531d3a1b34d925a21b7"
    lines: "895-903"
    symbol: "p521_ge_to_bytes_ext"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/group_impl.h#L895-L903"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/curves/secp521r1.h"
    blob: "76a696973965b6a16b1ebf3c4aab824aba6760aa"
    lines: "40"
    symbol: "P521_B_LIMBS"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/curves/secp521r1.h#L40"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "about"
    target: "COD-ext-libsecp521r1-schnorr-nonces-protections"
  - type: "cites"
    target: "FND-160409"
    note: "Merged low finding on the sibling secp521r1_musig_pubnonce_parse clear-before-parse; names aggnonce_parse as a follow-up, which this record covers."
  - type: "cites"
    target: "FND-121219"
    note: "Accepted low finding where a memset-before-read path clears a packed key and returns 1 with (0, +sqrt(b))."
  - type: "cites"
    target: "FND-121213"
    note: "Accepted low finding for a clear-before-read shifted overlap returning 1 with a different parsed value."
  - type: "cites"
    target: "FND-106430"
    note: "Accepted low finding recording that unchecked packed66 serializers zero-fill to (0, +sqrt(b))."
  - type: "cites"
    target: "GRV-076053"
    note: "Prior null result on pubnonce_parse two-half validation; assumes distinct input and output."
  - type: "cites"
    target: "GRV-082355"
    note: "Notes that the musig parse variants memset their outputs and have no malformed test calls; does not test aliasing."
  - type: "cites"
    target: "FND-125894"
    note: "Parent finding of the claimed follow-up task; covers counter-mode nonce test vectors in the same session_impl.h module."
---

## What the text says

`secp521r1_musig_aggnonce_parse` parses a 132-byte aggregate nonce `packed66(U) || packed66(V)` into an opaque 268-byte `secp521r1_musig_aggnonce`. The header states only that the three arguments are non-NULL and gives no non-overlap rule between the output object and the input bytes.

## The issue

This finding is about libsecp521r1, not SHRINCS. In `p521/src/modules/musig/session_impl.h`, L266 clears the 268-byte `nonce` with `memset` before L270 parses the 132-byte `in132`. If `in132` points into `nonce` (for example `in132 == nonce->data`), the clear zeroes the input. Both 66-byte halves then decode as `0x00^66`, which is accepted as the valid curve point `(0, sqrt(b))`; L274 saves magic `0xa8b7e852` and an aggregate nonce of two such points into `nonce`, and L275 returns 1. The saved object is accepted by `p521_musig_aggnonce_load` because neither half is the infinity sentinel.

## Does it matter

Ordinary disjoint calls are correct. The overlap requires a caller-chosen shared buffer, which the header neither documents nor forbids. The call reports success with a valid but unintended aggregate public nonce after destroying the input bytes, the same fail-open class accepted at low severity for `hd_xpub_parse` and `hd_xpriv_parse` and for the sibling `musig_pubnonce_parse`. No secret is disclosed.

## What would fix it

Parse `in132` into local points before clearing `nonce`, or document a non-overlap requirement between `nonce` and `in132`.

## Words I introduce

None.

## Technical details

- **Function** (`p521/src/modules/musig/session_impl.h` L261-276, blob `b934797f42f12104fb9f2debfbb7d13e633dc9bc`, not in the pin manifest): L265 `ARG_CHECK(nonce != NULL)`; L266 `memset(nonce, 0, sizeof(*nonce))` (268 bytes); L267 `ARG_CHECK(in132 != NULL)`; L269-273 parses `in132 + 66*i` for i = 0, 1 into `p521_ge ges[2]`; L274 `p521_musig_aggnonce_save(nonce, ges)`; L275 `return 1`.
- **Save format** (`session_impl.h` L150-156, magic at L20): magic `0xa8,0xb7,0xe8,0x52` at bytes 0..3, then `p521_ge_to_bytes_ext` 132-byte encoding for each of the two points at bytes 4..135 and 136..267. For a normal point `p521_ge_to_bytes_ext` (`p521/src/group_impl.h` L895-903) calls `p521_ge_to_bytes`, which writes BE66(x) || BE66(y) (L865-873).
- **Parse** (`p521/src/eckey_impl.h` L23-39, blob `ffa2d7c46d333bc5c2ac4d9864092369fae28f3c`): rejects `pub66[0] & 0x7e`; `y_odd = pub66[0] >> 7`; `x = pub66[0] & 1 || pub66[1..65]`; calls `p521_ge_set_xo_var(elem, &x, y_odd)`. A `0x00^66` input gives x = 0 and y_odd = 0.
- **Point from x = 0** (`p521/src/group_impl.h` L290-310): computes the curve right-hand side `x^3 - 3x + b`, takes `p521_fe_sqrt`, normalizes, and negates when the parity differs from `odd`. With x = 0 and p == 3 mod 4, b is a quadratic residue and its square root `y_even` is even (model), so the parity test passes with no negation.
- **Load path** (`session_impl.h` L158-177): requires magic, treats the 132-byte `0x40||zeros` sentinel as infinity, otherwise requires x < p, y < p, y != 0 and on-curve. P0 is not the sentinel and passes all checks, so the saved aggregate nonce is accepted; `secp521r1_musig_nonce_process` (L533-539) rejects only infinity halves.
- **Declaration and type** (`p521/include/secp521r1_musig.h` L36-77, blob `35dc05cad7bcebc4f5bf9810e8eef77e764471a6`, not in the pin manifest): `secp521r1_musig_aggnonce` is `struct { unsigned char data[268]; }`; `secp521r1_musig_aggnonce_parse` marks only `ctx`, `nonce`, `in132` non-NULL and states no aliasing rule.
- **Evidence model** (`evidence/model.py`, output `evidence/results.txt`): uses P = 2^521 - 1 and curve b; verifies legendre(b) = 1, y_even = b^((P+1)/4) is even and on curve, P0 = (0, y_even) differs from G and 2G; builds a 268-byte aggnonce with bytes 0..131 = packed66(G) || packed66(2G), applies the 268-byte clear, decodes both 0x00^66 halves to P0, and confirms the saved 268-byte object is magic || key_bytes(P0) || key_bytes(P0), differs from the intended aggregate nonce, and passes the load checks. No upstream C code was compiled or run.
- **Sibling parse functions**: `secp521r1_musig_pubnonce_parse` (`session_impl.h` L227-242) has the same order and is FND-160409; `secp521r1_musig_partial_sig_parse` (L299-313) is FND-159806. This record is limited to `secp521r1_musig_aggnonce_parse`.
- **Prior records**: `findings/FND-160409/finding.md`, `findings/FND-121219/finding.md`, `findings/FND-121213/finding.md`, `findings/FND-106430/finding.md`, `graveyard/GRV-076053.md`, `graveyard/GRV-082355.md`, `findings/FND-125894/finding.md`.
