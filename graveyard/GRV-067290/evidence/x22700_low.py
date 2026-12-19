#!/usr/bin/env python3
"""Evidence for GRV-067290: the 20 bytes extracted as X & 0xFF from the srand48
stream at offsets 22700..22719 are disjoint from S_1135. Python 3 stdlib; sub-second.
"""
MUL, ADD, MASK = 0x5DEECE66D, 0xB, (1 << 48) - 1
T = 871002724
S_1135 = bytes.fromhex("d09e8800291cb85396cc6717393284aaa0da64ba")


def main():
    X = (T << 16) | 0x330E
    low = []
    high = []
    for _ in range(22720):
        X = (MUL * X + ADD) & MASK
        low.append(X & 0xFF)
        high.append((X >> 40) & 0xFF)
    assert bytes(high[-20:]) == S_1135
    low_slice = bytes(low[-20:])
    assert low_slice.hex() == "1d649fbef1a893a2052cc7c659f03b2aedf4efce"
    print(f"S_1135                = {S_1135.hex()}")
    print(f"low byte slice        = {low_slice.hex()}")
    differing_bits = sum(bin(a ^ b).count("1") for a, b in zip(S_1135, low_slice))
    print(f"bits differing        = {differing_bits} / 160  (chance parity)")
    print(f"byte-equal            = {sum(a == b for a, b in zip(S_1135, low_slice))} / 20")
    assert differing_bits == 80
    print("OK: low-byte slice is disjoint from S_1135.")


if __name__ == "__main__":
    main()
