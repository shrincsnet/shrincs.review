# FORM=<k> STATE=<t> RUNARGS="N SEED" gdb -q -batch -x gdbstate.py ./f.NNNN.run
# Stops at the stub of form k on its execution number t+1 (state t), prints where the bit-test instruction will write, steps it, shows the change.
import gdb, os, re, subprocess
gdb.execute("set pagination off"); gdb.execute("set confirm off"); gdb.execute("set language c")
for s in ("SIGILL", "SIGBUS", "SIGFPE", "SIGSEGV"): gdb.execute(f"handle {s} nostop noprint pass")
prog = gdb.current_progspace().filename
nm = {l.split()[2]: int(l.split()[0], 16) for l in subprocess.run(["nm", prog], capture_output=True, text=True).stdout.splitlines() if len(l.split()) == 3}
k, t = int(os.environ["FORM"]), int(os.environ["STATE"])
gdb.execute(f"break *{nm['s%d' % k]:#x}", to_string=True)
if t: gdb.execute(f"ignore 1 {t}", to_string=True)
gdb.execute("run " + os.environ["RUNARGS"] + " > /dev/null", to_string=True)
ins = gdb.execute("x/i $pc", to_string=True).strip(); print(f"form {k}, state {t}:", ins)
m = re.search(r"(bt[src])\w*\s+%(\w+),(-?0x[0-9a-f]+|-?\d+)?\((?:%(\w+))?(?:,%(\w+),(\d))?\)", ins)
reg = lambda r: int(gdb.parse_and_eval(f"(unsigned long)${r}"))
w = {"r": 64, "e": 32}.get(m.group(2)[0], 16) if not re.fullmatch(r"r\d+", m.group(2)) else 64
if re.fullmatch(r"r\d+d", m.group(2)): w = 32
if re.fullmatch(r"r\d+w", m.group(2)): w = 16
full = re.sub(r"[dw]$", "", m.group(2)) if re.fullmatch(r"r\d+[dw]", m.group(2)) else {"e": "r" + m.group(2)[1:], "r": m.group(2)}.get(m.group(2)[0], "r" + m.group(2))
off = reg(full) & (2**w - 1); off -= 2**w if off >> (w - 1) else 0
ea = (int(m.group(3) or "0", 0) + (reg(m.group(4)) if m.group(4) else 0) + (reg(m.group(5)) * int(m.group(6)) if m.group(5) else 0)) % 2**64
a = (ea + (off >> 3)) % 2**64
print(f"  bit offset in the register: {off}; effective address {ea:#x} = buffer{ea - nm['buf']:+d}; addressed byte {a:#x} = buffer{a - nm['buf']:+d}, bit {off & 7}")
print("  " + gdb.execute(f"info symbol {a:#x}", to_string=True).strip())
try:
    b0 = int(gdb.parse_and_eval(f"*(unsigned char*){a:#x}")); q = a & ~7; q0 = int(gdb.parse_and_eval(f"*(unsigned long*){q:#x}"))
    gdb.execute("stepi", to_string=True)
    b1 = int(gdb.parse_and_eval(f"*(unsigned char*){a:#x}")); q1 = int(gdb.parse_and_eval(f"*(unsigned long*){q:#x}"))
    print(f"  byte before {b0:#04x}, after {b1:#04x}; the 8-byte word at {q:#x}: before {q0:#018x}, after {q1:#018x}; next pc: " + gdb.execute("info symbol $pc", to_string=True).strip())
except gdb.error as e: print("  the address is not mapped:", e)
