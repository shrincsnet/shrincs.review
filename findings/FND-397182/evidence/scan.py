#!/usr/bin/env python3
"""scan.py N FIRST LAST [WORKERS]: runs each of the nine chunk programs (the note's own list, gen.py and run.c, built as test/run.sh does)
with seeds FIRST..LAST and reports every run that does not write exactly 100*N records and end with status 0.
Safe against runaway output: reading stops 1 MiB past the expected amount, and a run with no output for 5 s is stopped."""
import subprocess, sys, select, os, time
from concurrent.futures import ThreadPoolExecutor
n, first, last = int(sys.argv[1]), int(sys.argv[2]), int(sys.argv[3]); workers = int(sys.argv[4]) if len(sys.argv) > 4 else 4
chunks = ["f.0115", "f.0116", "f.0117", "f.0118", "f.0119", "f.0120", "f.0121", "f.0122", "f.0123"]
want = 100 * n * 6720; cap = want + (1 << 20)
def one(job):
    c, s = job
    p = subprocess.Popen([os.path.abspath(c + ".run"), str(n), str(s)], stdout=subprocess.PIPE)
    got = 0; how = None; fd = p.stdout.fileno()
    while True:
        r, _, _ = select.select([fd], [], [], 5.0)
        if not r: how = "no output for 5 s: stopped (hang)"; break
        b = os.read(fd, 1 << 20)
        if not b: break
        got += len(b)
        if got > cap: how = "more than 1 MiB beyond the expected amount: stopped (runaway output)"; break
    if how: p.kill()
    rc = p.wait()
    if how is None: how = f"ended by itself with status {rc}"
    ok = (got == want and how == "ended by itself with status 0")
    return None if ok else f"{c} N={n} seed={s}: {got} bytes ({got // 6720} records + {got % 6720} bytes; expected {want}); {how}"
jobs = [(c, s) for s in range(first, last + 1) for c in chunks]
bad = 0; t0 = time.time()
with ThreadPoolExecutor(workers) as ex:
    for res in ex.map(one, jobs):
        if res: bad += 1; print(res, flush=True)
print(f"scan N={n} seeds {first}..{last}: {len(jobs)} runs ({last - first + 1} seeds x {len(chunks)} chunks), {bad} not as expected, {time.time() - t0:.0f} s", flush=True)
