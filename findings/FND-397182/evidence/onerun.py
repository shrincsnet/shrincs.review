#!/usr/bin/env python3
"""onerun.py PROGRAM N [SEED]: runs one stub program and reports how many bytes it wrote and how it ended.
Memory-safe: reading stops 1 MiB past the expected amount, and a run with no output for 5 s is stopped."""
import subprocess, sys, select, os
prog, n = sys.argv[1], int(sys.argv[2]); seed = sys.argv[3:4]
nforms = int(os.environ.get("NFORMS", "100")); want = nforms * n * 6720; cap = want + (1 << 20)
p = subprocess.Popen([os.path.abspath(prog), str(n)] + seed, stdout=subprocess.PIPE)
got = 0; how = None; fd = p.stdout.fileno()
while True:
    r, _, _ = select.select([fd], [], [], 5.0)
    if not r: how = "no output for 5 s: stopped by this script (hang)"; break
    b = os.read(fd, 1 << 20)
    if not b: break
    got += len(b)
    if got > cap: how = "more than 1 MiB beyond the expected amount: stopped by this script (runaway output)"; break
if how: p.kill()
rc = p.wait()
if how is None: how = f"ended by itself with status {rc}"
print(f"{prog} N={n} seed={seed[0] if seed else '1 (default)'}: {got} bytes = {got // 6720} records + {got % 6720} bytes; expected {want} = {want // 6720} records; {how}" + ("" if got == want and how.endswith("status 0") else "   <-- NOT AS EXPECTED"))
