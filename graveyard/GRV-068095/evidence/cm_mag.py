#!/usr/bin/env python3
"""Evidence for GRV-068095."""
p = 2**521 - 1
n = 0x01FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFA51868783BF2F966B7FCC0148F709A5D03BB5C9B8899C47AEBB6FB71E91386409
t = p + 1 - n
Dsq = 4 * p - t * t
print(f"t = {t:#x} (bits: {t.bit_length()})")
print(f"|D| = {Dsq:#x}, bits {Dsq.bit_length()}")
import math
thresh = math.isqrt(4 * p - (1 << 261))
print(f"threshold (|D| < 2^261 iff t > {thresh:#x})")
print(f"  t actual = {t}, t_hasse_edge = {int(math.isqrt(4*p))}")
print(f"  t / t_hasse_edge = {t / (2 * math.isqrt(p)):.4f} (mid-range)")
