"""Runs only the fault-drawing part of the pinned plant.py (L8-58, no build) for each architecture and compares names with the stored lists."""
import sys,re,os,platform
N=sys.argv[1]; D=N+"/bench/differential"; sys.dont_write_bytecode=True; sys.path.insert(0,D)
src=open(D+"/plant.py").read(); part=src[:src.index("def tree(n):")]
for arch in ("x86_64","aarch64"):
    asm=f"{N}/code/small/asm/machine_{arch}.S"
    if not os.path.exists(asm): print(arch,"asm text not in tree"); continue
    platform.machine=lambda a=arch:a; sys.argv=["plant.py",N+"/code/small","1"]; g={}
    exec(compile(part,"plant.py","exec"),g)
    want=g["faults"]; L=[l.rstrip("\n").split(" | ") for l in open(f"{D}/results/planted-{arch}.txt")]; got={l[0]:l for l in L if len(l)>2}
    miss=[n for n in want if n not in got]; extra=[n for n in got if n not in want]
    print(arch,"drawn",len(want),"stored",len(got),"drawn but not in the stored list",len(miss),"stored but not drawn",len(extra))
    for n in miss[:12]: print("   missing",n,want[n][2][:150])
    for n in extra[:5]: print("   extra",got[n])
    print("   same description:",sum(got[n][2]==want[n][2] for n in want if n in got))
