#!/usr/bin/env python3
"""Evidence for GRV-068285."""
p = 2**521 - 1
n = 0x01FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFA51868783BF2F966B7FCC0148F709A5D03BB5C9B8899C47AEBB6FB71E91386409


def main():
    for q in (2, 7, 11, 1283):
        v = pow(p, (n - 1) // q, n)
        status = "== 1" if v == 1 else "!= 1"
        print(f"q = {q:>5}: p^((n-1)/q) mod n {status}")
    assert pow(p, (n - 1) // 2, n) == 1
    assert pow(p, (n - 1) // 7, n) != 1
    assert pow(p, (n - 1) // 11, n) != 1
    assert pow(p, (n - 1) // 1283, n) != 1


if __name__ == "__main__":
    main()
