"""Final numbers for run s1. "stall" rows count only the second multiplier passes of multiplies whose result is
read by the very next instruction in the mips32r2 ReleaseFast code (model.c, vis_mul / vis_sq).
Final numbers for run s1, using the operand roles read from the listings that match the built
archives (build/asm). Rules: see model.c. Mappings give, per multiply site, which source operand
sits in the register the rule looks at (0 = first operand x of hook.mw, 1 = second operand y).
 mips32r2 ReleaseFast, rule looks at rt:   site1 k (y) | site2 b[j] (y) | site3 ai | site4 ai2 (x) | site5 self limb (x) | site6,7 constant (y)
 sparc64 ultrasparc3 ReleaseFast, rs1:     site1 limb (x) | site2 a[i] (x) | site3 ai | site4 a[j] (y) | site5 other limb (y) | site6,7 h (x)
"""
import numpy as np, json
from s1lib import *
mi={m:i for i,m in enumerate(MODELS)}
MIPS={1:1,2:1,3:0,4:0,5:0,6:1,7:1}
SPARC={1:0,2:0,3:0,4:1,5:1,6:0,7:0}
def tot(R, model, omap):
    """R[...,seg,site,order,model] -> total over segments and sites"""
    t=0
    for s,o in omap.items(): t=t+R[...,:,s,o,mi[model]].sum(axis=-1)
    return t
d=np.load("runs/pop.npz"); R=d['res']; lzx=d['lzx']; lzk=d['lzk']; N=len(lzx)
def fit(t):
    A=np.vstack([lzk,lzx,np.ones(N)]).T
    co,_,_,_=np.linalg.lstsq(A,t,rcond=None)
    r=t-A@co
    return co, r.std(ddof=3)
print(f"population: {N} random keys and digests, full sign call; lz(k) histogram {np.bincount(lzk).tolist()}; lz(x) histogram {np.bincount(lzx).tolist()}")
cnt=tot(R,'cnt',MIPS)
print("multiplies per sign call: min %d max %d"%(cnt.min(),cnt.max()))
rows=[("S1 stall cycles: second passes read at once, sext", tot(R,'m4kv',MIPS)),
      ("S1 stall cycles: second passes read at once, zext", tot(R,'m4kzv',MIPS)),
      ("S1 M4K-class MDU passes, rt sign-extended 16-bit test", tot(R,'cnt',MIPS)+tot(R,'m4k',MIPS)),
      ("S1 variant: rt zero-extended 16-bit test", tot(R,'cnt',MIPS)+tot(R,'m4kz',MIPS)),
      ("S2 UltraSPARC III MULX 16-bit steps on rs1", tot(R,'us3',SPARC)),
      ("UltraSPARC I/II MULX 2-bit steps on rs1", tot(R,'us12',SPARC)),
      ("zero operand in the rule register, mips map", tot(R,'zero',MIPS)),
      ("zero operand in the rule register, sparc map", tot(R,'zero',SPARC))]
for name,t in rows:
    co,sd=fit(t.astype(float))
    print(f"{name:52s} mean {t.mean():13.1f} sd {t.std(ddof=1):8.1f} min {t.min():10d} max {t.max():10d} | per lz(k) bit {co[0]:8.2f} | per lz(x) bit {co[1]:8.2f} | residual sd {sd:7.1f}")
# how well does one call's modelled count give lz(k) when the key is fixed?  (residual sd / slope)
p=np.load("runs/pairs.npz"); info=json.load(open("runs/pairs_info.json"))
def one(label, model, omap, add_cnt):
    r=p[label]; t=tot(r,model,omap)
    if add_cnt: t=t+tot(r,'cnt',omap)
    return int(t)
print("\nfixed inputs (runs/pairs_info.json): key generation, secret keys KA (lz 0), KB (lz 16), KC (lz 32)")
for lab in ['KA','KB','KC']:
    print(f"  {lab}: multiplies {one(lab,'cnt',MIPS,False)}  S1 stall sext {one(lab,'m4kv',MIPS,False)}  S1 stall zext {one(lab,'m4kzv',MIPS,False)}  S1 passes {one(lab,'m4k',MIPS,True)}  S1 zext {one(lab,'m4kz',MIPS,True)}  S2 steps {one(lab,'us3',SPARC,False)}  US-I/II steps {one(lab,'us12',SPARC,False)}")
print("sign, key KA, digest D, aux_rand = 32-byte big-endian counter")
for z in ['0','4','8','12','16']:
    lab=f"B_lz{z}"
    print(f"  aux {info['aux'][z][0]:>7d} nonce lz {z:>2s}: multiplies {one(lab,'cnt',MIPS,False)}  S1 stall sext {one(lab,'m4kv',MIPS,False)}  S1 stall zext {one(lab,'m4kzv',MIPS,False)}  S1 passes {one(lab,'m4k',MIPS,True)}  S1 zext {one(lab,'m4kz',MIPS,True)}  S2 steps {one(lab,'us3',SPARC,False)}  US-I/II steps {one(lab,'us12',SPARC,False)}")
print("sign without aux_rand, keys KA/KB/KC, digest D")
for n in ['KA','KB','KC']:
    lab=f"C_{n}"
    print(f"  {n} (nonce lz {info['nonce_noaux'][n][1]}): multiplies {one(lab,'cnt',MIPS,False)}  S1 stall sext {one(lab,'m4kv',MIPS,False)}  S1 stall zext {one(lab,'m4kzv',MIPS,False)}  S1 passes {one(lab,'m4k',MIPS,True)}  S1 zext {one(lab,'m4kz',MIPS,True)}  S2 steps {one(lab,'us3',SPARC,False)}  US-I/II steps {one(lab,'us12',SPARC,False)}")
