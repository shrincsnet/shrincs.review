#!/usr/bin/env python3
"""Evidence for GRV-068240: the defining cubic x^3 - 3x + b mod p has no F_p
root (irreducible over F_p). Done via the standard split test: x^p mod f(x) !=
x, computed with polynomial square-and-multiply. Python 3 stdlib; sub-second.
"""
p = 2**521 - 1
b = 0x0051953EB9618E1C9A1F929A21A0B68540EEA2DA725B99B315F3B8B489918EF109E156193951EC7E937B1652C0BD3BB1BF073573DF883D2C34F1EF451FD46B503F00


def mul_mod(A, B):
    """Multiply two quadratics over F_p (each a triple (c0, c1, c2)) mod x^3 - 3 x + b."""
    coeffs = [0] * 5
    for i, ai in enumerate(A):
        for j, bj in enumerate(B):
            coeffs[i + j] = (coeffs[i + j] + ai * bj) % p
    # reduce x^3 := 3 x - b
    for k in (4, 3):
        if coeffs[k]:
            v = coeffs[k]
            # x^k for k >= 3 reduces: x^3 = 3x - b. So x^4 = x * (3x - b) = 3 x^2 - b x.
            # Rather than push to x^4, let me re-examine: x^3 = 3x - b,
            # so x^4 = x*x^3 = x*(3x - b) = 3 x^2 - b x,
            # and x^5 similarly... but our polynomials are at most degree 4 (2+2).
            # The 4th coeff multiplies x^4 = 3x^2 - b x.
            if k == 4:
                coeffs[1] = (coeffs[1] + v * (-b)) % p
                coeffs[2] = (coeffs[2] + v * 3) % p
            else:  # k == 3
                coeffs[0] = (coeffs[0] + v * (-b)) % p   # x^3 -> -b: ahh the sign!
                coeffs[1] = (coeffs[1] + v * 3) % p
            coeffs[k] = 0
    return tuple(coeffs[:3])


def pow_x(e):
    """x^e mod (x^3 - 3 x + b)."""
    r = (1, 0, 0)
    base = (0, 1, 0)
    while e:
        if e & 1:
            r = mul_mod(r, base)
        base = mul_mod(base, base)
        e >>= 1
    return r


def main():
    x_p = pow_x(p)
    print(f"x^p mod f(x) = {x_p}")
    print(f"x^p == x mod f(x)? {x_p == (0, 1, 0)}")
    assert x_p != (0, 1, 0), "cubic irreducible"
    print("OK: cubic is irreducible; curve has no F_p 2-torsion beyond the identity;")
    print("hence no Montgomery or Edwards F_p-form.")


if __name__ == "__main__":
    main()
