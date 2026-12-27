FND-283261 evidence — msp430-elf-gcc 9.3.1 lowers the 9x58 p521_fe_impl_cmov volatile flag mask to 11 branches

Source: rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1
commit 5576d1da62415864b2046e0e208ad63f89d95258
Pinned blob matches (git hash-object):
  p521/src/field_9x58_impl.h   9add48b40288726187fb58d64249f0a3587b246b
  p521/src/field_21x25_impl.h  0ba766e7357c1d18aebd5e841677ca7de5f9924e
  p521/src/field_impl.h        9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46
  p521/src/field.h             efe0d041af7df28dacd3845e060377612aa9033d
  p521/src/ecmult_gen_impl.h   4aff7f1cfacda0895129a00726ce293943824a68
  p521/src/ecmult_const_impl.h <see finding.md evidence>
  src/util.h                   3a8797debe09271ebc3a9519e16d6a8fba2d48c3
  src/assumptions.h            c87c74c9cf29e0708b29fd649cf1f818e436b625
  p521/README.md               7a31248104e815790ffd60f8a6753c8530e94a42

Toolchains:
  msp430-elf-gcc (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1
  avr-gcc (GCC) 7.3.0
  sh-elf-gcc (GCC) 13.2.0
  gcc-13 (Ubuntu 13.3.0-6ubuntu2~24.04.2) 13.3.0
  Ubuntu clang version 18.1.3

Probe: fcmov.c includes unmodified util.h and field_impl.h and calls the static
inline helper through one wrapper:
  int w(p521_fe *r, const p521_fe *a, int f) { p521_fe_cmov(r, a, f); return 0; }
VERIFY is not defined. Compile-only (-S); nothing was linked or run.
-DUSE_FORCE_WIDEMUL_INT128_STRUCT selects the 9x58 backend; the 21x25 files
omit it and select the default backend (SECP256K1_WIDEMUL_INT64).

Command pattern (one variant per evidence .s):
  msp430-elf-gcc -mmcu=msp430g2553 -DUSE_FORCE_WIDEMUL_INT128_STRUCT -O2 -S \
      -o fc_g2553_9x58_O2.s fcmov.c -I p521/src -I src -I p521/src/curves
  msp430-elf-gcc -mmcu=msp430f5529 -mlarge -DUSE_FORCE_WIDEMUL_INT128_STRUCT ...
  avr-gcc -mmcu=atmega328p -DUSE_FORCE_WIDEMUL_INT128_STRUCT -O2 ...
  sh-elf-gcc -m2a / -m4 ..., gcc-13 -fno-asynchronous-unwind-tables ...,
  clang-18 ...

Conditional-branch counts in the wrapper body (msp430 omits the loop latch
term only where noted; "{ JNE/JLO ..." is msp430 conditional-jump syntax):

toolchain / target              variant  level  p521_fe_impl_cmov
msp430-elf-gcc 9.3.1.11 g2553   9x58     -O1    11 (7 JLO + 4 JNE)
msp430-elf-gcc 9.3.1.11 g2553   9x58     -O2    11 (5 JLO + 6 JNE)
msp430-elf-gcc 9.3.1.11 g2553   9x58     -O3    10 (5 JLO + 5 JNE)
msp430-elf-gcc 9.3.1.11 g2553   9x58     -Os    11 (5 JLO + 6 JNE)
msp430-elf-gcc 9.3.1.11 f5529 -mlarge 9x58 -O1..-Os  same counts as g2553
msp430-elf-gcc 9.3.1.11 g2553   21x25    -O1..-Os 1 (loop latch only; same at -O3/-Os)
avr-gcc 7.3.0 atmega328p        9x58     -O2    1 (breq loop latch)
sh-elf-gcc 13.2.0 -m2a          9x58     -O2    1 (bf.s loop latch)
sh-elf-gcc 13.2.0 -m4           9x58     -O2    1 (bf/s loop latch)
gcc 13.3.0 x86-64               9x58     -O2    1 (jne loop latch)
clang 18.1.3 x86-64             9x58     -O2    0 (unrolled)

Relocation check on the msp430g2553 -O2 9x58 object:
  msp430-elf-objdump -r shows 11 R_MSP430_10_PCREL relocations in w.

At -O2 the first mask branch is:
  MOV.W R14, 16(R1)      ; volatile store of flag
  MOV.W 16(R1), R14      ; volatile reload
  ...
  CMP.W #0, R14 { JNE .L2   ; taken exactly when vflag != 0
  the remaining sites are further JNE on derived flag words and JLO on
  carries of the 64-bit mask add.

Files:
  fcmov.c
  fc_g2553_9x58_O1.s / _O2.s / _O3.s / _Os.s
  fc_f5529_mlarge_9x58_O1.s / _O2.s / _O3.s / _Os.s
  fc_g2553_21x25_O1.s / _O2.s / _O3.s / _Os.s
  fc_avr_9x58_O2.s, fc_sh2a_9x58_O2.s, fc_sh4_9x58_O2.s,
  fc_gcc13_9x58_O2.s, fc_clang18_9x58_O2.s
