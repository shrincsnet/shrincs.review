#!/bin/sh
# Rebuild and re-run the s1 host model (run from this folder).
# Needs: python3 with the ziglang 0.17.1 wheel and numpy, gcc, and a checkout of
#   BP-WG/schnorr448 at 96710ea251eceb396934b4457f611421f7b0b9f8 with its submodule
#   deps/decaf448.zig at af7a0c50c7006fb14a4b2c826fffaf4b6a1127c7
# SRC = path of that checkout (default /work/w/s448).
set -e
SRC=${SRC:-/work/w/s448}
ZIG="python3 -m ziglang"
mkdir -p runs
# 1. instrumented copy of the tree (seven product expressions routed through hook.mw)
sed -e "s#^SRC=.*#SRC='$SRC'; DST='$(pwd)/tree'#" instrument.py > instrument_local.py
python3 instrument_local.py
# 2. Zig shim as an object: once on the instrumented tree, once on the pristine tree
$ZIG build-obj -OReleaseFast -fcompiler-rt --dep schnorr448 -Mroot=shim.zig --dep decaf448 \
     -Mschnorr448=tree/src/root.zig -Mdecaf448=tree/deps/decaf448.zig/src/root.zig -femit-bin=shim.o
$ZIG build-obj -OReleaseFast -fcompiler-rt --dep schnorr448 -Mroot=shim.zig --dep decaf448 \
     -Mschnorr448=$SRC/src/root.zig -Mdecaf448=$SRC/deps/decaf448.zig/src/root.zig -femit-bin=shim_pristine.o
# 3. link with the C driver and the model (or the no-op model)
gcc -O2 -no-pie -o harness main.c model.c shim.o
gcc -O2 -no-pie -o harness_pristine main.c model_stub.c shim_pristine.o
# 4. same results from both builds (12 sign + 12 key-generation lines)
python3 - <<'PY'
import subprocess, random
random.seed(1)
L = 2**446 - 0x8335DC163BB124B65129C96FDE933D8D723A70AADC873D6D54A7BB0D
cmds = []
for i in range(12):
    k = random.randrange(1, L); d = random.getrandbits(256).to_bytes(32, 'big').hex()
    cmds += [f"sign {k.to_bytes(56,'little').hex()} {d} - s{i}", f"pub {k.to_bytes(56,'little').hex()} p{i}"]
inp = "\n".join(cmds) + "\n"
a = subprocess.run(["./harness", "runs/eq_inst.txt"], input=inp, capture_output=True, text=True).stdout
b = subprocess.run(["./harness_pristine", "runs/eq_prist.txt"], input=inp, capture_output=True, text=True).stdout
assert a == b and a.count("verify=0") == 12, "instrumented and pristine builds disagree"
print("instrumented and pristine builds print the same", len(a.splitlines()), "result lines; all 12 signatures verify")
PY
# 5. the runs behind the numbers
python3 exp_pop.py 400
python3 exp_pairs.py
python3 ana_final.py | tee runs/final.txt
