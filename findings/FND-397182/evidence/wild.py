#!/usr/bin/env python3
"""wild.py CHUNK N [SEED]: builds the stub program for one 100-line chunk of the note's own form list exactly as test/run.sh does
(gen.py, then cc -no-pie -O1 -static -fno-builtin with run.c), runs it, and for every bts/btr/btc form with a register bit offset and a
memory operand reports where the addressed bit lies for each state that ended without a fault.  The pre-state is the one in the record.
N15 names the note's folder; WILD_ALL=1 lists every state outside the buffer (default: the first two for each object)."""
import re, struct, subprocess, sys, os
N15 = os.environ.get("N15", "/home/claude/m4/work/n15/repo/notes/000015-processor-model")   # the note's folder at the pinned commit
chunk, n = sys.argv[1], int(sys.argv[2]); seed = sys.argv[3:4]
R = "rax rcx rdx rbx rsp rbp rsi rdi r8 r9 r10 r11 r12 r13 r14 r15".split()
def regnum(name):
    name = name.lstrip("%")
    m = re.fullmatch(r"r(\d+)[dwb]?", name)
    if m: return int(m.group(1)), (64 if name[-1].isdigit() else {"d": 32, "w": 16, "b": 8}[name[-1]])
    t = {"ax": 0, "cx": 1, "dx": 2, "bx": 3, "sp": 4, "bp": 5, "si": 6, "di": 7}
    if name[0] == "r": return t[name[1:]], 64
    if name[0] == "e": return t[name[1:]], 32
    return t[name], 16
forms = [l.strip() for l in open(chunk) if l.strip()]
subprocess.run(["python3", f"{N15}/test/x86/gen.py", chunk, chunk + ".s"], check=True)
subprocess.run(["cc", "-no-pie", "-O1", "-static", "-fno-builtin", "-o", chunk + ".run", f"{N15}/test/x86/run.c", chunk + ".s"], check=True)
sym = {}
for l in subprocess.run(["nm", "-n", chunk + ".run"], capture_output=True, text=True).stdout.split("\n"):
    p = l.split()
    if len(p) == 3: sym.setdefault(int(p[0], 16), p[2])
addrs = sorted(sym)
sect = []
for l in subprocess.run(["readelf", "-S", "-W", chunk + ".run"], capture_output=True, text=True).stdout.split("\n"):
    m = re.match(r"\s*\[\s*\d+\]\s+(\S+)\s+\S+\s+([0-9a-f]+)\s+[0-9a-f]+\s+([0-9a-f]+)\s+\S+\s+(\S*)", l)
    if m and int(m.group(2), 16): sect.append((int(m.group(2), 16), int(m.group(3), 16), m.group(1), m.group(4)))
def where(a):
    s = next((f"{nm}[{fl}]" for lo, sz, nm, fl in sect if lo <= a < lo + sz), "unmapped or heap/stack")
    import bisect
    i = bisect.bisect_right(addrs, a) - 1
    near = f"{sym[addrs[i]]}+{a - addrs[i]}" if i >= 0 and a - addrs[i] < (1 << 20) else "-"
    if i >= 0 and sym[addrs[i]] == "safter" and a - addrs[i] >= 2304: near = "padding between safter and buf+0"   # gen.py L44: .p2align 12, .skip 3072
    return s, near
import select
want = len(forms) * n * 6720
p = subprocess.Popen([os.path.abspath(chunk + ".run"), str(n)] + seed, stdout=subprocess.PIPE)
parts = []; got = 0; timed_out = False; fd = p.stdout.fileno()
while True:                                   # memory-safe: stop 1 MiB past the expected amount, or after 5 s without output
    r, _, _ = select.select([fd], [], [], 5.0)
    if not r: timed_out = True; break
    b = os.read(fd, 1 << 20)
    if not b: break
    parts.append(b); got += len(b)
    if got > want + (1 << 20): timed_out = True; break
if timed_out: p.kill()
p.wait(); rec = b"".join(parts)
want = len(forms) * n * 6720
print(f"{chunk}: {len(forms)} forms, N={n}, seed={seed[0] if seed else 1}: {len(rec)} bytes of records, expected {want}" + (" (the runner did not end by itself: stopped by this script)" if timed_out else "") + ("" if len(rec) == want else "  <-- NOT the expected amount"))
tot = outside = 0; hits = {}; trail = []
for k in range(min(len(rec), want) // 6720):
    r = rec[k * 6720:(k + 1) * 6720]; h = struct.unpack_from("<8Q", r, 0); f = h[0]
    if f >= len(forms): print("  record with form number", f, "(no such form)"); break
    m = re.match(r"(bt[src])[lqw]? %(\w+), (?:(D)([+-]\d+)?|(-?\d+)?)\((%\w+)?(?:,(%\w+)(?:,(\d))?)?\)", forms[f])
    if not m or h[1] != 0: continue
    reg = struct.unpack_from("<288Q", r, 64); buf = h[5]
    bn, w = regnum(m.group(2)); off = reg[bn] & ((1 << w) - 1)
    if off >> (w - 1): off -= 1 << w
    if m.group(3): ea = buf + 512 + int(m.group(4) or 0)          # D is 512 bytes into the buffer
    else:
        ea = int(m.group(5) or 0)
        if m.group(6) and m.group(6) != "%rip": ea += reg[regnum(m.group(6))[0]]
        if m.group(7): ea += reg[regnum(m.group(7))[0]] * int(m.group(8) or 1)
    a = (ea + (off >> 3)) & (2**64 - 1); tot += 1
    if not (buf <= a < buf + 1024):
        outside += 1; s, near = where(a); key = (s, near.split("+")[0])
        hits[key] = hits.get(key, 0) + 1
        trail.append(f"  form {f} `{forms[f]}` state {k % n}: bit offset {off}, addressed byte at {a:#x} = buffer{a - buf:+d} -> {s}, {near}")
        if hits[key] <= 2 or os.environ.get("WILD_ALL"): print(f"  form {f} `{forms[f]}` state {k % n}: bit offset {off}, addressed byte at {a:#x} = buffer{a - buf:+d} -> {s}, {near}")
print(f"  register-offset bts/btr/btc states without a fault: {tot}; addressed bit outside the 1,024-byte buffer: {outside}")
if len(rec) != want and trail:
    print('  last addressed bytes outside the buffer before the records stop:'); print('\n'.join(trail[-3:]))
for (s, nm), c in sorted(hits.items(), key=lambda x: -x[1]): print(f"    {c:5d}  {s}  near {nm}")
os.remove(chunk + ".s")
