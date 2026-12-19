#!/usr/bin/env python3
"""Evidence for GRV-067394: c_264 is not 0, p, or 2^521; bit length is 520.
Python 3 stdlib; sub-second."""
import hashlib

p = 2**521 - 1
MUL, ADD, MASK = 0x5DEECE66D, 0xB, (1 << 48) - 1
T = 871002724


def stream_slice(t, start, length):
    X = (t << 16) | 0x330E
    for _ in range(start):
        X = (MUL * X + ADD) & MASK
    out = []
    for _ in range(length):
        X = (MUL * X + ADD) & MASK
        out.append((X >> 40) & 0xFF)
    return bytes(out)


def c_of(S_bytes):
    S_int = int.from_bytes(S_bytes, "big")
    H = [int.from_bytes(hashlib.sha1(((S_int + j) % (1 << 160)).to_bytes(20, "big")).digest(), "big")
         for j in range(4)]
    W0 = H[0] % (1 << 40)
    return (W0 << 480) | (H[1] << 320) | (H[2] << 160) | H[3]


def main():
    S = stream_slice(T, 5280, 20)
    assert S.hex() == "2d4a277995cdfcc1799fae8baf81e18153ea7e80"
    c = c_of(S)
    print("c_264 =", hex(c))
    assert c != 0
    assert c != p
    assert c != (1 << 521)
    assert c.bit_length() == 520


if __name__ == "__main__":
    main()
