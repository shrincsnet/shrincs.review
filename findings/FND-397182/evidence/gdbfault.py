# gdb -q -batch -x gdbfault.py --args ./f.NNNN.run N SEED
# Lets the runner handle the faults of the tested instructions (pc inside the stubs) and stops at the first fault anywhere else.
import gdb
gdb.execute("set pagination off"); gdb.execute("set confirm off"); gdb.execute("set language c")
for s in ("SIGILL", "SIGBUS", "SIGFPE"): gdb.execute(f"handle {s} nostop noprint pass")
gdb.execute("handle SIGSEGV stop print pass")
lo = int(gdb.parse_and_eval("(unsigned long)&run_stub")); hi = int(gdb.parse_and_eval("(unsigned long)&main_arena")) * 0
syms = gdb.execute("info address post", to_string=True)
import re, subprocess, sys
prog = gdb.current_progspace().filename
nm = {l.split()[2]: int(l.split()[0], 16) for l in subprocess.run(["nm", prog], capture_output=True, text=True).stdout.splitlines() if len(l.split()) == 3}
last = max(v for k, v in nm.items() if re.fullmatch(r"t\d+", k)) + 16
lo = nm["run_stub"]
import os; gdb.execute("run " + os.environ["RUNARGS"] + " > /dev/null")
n = 0
while True:
    try: pc = int(gdb.selected_frame().pc())
    except gdb.error: print("the program ended; faults inside the stubs:", n); break
    if lo <= pc <= last: n += 1; gdb.execute("continue", to_string=True); continue
    print(f"first fault outside the tested stubs, after {n} faults inside them: pc = {pc:#x}")
    gdb.execute("bt 6"); gdb.execute("x/i $pc"); gdb.execute("info registers rdi rsi rdx rcx rax")
    print("stdout FILE object:"); gdb.execute(f"x/28gx {nm['_IO_2_1_stdout_']:#x}")
    break
