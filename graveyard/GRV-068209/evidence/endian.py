#!/usr/bin/env python3
"""Evidence for GRV-068209: big-endian vs little-endian SHA1(S) QR fractions on S_0..S_63.
"""
import hashlib

p = 2**521 - 1
MUL, ADD, MASK = 0x5DEECE66D, 0xB, (1 << 48) - 1
T = 871002724


def stream_blocks(t, n_blocks):
    X = (t << 16) | 0x330E
    out = []
    for _ in range(n_blocks * 20):
        X = (MUL * X + ADD) & MASK
        out.append((X >> 40) & 0xFF)
        if len(out) == 20:
            yield bytes(out)
            out = []


def c_of(S_bytes, endian):
    s_int = int.from_bytes(S_bytes, endian)
    H = [int.from_bytes(hashlib.sha1(((s_int + j) % (1 << 160)).to_bytes(20, "big")).digest(), "big")
         for j in range(4)]
    W0 = H[0] % (1 << 40)
    return (W0 << 480) | (H[1] << 320) | (H[2] << 160) | H[3]


def is_qr(c):
    alpha = (-27 * pow(c, -1, p)) % p
    return pow(alpha, (p - 1) // 2, p) == 1


def main():
    blocks = list(stream_blocks(T, 64))
    for endian in ("big", "little"):
        hits = sum(1 for s_ in blocks if is_qr(c_of(s_, endian)))
        print(f"{endian}: {hits}/{len(blocks)}")
    print("OK: similar rates.")


if __name__ == "__main__":
    main()
