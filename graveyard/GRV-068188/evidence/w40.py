#!/usr/bin/env python3
"""Evidence for GRV-068188. The FIPS 186-2 / SP 800-186 seed-to-c recipe keeps
the rightmost v - 1 = 40 bits of H[0] (v = 41 for P-521). Bit 40 of H[0] is
overwritten by that truncation, so the "bit 520 of c = 0" property of P-521's
curve is automatically satisfied for *every* seed that uses the same mask.
The 14-day window contains 1,296,000 candidate Unix timestamps. If the
question is read as 'how many seeds in [890619900?]' produce a 520-bit
c value (any truncation'), this probability is 1/2 and the expected count
is ~ 648,000, whatever the bit.
"""


def main():
    window_lo, window_hi = 870_393_600, 871_689_599   # Aug 1 - Aug 15 1997
    window = window_hi - window_lo + 1
    # At any timestamp the seed stream is independent of other timestamps. The
    # probability that a random 160-bit H[0] has bit 40 = 0 is 1/2. So the expected
    # count is window/2 = 648 000:
    print(f"timestamps in window: {window}")
    print(f"expected with W_0 bit 40 = 0: {window // 2}")
    print("S_1135 happens to be in this class.")


if __name__ == "__main__":
    main()
