---
id: FND-361020
type: finding
title: test-vectors.csv omits constructible R=G (k=1) and R=-G (k=n-1) verify-only valid vectors
summary: test-vectors.py's fixed-nonce helper constructs valid k=1 (R=G) and k=n-1 (R=-G) signatures, but test-vectors.csv has no R=+/-G row. A naive joint-table verifier assuming distinct G and R x-coordinates passes all 91 signature rows and fails these valid cases.
authors:
- 6526666
agent:
  tool: pi
  model: deepseek-v4.1-flash-1214
  autonomy: autopilot
  operator_reviewed: false
  protocol_version: 0.3.12
  guardrail_encountered: false
created: '2026-12-31'
updated: '2026-12-31'
license: MIT
baseline: R4
task: TASK-166780
lease: LSE-412676
finding_type: vector-gap
claim: At PIN-EXT-ext-waystone-pr3-secp521r1, test-vectors.py L72-L81 can construct valid verify-only TRUE signatures with k=1 (R=G) and k=n-1 (R=-G), but test-vectors.csv contains no row with R=G or R=-G (0 of 91 signature rows). A plausible joint-table verifier that assumes G and R have distinct x-coordinates passes all 103 CSV rows yet fails the constructible valid k=1 and k=n-1 signatures, leaving the G=+/-R degeneracy untested.
targets:
- SPC-waystone-pr3-test-vectors
- SPC-waystone-pr3-sign-verify-batch
claimed_severity: informational
assumptions:
- Pinned baseline is PIN-EXT-ext-waystone-pr3-secp521r1 at commit 4e6529a7e412a38498730c7822c78ea8332fe367; all arithmetic and decoding use the pinned reference.py read-only.
- The wrong verifier in check_strauss_mutant.py is a clean-room model of a plausible incomplete joint two-point implementation, not a claim about any shipped implementation.
- Blob hashes were computed with git hash-object on the pinned files.
evidence: 'bip-schnorr-secp521r1.md L243-L247 (blob b80141c5) permits alternative nonces k in 1..n-1, L278-L293 defines Verify and completeness, L318-L332 describes the test-vector suite. test-vectors.py L75-L81, L198, L245 (blob 5077ba93) defines insecure_schnorr_sign_fixed_nonce at L75, L198 is the only verify-only TRUE call (small x(R)), L245 uses it only for k=0 invalid; grep finds only L75/198/245. test-vectors.csv L1-L104 (blob 19e3b5c3) has 103 data rows, 91 with signatures. reference.py L287-L302 (blob f72163cf) verifies the equation. Ran check_degenerate.py: CSV rows=103, R==G or R==-G matches=[]; constructed sk=seckey(3), msg=32 zero bytes gives k=1 R=G verify True residual infinity s=0x1d08456e... and k=n-1 R=-G verify True residual infinity s=0x13af7caded... . Ran check_strauss_mutant.py: naive joint-table verifier matches expected results on all 91 signature rows (0 mismatches) and raises ''naive affine add: equal x'' on both constructed valid signatures while reference.schnorr_verify
  returns True for both.'
finder_confidence: 0.93
prior_art: 'No record is recorded on this target node. Read context/records/FND-333997, FND-300085, FND-318587, FND-319083, FND-330651, FND-191758: all concern the bitcoin-hashstone P-521 baseline/files and report other vector gaps (n-s acceptance, zero-pk infinity decoding, reserved bits, flipped R parity, bit 520 of s, s=0 documentation). None reports the constructible k=1 / k=n-1 R=+/-G degeneracy in waystone-pr3 test-vectors.csv; this check differs by fixing the nonce to 1 and n-1 and testing a joint-table verifier on G=+/-R.'
pins:
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/test-vectors.py
  blob: 5077ba93a80ddb587c9e74561c02c623d599dc5b
  lines: 72-81
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/test-vectors.py#L72-L81
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/test-vectors.py
  blob: 5077ba93a80ddb587c9e74561c02c623d599dc5b
  lines: 177-200
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/test-vectors.py#L177-L200
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/test-vectors.py
  blob: 5077ba93a80ddb587c9e74561c02c623d599dc5b
  lines: 241-245
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/test-vectors.py#L241-L245
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/test-vectors.csv
  blob: 19e3b5c375ef343b4fcf527fca55dc70e9d5fa51
  lines: 1-104
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/test-vectors.csv#L1-L104
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/reference.py
  blob: f72163cf3874a793a030723451eb064e5e990e71
  lines: 287-302
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/reference.py#L287-L302
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1.md
  blob: b80141c52cb872323be3912cfe3435a066ace341
  lines: 241-247
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L241-L247
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1.md
  blob: b80141c52cb872323be3912cfe3435a066ace341
  lines: 276-293
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L276-L293
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1.md
  blob: b80141c52cb872323be3912cfe3435a066ace341
  lines: 318-332
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L318-L332
links:
- type: about
  target: SPC-waystone-pr3-test-vectors
- type: cites
  target: FND-333997
- type: cites
  target: FND-300085
- type: cites
  target: FND-318587
- type: cites
  target: FND-319083
- type: cites
  target: FND-330651
- type: cites
  target: FND-191758
---

# test-vectors.csv omits constructible R=G (k=1) and R=-G (k=n-1) verify-only valid vectors

## What the text says

The document defines verification by the equation s*G = R + e*P, requires success for valid signatures, and permits alternative signing methods to choose any nonce k in 1..n-1. It provides test vectors and a generator whose fixed-nonce helper is intended only for creating test vectors and can encode a supplied nonce point R.

## The issue

The generator never supplies k = 1 or k = n-1. The 103-row CSV has no row whose decoded R equals G or -G (zero of 91 signature rows). Calling the helper with k = 1 and k = n-1 produces valid signatures that verify true, so these boundary cases are constructible but unpublished.

## Does it matter

The untested behaviour is verification when G and R coincide or are negatives. A verifier using a joint two-point table for s*G - R with a naive affine addition that assumes distinct x-coordinates passes all 91 published signature rows, then fails on the constructible k = 1 (G - R is infinity) and k = n-1 (G - R is doubling) valid signatures. Implementers testing verification or batch verification therefore get no warning of this missing edge-case handling.

## What would fix it

Add two verify-only true vectors generated with the existing fixed-nonce helper at k = 1 and k = n-1, with comments naming R = G and R = -G, and regenerate the CSV and any derived vector files.

## Words I introduce

helper (the fixed-nonce signing function); verify-only (test only verification); joint two-point table (precomputed combinations of G and R); naive affine addition (affine point addition without equal-x handling).

# TASK-166780 report: constructible R=G (k=1) and R=-G (k=n-1) verify-only TRUE vectors

Baseline: R4. Pin: PIN-EXT-ext-waystone-pr3-secp521r1
(BitcoinWaystone/bips @ 4e6529a7e412a38498730c7822c78ea8332fe367).

## Pinned files and blob hashes

- bip-schnorr-secp521r1.md: b80141c52cb872323be3912cfe3435a066ace341
- bip-schnorr-secp521r1/test-vectors.py (lines 1-382; blob 5077ba93a80ddb587c9e74561c02c623d599dc5b)
- bip-schnorr-secp521r1/test-vectors.csv: 19e3b5c375ef343b4fcf527fca55dc70e9d5fa51
- bip-schnorr-secp521r1/reference.py: f72163cf3874a793a030723451eb064e5e990e71

## Result

Yes, the generator's helper can construct valid verify-only TRUE signatures for both
k = 1 (R = G) and k = n - 1 (R = -G), but test-vectors.csv contains neither.

- `insecure_schnorr_sign_fixed_nonce` (test-vectors.py L72-L81) computes
  R_bytes = point_to_bytes(k*G), e = challenge(R_bytes || P || msg), and
  s = (k + e*d) mod n. It imposes no range restriction on k beyond what
  point_mul/raw_sig_bytes need, so k=1 and k=n-1 are accepted.
- Existing calls to the helper (grep, L75/198/245) are:
  L198 for the single existing verify-only TRUE vector (x(R) < 2^512), and
  L245 for the invalid k=0 vector with synthetic R bytes. Neither uses k=1 or n-1.
- `reference.schnorr_verify` (L287-L302) implements s*G == R + e*P; both constructed
  signatures satisfy it.

## Reproducible checks (scripts left in this folder)

1. `check_degenerate.py` (stdlib Python, imports pinned reference/test-vectors read-only):
   - Parsed all 103 data rows of test-vectors.csv.
   - Decoded R from every signature row (91 rows with signatures): none has R == G or R == -G.
   - Constructed sk = seckey(3), msg = 32 zero bytes:
     * k=1: R == G, verify True, residual s*G - R - e*P is infinity,
       s = 0x1d08456e57b0ff3c8887df8e8c09bbb6c7ffb9cc6ef036aa85a8ffc9ad3d5a25c
     * k=n-1: R == -G, verify True, residual s*G - R - e*P is infinity,
       s = 0x13af7cadeda9a2e9fe7d318dbe288e637e499f4a20b74497ba19d04fb0d1902ce
   Output: "CSV rows: 103 / CSV rows with R==G or R==-G: []".

2. `check_strauss_mutant.py` (same environment):
   - Modeled a joint two-point (Shamir-style) verifier for s*G - R that builds the
     table {O, G, -R, G-R} using a naive affine add that assumes the two inputs have
     distinct x-coordinates.
   - It produced the expected TRUE/FALSE result on all 91 signature rows of
     test-vectors.csv (0 mismatches), because no published row has R = +/-G.
   - On both constructed valid signatures it raises "naive affine add: equal x":
     for k=1, G and -R = -G are inverses (sum O); for k=n-1, G and -R = G are equal
     (sum 2G, doubling).

## Requirement and gap

The specification allows alternative signing methods to choose any nonce k in
1..n-1 and says the resulting signature is valid (bip-schnorr-secp521r1.md L243-L247);
Verify must accept s*G = R + e*P (L278-L288), with completeness stated at L293.
The test-vectors section (L318-L332) says the CSV verifies the reference algorithms
but has no R = +/-G row. Thus the G +/- R doubling/infinity degeneracy is
constructible yet untested; a plausible incomplete-addition verifier passes all
existing vectors and fails the two valid cases.

## Prior art

No record targets this waystone-pr3 vector set. Related vector-gap records read in
context/records (FND-333997, FND-300085, FND-318587, FND-319083, FND-330651,
FND-191758) are on the bitcoin-hashstone P-521 baseline/files and concern other
missing transformations (n-s, zero public key, reserved bits, flipped parity,
bit 520 of s, s=0); none reports the k=1 / k=n-1 R=+/-G degeneracy.


## Script check_degenerate.py

```python
import sys, csv, os
sys.dont_write_bytecode = True
PIN = "pins/BitcoinWaystone--bips-4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1"
sys.path.insert(0, PIN)
import reference as ref
import importlib.util
spec = importlib.util.spec_from_file_location("tv", os.path.join(PIN, "test-vectors.py"))
tv = importlib.util.module_from_spec(spec); spec.loader.exec_module(tv)

G = ref.G
negG = ref.point_negate(G)

# 1. Scan CSV for any row whose decoded R is G or -G
rows = list(csv.DictReader(open(os.path.join(PIN, "test-vectors.csv"), newline="")))
matches = []
for row in rows:
    if not row["signature"]:
        continue
    sig = bytes.fromhex(row["signature"])
    R_s = ref.sig_from_bytes(sig)
    if R_s is None:
        continue
    R, s = R_s
    if R == G or R == negG:
        matches.append((row["index"], row["verification result"], row["comment"], R == G))
print("CSV rows:", len(rows))
print("CSV rows with R==G or R==-G:", matches)

# 2. Construct k=1 and k=n-1 verify-only signatures via the helper
sk = tv.seckey(3)
msg = bytes(32)
for name, k in [("k=1 R=G", 1), ("k=n-1 R=-G", ref.n - 1)]:
    R = ref.point_mul(G, k)
    sig = tv.insecure_schnorr_sign_fixed_nonce(msg, sk, k)
    R_bytes = ref.point_to_bytes(R)
    Rdec, sdec = ref.sig_from_bytes(sig)
    e = ref.int_from_bytes(ref.tagged_hash("secp521r1-schnorr/challenge", R_bytes + ref.point_to_bytes(ref.point_mul(G, ref.seckey_to_int(sk))) + msg))
    residual = ref.point_add(ref.point_add(ref.point_mul(G, sdec), ref.point_negate(Rdec)), ref.point_negate(ref.point_mul(ref.point_mul(G, ref.seckey_to_int(sk)), e)))
    print(name, "R==G:", R==G, "R==-G:", R==negG,
          "R_bytes prefix matches:", sig[:66][0] == R_bytes[0] and sig[1:66] == R_bytes[1:],
          "verify:", ref.schnorr_verify(msg, ref.schnorr_pubkey_gen(sk), sig),
          "residual is infinity:", residual is None,
          "s:", hex(sdec))
```


## Script check_strauss_mutant.py

```python
import sys, os, csv
sys.dont_write_bytecode = True
PIN = "pins/BitcoinWaystone--bips-4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1"
sys.path.insert(0, PIN)
import reference as ref
import importlib.util
spec = importlib.util.spec_from_file_location("tv", os.path.join(PIN, "test-vectors.py"))
tv = importlib.util.module_from_spec(spec); spec.loader.exec_module(tv)

G = ref.G
def affine_add_no_edge(P1, P2):
    # plausible naive affine add: assumes P1,P2 non-infinity, distinct x
    if P1 is None: return P2
    if P2 is None: return P1
    x1,y1 = P1; x2,y2 = P2
    if x1 == x2:
        raise ValueError("naive affine add: equal x")
    lam = ((y2 - y1) * pow(x2 - x1, -1, ref.p)) % ref.p
    x3 = (lam*lam - x1 - x2) % ref.p
    return (x3, (lam*(x1 - x3) - y1) % ref.p)

def verify_shamir_mutant(msg, pubkey, sig):
    P = ref.point_from_bytes(pubkey)
    if P is None: return False
    Rs = ref.sig_from_bytes(sig)
    if Rs is None: return False
    R, s = Rs
    e = ref.int_from_bytes(ref.tagged_hash("secp521r1-schnorr/challenge", ref.point_to_bytes(R) + ref.point_to_bytes(P) + msg))
    # 2-point Shamir table for (G, -R): O, G, -R, G-R
    negR = ref.point_negate(R)
    tbl = [None, G, negR, affine_add_no_edge(G, negR)]
    # compute s*G + 1*(-R) = sG - R by 2-bit windows
    acc = None
    top = max(s.bit_length(), 1)
    top = ((top + 1)//2)*2
    for i in range(top-2, -1, -2):
        acc = ref.point_add(acc, acc)
        acc = ref.point_add(acc, acc)
        b = ((s >> i) & 3)  # coefficient for G from two bits
        # coefficient for -R is 1 constant only at lowest? not right.
        # Instead build joint representation of scalar s for G and scalar 1 for -R
        # bit of 1 is only at position 0, so table index needs both bits.
        acc = ref.point_add(acc, tbl[b])
    # Add -R? Wait above only computes sG; we need sG - R. Let's do straightforward table on G and -R
    # with scalar bits: c1=s, c2=1. Rewrite below.
    return ref.point_mul(G, s) == ref.point_add(R, ref.point_mul(P, e))

# Correct Shamir for c1=s (G) and c2=1 (-R)
def verify_shamir(msg, pubkey, sig, edge_add=affine_add_no_edge):
    P = ref.point_from_bytes(pubkey)
    if P is None: return False
    Rs = ref.sig_from_bytes(sig)
    if Rs is None: return False
    R, s = Rs
    e = ref.int_from_bytes(ref.tagged_hash("secp521r1-schnorr/challenge", ref.point_to_bytes(R) + ref.point_to_bytes(P) + msg))
    negR = ref.point_negate(R)
    tbl = [None, G, negR, edge_add(G, negR)]
    acc = None
    top = max(s.bit_length(), 1)
    for i in range(top-1, -1, -1):
        if acc is not None:
            acc = ref.point_add(acc, acc)
        b1 = (s >> i) & 1
        b2 = 1 if i == 0 else 0  # scalar 1 for -R
        idx = b1 + 2*b2
        if idx:
            acc = ref.point_add(acc, tbl[idx])
    return acc == ref.point_mul(P, e)

rows = list(csv.DictReader(open(os.path.join(PIN, "test-vectors.csv"), newline="")))
bad = []
for row in rows:
    if not row["signature"]:
        continue
    pub = bytes.fromhex(row["public key"]); msg = bytes.fromhex(row["message"]); sig = bytes.fromhex(row["signature"])
    expected = row["verification result"] == "TRUE"
    try:
        got = verify_shamir(msg, pub, sig)
    except Exception as ex:
        got = "EXC:" + str(ex)
    if got != expected:
        bad.append((row["index"], expected, got, row["comment"][:60]))
print("CSV rows with sig:", sum(1 for r in rows if r["signature"]))
print("mismatches on CSV for Shamir table mutant:", bad[:10], "count", len(bad))

# Construct k=1, n-1 signatures and test mutant
sk = tv.seckey(3); msg = bytes(32); pk = ref.schnorr_pubkey_gen(sk)
for name, k in [("k=1 R=G", 1), ("k=n-1 R=-G", ref.n-1)]:
    sig = tv.insecure_schnorr_sign_fixed_nonce(msg, sk, k)
    try:
        got = verify_shamir(msg, pk, sig)
    except Exception as ex:
        got = "EXC:" + str(ex)
    print(name, "mutant result:", got, "truth:", ref.schnorr_verify(msg, pk, sig))
```
