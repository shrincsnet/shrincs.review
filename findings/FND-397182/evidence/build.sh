#!/bin/bash
# build.sh NOTE       NOTE = the folder notes/000015-processor-model of anthropics/crypto-notes at commit a9d52cd52f439085d5bcb306a8c318cd258878e9
# Writes the list that test/run.sh L11 calls "more", splits it 100 lines a file as run.sh L23 does, and builds, with the command of run.sh L20,
# the nine chunk programs that hold the 36 register-offset bts/btr/btc forms, plus two controls in which only those lines are replaced by nop.
# Nothing of the note is changed.  Run it in an empty folder; the other scripts expect to run in the same folder.
set -e; N=${1:?folder of the note}
{ python3 $N/test/x86/scalar_forms.py; python3 $N/test/x86/vector_forms.py; } > more
wc -l more; sha256sum more        # 43,853 lines, 787e2c16bb481b0147748c705abc80bcddb34d79e6b2722a5be41fc6e6b7aea5 with GNU as 2.42
split -l 100 -a 4 -d more f.
grep -nE '^bt[src][lqw]? +%[a-z0-9]+, *[^%]*\(' more | awk -F: '{printf "line %d (chunk f.%04d, form %d): %s\n", $1, ($1-1)/100, ($1-1)%100, $2}' > bt_forms.txt
for c in f.0116 f.0121; do sed -E 's/^bt[src][lqw]? +%[a-z0-9]+, *[^%]*\(.*$/nop/' $c > ctl.$c; done
for c in f.0115 f.0116 f.0117 f.0118 f.0119 f.0120 f.0121 f.0122 f.0123 ctl.f.0116 ctl.f.0121; do
  python3 $N/test/x86/gen.py $c $c.s && cc -no-pie -O1 -static -fno-builtin -o $c.run $N/test/x86/run.c $c.s && rm -f $c.s
done
ls -la f.0116.run f.0118.run f.0121.run ctl.f.0116.run ctl.f.0121.run   # the programs are not byte-identical between build folders; the failures are
