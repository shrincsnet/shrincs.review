#!/usr/bin/env python3
"""Evidence for GRV-067712: S_796, its c_796 under the standard mask, and the
Euler criterion.
"""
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


def euler(c):
    alpha = (-27 * pow(c, -1, p)) % p
    return pow(alpha, (p - 1) // 2, p)


def main():
    S = stream_bytes(T, 15920, 20)
    assert S.hex() == "5af7a3836622618911e37b2d94ed3a376060b69c"
    c = c_of(S)
    print("S_796  =", S.hex())
    print(f"c_796  = {c:#x} ({c.bit_length()} bits)")
    e = euler(c)
    print(f"euler = {e:#x} (p-1 means non-residue)")
    assert e == p - 1


if __name__ == "__main__":
    main()
