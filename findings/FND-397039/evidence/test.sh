#!/bin/bash
# test.sh NOTE: NOTE = notes/000002-fast-p521-p384 at crypto-notes a9d52cd5. Nothing of the library is built:
# the program build/routine_mutants is a stand-in; the Makefile, run.sh and count.py are the pinned files, unchanged.
here=$(cd "$(dirname "$0")" && pwd); cd "$1" || exit 1; mkdir -p $here/bin; cp $here/fakemake.sh $here/bin/make; chmod +x $here/bin/make $here/stub; export PATH=$here/bin:$PATH   # fakemake.sh is the stand-in wrapper for make
for F in none 384:fails 521:fails 384:crash; do
  echo "=== stand-in fails for: $F"; export FAIL=$F
  make -s -C code/small OUT=$here/out check-mutants SET=66051 JOBS=2; echo "--> make check-mutants: exit $?"
  sh bench/mutants/run.sh 2 > $here/list.txt; echo "--> bench/mutants/run.sh: exit $?"; head -4 $here/list.txt
  python3 bench/mutants/count.py $here/list.txt 2>&1 | grep -v '^#' | tail -4; echo "--> count.py: exit ${PIPESTATUS[0]}"
done
