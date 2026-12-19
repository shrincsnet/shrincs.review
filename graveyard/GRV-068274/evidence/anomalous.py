#!/usr/bin/env python3
"""Evidence for GRV-068274: P-521's trace t = p + 1 - n is large and far
from the anomalous hallmark t = 1. Sub-second."""
import math

p = 2**521 - 1
n = 0x01FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFA51868783BF2F966B7FCC0148F709A5D03BB5C9B8899C47AEBB6FB71E91386409
t = p + 1 - n
print(f"t = 0x{t:x}")
print(f"t bits = {t.bit_length()}, positive? {t > 0}")
print(f"t == 1 (anomalous)? {t == 1}")
print(f"|t| / (2 sqrt(p)) = {t / (2 * math.isqrt(p)):.4f} (needs ~1 for Hasse edge)")
