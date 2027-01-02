# m4-1 evidence

Everything here was made in a cloud Linux shell (Ubuntu 24.04.5, gcc 13.3.0, glibc 2.39, GNU as and ld 2.42, Intel Xeon with AVX-512; see `toolchain.txt`) from `anthropics/crypto-notes` at commit `a9d52cd52f439085d5bcb306a8c318cd258878e9`, folder `notes/000015-processor-model`. No file of the note was changed: `test/x86/gen.py`, `test/x86/run.c`, `test/x86/scalar_forms.py`, `test/x86/vector_forms.py` and `test/run.sh` were compared byte for byte with the pinned checkout before the runs.

## How to repeat (about 10 minutes, 2 cores)

    mkdir work && cd work && cp ../m4-1-evidence/*.py ../m4-1-evidence/build.sh .
    export N15=<checkout>/notes/000015-processor-model
    bash build.sh $N15                     # the list, its 100-line chunks, nine chunk programs, two controls
    python3 onerun.py f.0116.run 24 58     # hangs after 307,200 bytes
    python3 onerun.py f.0118.run 24 230    # ends with status 0 after 1,927 of 2,400 records
    python3 onerun.py f.0121.run 848       # default seed: hangs (N=847 is complete)
    python3 onerun.py ctl.f.0116.run 24 58 # control: complete
    WILD_ALL=1 python3 wild.py f.0116 24   # the default run: where each register-offset bit test writes
    python3 scan.py 24 1 1000 2            # seeds 1..1000, about 2 minutes
    python3 minn.py 1 3000                 # default seed: smallest N that breaks each chunk
    python3 shift.py more 1 99             # default seed and N, k lines added before the forms
    FORM=1 STATE=22 RUNARGS="24 58" gdb -q -batch -x gdbstate.py ./f.0116.run
    RUNARGS="24 58" gdb -q -batch -x gdbfault.py ./f.0116.run

Warning: some broken runs write without end (gigabytes a second). Never send a runner's output to a file or to a memory-backed folder without a cap. The scripts here read through a pipe, stop 1 MiB past the expected amount and stop a run that is silent for 5 s.

The chunk programs are not byte-identical between two build folders (their hashes differ), but the failures are the same: a second build in another folder from the pinned checkout gave the same byte counts for seed 58 and seed 230.

## Files

| File | What it is |
|---|---|
| `RESULTS.txt` | every command's output, sections 1 to 15 |
| `default_run_N24_seed1.txt` | the note's default run of the nine chunks: each state of a register-offset bit test that ended without a fault and addressed a bit outside the buffer, with the object it lies in |
| `scan_N24_seeds_1_1000.txt` | seeds 1 to 1000 at N=24: the 23 runs that were not as expected |
| `minn_seed1.txt` | default seed: smallest N at which each chunk breaks (up to 3000) |
| `shift_k1_99.txt` | default seed and N=24 after k = 1..99 lines are added before the forms |
| `bt_forms.txt` | the 36 forms with their line in the list, chunk and number in the chunk |
| `f.0116`, `f.0118`, `f.0121` | three of the 100-line chunks, exactly as `split -l 100 -a 4 -d` of `test/run.sh` L23 makes them |
| `ctl.f.0116`, `ctl.f.0121` | controls: the same chunks with only the register-offset bts/btr/btc lines replaced by `nop` |
| `k52_chunk.txt` | lines 11,549 to 11,648 of the list (the chunk after 52 lines are added earlier) |
| `toolchain.txt` | versions |
| `build.sh` | builds everything from the pinned checkout with the commands of `test/run.sh` L11, L20 and L23 |
| `onerun.py` | one run of one chunk program, memory-safe; reports bytes and how it ended |
| `wild.py` | builds and runs one chunk; for each register-offset bit test that ended without a fault, computes the addressed byte from the recorded pre-state and names the object |
| `wildrec.py` | the same for a record file made by `test/run.sh x86 record` |
| `scan.py`, `minn.py`, `shift.py` | the three sweeps |
| `gdbstate.py` | debugger: stops at one state of one form, shows the address the bit test will write to, steps it, shows the changed word |
| `gdbfault.py` | debugger: stops at the first fault that is not inside a tested instruction and prints the stdout stream object |
| `mode_test.c` | shows that glibc's `fwrite` writes nothing and returns 0 once the stream's orientation field is not exactly -1 |

## What the address computation assumes

For `bts/btr/btc %reg, mem` the processor takes the register as a signed bit offset of the operand size, relative to the first bit of the memory operand. The byte that holds the addressed bit is `EA + (offset >> 3)` with an arithmetic shift. `wild.py` computes EA from the registers in the record's pre-state (`D` is `buf + 512`). The debugger runs (`RESULTS.txt` sections 6 and 14) confirm four of these addresses by stepping the instruction and reading the byte before and after.
