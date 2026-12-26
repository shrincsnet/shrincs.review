#!/bin/sh
set -u
cd /w
gcc -O2 -std=c99 -Wall -Wextra -o drv_o2 drv.c sha256.c || exit 1
gcc -O0 -g -std=c99 -fsanitize=address,undefined -fno-sanitize-recover=undefined -o drv_san drv.c sha256.c || exit 1
echo "== sweep 0..2200 (O2 and O0+ASan/UBSan) vs python hashlib"
python3 ref.py 2200 > ref.txt
./drv_o2 sweep 2200 | sed 's/^\([0-9]*\) /\1 /' > o2.txt
./drv_san sweep 2200 > san.txt 2>san.err
wc -l ref.txt o2.txt san.txt; wc -c san.err
cmp ref.txt o2.txt && echo "O2 sweep identical"
cmp ref.txt san.txt && echo "O0+ASan+UBSan sweep identical"
echo "== large zero-byte messages vs coreutils sha256sum"
B=536870912   # 2^29
for L in 536870911 536870912 536870913 $((B+55)) $((B+56)) $((B+63)) $((B+64)) $((B+119)) $((B+120)) 1073741824 2147483648 4294967295 4294967296 4294967297 $((4294967296+56)); do
  a=$(./drv_o2 zero $L | cut -d' ' -f1)
  b=$(head -c $L /dev/zero | sha256sum | cut -d' ' -f1)
  if [ "$a" = "$b" ]; then r=MATCH; else r=MISMATCH; fi
  echo "$L bits=$((L*8)) $a $b $r"
done
