#!/usr/bin/env python3
"""Evidence for GRV-068163: read t from deployed n and p, compute |D| mod 16 and mod 27."""
p = 2**521 - 1
n = 0x01FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFA51868783BF2F966B7FCC0148F709A5D03BB5C9B8899C47AEBB6FB71E91386409
t = p + 1 - n
D = 4 * p - t * t

print(f"t mod 16 = {t % 16}")
print(f"t mod 27 = {t % 27}")
print(f"|D| mod 16 = {D % 16}   (not divisible by 4)")
assert D % 16 == 11
print(f"|D| mod 27 = {D % 27}   (not divisible by 9)")
assert D % 27 == 16
print("OK.")
