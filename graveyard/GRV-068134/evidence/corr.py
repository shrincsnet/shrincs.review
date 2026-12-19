#!/usr/bin/env python3
"""Evidence for GRV-068134: corrected joint-flip count on S_1135 across the 160
one-bit input mutations. Per corrected counts, kept bit 24 and dropped bit 99
bit flip counts, joint flips, and z against independence. Sub-second.
"""
import hashlib
import math

S = bytes.fromhex("d09e8800291cb85396cc6717393284aaa0da64ba")
base = int.from_bytes(hashlib.sha1(S).digest(), "big")


def main():
    jk24 = jd99 = joint = 0
    for i in range(160):
        s_mut = (int.from_bytes(S, "big") ^ (1 << i)).to_bytes(20, "big")
        h = int.from_bytes(hashlib.sha1(s_mut).digest(), "big")
        flip24 = ((h >> 24) & 1) != ((base >> 24) & 1)
        flip99 = ((h >> 99) & 1) != ((base >> 99) & 1)
        jk24 += flip24
        jd99 += flip99
        joint += flip24 and flip99
    exp_joint = jk24 * jd99 / 160
    var = 160 * (jk24 / 160) * (jd99 / 160) * (1 - jk24 / 160) * (1 - jd99 / 160)
    z = (joint - exp_joint) / math.sqrt(var)
    print(f"kept-bit-24 flips: {jk24}/160")
    print(f"dropped-bit-99 flips: {jd99}/160")
    print(f"joint: {joint}/160  expected {exp_joint:.1f}")
    print(f"z = {z:.2f}")


if __name__ == "__main__":
    main()
