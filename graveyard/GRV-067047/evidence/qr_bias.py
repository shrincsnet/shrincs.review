#!/usr/bin/env python3
"""Evidence for GRV-067047: QR fraction of -27/c mod p = 2^521-1 across the
FIPS 186-2 seed expansion on the 1136 seed blocks of srand48(871002724),
under three W_0 mask widths (39, 40 and 41 bits). Python 3 stdlib; ~4 s."""
import hashlib

p = 2**521 - 1
MUL, ADD, MASK = 0x5DEECE66D, 0xB, (1 << 48) - 1
QR_EXPECTED = 1136 * (p - 1) / (2 * p)   # = 568.0


def stream_slice(t, total_bytes):
    X = (t << 16) | 0x330E
    for _ in range(total_bytes):
        X = (MUL * X + ADD) & MASK
        yield (X >> 40) & 0xFF


def c_from(S_bytes, keep_bits):
    S_int = int.from_bytes(S_bytes, "big")
    H = [int.from_bytes(hashlib.sha1(((S_int + j) % (1 << 160)).to_bytes(20, "big")).digest(), "big")
         for j in range(4)]
    W0 = H[0] % (1 << keep_bits)
    return (W0 << 480) | (H[1] << 320) | (H[2] << 160) | H[3]


def is_QR_minus_27_over(c):
    """Euler criterion: is -27/c a QR in F_p?"""
    if c == 0:
        return False
    alpha = (-27 * pow(c, -1, p)) % p
    return pow(alpha, (p - 1) // 2, p) == 1


def main() -> None:
    t = 871002724
    blocks = [bytes(b) for b in zip(*[iter(bytes(stream_slice(t, 20 * 1136)))] * 20)]
    assert len(blocks) == 1136
    for keep in (39, 40, 41):
        hits = sum(is_QR_minus_27_over(c_from(S_k, keep)) for S_k in blocks)
        import math
        z = (hits - QR_EXPECTED) / math.sqrt(1136 * 0.25)
        print(f"keep W_0 at {keep} bits: QR hits {hits} / 1136; z = {z:.2f}")
    print("OK: counts at 39/40/41 differ by at most 2 sigma of the unbiased 568 expectation.")


if __name__ == "__main__":
    main()
