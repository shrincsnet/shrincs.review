#!/usr/bin/env python3
"""shift.py MORE K1 K2: default seed, default N=24.  For k = K1..K2, puts k `nop` lines in front of lines 11,501..12,400 of the note's list
(the nine 100-line chunks that hold the 36 register-offset bts/btr/btc forms), splits again 100 lines a file, builds every chunk that holds
such a form with the note's unmodified gen.py and run.c (command of test/run.sh L20) and runs it as run.sh does (N=24, no seed argument).
This is what happens to those chunks when k forms are added to the list anywhere before them: the chunk-local form numbers move by k,
and run.c L54 draws the states of a form from the seed and that number.  Memory-safe like scan.py."""
import subprocess, sys, select, os, re
N15 = os.environ.get("N15", "/home/claude/m4/work/n15/repo/notes/000015-processor-model")
more = [l.rstrip("\n") for l in open(sys.argv[1])]; k1, k2 = int(sys.argv[2]), int(sys.argv[3]); n = 24
pat = re.compile(r"^bt[src][lqw]? +%[a-z0-9]+, *[^%]*\(")
def run(prog, nforms):
    want = nforms * n * 6720; cap = want + (1 << 20)
    p = subprocess.Popen([os.path.abspath(prog), str(n)], stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
    got = 0; how = None; fd = p.stdout.fileno()
    while True:
        r, _, _ = select.select([fd], [], [], 5.0)
        if not r: how = "hang (no output for 5 s)"; break
        b = os.read(fd, 1 << 20)
        if not b: break
        got += len(b)
        if got > cap: how = "runaway output"; break
    if how: p.kill()
    rc = p.wait()
    if how is None: how = f"ended by itself with status {rc}"
    return got == want and how.endswith("status 0"), f"{got} bytes = {got // 6720} records + {got % 6720} bytes (expected {want}); {how}"
bad = runs = 0
for k in range(k1, k2 + 1):
    lines = ["nop"] * k + more[11500:12400]
    for c in range(0, len(lines), 100):
        chunk = lines[c:c + 100]
        if not any(pat.match(l) for l in chunk): continue
        open("c.txt", "w").write("\n".join(chunk) + "\n")
        subprocess.run(["python3", f"{N15}/test/x86/gen.py", "c.txt", "c.s"], check=True)
        subprocess.run(["cc", "-no-pie", "-O1", "-static", "-fno-builtin", "-o", "c.run", f"{N15}/test/x86/run.c", "c.s"], check=True)
        ok, what = run("c.run", len(chunk)); runs += 1
        if not ok:
            bad += 1; firstbt = next(i for i, l in enumerate(chunk) if pat.match(l))
            print(f"k={k}: chunk starting at line {11501 - k + c} of the list (first register-offset form: `{chunk[firstbt]}` as form {firstbt}): {what}", flush=True)
            os.replace("c.txt", f"broken_k{k}_chunk{c // 100}.txt")
print(f"shift k={k1}..{k2}: {runs} chunk runs at the default seed and N=24, {bad} not as expected", flush=True)
