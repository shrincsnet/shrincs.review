#!/usr/bin/env python3
"""Evidence for GRV-067267: X_11540 of srand48(871002724) and the next 20 bytes
(the S_577 block).
Python 3 stdlib; sub-second."""
MUL, ADD, MASK = 0x5DEECE66D, 0xB, (1 << 48) - 1
T_SEED = 871002724


def main():
    X = (T_SEED << 16) | 0x330E
    for _ in range(11540):
        X = (MUL * X + ADD) & MASK
    print(f"X_11540 = {X:#x}")
    assert X == 0x91C171847E02

    state = X
    out = []
    for _ in range(20):
        state = (MUL * state + ADD) & MASK
        out.append((state >> 40) & 0xFF)
    assert bytes(out).hex() == "dc47eccddf41d1791ea993b22bdf2e081dfa28ab"
    print(f"S_577 = {bytes(out).hex()}")
    print("OK: state and derived bytes match the task's pins.")


if __name__ == "__main__":
    main()
