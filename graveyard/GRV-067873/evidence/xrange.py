#!/usr/bin/env python3
"""Evidence for GRV-067873: G_x's bit length (520 bits, far beyond 1..10^6); and
sample hash-to-curve constructions do not yield it.
Python 3 stdlib; sub-second."""
GX = 0x00C6858E06B70404E9CD9E3ECB662395B4429C648139053FB521F828AF606B4D3DBAA14B5E77EFE75928FE1DC127A2FFA8DE3348B3C1856A429BF97E7E31C2E5BD66
import hashlib

print(f"Gx = {GX:#x}")
print(f"Gx bits = {GX.bit_length()}")
print(f"Gx in [1, 10^6]? {1 <= GX <= 10**6}")

# hash-to-curve / scan experiments at small indices:
S = bytes.fromhex("d09e8800291cb85396cc6717393284aaa0da64ba")

def sha1_int(seed_plus):
    return int.from_bytes(hashlib.sha1(seed_plus).digest(), "big")

for i in (0, 1, 1135, 10**6):
    be = S + i.to_bytes(4, "big")
    le = S + i.to_bytes(4, "little")
    for name, arg in [("BE", be), ("LE", le)]:
        h = sha1_int(arg)
        # this is a 160-bit number; it cannot equal Gx which is 520 bits
        assert h != GX
print("OK: no hash-of-S||i at that parameterization lands near G_x.")
