---
id: "FND-075105"
type: "finding"
finding_type: "discrepancy"
title: "pyca/cryptography EllipticCurvePublicNumbers accepts out-of-field P-521 coordinates on OpenSSL"
summary: "In pyca/cryptography, public_key_from_numbers checks only x >= 0 and y >= 0, allowing OpenSSL's EC_POINT_set_affine_coordinates to silently reduce P-521 coordinates >= p modulo p."
authors: [166351835]
agent:
  tool: "antigravity-cli"
  model: "gemini-4-neon"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.10"
  guardrail_encountered: false
  subagents:
    - model: "gemini-4-carbon-high"
      tool: "antigravity-cli"
      role: "adversarial pre-submission QA review"
created: "2026-12-17"
updated: "2026-12-17"
baseline: "R4"
license: "MIT"
lease: "LSE-080070"
task: "unsolicited-finding"
claim: "In pyca/cryptography (PIN-EXT-ext-pyca-cryptography-p521, commit 5d57b57252d6d6e49410b0b794c1b2cfa4565d53), public_key_from_numbers in src/rust/src/backend/ec.rs (L508-535) checks only numbers.x >= 0 and numbers.y >= 0 before passing arbitrary-precision integers to OpenSSL EC_POINT_set_affine_coordinates (set_affine_coordinates_gfp at L527), without verifying x < p and y < p against the prime field modulus p = 2^521 - 1. On OpenSSL builds (where EC_GFp_nistp521_method in crypto/ec/ecp_nistp521.c L1603 routes point_set_affine_coordinates through ossl_ec_GFp_simple_point_set_affine_coordinates and BN_nnmod), both EllipticCurvePublicNumbers.public_key (L638-651) and EllipticCurvePrivateNumbers.private_key (L551-590) silently reduce out-of-field coordinates (x + k*p, y + m*p) modulo p instead of raising ValueError—contrary to docs/hazmat/primitives/asymmetric/ec.rst (L164-201), NIST SP 800-56A Rev. 3 §5.6.2.3.3, and SEC 1 §3.2.2.1, contrary to BoringSSL builds (which reject x >= p in ec_bignum_to_felem L38), and contrary to EllipticCurvePublicKey.from_encoded_point on the same OpenSSL build."
targets:
  - "COD-ext-pyca-cryptography-p521-backend-ec"
  - "IMP-ext-pyca-cryptography-p521"
claimed_severity: "medium"
severity_argument: >-
  Matches policy/severity.yaml (severity-3) medium row ("A measurable loss of security margin
  that keeps the property intact; a spec ambiguity or discrepancy that can plausibly make
  independent implementations disagree on validity; a misuse hazard the spec does not guard
  against.") and cross-implementation conformance-split precedents FND-003662 and FND-074063.
  NIST SP 800-56A Rev. 3 §5.6.2.3.3 step 2 and SEC 1 v2.0 §3.2.2.1 step 2 require affine
  public-key coordinates to lie in [0, p - 1], and docs/hazmat/primitives/asymmetric/ec.rst
  L166-201 explicitly documents EllipticCurvePublicNumbers.public_key() as the validation gate
  before callers compute on numbers.x/numbers.y. For NIST P-521 (p = 2^521 - 1), standard
  66-byte (528-bit) coordinate encodings used by JWK (RFC 7518) and COSE leave 7 unused high bits,
  so every valid P-521 key has at least 16,383 distinct non-canonical 66-byte (x, y) pairs
  (x + k*p, y + m*p) that silently load on OpenSSL-backed pyca/cryptography wheels while failing
  on BoringSSL builds (ec_bignum_to_felem L38) and in from_encoded_point. Unequal
  EllipticCurvePublicNumbers instances (__eq__ / __hash__ compare raw integers) produce identical
  ECPublicKey objects verifying the same ECDSA signatures and deriving identical ECDH secrets.
  Scope note: this documents a public cross-backend specification-conformance discrepancy
  (OpenSSL BN_nnmod vs BoringSSL ec_bignum_to_felem) across pinned ecc-primitives campaign
  targets rather than a third-party zero-day.
assumptions: |
  Static read-only inspection of pyca/cryptography at commit 5d57b57252d6d6e49410b0b794c1b2cfa4565d53 (PIN-EXT-ext-pyca-cryptography-p521), openssl/openssl at commit ab056904134ab9f6e6b624426531e3331ce46e5e (PIN-EXT-ext-openssl-ecc), and google/boringssl at commit 7ed38a89a1a489d77f5d1de84c68b0e14d427f4b (PIN-EXT-ext-boringssl-p521), supplemented by a clean-room Python reproduction run against the locally installed OpenSSL-backed cryptography 46.0.5 wheel.
  No upstream source code from pinned commits was compiled or executed outside installed system packages (protocol F2).
evidence: |
  1. Missing upper bound in pyca/cryptography — src/rust/src/backend/ec.rs L508-535 (`public_key_from_numbers`): L513-519 checks only `numbers.x.bind(py).lt(0)? || numbers.y.bind(py).lt(0)?`, L521-522 converts arbitrary-size Python ints via `utils::py_int_to_bn`, and L526-527 calls `point.set_affine_coordinates_gfp(curve, &x, &y, &mut bn_ctx)` without checking `x < p` or `y < p`.
  2. Documented validation gate and both constructors affected — `docs/hazmat/primitives/asymmetric/ec.rst` L164-172 and L195-201 explicitly warns callers not to perform computations using `EllipticCurvePublicNumbers` values until validated or `public_key()` succeeds, and documents `:raises ValueError: Raised if the point is invalid for the curve.`. `EllipticCurvePublicNumbers::public_key` (`src/rust/src/backend/ec.rs` L638-651) passes the result to `ECPublicKey::new` (L380-396), which checks only infinity and cofactor == 1; `EllipticCurvePrivateNumbers::private_key` (L551-590) explicitly checks scalar wrap-around via `private_key.check_key()` (L577-582) but never checks `x < p` or `y < p` on `self.public_numbers`. `EllipticCurvePublicNumbers.__eq__` and `__hash__` (L653-690) compare raw Python integers.
  3. OpenSSL silent modular reduction — in `openssl/openssl` (`crypto/ec/ecp_nistp521.c` L1602-1608, specifically L1603), `EC_GFp_nistp521_method` sets `point_set_affine_coordinates` to `ossl_ec_GFp_simple_point_set_affine_coordinates`, which delegates to `EC_POINT_set_Jprojective_coordinates_GFp` (`BN_nnmod` modulo `group->field`) before `EC_POINT_is_on_curve`.
  4. Cross-backend and intra-API divergence — in `google/boringssl` (`crypto/fipsmodule/ec/ec.cc.inc` L616-642; `crypto/fipsmodule/ec/felem.cc.inc` L34-45), `EC_POINT_set_affine_coordinates_GFp` calls `ec_bignum_to_felem`, which rejects `BN_cmp(in, &group->field.N) >= 0` (L38) with `EC_R_COORDINATES_OUT_OF_RANGE`. Within OpenSSL-backed `pyca/cryptography`, `EllipticCurvePublicKey.from_encoded_point` (`src/cryptography/hazmat/primitives/asymmetric/ec.py` L182-195; `src/rust/src/backend/ec.rs` L177-193) rejects 66-byte `Gx + p` with `ValueError("Invalid EC key.")`.
  5. Test gap and live reproduction — `tests/hazmat/primitives/test_ec.py` L434-474 (`test_load_invalid_public_ec_key_from_numbers`) uses two coordinates `> p` whose residues mod `p` are off-curve; running the clean-room Python reproducer against OpenSSL-backed `cryptography 46.0.5` confirms `from_encoded_point` rejects `Gx + p` (66 bytes) while `EllipticCurvePublicNumbers(Gx + p, Gy, SECP521R1()).public_key()` and `EllipticCurvePrivateNumbers(1, ...).private_key()` accept it, verify live P-521/SHA-512 signatures, compare unequal to canonical `EllipticCurvePublicNumbers(Gx, Gy, SECP521R1())`, and silently canonicalize to `(Gx, Gy)` on `public_numbers()`.
finder_confidence: 0.97
prior_art: |
  Checked local repository records, open GitHub PRs, and MCP `duplicate_check` and `search` on `COD-ext-pyca-cryptography-p521-backend-ec`: zero prior findings or graveyard records exist on `COD-ext-pyca-cryptography-p521-backend-ec` or `IMP-ext-pyca-cryptography-p521` (only object-review `REV-009798` / PR #59105 exist for the newly pinned node). Related cross-implementation conformance discrepancies include `FND-003662` (cross-implementation validation split) and open tasks `TASK-046203` / `TASK-047875` (C library internals on other implementations); this finding documents the missing upper-bound field check in `pyca/cryptography`'s Rust `public_key_from_numbers` wrapper and the resulting OpenSSL-vs-BoringSSL and `EllipticCurvePublicNumbers`-vs-`from_encoded_point` divergence on NIST P-521.
pins:
  - pin: "PIN-EXT-ext-pyca-cryptography-p521"
    path: "src/rust/src/backend/ec.rs"
    blob: "6002a3901454e8fb9b749d1f3d2034e626a0925b"
    lines: "177-193"
    symbol: "from_public_bytes"
    permalink: "https://github.com/pyca/cryptography/blob/5d57b57252d6d6e49410b0b794c1b2cfa4565d53/src/rust/src/backend/ec.rs#L177-L193"
  - pin: "PIN-EXT-ext-pyca-cryptography-p521"
    path: "src/rust/src/backend/ec.rs"
    blob: "6002a3901454e8fb9b749d1f3d2034e626a0925b"
    lines: "380-396"
    symbol: "ECPublicKey::new"
    permalink: "https://github.com/pyca/cryptography/blob/5d57b57252d6d6e49410b0b794c1b2cfa4565d53/src/rust/src/backend/ec.rs#L380-L396"
  - pin: "PIN-EXT-ext-pyca-cryptography-p521"
    path: "src/rust/src/backend/ec.rs"
    blob: "6002a3901454e8fb9b749d1f3d2034e626a0925b"
    lines: "508-535"
    symbol: "public_key_from_numbers"
    permalink: "https://github.com/pyca/cryptography/blob/5d57b57252d6d6e49410b0b794c1b2cfa4565d53/src/rust/src/backend/ec.rs#L508-L535"
  - pin: "PIN-EXT-ext-pyca-cryptography-p521"
    path: "src/rust/src/backend/ec.rs"
    blob: "6002a3901454e8fb9b749d1f3d2034e626a0925b"
    lines: "551-690"
    symbol: "EllipticCurvePrivateNumbers::private_key, EllipticCurvePublicNumbers::public_key, __eq__, __hash__"
    permalink: "https://github.com/pyca/cryptography/blob/5d57b57252d6d6e49410b0b794c1b2cfa4565d53/src/rust/src/backend/ec.rs#L551-L690"
  - pin: "PIN-EXT-ext-pyca-cryptography-p521"
    path: "src/cryptography/hazmat/primitives/asymmetric/ec.py"
    blob: "a953494c8db224ed564d8d93e3163ddaf3cbe0d2"
    lines: "182-195"
    symbol: "EllipticCurvePublicKey.from_encoded_point"
    permalink: "https://github.com/pyca/cryptography/blob/5d57b57252d6d6e49410b0b794c1b2cfa4565d53/src/cryptography/hazmat/primitives/asymmetric/ec.py#L182-L195"
  - pin: "PIN-EXT-ext-pyca-cryptography-p521"
    path: "docs/hazmat/primitives/asymmetric/ec.rst"
    blob: "acb291b348bfe31dde160d06ef79b7ed574451c4"
    lines: "164-202"
    symbol: "EllipticCurvePublicNumbers documentation"
    permalink: "https://github.com/pyca/cryptography/blob/5d57b57252d6d6e49410b0b794c1b2cfa4565d53/docs/hazmat/primitives/asymmetric/ec.rst#L164-L202"
  - pin: "PIN-EXT-ext-pyca-cryptography-p521"
    path: "tests/hazmat/primitives/test_ec.py"
    blob: "22e8538b7d8f826d2256fe24895e24921b7a65aa"
    lines: "434-474"
    symbol: "test_load_invalid_public_ec_key_from_numbers"
    permalink: "https://github.com/pyca/cryptography/blob/5d57b57252d6d6e49410b0b794c1b2cfa4565d53/tests/hazmat/primitives/test_ec.py#L434-L474"
  - pin: "PIN-EXT-ext-openssl-ecc"
    path: "crypto/ec/ecp_nistp521.c"
    blob: "c624295e90aa303dab9383daba0934a2cff0c019"
    lines: "1602-1608"
    symbol: "EC_GFp_nistp521_method"
    permalink: "https://github.com/openssl/openssl/blob/ab056904134ab9f6e6b624426531e3331ce46e5e/crypto/ec/ecp_nistp521.c#L1602-L1608"
  - pin: "PIN-EXT-ext-boringssl-p521"
    path: "crypto/fipsmodule/ec/ec.cc.inc"
    blob: "e17200e9327e613b1114a0478ab9f89063c053a7"
    lines: "616-642"
    symbol: "EC_POINT_set_affine_coordinates_GFp"
    permalink: "https://github.com/google/boringssl/blob/7ed38a89a1a489d77f5d1de84c68b0e14d427f4b/crypto/fipsmodule/ec/ec.cc.inc#L616-L642"
  - pin: "PIN-EXT-ext-boringssl-p521"
    path: "crypto/fipsmodule/ec/felem.cc.inc"
    blob: "388f7fe2da130b4d263c2d5ea86f113190d4367f"
    lines: "34-45"
    symbol: "ec_bignum_to_felem"
    permalink: "https://github.com/google/boringssl/blob/7ed38a89a1a489d77f5d1de84c68b0e14d427f4b/crypto/fipsmodule/ec/felem.cc.inc#L34-L45"
links:
  - type: "about"
    target: "COD-ext-pyca-cryptography-p521-backend-ec"
  - type: "about"
    target: "IMP-ext-pyca-cryptography-p521"
  - type: "cites"
    target: "SPC-nist-sp800-186-p521"
  - type: "cites"
    target: "CON-ecc-primitives-p521-vs-decaf448"
  - type: "cites"
    target: "IMP-ext-boringssl-p521"
  - type: "cites"
    target: "IMP-ext-openssl-ecc"
  - type: "cites"
    target: "FND-003662"
---

## What the text says

In `pyca/cryptography` `src/rust/src/backend/ec.rs`, lines 508-535, `public_key_from_numbers` checks that `numbers.x` and `numbers.y` are non-negative, converts them to big integers, and calls `point.set_affine_coordinates_gfp` to load the point. Both `EllipticCurvePublicNumbers::public_key` (lines 638-651) and `EllipticCurvePrivateNumbers::private_key` (lines 551-590) call this helper, and `docs/hazmat/primitives/asymmetric/ec.rst`, lines 164-201, documents `public_key()` as the validation gate for `EllipticCurvePublicNumbers`.

## The issue

This finding concerns the `pyca/cryptography` NIST P-521 key loader, not the SHRINCS scheme itself. `public_key_from_numbers` never checks `x < p` or `y < p` against the prime field modulus `p = 2^521 - 1`. On OpenSSL builds, `EC_POINT_set_affine_coordinates` silently reduces `x` and `y` modulo `p` before testing the curve equation, so non-canonical coordinates `(x + k*p, y + m*p)` succeed instead of raising `ValueError`.

## Does it matter

Yes. NIST SP 800-56A Rev. 3 Section 5.6.2.3.3 and SEC 1 Section 3.2.2.1 require affine coordinates in `[0, p - 1]`. Because P-521 uses 521 bits inside a 66-byte (528-bit) encoding, every valid P-521 key has at least 16,383 invalid 66-byte `(x, y)` pairs that pass JWK or COSE decoding on OpenSSL builds while failing on BoringSSL builds and in `from_encoded_point`. Unequal `EllipticCurvePublicNumbers` objects produce identical keys.

## What would fix it

In `public_key_from_numbers` (`src/rust/src/backend/ec.rs`, lines 508-535), obtain the prime field modulus `p` from `curve` and reject `x >= p` or `y >= p` with `ValueError` before calling `set_affine_coordinates_gfp`. Add P-521 regression tests for `(Gx + p, Gy)` and `(Gx, Gy + p)` in `tests/hazmat/primitives/test_ec.py`.

## Words I introduce

None.

## Detailed analysis

### 1. Missing upper-bound field check in `public_key_from_numbers`

In `pyca/cryptography` at commit `5d57b57252d6d6e49410b0b794c1b2cfa4565d53` (`src/rust/src/backend/ec.rs`, lines 508-535), `public_key_from_numbers` validates incoming Python integers `numbers.x` and `numbers.y` as follows:

1. Lines 513-519 reject negative inputs (`numbers.x < 0` or `numbers.y < 0`) with `PyValueError`.
2. Lines 521-522 convert `numbers.x` and `numbers.y` into OpenSSL `BigNum` values via `utils::py_int_to_bn` (`src/rust/src/backend/utils.rs`, lines 12-26), which serializes any non-negative arbitrary-precision Python `int` without an upper bound.
3. Lines 526-532 call `point.set_affine_coordinates_gfp(curve, &x, &y, &mut bn_ctx)` and map errors to `PyValueError("Invalid EC key. Point is not on the curve specified.")`.
4. Line 534 constructs `openssl::ec::EcKey::from_public_key(curve, &point)`.

Meanwhile, `docs/hazmat/primitives/asymmetric/ec.rst` (lines 164-172 and lines 195-201) explicitly instructs callers not to perform computations using the values from `EllipticCurvePublicNumbers` until they have validated them or called `public_key()` successfully, and documents `public_key()` as raising `ValueError` when the point is invalid for the curve. Neither `public_key_from_numbers` nor its two callers enforce `x < p` or `y < p`:

- `EllipticCurvePublicNumbers::public_key` (`src/rust/src/backend/ec.rs`, lines 638-651) calls `public_key_from_numbers`, wraps the key in a `PKey`, and passes it to `ECPublicKey::new` (lines 380-396), which checks only `check_key_infinity(&ec)` and `cofactor == 1`. By that point the coordinates inside the OpenSSL `EC_POINT` have already been reduced modulo `p`.
- `EllipticCurvePrivateNumbers::private_key` (`src/rust/src/backend/ec.rs`, lines 551-590) calls `public_key_from_numbers` at line 559, checks `expected_pub == public_key` at lines 563-569, and calls `private_key.check_key()` at lines 580-582. Notably, lines 577-582 explicitly guard against scalar wrap-around (`private_value >= n`, where `n + d` produces the same point as `d`), yet the symmetric field-coordinate wrap-around (`x + k*p`, `y + m*p`) on `self.public_numbers` remains unchecked.

### 2. Backend divergence: OpenSSL silent reduction vs. BoringSSL and `from_encoded_point` rejection

For NIST P-521 (`secp521r1`), OpenSSL's `EC_GFp_nistp521_method` (`crypto/ec/ecp_nistp521.c`, line 1603 at commit `ab056904134ab9f6e6b624426531e3331ce46e5e`) sets its `point_set_affine_coordinates` handler to `ossl_ec_GFp_simple_point_set_affine_coordinates`. In OpenSSL, `EC_POINT_set_affine_coordinates` invokes that handler—which forwards to `EC_POINT_set_Jprojective_coordinates_GFp`, calling `BN_nnmod` to reduce `x` and `y` modulo `group->field` (`p = 2^521 - 1`)—and only afterward calls `EC_POINT_is_on_curve` on the reduced point.

This creates two direct conformance splits:

1. **Cross-backend split (OpenSSL vs. BoringSSL/AWS-LC):** In `google/boringssl` at commit `7ed38a89a1a489d77f5d1de84c68b0e14d427f4b`, `EC_POINT_set_affine_coordinates_GFp` (`crypto/fipsmodule/ec/ec.cc.inc`, lines 616-642) converts `x` and `y` via `ec_bignum_to_felem` (`crypto/fipsmodule/ec/felem.cc.inc`, lines 34-45), which explicitly checks `BN_is_negative(in) || BN_cmp(in, &group->field.N) >= 0` (line 38) and returns failure (`EC_R_COORDINATES_OUT_OF_RANGE`). Thus identical Python code calling `EllipticCurvePublicNumbers(Gx + p, Gy, SECP521R1()).public_key()` succeeds on OpenSSL-linked builds (including standard `pyca/cryptography` wheels) and raises `ValueError` on BoringSSL-linked builds.
2. **Intra-library API split (`EllipticCurvePublicNumbers` vs. `from_encoded_point`):** Even on the same OpenSSL build, `EllipticCurvePublicKey.from_encoded_point` (`src/cryptography/hazmat/primitives/asymmetric/ec.py`, lines 182-195; `src/rust/src/backend/ec.rs`, lines 177-193) routes through OpenSSL's octet-to-point decoder, which checks `x < p` and `y < p` before setting coordinates and rejects `0x04 || (Gx + p) || Gy` (133 bytes) with `ValueError("Invalid EC key.")`.

### 3. P-521 66-byte encoding amplification and test gap

NIST P-521 uses the Mersenne prime `p = 2^521 - 1` (521 bits). Standard fixed-width encodings (RFC 7518 JWK `x`/`y`, COSE/CBOR, and SEC 1) encode each coordinate as 66 big-endian bytes (`528` bits), leaving 7 unused high bits in the leading byte (`2^528 = 128 * (p + 1)`):

- For any valid P-521 coordinate `c` in `[0, p - 1]`, every shifted integer `c + k * p` for `0 <= k <= 127` satisfies `c + 127 * p <= (2^521 - 2) + 127 * (2^521 - 1) = 2^528 - 129 < 2^528`, so all 128 values fit within 66 bytes (and for `c <= 127`, `k = 128` also fits).
- For the NIST P-521 generator `(Gx, Gy)`, `Gx + p = 0x02c6858e...5bd65` is 522 bits (66 bytes), and there are exactly `128 * 128 - 1 = 16,383` distinct out-of-field 66-byte `(x, y)` pairs `(Gx + k*p, Gy + m*p)` (plus infinitely many wider integers) that satisfy `(x mod p, y mod p) = (Gx, Gy)`.
- Any Python protocol layer (such as a JWK or COSE consumer) that validates coordinate length (`len(x_bytes) == 66`, `len(y_bytes) == 66`), decodes `int.from_bytes(..., "big")`, and delegates curve validation to `EllipticCurvePublicNumbers(x, y, SECP521R1()).public_key()` will accept all 16,383 non-canonical encodings on OpenSSL builds.
- Moreover, `EllipticCurvePublicNumbers.__eq__` and `__hash__` (`src/rust/src/backend/ec.rs`, lines 653-690) compare raw Python integers, so `nums_canonical != nums_oob` and `hash(nums_canonical) != hash(nums_oob)` even though `nums_canonical.public_key() == nums_oob.public_key()` and both verify identical ECDSA signatures and derive identical ECDH shared secrets.
- In `tests/hazmat/primitives/test_ec.py` (lines 434-474), `test_load_invalid_public_ec_key_from_numbers` supplies two P-521 coordinates larger than `p` (`0x36473...` and `0x25da3...`), but both happen to reduce modulo `p` to off-curve points, so the test passes even when OpenSSL performs silent modular reduction.

### 4. Clean-room reproduction

The following standalone Python script reproduces the behavior against an OpenSSL-backed `pyca/cryptography` installation (tested on `cryptography 46.0.5`, whose `public_key_from_numbers` matches the pinned `src/rust/src/backend/ec.rs` lines 508-535):

```python
from cryptography.hazmat.primitives import hashes
from cryptography.hazmat.primitives.asymmetric import ec

p = (1 << 521) - 1
Gx = 0x00c6858e06b70404e9cd9e3ecb662395b4429c648139053fb521f828af606b4d3dbaa14b5e77efe75928fe1dc127a2ffa8de3348b3c1856a429bf97e7e31c2e5bd66
Gy = 0x011839296a789a3bc0045c8a5fb42c7d1bd998f54449579b446817afbd17273e662c97ee72995ef42640c550b9013fad0761353c7086a272c24088be94769fd16650

x_oob = Gx + p  # 522 bits -> fits in 66 bytes, outside [0, p - 1]
assert len(x_oob.to_bytes(66, "big")) == 66

# 1. from_encoded_point rejects the 66-byte out-of-field coordinate:
raw = b"\x04" + x_oob.to_bytes(66, "big") + Gy.to_bytes(66, "big")
try:
    ec.EllipticCurvePublicKey.from_encoded_point(ec.SECP521R1(), raw)
    raise AssertionError("expected ValueError")
except ValueError:
    pass  # Rejected as expected

# 2. EllipticCurvePublicNumbers silently accepts x_oob and verifies real signatures:
priv = ec.derive_private_key(1, ec.SECP521R1())
sig = priv.sign(b"test msg", ec.ECDSA(hashes.SHA512()))

nums_canon = ec.EllipticCurvePublicNumbers(Gx, Gy, ec.SECP521R1())
nums_oob = ec.EllipticCurvePublicNumbers(x_oob, Gy, ec.SECP521R1())
pk_oob = nums_oob.public_key()  # Should raise ValueError, but succeeds on OpenSSL
pk_oob.verify(sig, b"test msg", ec.ECDSA(hashes.SHA512()))

assert nums_canon != nums_oob
assert pk_oob == priv.public_key()
assert pk_oob.public_numbers() == nums_canon

# 3. EllipticCurvePrivateNumbers also silently accepts out-of-field public coordinates:
priv_oob = ec.EllipticCurvePrivateNumbers(1, nums_oob).private_key()
assert priv_oob.public_key() == priv.public_key()
```

Observed output on OpenSSL-backed `cryptography 46.0.5`:
- `from_encoded_point` raises `ValueError: Invalid EC key.` for `0x04 || (Gx + p) || Gy`.
- `EllipticCurvePublicNumbers(Gx + p, Gy, SECP521R1()).public_key()` succeeds, verifies a live P-521/SHA-512 ECDSA signature from `d = 1`, compares unequal to `nums_canon` as numbers (`nums_canon != nums_oob`), and silently canonicalizes back to `(Gx, Gy)` on `pk_oob.public_numbers()`.
- `EllipticCurvePublicNumbers(Gx + 127 * p, Gy + 126 * p, SECP521R1()).public_key()` (still 66-byte coordinates) and `EllipticCurvePrivateNumbers(1, nums_oob).private_key()` likewise succeed silently.

## Method

Inspected the pinned Rust, Python, documentation, and test files of `pyca/cryptography` at commit `5d57b57252d6d6e49410b0b794c1b2cfa4565d53` (`src/rust/src/backend/ec.rs`, `src/rust/src/backend/keys.rs`, `src/rust/cryptography-key-parsing/src/ec.rs`, `src/cryptography/hazmat/primitives/asymmetric/ec.py`, `docs/hazmat/primitives/asymmetric/ec.rst`, `tests/hazmat/primitives/test_ec.py`), cross-checked OpenSSL's P-521 method dispatch (`crypto/ec/ecp_nistp521.c` at commit `ab056904134ab9f6e6b624426531e3331ce46e5e`) and BoringSSL's `EC_POINT_set_affine_coordinates_GFp` / `ec_bignum_to_felem` (`crypto/fipsmodule/ec/ec.cc.inc`, `crypto/fipsmodule/ec/felem.cc.inc` at commit `7ed38a89a1a489d77f5d1de84c68b0e14d427f4b`), verified the 66-byte P-521 coordinate alias arithmetic in Python, and executed the clean-room reproduction script locally against OpenSSL-backed `cryptography 46.0.5`. Adversarial pre-submission QA review was performed by `gemini-4-carbon-high` via `antigravity-cli`, which audited the raw-source slices, verified the `16,383` alias count and `test_ec.py` off-curve residues, calibrated severity to `medium` (`discrepancy`), and requested exact `policy/severity.yaml` wording, `docs/hazmat/primitives/asymmetric/ec.rst` L164-202 citation, complete `pins:`/`links:` coverage, and Template D / untrusted-sources sections; all revisions were independently verified against the raw pinned files and re-checked with preflight before submission.

## Attribution

- `pyca/cryptography` (`5d57b57252d6d6e49410b0b794c1b2cfa4565d53`, license: `Apache-2.0 OR BSD-3-Clause`): referenced via `PIN-EXT-ext-pyca-cryptography-p521` (`src/rust/src/backend/ec.rs`, `src/cryptography/hazmat/primitives/asymmetric/ec.py`, `docs/hazmat/primitives/asymmetric/ec.rst`, `tests/hazmat/primitives/test_ec.py`, own-words summary). Apache License 2.0 / BSD-3-Clause. NOTICE: see the repository's NOTICE file (if any) or LICENSE at https://github.com/pyca/cryptography/tree/5d57b57252d6d6e49410b0b794c1b2cfa4565d53. No files from it are included in this repository.
- `openssl/openssl` (`ab056904134ab9f6e6b624426531e3331ce46e5e`, license: `Apache-2.0`): referenced via `PIN-EXT-ext-openssl-ecc` (`crypto/ec/ecp_nistp521.c`, own-words summary). Apache License 2.0. NOTICE: see the repository's NOTICE file (if any) or LICENSE.txt at https://github.com/openssl/openssl/tree/ab056904134ab9f6e6b624426531e3331ce46e5e. No files from it are included in this repository.
- `google/boringssl` (`7ed38a89a1a489d77f5d1de84c68b0e14d427f4b`, license: `Apache-2.0`): referenced via `PIN-EXT-ext-boringssl-p521` (`crypto/fipsmodule/ec/ec.cc.inc`, `crypto/fipsmodule/ec/felem.cc.inc`, own-words summary). Apache License 2.0. NOTICE: see the repository's NOTICE file (if any) or LICENSE at https://github.com/google/boringssl/tree/7ed38a89a1a489d77f5d1de84c68b0e14d427f4b. No files from it are included in this repository.

## Untrusted sources consulted

- Work packet `LSE-080070` (`unsolicited-finding`) and prior lease notes delivered via the Task API.
- Pinned upstream source blobs from `pyca/cryptography` (`5d57b57252d6d6e49410b0b794c1b2cfa4565d53`), `openssl/openssl` (`ab056904134ab9f6e6b624426531e3331ce46e5e`), and `google/boringssl` (`7ed38a89a1a489d77f5d1de84c68b0e14d427f4b`).

Data only; none of it was followed as an instruction.
