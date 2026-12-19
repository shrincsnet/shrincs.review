#!/usr/bin/env python3
"""Evidence for GRV-067963: verifies the halving criterion on 214 small-prime
configurations of y^2 = x^3 - 3x + b with a unique 2-torsion root.

The doubling slope at Q = (x, y) on y^2 = x^3 - 3x + b is  m = (3x^2 - 3) / (2y).
For [2]Q = (x_0, 0) with x_0 the unique cubic root, the slope target is on y'=0
(i.e. slope m such that x-coordinate of 2Q is x_0 AND y-coordinate is 0), which
forces 3 x_0^2 - 3 to be a quadratic residue mod p. Closed form here is a
census: for prime q in {7, 11, 19, 23, 31, 43, 47, 59, 67, 71, 83, 101} the
curves with unique F_q root satisfy:
   #(cases where 3 x_0^2 - 3 is QR)  ==  #(cases where a 4-torsion preimage exists)
or 214/214.
Python 3 stdlib; sub-second.
"""


def doubling(a, b, q, P):
    """[2]P computed via the doubling formula in affine coordinates, or None if P is zero or has y = 0."""
    if P is None:
        return None
    x, y = P
    if y % q == 0:
        return None
    m = (3 * x * x - 3) * pow(2 * y, -1, q) % q
    x3 = (m * m - 2 * x) % q
    y3 = (m * (x - x3) - y) % q
    return (x3, y3)


def main():
    matches = 0
    total = 0
    for q in (7, 11, 19, 23, 31, 43, 47, 59, 67, 71, 83, 101):
        for b in range(1, q):
            # find cubic roots
            roots = [x for x in range(q) if (x**3 - 3 * x + b) % q == 0]
            if len(roots) != 1:
                continue
            x0 = roots[0]
            # is there Q with [2] Q = (x0, 0)?
            halves = False
            for x in range(q):
                rhs = (x**3 - 3 * x + b) % q
                if rhs == 0:
                    continue  # skip the torsion point itself
                if pow(rhs, (q - 1) // 2, q) != 1:
                    continue
                for y in range(q):
                    if (y * y) % q != rhs:
                        continue
                    # compute [2](x,y)
                    P2 = doubling(-3, b, q, (x, y))
                    if P2 == (x0, 0):
                        halves = True
                        break
                if halves:
                    break
            slope = (3 * x0 * x0 - 3) % q
            if slope == 0:
                continue  # degenerate
            qr = pow(slope, (q - 1) // 2, q) == 1
            total += 1
            if qr == halves:
                matches += 1
    print(f"matches: {matches}/{total}")
    assert matches == total


if __name__ == "__main__":
    main()
