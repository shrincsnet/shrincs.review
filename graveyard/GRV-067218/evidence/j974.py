#!/usr/bin/env python3
"""Evidence for GRV-067218: S_974 bytes, FIPS 186-2 c_974 under standard W_0
mask, and the short-Weierstrass j-invariant of y^2 = x^3 - 3x + c_974 mod
p = 2^521 - 1. Python 3 stdlib; sub-second."""
import hashlib

p = 2**521 - 1
MUL, ADD, MASK = 0x5DEECE66D, 0xB, (1 << 48) - 1
t_seed = 871002724

# S_974 = bytes 19480..19499
X = (t_seed << 16) | 0x330E
for _ in range(19480):
    X = (MUL * X + ADD) & MASK
out = []
for _ in range(20):
    X = (MUL * X + ADD) & MASK
    out.append((X >> 40) & 0xFF)
S_974 = bytes(out)
assert S_974.hex() == "322d42e50995c9f32481df7d40943a1dda32c9f4"

S_int = int.from_bytes(S_974, "big")
H = [int.from_bytes(hashlib.sha1(((S_int + j) % (1 << 160)).to_bytes(20, "big")).digest(), "big") for j in range(4)]
W0 = H[0] % (1 << 40)
c_974 = (W0 << 480) | (H[1] << 320) | (H[2] << 160) | H[3]
print(f"S_974           = 0x{S_974.hex()}")
print(f"c_974           = {c_974:#x} (bits {c_974.bit_length()})")

a = (-3) % p
b = c_974
den = (4 * pow(a, 3, p) + 27 * pow(b, 2, p)) % p
numer = (1728 * 4 * pow(a, 3, p)) % p
assert den != 0, "singular"
j = numer * pow(den, -1, p) % p
print(f"j = {j}")
print(f"j == 0? {j == 0};  j == 1728? {j == 1728};  denominator == 0? {den == 0}")

# Also verify the task's literal formula gives the same j because a = -3
# (4 a^3 = -108, so 4 a^3 + 27 b^2 = -108 + 27 b^2 = 27 ( b^2 - 4 );
# and 1728 * 4 a^3 = -186624 = -1728 * 108; ratio -1728*108 / [27 (b^2 - 4)] = -6912 / (b^2 - 4) = 1728 * 4 / (4 - b^2) )
num_lit = (1728 * 4) % p
den_lit = (4 - b * b) % p
j_lit = num_lit * pow(den_lit, -1, p) % p
print(f"j via task's literal = {j_lit}")
assert j == j_lit, "literal formula matches standard j when a = -3"
print("OK: standard j and task's literal formula coincide for a = -3 (algebraic identity); j is neither 0 nor 1728.")
