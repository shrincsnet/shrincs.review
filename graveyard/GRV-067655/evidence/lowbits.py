#!/usr/bin/env python3
"""Evidence for GRV-067655: scanning the srand48(871002724) stream's 22 720
states for any X_k with X_k & 0xFFFFFFFFFF == 0.
"""
MUL, ADD, MASK48 = 0x5DEECE66D, 0xB, (1 << 48) - 1
MASK40 = (1 << 40) - 1
T = 871002724


def main():
    X = (T << 16) | 0x330E
    hits = []
    for k in range(22_720):
        X = (MUL * X + ADD) & MASK48
        if X & MASK40 == 0:
            hits.append(k)
    assert hits == []
    print("No state in steps 0..22719 has bottom 40 bits zero.")
    print(f"expected hits under max-period LCG: {22720 / (1 << 40):.2e}")


if __name__ == "__main__":
    main()
