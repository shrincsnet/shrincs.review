#!/usr/bin/env python3
"""Independent recomputation for MIS-000140 on GRV-005847 (quantum ITSR under FND-002184).
Own model, standard library only. Costs are log2 of expected counts.

Parameters read from SHRINCS.md at R1 (blob 1fb1f2a8): a=13, k=10, h=45 (5 layers x 9).
t = 2^13 FORS leaves per tree, N = 2^45 FORS instances (36-bit tree index + 9-bit leaf index).
"""
import math

A, K_TREES, H = 13, 10, 45
T = 2 ** A
N = 2 ** H
LG = math.log2

def coverage(r):
    """Fraction of leaves revealed in one FORS tree after r signatures on the instance."""
    return 1.0 - (1.0 - 1.0 / T) ** r

def lg_p_forge(r):
    """Per fresh (R*, M*) trial: lands on the loaded instance (2^-45) and all 10 indices covered."""
    return -H + K_TREES * LG(coverage(r))

def lg_grover(lg_p):
    """Grover iterations (pi/4)/sqrt(p) for success probability p."""
    return LG(math.pi / 4) + (-lg_p) / 2

def lg_add(*xs):
    return LG(sum(2 ** x for x in xs))

def costs(r, K, per_query_sqrtK=True):
    q_init = r * N / K            # request-1 style queries, each gives K embedded candidates
    q_second = r                  # one signing request per loaded signature on the instance
    q_online = q_init + q_second
    load_grover = q_init * (math.sqrt(K) if per_query_sqrtK else K)
    forge_grover = 2 ** lg_grover(lg_p_forge(r))
    return dict(r=r, q_online=q_online, lg_q=LG(q_online),
                lg_load=LG(load_grover), lg_forge=LG(forge_grover),
                lg_total=LG(load_grover + forge_grover), c=coverage(r))

def best_r(K, key):
    best = None
    for r in range(1, 200000):
        c = costs(r, K)
        v = key(c)
        if best is None or v < best[0]:
            best = (v, c)
        if r > 60000:
            break
    return best[1]

out = []
def p(s=""):
    out.append(s); print(s)

p("Check of GRV-005847 table rows: q = 8192 * 2^45 * K^-1.1, r = 8192 * K^-0.1")
for K, L in ((128, "272 B"), (2**19, "1.1 MB"), (2**25, "71 MB")):
    r = T * K ** -0.1
    q = T * N * K ** -1.1
    p(f"  L={L:7s} K=2^{LG(K):.0f}: r={r:.1f}, q=2^{LG(q):.2f}, q*sqrt(K)=2^{LG(q)+LG(K)/2:.2f}")

p()
p("GRV balance condition K*(r/t)^10 = 1 evaluated with the instance factor:")
for K in (128, 2**19, 2**25):
    r = T * K ** -0.1
    p(f"  K=2^{LG(K):.0f}, r={r:.1f}: K * 2^-45 * (r/t)^10 = 2^{LG(K) - H + 10*LG(r/T):.2f}")

for K in (128, 2**19, 2**25):
    p()
    p(f"===== K = 2^{LG(K):.0f}")
    r_grv = T * K ** -0.1
    g = costs(r_grv, K)
    p(f"GRV balance r={r_grv:.1f}: online q=2^{g['lg_q']:.2f}, loading Grover 2^{g['lg_load']:.2f}, "
      f"forgery Grover (fresh pair, own model) 2^{g['lg_forge']:.2f}, total 2^{g['lg_total']:.2f}")
    # GRV embedded-forgery reading: success needs K candidates, each hitting instance and coverage
    lg_need = H - K_TREES * LG(coverage(r_grv))
    p(f"   embedded-candidate reading: candidates needed for K*2^-45*c^10 = 1: 2^{lg_need:.2f}")
    bq = best_r(K, lambda c: c["lg_q"])
    bt = best_r(K, lambda c: c["lg_total"])
    for name, b in (("min online queries", bq), ("min total Grover work", bt)):
        p(f"free-forgery model, {name}: r={b['r']}, online q=2^{b['lg_q']:.2f}, loading Grover 2^{b['lg_load']:.2f}, "
          f"forgery Grover 2^{b['lg_forge']:.2f}, total 2^{b['lg_total']:.2f}, c={b['c']:.5f}")
    m = costs(512, K)
    p(f"MIS witness r=512: online q=2^{m['lg_q']:.2f}, loading Grover 2^{m['lg_load']:.2f}, "
      f"forgery Grover 2^{m['lg_forge']:.2f}, total 2^{m['lg_total']:.2f}, c={m['c']:.7f}")
    # GRV Grover accounting counts only loading; compare like with like
    p(f"   like-for-like loading-only Grover: GRV 2^{g['lg_load']:.2f} vs best free-forgery 2^{bt['lg_load']:.2f}")

p()
p("Forgery Grover alone at selected r (independent of K):")
for r in (1, 2, 16, 512, 2195, 8192):
    p(f"  r={r}: c={coverage(r):.5f}, p=2^{lg_p_forge(r):.3f}, Grover 2^{lg_grover(lg_p_forge(r)):.3f}")

open("itsr_balance.out", "w").write("\n".join(out) + "\n")
