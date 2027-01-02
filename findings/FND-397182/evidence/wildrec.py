#!/usr/bin/env python3
"""wildrec.py FORMS RECORDS.zst N: for a record file made by `test/run.sh x86 record` (one program for the whole list), rebuilds the same
program to get its symbol addresses, counts the records, and for every bts/btr/btc form with a register bit offset and a memory operand
reports where the addressed bit lies for each state that ended without a fault."""
import re, struct, subprocess, sys, os, bisect
N15 = os.environ.get("N15", "/home/claude/m4/work/n15/repo/notes/000015-processor-model")   # the note's folder at the pinned commit
fl, zst, n = sys.argv[1], sys.argv[2], int(sys.argv[3])
R = "rax rcx rdx rbx rsp rbp rsi rdi r8 r9 r10 r11 r12 r13 r14 r15".split()
def regnum(name):
    name = name.lstrip("%")
    m = re.fullmatch(r"r(\d+)[dwb]?", name)
    if m: return int(m.group(1)), (64 if name[-1].isdigit() else {"d": 32, "w": 16, "b": 8}[name[-1]])
    t = {"ax": 0, "cx": 1, "dx": 2, "bx": 3, "sp": 4, "bp": 5, "si": 6, "di": 7}
    if name[0] == "r": return t[name[1:]], 64
    if name[0] == "e": return t[name[1:]], 32
    return t[name], 16
forms = [l.strip() for l in open(fl) if l.strip() and not l.startswith("#")]
exe = os.path.abspath("rec.run")
subprocess.run(["python3", f"{N15}/test/x86/gen.py", fl, "rec.s"], check=True)
subprocess.run(["cc", "-no-pie", "-O1", "-static", "-fno-builtin", "-o", exe, f"{N15}/test/x86/run.c", "rec.s"], check=True)
sym = {}
for l in subprocess.run(["nm", "-n", exe], capture_output=True, text=True).stdout.split("\n"):
    p = l.split()
    if len(p) == 3: sym.setdefault(int(p[0], 16), p[2])
addrs = sorted(sym); sect = []
for l in subprocess.run(["readelf", "-S", "-W", exe], capture_output=True, text=True).stdout.split("\n"):
    m = re.match(r"\s*\[\s*\d+\]\s+(\S+)\s+\S+\s+([0-9a-f]+)\s+[0-9a-f]+\s+([0-9a-f]+)\s+\S+\s+(\S*)", l)
    if m and int(m.group(2), 16): sect.append((int(m.group(2), 16), int(m.group(3), 16), m.group(1), m.group(4)))
def where(a):
    s = next((f"{nm}[{f_}]" for lo, sz, nm, f_ in sect if lo <= a < lo + sz), "unmapped or heap/stack")
    i = bisect.bisect_right(addrs, a) - 1
    if i >= 0 and sym[addrs[i]] == "safter" and a - addrs[i] >= 2304: return s, "padding between safter and buf+0"   # gen.py L44: .p2align 12, .skip 3072
    return s, (f"{sym[addrs[i]]}+{a - addrs[i]}" if i >= 0 and a - addrs[i] < (1 << 20) else "-")
pat = re.compile(r"(bt[src])[lqw]? %(\w+), (?:(D)([+-]\d+)?|(-?\d+)?)\((%\w+)?(?:,(%\w+)(?:,(\d))?)?\)")
isbt = [pat.match(f) for f in forms]
print(f"{fl}: {len(forms)} forms, of which {sum(1 for m in isbt if m)} are bts/btr/btc with a register bit offset and a memory operand; buf at {[a for a in addrs if sym[a] == 'buf'][0]:#x}, stdout FILE at {[a for a in addrs if sym[a] == '_IO_2_1_stdout_'][0]:#x}")
p = subprocess.Popen(["zstd", "-dc", zst], stdout=subprocess.PIPE)
k = tot = outside = 0; hits = {}; per = {}; lastf = -1; order_ok = True
while True:
    r = p.stdout.read(6720)
    if len(r) < 6720: tail = len(r); break
    h = struct.unpack_from("<8Q", r, 0); f = h[0]; k += 1
    if f < lastf or f >= len(forms): order_ok = False
    lastf = f; per[f] = per.get(f, 0) + 1
    m = isbt[f] if f < len(forms) else None
    if not m or h[1] != 0: continue
    reg = struct.unpack_from("<288Q", r, 64); buf = h[5]
    bn, w = regnum(m.group(2)); off = reg[bn] & ((1 << w) - 1)
    if off >> (w - 1): off -= 1 << w
    if m.group(3): ea = buf + 512 + int(m.group(4) or 0)
    else:
        ea = int(m.group(5) or 0)
        if m.group(6) and m.group(6) != "%rip": ea += reg[regnum(m.group(6))[0]]
        if m.group(7): ea += reg[regnum(m.group(7))[0]] * int(m.group(8) or 1)
    a = (ea + (off >> 3)) & (2**64 - 1); tot += 1
    if not (buf <= a < buf + 1024):
        outside += 1; s, near = where(a); key = (s, near.split("+")[0]); hits[key] = hits.get(key, 0) + 1
        if hits[key] <= 3: print(f"  form {f} `{forms[f]}` state {per[f] - 1}: bit offset {off}, addressed byte at {a:#x} = buffer{a - buf:+d} -> {s}, {near}")
want = len(forms) * n
print(f"  whole records: {k} (expected {want} = {len(forms)} x {n}), bytes left over: {tail}; form numbers in order: {order_ok}; forms with a record count other than {n}: {sum(1 for f in range(len(forms)) if per.get(f, 0) != n)}")
print(f"  register-offset bts/btr/btc states without a fault: {tot}; addressed bit outside the 1,024-byte buffer: {outside}")
for (s, nm), c in sorted(hits.items(), key=lambda x: -x[1]): print(f"    {c:5d}  {s}  near {nm}")
os.remove("rec.s")
