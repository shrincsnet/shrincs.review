#!/bin/sh
cd /w
export ASAN_OPTIONS=detect_leaks=0
./drv_san sweep 2200 > san.txt 2>san.err; echo "san exit $?"; wc -l san.txt; wc -c san.err
cmp ref.txt san.txt && echo "O0+ASan+UBSan sweep identical (2201 lengths 0..2200)"
# mutation controls: each must be DETECTED (mismatch) by the zero-buffer length test at 2^29 and the sweep
for m in 's/(uint32_t)(inlen >> 29)/(uint32_t)0/' 's/(uint32_t)(inlen >> 29)/(uint32_t)(inlen >> 28)/' 's/(uint32_t)inlen << 3/(uint32_t)(inlen << 3)/' 's/rem < 56/rem < 55/' 's/rem < 56/rem < 57/'; do
  sed "$m" sha256.c > mut.c
  gcc -O2 -std=c99 -o mut drv.c mut.c -I. 2>/dev/null || { echo "build fail $m"; continue; }
  ./mut sweep 2200 > mut_sweep.txt; s=$(cmp -s ref.txt mut_sweep.txt && echo SWEEP-SAME || echo SWEEP-DIFF)
  a=$(./mut zero 536870912 | cut -d' ' -f1); b=9acca8e8c22201155389f65abbf6bc9723edc7384ead80503839f49dcc56d767
  z=$([ "$a" = "$b" ] && echo ZERO2^29-SAME || echo ZERO2^29-DIFF)
  echo "mutant [$m]: $s $z"
done
