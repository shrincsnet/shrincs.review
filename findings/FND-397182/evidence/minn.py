#!/usr/bin/env python3
"""minn.py [SEED] [NMAX]: for each of the nine chunk programs, the smallest N (states for each form) at which the run with this seed
(default 1, the seed test/run.sh uses) is not as expected, found by bisection up to NMAX (default 3000).  Memory-safe like scan.py."""
import subprocess, sys, select, os
seed = sys.argv[1] if len(sys.argv) > 1 else "1"; nmax = int(sys.argv[2]) if len(sys.argv) > 2 else 3000
chunks = ["f.0115", "f.0116", "f.0117", "f.0118", "f.0119", "f.0120", "f.0121", "f.0122", "f.0123"]
def run(c, n):
    want = 100 * n * 6720; cap = want + (1 << 20)
    p = subprocess.Popen([os.path.abspath(c + ".run"), str(n), seed], stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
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
    if how is None: how = f"ended with status {rc}"
    return (got == want and how == "ended with status 0"), f"{got} bytes of {want}, {got // 6720} whole records (form {got // 6720 // n}, state {got // 6720 % n}), {how}"
for c in chunks:
    ok, what = run(c, nmax)
    if ok: print(f"{c} seed {seed}: as expected up to N={nmax}", flush=True); continue
    lo, hi, last = 1, nmax, what        # invariant: hi fails
    while lo < hi:
        mid = (lo + hi) // 2; ok, what = run(c, mid)
        if ok: lo = mid + 1
        else: hi = mid; last = what
    ok2, what2 = run(c, hi - 1) if hi > 1 else (True, "")
    print(f"{c} seed {seed}: smallest N not as expected = {hi}: {last}; N={hi - 1}: {'as expected' if ok2 else what2}", flush=True)
