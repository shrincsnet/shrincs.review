#!/usr/bin/env python3
"""Evidence for GRV-067630: S_956's bytes, c_956 with the standard mask, and
Euler criterion for -27/c_956 mod 2^521 - 1. Python 3 stdlib; sub-second."""
import hashlib

p = 2**521 - 1
MUL, ADD, MASK = 0x5DEECE66D, 0xB, (1 << 48) - 1
T = 871002724


def stream_bytes(t, start, length):
    X = (t << 16) | 0x330E
    for _ in range(start):
        X = (MUL * X + ADD) & MASK
    out = []
    for _ in range(length):
        X = (MUL * X + ADD) & MASK
        out.append((X >> 40) & 0xFF)
    return bytes(out)


def c_of(S):
    s = int.from_bytes(S, "big")
    H = [int.from_bytes(hashlib.sha1(((s + j) % (1 << 160)).to_bytes(20, "big")).digest(), "big")
         for j in range(4)]
    W0 = H[0] % (1 << 40)
    return (W0 << 480) | (H[1] << 320) | (H[2] << 160) | H[3]


def euler_residue(c):
    alpha = (-27 * pow(c, -1, p)) % p
    return pow(alpha, (p - 1) // 2, p)  # 1 if QR, p-1 if non-residue


def main():
    S = stream_bytes(T, 19120, 20)
    assert S.hex() == "e9adbeff1717db74eb64c8f034c034fba3483718"
    c = c_of(S)
    print("S_956 =", S.hex())
    print(f"c_956 = {c:#x} ({c.bit_length()} bits)")
    print(f"bit 520 of c_956 = {(c >> 520) & 1}")
    e = euler_residue(c)
    print(f"Euler(-27/c_956) mod p = {e:#x} (p-1 iff non-residue)")
    assert e == p - 1, "S_956 must be a non-Euler survivor"


if __name__ == "__main__":
    main()
