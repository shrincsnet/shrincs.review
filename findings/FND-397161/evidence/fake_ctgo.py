#!/usr/bin/env python3
# Stand-in for bench/ct/build/N/ctgo (no Go, C or assembly is built): lists one call, or writes a raw file of simulated times in the sampler's format.
# FAKE_FINER: full (enough calls), differ (enough calls, inputs differ), few (too few calls per input), crash (exit 1) - for the finer test's table of 256 records only.
import json, os, sys, struct
import numpy as np
a = sys.argv[1:]
if len(a) == 1:
    print("go-ifma P-384 sign N"); sys.exit()
opt, pos, i = {}, [], 0
while i < len(a):
    if a[i] in ("-s", "-n", "-r", "-c", "-m", "-w"): opt[a[i]] = a[i + 1]; i += 2
    elif a[i][0] == "-": i += 1
    else: pos.append(a[i]); i += 1
adapter, curve, op, table, raw = pos
data = open(table, "rb").read(); n, size = struct.unpack("<II", data[:8])
delay = np.frombuffer(data[8:], np.uint8).reshape(n, -1)[:, 0]
mode = os.environ.get("FAKE_FINER", "full") if n == 256 else "full"
if mode == "crash": sys.exit(1)
seed = int(opt["-r"]); r = np.random.default_rng(seed)
deals = 15 if mode == "few" else 150
record = np.repeat(np.concatenate([r.permutation(n) for _ in range(deals)]), 2); calls = len(record)
cycles = 6000 + 4 * r.standard_t(4, calls) + 5000 * r.exponential(1, calls) * (r.random(calls) < 0.002)
for byte, steps, share in ((1, 1, 1), (2, 4, 1), (4, -16, 1), (16, 64, 1), (8, 64, 1 / 16)):
    cycles += steps * (delay[record] == byte) * (r.random(calls) < share)
if mode == "differ": cycles += 3 * np.random.default_rng(7).normal(size=n)[record]
clock = 1.3
head = dict(lib="go-ifma", set=curve, op=op, out=8, varies=0, distinct=128, records=n, calls=calls, seed=seed, ssbd=0, dit=0, nops=400, stamp=36,
            cycles_per_tick=1.3, step=1.0, unit=1, extra=0, grain=2, counter="sim", call=6000)
with open(raw, "wb") as f:
    f.write(json.dumps(head).encode() + b"\n")
    for x in (np.zeros(n, "i4"), np.arange(n, dtype="u8"), (2 * np.floor(cycles / clock / 2 + 0.5) + 36).astype("u4"),
              ((440 + r.exponential(10, calls)) / 1.3 + 36).astype("u2"), record.astype("u2")): x.tofile(f)
