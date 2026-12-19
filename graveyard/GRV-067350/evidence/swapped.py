#!/usr/bin/env python3
"""Evidence for GRV-067350: forward-walk of the srand48 stream from
'seed48([0x330E, 0x33EA, 0x50E4])' (i.e. X = (0x50E4 << 32) | (0x33EA << 16) | 0x330E).
The stream is walked 10 000 steps; no 20-byte block equals S_1135.
Python 3 stdlib only; sub-second."""
MUL, ADD, MASK = 0x5DEECE66D, 0xB, (1 << 48) - 1
TARGET = bytes.fromhex("d09e8800291cb85396cc6717393284aaa0da64ba")


def step(X):
    return (MUL * X + ADD) & MASK


def byte(X):
    return (X >> 40) & 0xFF


def main():
    X = (0x50E4 << 32) | (0x33EA << 16) | 0x330E
    assert X == 0x50E433EA330E
    print(f"X_start = {X:#x}")
    needle0 = TARGET[0]
    hits = []
    full_match = None
    for k in range(10_000):
        X = step(X)
        if byte(X) == needle0:
            hits.append(k)
            # extend 19 more bytes
            st = X
            out = [needle0]
            for _ in range(19):
                st = step(st)
                out.append(byte(st))
            if bytes(out) == TARGET:
                full_match = k
                break
    print(f"first-byte 0x{needle0:02x} hits: {len(hits)} / 10 000 steps (binomial ~ 39)")
    print(f"first-byte hits (first 10): {sorted(hits)[:10]}")
    assert full_match is None
    print("OK: no 20-byte S_1135 block in the first 10 000 steps.")


if __name__ == "__main__":
    main()
