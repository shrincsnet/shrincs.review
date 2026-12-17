#!/usr/bin/env python3
"""Reproduce srand48(871002724) P-521 40/41-bit QR census and window survivors."""
import hashlib, json
p = 2**521 - 1
def stream(nbytes):
    X = (871002724 << 16) | 0x330E
    out = bytearray()
    for _ in range(nbytes):
        X = (0x5DEECE66D * X + 0xB) % (1 << 48)
        out.append((X >> 40) & 0xFF)
    return bytes(out)
buf = stream(20 * 1136)
def seed(i):
    return buf[20 * i:20 * i + 20]
def expand(S, headbits):
    s = int.from_bytes(S, "big")
    W = [int.from_bytes(hashlib.sha1(((s + j) % (1 << 160)).to_bytes(20, "big")).digest(), "big") for j in range(4)]
    head = W[0] & ((1 << headbits) - 1)
    return (head << 480) | (W[1] << 320) | (W[2] << 160) | W[3]
print("S_1135", seed(1135).hex())
for hb in (40, 41):
    qr = [i for i in range(1135) if pow(((-27 * pow(expand(seed(i), hb), p - 2, p)) % p), (p - 1) // 2, p) == 1]
    print("headbits", hb, "QR", len(qr))
qr40 = [i for i in range(1135) if pow(((-27 * pow(expand(seed(i), 40), p - 2, p)) % p), (p - 1) // 2, p) == 1]
win = [i for i in qr40 if 1080 <= i <= 1134]
print("window_qr", win)
