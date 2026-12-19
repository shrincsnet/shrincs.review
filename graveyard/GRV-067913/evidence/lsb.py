#!/usr/bin/env python3
"""Evidence for GRV-067913: X_k & 1 alternates 0, 1, 0, ... for any srand48 seed.
Python 3 stdlib; sub-second."""
MUL, ADD, MASK = 0x5DEECE66D, 0xB, (1 << 48) - 1


def parities(t, n=50):
    X = (t << 16) | 0x330E
    out = [X & 1]
    for _ in range(n):
        X = (MUL * X + ADD) & MASK
        out.append(X & 1)
    return out


for t in (871002724, 875664000, 883612799):
    seq = parities(t)
    assert seq == [i % 2 for i in range(len(seq))], t
    print(f"t={t}: first 50 LSBs alternate 0/1 as required; initial bit = {seq[0]}")
print("OK: period exactly 2 independent of seed parity.")
