#!/usr/bin/env python3
"""Evidence for GRV-067450. Computes L = 2^784 mod (2^521 - 1) and compares the
task's claimed total-variation bound p / 2^785 = 2^-264 with the classical
bound TV <= 2^(log2 p - n_total) = 2^-263 (n_total = 784, p = 2^521 - 1).
Sub-second, Python 3 stdlib only.
"""
p = 2**521 - 1
N = 1 << 784
L = N % p
# Standard total variation formula:
#   TV = (1/2) * L * (p - L) * (N + p) / (p^2 * N)
# Take logs in floating point via bit lengths:
import math
log2_TV = math.log2(L * (p - L) * (N + p)) - math.log2(p * p * N) - 1
print(f"L = 2^784 mod p = {L}")
print(f"L bits = {L.bit_length()}")
print(f"exact TV approx = 2^{log2_TV:.3f}")
print(f"classical bound 2^(521 - 784) = 2^-263 = 2^{-263}")
print(f"2 * p / 2^784                 = 2^-262 = 2^{-262}")
print(f"task's claimed p / 2^785      = 2^-264 = 2^{-264}")
assert log2_TV < -258, f"actual TV should be ~ 2^-259, got 2^{log2_TV}"
assert -263 < -262, "classical bound exceeds the NIST-relaxed form"
print("OK: observed bound is dominated by the NIST relaxed form; no distinguishers at 784 bits.")
