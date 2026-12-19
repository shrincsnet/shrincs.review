#!/usr/bin/env python3
"""Evidence for GRV-067104: bit-0 of the output byte (X>>40)&1 shows no
power-of-two period <= 2^16 on 2^17 samples, and Hull-Dobell gives full 2^48 LCG
state period for the srand48 constants (a = 0x5DEECE66D, c = 0xB, m = 2^48).
Python 3 stdlib only; seconds."""
import math

MUL, ADD, MASK = 0x5DEECE66D, 0xB, (1 << 48) - 1
SEED_T = 871002724


def bit_stream(t, n):
    X = (t << 16) | 0x330E
    out = []
    for _ in range(n):
        X = (MUL * X + ADD) & MASK
        out.append((X >> 40) & 1)
    return out


def has_period(seq, period):
    if period >= len(seq):
        return False
    return all(seq[i] == seq[i % period] for i in range(len(seq)))


def main():
    # Hull-Dobell sanity
    assert MUL % 4 == 1, "a mod 4 should be 1"
    assert ADD % 2 == 1, "c should be odd"
    assert math.gcd(ADD, MASK + 1) == 1
    print("Hull-Dobell satisfied; LCG state has full 2^48 period (independent of seed).")

    seq = bit_stream(SEED_T, 2**17)
    print(f"collected {len(seq)} output-bit samples")

    # test each power-of-two period <= 2^16
    smallest = None
    for log2p in range(0, 17):
        if has_period(seq, 1 << log2p):
            smallest = 1 << log2p
            break
    print(f"smallest power-of-two period <= 2^16: {smallest}")
    assert smallest is None, "found a short period"

    # pair parity statistic
    n_pairs = len(seq) // 2
    n_xor = sum(seq[2 * m] ^ seq[2 * m + 1] for m in range(n_pairs))
    print(f"pair XOR / total: {n_xor}/{n_pairs} = {n_xor / n_pairs:.4f} (expect ~0.5)")

    # 2-step Markov table
    for cur in (0, 1):
        for nxt in (0, 1):
            pct = sum(1 for i in range(len(seq) - 1)
                      if seq[i] == cur and seq[i + 1] == nxt) / (len(seq) - 1)
            print(f"P(next={nxt}|cur={cur}) = {pct:.4f}")
    print("OK: no alternation, no short subperiod <= 2^16.")


if __name__ == "__main__":
    main()
