#!/usr/bin/env python3
"""Evidence for GRV-067498: computes S_869 from the srand48 stream and c_869
via the FIPS 186-2 standard mask, then checks c_869 * b_nist^2 mod p.
Python 3 stdlib; sub-second."""
import hashlib

p = 2**521 - 1
MUL, ADD, MASK = 0x5DEECE66D, 0xB, (1 << 48) - 1
T = 871002724
B_NIST = 0x0051953EB9618E1C9A1F929A21A0B68540EEA2DA725B99B315F3B8B489918EF109E156193951EC7E937B1652C0BD3BB1BF073573DF883D2C34F1EF451FD46B503F00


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


def main():
    S = stream_bytes(T, 17380, 20)
    c = c_of(S)
    print("S_869 =", S.hex())
    print("c_869 =", hex(c))
    print(f"c_869 bits: {c.bit_length()}")
    lhs = (c * B_NIST * B_NIST) % p
    rhs = (-27) % p
    print(f"c_869 * b_nist^2 mod p = {lhs:#x}")
    print(f"(-27) mod p            = {rhs:#x}")
    assert lhs != rhs, "S_869 should not satisfy the validator (that is S_1135's property)"
    print("OK: c_869 fails the validator relation as expected.")


if __name__ == "__main__":
    main()
