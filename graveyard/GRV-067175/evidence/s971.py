#!/usr/bin/env python3
"""Evidence for GRV-067175: exact S_971 bytes and SHA-1 expansion.
Python 3 stdlib; sub-second."""
import hashlib

MUL, ADD, MASK = 0x5DEECE66D, 0xB, (1 << 48) - 1
t = 871002724

X = (t << 16) | 0x330E
for _ in range(19420):
    X = (MUL * X + ADD) & MASK
out = []
for _ in range(20):
    X = (MUL * X + ADD) & MASK
    out.append((X >> 40) & 0xFF)
S_971 = bytes(out)
assert S_971.hex() == "ac29b6fd7a8c10d47d3b275c0c728fb5860b57da"

S_int = int.from_bytes(S_971, "big")
H = [int.from_bytes(hashlib.sha1(((S_int + j) % (1 << 160)).to_bytes(20, "big")).digest(), "big") for j in range(4)]
print("S_971 =", S_971.hex())
print(f"H[0] = {H[0]:#x}")
print(f"H[1] = {H[1]:#x}")
print(f"H[2] = {H[2]:#x}")
print(f"H[3] = {H[3]:#x}")
print(f"W_0 (40 bits) = {H[0] % (1 << 40):#x}")
c = ((H[0] % (1 << 40)) << 480) | (H[1] << 320) | (H[2] << 160) | H[3]
print(f"c_971 = {c:#x}, {c.bit_length()} bits")

# Non-verification against deployed NIST b
b_nist = 0x0051953eb9618e1c9a1f929a21a0b68540eea2da725b99b315f3b8b489918ef109e156193951ec7e937b1652c0bd3bb1bf073573df883d2c34f1ef451fd46b503f00
p = 2**521 - 1
print(f"c_971 * b_nist^2 == -27 mod p? {(c * b_nist * b_nist) % p == (-27) % p}")
