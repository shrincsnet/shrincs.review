#!/usr/bin/env python3
"""Evidence for GRV-067755: per-prime divisor rates on the 21 Euler-valid
S_40..S_79 candidates vs the Lenstra 1/q model. Includes chi-squared sanity.
Python 3 stdlib."""
import hashlib
from math import comb, sqrt

p = 2**521 - 1
MUL, ADD, MASK = 0x5DEECE66D, 0xB, (1 << 48) - 1
T = 871002724


def stream_blocks(t, n_blocks):
    X = (t << 16) | 0x330E
    out = []
    for k in range(n_blocks * 20):
        X = (MUL * X + ADD) & MASK
        out.append((X >> 40) & 0xFF)
        if len(out) == 20:
            yield bytes(out)
            out = []


def c_of(S):
    s = int.from_bytes(S, "big")
    H = [int.from_bytes(hashlib.sha1(((s + j) % (1 << 160)).to_bytes(20, "big")).digest(), "big")
         for j in range(4)]
    W0 = H[0] % (1 << 40)
    return (W0 << 480) | (H[1] << 320) | (H[2] << 160) | H[3]


def is_qr(c):
    alpha = (-27 * pow(c, -1, p)) % p
    return pow(alpha, (p - 1) // 2, p) == 1


def main():
    blocks = list(stream_blocks(T, 80))
    valids = [c_of(S_k) for k, S_k in enumerate(blocks[40:80]) if is_qr(c_of(S_k))]
    print(f"  Euler-valid count (S_40..S_79): {len(valids)}")
    assert len(valids) == 21
    qs = (2, 3, 5, 7, 11, 13)
    chi2 = 0.0
    for q in qs:
        obs = sum(1 for c in valids if c % q == 0)
        exp = len(valids) / q
        var = len(valids) * (1 / q) * (1 - 1 / q)
        z = (obs - exp) / sqrt(var) if var else 0.0
        chi2 += ((obs - exp) ** 2) / exp
        print(f"  q={q:>2}: obs={obs:>2} exp={exp:.2f} z={z:+.2f}")
    print(f"chi2 over 6 primes: {chi2:.3f} (df=5, crit ~ 11.07 at p=0.05)")
    assert chi2 < 11.07


if __name__ == "__main__":
    main()
