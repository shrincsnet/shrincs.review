#!/bin/sh
# Second check on an Apple-silicon Mac: the same two-call test for all three parameter sets at the Makefile's
# optimisation level. constants.h L8-L10 makes L the default set when no -DSHRINCS_... is given.
# Run inside a shrincs-c clone at 345b0a64 that has sf_reuse.c copied into it (mac_check.sh leaves one behind).
#   sh mac_check_sets.sh
OP=$(brew --prefix openssl)
clang --version | head -1
for P in L B B32; do
  clang -O3 -Wall -std=c17 -Wno-deprecated-declarations -Iinclude -I"$OP/include" -DSHRINCS_$P src/*.c sf_reuse.c -o t_$P -L"$OP/lib" -lssl -lcrypto 2>/dev/null
  echo "== $P"; ./t_$P
done
