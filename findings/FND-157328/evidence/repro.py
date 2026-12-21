#!/usr/bin/env python3
"""Clean-room verification of O(p^2) oracle state tracking in proof/games.v
(SMUD_game, SMPRE_game, SMTCR_game) and GEN fmap/batch/root costs across all
18 stateless WOTS+TW reductions in SHRINCS/libshrincs (8d3798fe).
"""

import math

# Exact SHRINCS stateless parameters (proof/schemes.v L664, L668; slh/params.v)
SLH_WOTS_COUNT = 2**45 + 2**36 + 2**27 + 2**18 + 2**9
SLH_FORS_SECRET_COUNT = 2**45 * 10 * 2**13
SLH_CHAIN_COUNT = 35
UD_FPOS = 15

N_LEG = SLH_WOTS_COUNT * SLH_CHAIN_COUNT
UD_FCAP = N_LEG * UD_FPOS
M_SECRET = N_LEG + SLH_FORS_SECRET_COUNT


def quad_pairs(n: int) -> int:
    return n * (n - 1) // 2


def stack_ops(inserts: int, base: int) -> int:
    return inserts * base + quad_pairs(inserts)


def puniv_tquery_stats():
    """Exact 32-nibble DP expectation and deterministic minimum for pchain_prog."""
    dp = {0: 1}
    for _ in range(32):
        ndp = {}
        for s, c in dp.items():
            for d in range(16):
                ndp[s + d] = ndp.get(s + d, 0) + c
        dp = ndp
    total_ways = 16**32
    assert sum(dp.values()) == total_ways

    def steps(d: int) -> int:
        return 15 if d == 0 else 16 - d

    exp_msg = 32 * (135 / 16)
    exp_csum = 0.0
    for s, c in dp.items():
        csum = 480 - s
        c0, c1, c2 = (csum >> 8) & 15, (csum >> 4) & 15, csum & 15
        exp_csum += (c / total_ways) * (steps(c0) + steps(c1) + steps(c2))
    exp_key = exp_msg + exp_csum

    min_key = 10**9
    min_sum = -1
    for s in range(481):
        max_zeros = 32 - (s + 14) // 15
        min_msg = 512 - s - max_zeros
        csum = 480 - s
        c0, c1, c2 = (csum >> 8) & 15, (csum >> 4) & 15, csum & 15
        tot = min_msg + steps(c0) + steps(c1) + steps(c2)
        if tot < min_key:
            min_key = tot
            min_sum = s
    return exp_key, min_key, min_sum


def main() -> None:
    assert SLH_WOTS_COUNT == 35_253_226_045_952
    assert SLH_FORS_SECRET_COUNT == 2_882_303_761_517_117_440
    assert N_LEG == 1_233_862_911_608_320
    assert UD_FCAP == 18_507_943_674_124_800
    assert M_SECRET == 2_883_537_624_428_725_760

    q_leg = quad_pairs(N_LEG)
    q_fcap = quad_pairs(UD_FCAP)
    q_secret = quad_pairs(M_SECRET)
    s_leg = stack_ops(N_LEG, M_SECRET)
    s_fcap = stack_ops(UD_FCAP, M_SECRET)

    fors_hashes_once = 2**45 * (10 * (2 * 2**13 - 1) + 1)
    fors_hashes_twice = 2 * fors_hashes_once

    exp_key, min_key, min_sum = puniv_tquery_stats()
    assert min_key == 77 and min_sum == 465
    exp_tquery = SLH_WOTS_COUNT * exp_key
    min_tquery = SLH_WOTS_COUNT * min_key
    q_puniv_exp = exp_tquery * (exp_tquery - 1) / 2
    q_puniv_min = quad_pairs(min_tquery)

    print(f"N_leg          = {N_LEG:,} (2^{math.log2(N_LEG):.2f})")
    print(f"ud_fcap        = {UD_FCAP:,} (2^{math.log2(UD_FCAP):.2f})")
    print(f"M_secret       = {M_SECRET:,} (2^{math.log2(M_SECRET):.2f})")
    print(f"SMUD leg tws   = {q_leg:.3e} (2^{math.log2(q_leg):.2f}), 15x = 2^{math.log2(15*q_leg):.2f}")
    print(f"fcap tws/tgts  = {q_fcap:.3e} (2^{math.log2(q_fcap):.2f})")
    print(f"sample_keys    = {q_secret:.3e} (2^{math.log2(q_secret):.2f}), 15x = 2^{math.log2(15*q_secret):.2f}")
    print(f"keys_stack leg = {s_leg:.3e} (2^{math.log2(s_leg):.2f})")
    print(f"keys_stack fcp = {s_fcap:.3e} (2^{math.log2(s_fcap):.2f})")
    print(f"ud_root FORS   = {fors_hashes_once:,} (2^{math.log2(fors_hashes_once):.2f}), ud_fk 2x = 2^{math.log2(fors_hashes_twice):.2f}")
    print(f"puniv TQUERY   = exp {exp_tquery:.3e} (2^{math.log2(exp_tquery):.2f}), min {min_tquery:,} (2^{math.log2(min_tquery):.2f})")
    print(f"puniv SMTCR    = exp {q_puniv_exp:.3e} (2^{math.log2(q_puniv_exp):.2f}), min {q_puniv_min:.3e} (2^{math.log2(q_puniv_min):.2f})")


if __name__ == "__main__":
    main()
