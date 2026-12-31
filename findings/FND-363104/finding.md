---
id: FND-363104
type: finding
title: xSHA256 length-prefix sign bit is untested; signed 32-bit handling can pass all vectors
summary: The BIP defines xSHA256 for len(x) up to 2^32-1 with a 4-byte length prefix, but vectors reach only 1132 bytes. A signed 32-bit implementation passes all vectors while rejecting or misencoding lengths 2^31..2^32-1; the pinned Python, Lean and Rocq definitions are unaffected.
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
task: TASK-168112
lease: LSE-414789
finding_type: vector-gap
claim: The specification permits xSHA256 inputs with len(x) in 2^31..2^32-1 and requires a four-byte big-endian length prefix, but the published vectors only exercise lengths up to 1132 bytes; a signed 32-bit implementation that rejects or misencodes lengths >= 2^31 passes every existing vector while violating that requirement.
targets:
- SPC-waystone-pr3-encodings-xsha256
- CON-bitcoin-waystone
claimed_severity: informational
assumptions:
- The relevant requirement is the algorithm statement in bip-schnorr-secp521r1.md lines 81 and 88-93; the published vectors exist to test that statement.
- A C or Java wrapper may represent or serialize a byte-array length with signed 32-bit arithmetic, as the lead describes.
- A full 2 GiB test vector was not feasible to allocate or execute; the check used the reference encoder and the existing vector lengths.
evidence: 'Read bip-schnorr-secp521r1.md lines 81, 86-93, 219-222, 514-516 (blob b80141c52cb872323be3912cfe3435a066ace341); reference.py lines 69-70, 153-158 (blob f72163cf3874a793a030723451eb064e5e990e71); test-vectors.py lines 136-153 (blob 5077ba93a80ddb587c9e74561c02c623d599dc5b); test-vectors.csv all 103 rows (blob 19e3b5c375ef343b4fcf527fca55dc70e9d5fa51); Lean Secp521r1Schnorr.lean lines 315-322 (blob 6f7e5214068f05ca13903cb59fdc33bdf378f653); Rocq Secp521r1Schnorr.v lines 421-426 (blob aaf2c527dfb18a65ebb5b352f79c331d08886204). Ran check_len32.py: reference int_to_bytes(2**31,4)=80000000 and int_to_bytes(2**32-1,4)=ffffffff, int_to_bytes(2**32,4) raises OverflowError; struct.pack(''>i'', 2**31) raises a signed-range error; CSV max message 1000 bytes, max nonce input 1132 (0000046C), no length >= 2**31.'
finder_confidence: 0.74
prior_art: No record on this target was found. The context already-known records FND-017100, FND-032815, FND-065080, FND-131815, FND-120535 and FND-198288 concern other targets or 16-bit int overflow in libsecp521r1, not xSHA256 length framing. GRV-164394 mentions xSHA256 only incidentally while analysing a different note's nonce width.
pins:
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1.md
  blob: b80141c52cb872323be3912cfe3435a066ace341
  lines: 81-93
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L81-L93
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1.md
  blob: b80141c52cb872323be3912cfe3435a066ace341
  lines: 219-222
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L219-L222
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1.md
  blob: b80141c52cb872323be3912cfe3435a066ace341
  lines: 514-516
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L514-L516
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/reference.py
  blob: f72163cf3874a793a030723451eb064e5e990e71
  lines: 69-70
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/reference.py#L69-L70
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/reference.py
  blob: f72163cf3874a793a030723451eb064e5e990e71
  lines: 153-158
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/reference.py#L153-L158
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/test-vectors.py
  blob: 5077ba93a80ddb587c9e74561c02c623d599dc5b
  lines: 136-153
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/test-vectors.py#L136-L153
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/test-vectors.csv
  blob: 19e3b5c375ef343b4fcf527fca55dc70e9d5fa51
  lines: 1-104
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/test-vectors.csv#L1-L104
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/spec/lean4/Secp521r1Schnorr.lean
  blob: 6f7e5214068f05ca13903cb59fdc33bdf378f653
  lines: 315-322
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/lean4/Secp521r1Schnorr.lean#L315-L322
- pin: PIN-EXT-ext-waystone-pr3-secp521r1
  path: bip-schnorr-secp521r1/spec/rocq/Secp521r1Schnorr.v
  blob: aaf2c527dfb18a65ebb5b352f79c331d08886204
  lines: 421-426
  permalink: https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/rocq/Secp521r1Schnorr.v#L421-L426
links:
- type: about
  target: SPC-waystone-pr3-encodings-xsha256
- type: cites
  target: FND-017100
- type: cites
  target: FND-032815
- type: cites
  target: FND-065080
- type: cites
  target: FND-131815
- type: cites
  target: FND-120535
- type: cites
  target: FND-198288
- type: cites
  target: GRV-164394
---

# xSHA256 length-prefix sign bit is untested; signed 32-bit handling can pass all vectors

## What the text says

The BIP text defines int_to_bytes(x, l) for nonnegative x with 0 <= x < 2^(8l), returning the l-byte encoding most significant byte first (bip-schnorr-secp521r1.md, line 81). For xSHA256 it requires len(x) < 2^32 and frames the input as z = int_to_bytes(len(x), 4) || x (lines 88-91). Default signing admits messages shorter than 2^32 - 132 bytes (line 221; footnote lines 514-516).

## The issue

The vectors and generator exercise xSHA256 input lengths only up to 1132 bytes: bip-schnorr-secp521r1/test-vectors.py, lines 136-151, uses messages of up to 1000 bytes and targets the 255/256 length-prefix boundary, so bytes 0 and 1 of the four-byte prefix are always zero. No vector or reference check covers a length in 2^31..2^32-1. A plausible implementation that packs the length as a signed 32-bit integer, or rejects lengths whose signed value is negative, passes all 103 vectors while rejecting or misencoding those permitted inputs. The Python, Lean and Rocq definitions are not affected; they use arbitrary-precision nonnegative integers.

## Does it matter

Independent C or Java implementations with signed 32-bit length handling can accept every published vector yet reject or misencode valid xSHA256 inputs with lengths in 2^31..2^32-1. This leaves the stated input range untested and can cause edge-case non-interoperability for multi-gigabyte messages.

## What would fix it

Add boundary checks for the four-byte encoder at 2^31 and 2^32 - 1 to the reference test script, and state plainly in the xSHA256 definition that len(x) is encoded as an unsigned four-byte integer. Where a full-length vector is impractical, test the length-prefix encoder directly rather than only through small messages.

## Words I introduce

signed 32-bit integer and unsigned four-byte integer: implementation and framing terms; the source says nonnegative integer and most significant byte first.

# LSE-414789 — signed 32-bit length boundary in xSHA256

## Lead and answer

The lead asks whether, in languages with signed 32-bit array lengths or signed
int32 casts, `len(x)` in 2^31..2^32-1 fails or sign-extends negatively even
though the pin text permits all lengths below 2^32.

Answer: no pinned implementation fails for that range. The specification uses
nonnegative mathematical integers, and all three pinned realizations (Python
reference, Lean, Rocq) use arbitrary-precision nonnegative integers. However,
the published test vectors never exercise the high bit of the 4-byte length
prefix: every xSHA256 input used by `test-vectors.csv` is at most 1132 bytes
(`0x0000046C`). A plausible signed-32-bit implementation passes all 103
vectors while rejecting or misencoding permitted lengths in
2^31..2^32-1. I therefore file an informational vector-gap, not an
implementation bug.

## Pinned facts checked

All citations are on `PIN-EXT-ext-waystone-pr3-secp521r1` (commit
`4e6529a7e412a38498730c7822c78ea8332fe367`).

- `bip-schnorr-secp521r1.md` blob `b80141c52cb872323be3912cfe3435a066ace341`
  - line 81: `int_to_bytes(x, l)` is defined for integers `0 <= x < 2^(8l)` and
    returns the l-byte encoding most significant byte first.
  - lines 86-93: `xSHA256_name(x, l)` requires `len(x) < 2^32`, sets
    `z = int_to_bytes(len(x), 4) || x`, and hashes `z || int_to_bytes(i, 4)`
    for successive 4-byte counters `i`.
  - lines 219-222: default `Sign` requires `len(m) < 2^32 - 132`; footnote
    lines 514-516 explains the cap is because xSHA256 encodes its input length
    in 4 bytes. Thus the nonce input length is `132 + len(m)`, max
    `2^32 - 1 = 0xFFFFFFFF`.
- `reference.py` blob `f72163cf3874a793a030723451eb064e5e990e71`
  - lines 69-70: `int_to_bytes` calls Python `int.to_bytes(length, "big")`
    (unsigned, arbitrary precision).
  - lines 153-158: `xsha256` rejects `len(msg) >= 2**32` and computes
    `prefix = int_to_bytes(len(msg), 4) + msg`. No signed 32-bit cast exists.
- `test-vectors.py` blob `5077ba93a80ddb587c9e74561c02c623d599dc5b`
  - lines 136-151: message sizes `[0, 1, 17, 35, 36, 100]` and
    `[123, 124, 1000]`; comment explicitly targets the 255/256 length-prefix
    boundary with messages 123 and 124 (nonce inputs 255 and 256).
  - No xSHA256 input length reaches 2^16, let alone 2^31.
- `test-vectors.csv` blob `19e3b5c375ef343b4fcf527fca55dc70e9d5fa51`
  - 103 data rows; distinct message byte lengths
    `[0, 1, 17, 32, 35, 36, 66, 100, 123, 124, 1000]`. Max message 1000,
    max nonce input 1132 = `0x0000046C`, so byte 0 and byte 1 of the 4-byte
    length prefix are zero in every vector.
- `spec/lean4/Secp521r1Schnorr.lean` blob
  `6f7e5214068f05ca13903cb59fdc33bdf378f653`, lines 315-322: `len x` is
  `ByteArray.size : Nat`; `int_to_bytes` is a `Nat` function.
- `spec/rocq/Secp521r1Schnorr.v` blob
  `aaf2c527dfb18a65ebb5b352f79c331d08886204`, lines 421-426: `len` is
  `Z.of_nat (length x)`, nonnegative `Z`; `int_to_bytes` uses `Z.shiftr`.

## Executed checks

Script `check_len32.py` in this folder (run with `python3 check_len32.py`):

- `reference.int_to_bytes(x,4)` for `x = 0, 255, 256, 1132, 2^31-1, 2^31,
  2^32-1` matches unsigned big-endian `x.to_bytes(4,"big")`; `2^32` raises
  `OverflowError`.
- `reference.py` xSHA256 source contains only `if len(msg) >= 2**32`.
- `struct.pack(">i", x)` (a plausible signed 4-byte serializer) succeeds for
  `x = 1132` and `2^31-1` but raises
  `error: 'i' format requires -2147483648 <= number <= 2147483647` at `2^31`
  and `2^32-1`.
- Parsing `test-vectors.csv` confirms max message 1000 bytes, max nonce input
  1132 bytes; no vector length `>= 2^31`.
- Checked `132 + (2^32 - 133) = 2^32 - 1 < 2^32`, matching footnote
  lines 514-516.

## Why informational and not low/null

The requirement is written: lines 81, 88-93 define the 4-byte big-endian
encoding for all `len(x) < 2^32`. The existing positive vectors vary only the
low two bytes of that prefix; a signed 32-bit serializer or a negative-length
rejection passes all vectors and changes the computed value or rejects valid
inputs in 2^31..2^32-1. That satisfies both conditions for an untested
behaviour. The pinned code itself is correct, no security property breaks, and
a full 2 GiB vector is impractical, so the defect is a coverage gap at
informational severity, not an implementation-bug finding. A direct unit check
of the 4-byte encoder at 2^31 and 2^32-1 is feasible and would catch the
reference-side form of the mistake.

## Prior records

No prior record addresses this target. `context/records/` contains FND-017100,
FND-032815, FND-065080, FND-131815, FND-120535 and FND-198288; all concern
other targets or 16-bit-int overflow in libsecp521r1. A search of the clone
found only GRV-164394 mentioning xSHA256 incidentally in a note about nonce
width; it does not answer this question.

## Working script

`check_len32.py` is the only script needed; it reads the pinned files directly
and prints all boundary values and vector-length counts.


## Script check_len32.py

```python
import csv, importlib.util, inspect, struct
from pathlib import Path

PIN = Path('pins/BitcoinWaystone--bips-4e6529a7e412a38498730c7822c78ea8332fe367')
spec = importlib.util.spec_from_file_location('ref', PIN/'bip-schnorr-secp521r1/reference.py')
ref = importlib.util.module_from_spec(spec)
spec.loader.exec_module(ref)

print('== reference.int_to_bytes on the 4-byte length-prefix boundaries ==')
for x in [0, 255, 256, 1132, 2**31-1, 2**31, 2**32-1]:
    got = ref.int_to_bytes(x, 4)
    exp = x.to_bytes(4, 'big')
    print(f'x={x} (0x{x:08X}) -> {got.hex()} ok={got == exp}')

try:
    ref.int_to_bytes(2**32, 4)
    print('x=2**32 unexpectedly accepted')
except OverflowError as e:
    print('x=2**32 rejected by int_to_bytes:', type(e).__name__)

print('== xsha256 guard in reference.py (source) ==')
for i, line in enumerate(inspect.getsource(ref.xsha256).splitlines(), 1):
    print(f'  {i}: {line}')

print('== plausible wrong 4-byte signed pack ==')
for x in [1132, 2**31-1, 2**31, 2**32-1]:
    try:
        got = struct.pack('>i', x)
        print(f'x={x}: struct.pack(">i") -> {got.hex()}')
    except Exception as e:
        print(f'x={x}: struct.pack(">i") -> {type(e).__name__}: {e}')

print('== signed int32 arithmetic right-shift extraction at len=2**31 ==')
x_signed = 2**31 - 2**32  # same bit pattern 0x80000000 as signed int32
wrong = bytes((x_signed >> (8*(3-i))) & 0xFF for i in range(4))
right = (2**31).to_bytes(4, 'big')
print('signed/arithmetic-shift bytes:', wrong.hex(), 'correct:', right.hex(), 'equal:', wrong == right)

print('== test-vector message lengths ==')
with open(PIN/'bip-schnorr-secp521r1/test-vectors.csv', newline='') as f:
    rows = list(csv.reader(f))
# header: index, seckey_hex, pubkey_hex, cxof_name, aux_rand_hex, msg_hex, sig_hex, result_str, comment
lens = []
for row in rows[1:]:
    if len(row) >= 9 and row[5]:
        lens.append(len(bytes.fromhex(row[5])))
print('vectors:', len(lens), 'min msg bytes:', min(lens), 'max msg bytes:', max(lens))
print('max nonce input len 132+msg:', 132 + max(lens), 'hex:', f'{132+max(lens):08X}')
print('any msg len >= 2^31:', any(n >= 2**31 for n in lens))
print('any nonce input len >= 2^31:', any(132+n >= 2**31 for n in lens))

print('== Sign input bound in spec: 132 + max msg < 2^32 ==')
print(2**32 - 132, 'max message len:', 2**32 - 133, '=> nonce input', 132 + 2**32 - 133, '<', 2**32)
```
