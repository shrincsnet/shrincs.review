#!/usr/bin/env python3
"""Evidence for GRV-068082: j(+b) = j(-b) (P-521 a = -3 curve family)."""
p = 2**521 - 1
B = 0x0051953EB9618E1C9A1F929A21A0B68540EEA2DA725B99B315F3B8B489918EF109E156193951EC7E937B1652C0BD3BB1BF073573DF883D2C34F1EF451FD46B503F00


def j(b):
    num = 1728 * 4 * pow(-3, 3, p) % p
    den = (4 * pow(-3, 3, p) + 27 * b * b) % p
    return num * pow(den, -1, p) % p


jp = j(B)
jn = j((-B) % p)
print(f"j(+b) = {jp:#x}")
print(f"j(-b) = {jn:#x}")
assert jp == jn
print("OK: the two are equal, so the two F_p-isomorphism classes for a = -3 are the quadratic twists +b, -b.")
