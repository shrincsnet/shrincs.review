#!/bin/sh
# usage: run_many.sh <opt> <cpu> <n>  -> prints per-seed instruction counts by function
O=$1; CPU=$2; N=$3
for k in $(seq 1 $N); do
  S=$(python3 -c "import random;random.seed($k*7919);b=bytearray(random.getrandbits(8) for _ in range(66));b[0]&=1;print(','.join(hex(x) for x in b))")
  ./build1.sh $O $CPU "$S" r.elf
  qemu-sparc -one-insn-per-tb -d exec,nochain -D r.log ./r.elf; rc=$?
  echo "seed$k rc=$rc $(python3 /home/claude/s2/tools/trace2.py r.elf r.log)"
done
