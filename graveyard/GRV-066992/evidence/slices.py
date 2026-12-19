#!/usr/bin/env python3
"""Evidence for GRV-066992: bytes 20880..20899 of srand48(t) for
t = 871002723, 871002724, 871002725; pairwise byte equality, longest common
prefix length, Hamming distance and bit parity.
Python 3 stdlib only; finishes in < 1 s.
"""
MUL, ADD, MASK = 0x5DEECE66D, 0xB, (1 << 48) - 1

def stream_slice(t, start, length):
    """Return bytes in drand48 stream (advance-and-output convention) for
    seed t (X_0 = (t << 16) | 0x330E), covering offsets [start, start+length)."""
    X = (t << 16) | 0x330E
    for _ in range(start):
        X = (MUL * X + ADD) & MASK
    out = []
    for _ in range(length):
        X = (MUL * X + ADD) & MASK
        out.append((X >> 40) & 0xFF)
    return bytes(out)


def main():
    t_main = 871002724
    sm = stream_slice(t_main, 20880, 20)
    print(f"t={t_main} S_1044 = {sm.hex()}")
    for t in (t_main - 1, t_main + 1):
        ss = stream_slice(t, 20880, 20)
        eq = ss == sm
        lcp = sum(1 for _ in __import__('itertools').takewhile(lambda p: p[0]==p[1], zip(sm, ss)))
        hamming_bytes = sum(a != b for a, b in zip(sm, ss))
        common_bits = sum(bin(a ^ b).count('0') for a, b in zip(sm, ss))
        print(f"t={t} S_1044 = {ss.hex()}")
        print(f"   equal={eq}  LCP_bytes={lcp}  differing_bytes={hamming_bytes}/20  common_bits={common_bits}/160")
        assert not eq
        assert lcp == 0
        assert hamming_bytes == 20
    # and one control slice S_1045
    m45 = stream_slice(t_main, 20900, 20)
    for t in (t_main - 1, t_main + 1):
        other = stream_slice(t, 20900, 20)
        assert other != m45
        print(f"t={t} S_1045 also distinct")
    print("OK: no byte-level collision for any near-timestamp pair at S_1044 or S_1045.")


if __name__ == "__main__":
    main()
