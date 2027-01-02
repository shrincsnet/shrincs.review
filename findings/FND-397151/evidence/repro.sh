#!/bin/bash
# usage: bash repro.sh NOTE   (NOTE = checkout of a9d52cd/notes/000002-fast-p521-p384)
# Python and make only. No C, assembly, Rust or Go is built: "make -o" takes the small script below in place of the
# binary "programs", which for "0 layouts" only prints the rows of best[] and others[] of code/small/c/layouts.c.
unset PYTHONOPTIMIZE
W=$(mktemp -d); cp -r "$1" $W/note; N=$W/note; B=$W/build; mkdir -p $B
layouts() { # $1: the row of the P-384 mulx comb, {4, 14, FROM_TOP, 3} in layouts.c
cat > $B/programs <<L
#!/bin/sh
cat <<X
384 4 16 2 0
521 6 15 2 0
$1
521 8 10 1 0
384 8 8 1 7
521 8 11 1 0
384 4 16 1 3
521 10 8 1 0
384 14 4 2 0
521 19 4 2 0
X
L
chmod +x $B/programs; }
# check.sh of the pin, unchanged except that 'full' is cut down to its step 'code/small make check-layouts' (line 84)
awk '/^full\)/ {print; print "    step code/small make -o $OUT/programs check-layouts;;"; skip=1; next} /^mutants\)/ {skip=0} !skip' $N/check.sh > $N/check1.sh
echo "== difference to the pinned check.sh outside 'full)'"; diff $N/check.sh $N/check1.sh | grep '^[<>]' | grep -v '^<' ; echo "line 19 and 20, pinned:"; sed -n '19,20p;22,23p' $N/check1.sh
export OUT=$B
run() { echo; echo "== $1"; layouts "$2"; bash $N/check1.sh full 2>&1 | sed "s#$W#W#g"; echo "exit status of check.sh: ${PIPESTATUS[0]}"; }
run "layouts as pinned" "384 4 14 1 3"
run "fault: shift of the P-384 mulx comb lost, {4, 14, FROM_TOP, 0}" "384 4 14 1 0"
echo; echo "== the same fault, the target by itself"; (cd $N/code/small && make -o $B/programs check-layouts 2>&1; echo "exit status of make: $?") | sed "s#$W#W#g"
echo; echo "== control: the same fault, only the assert line written differently (assert found == [])"
sed -i 's/^    assert not found$/    assert found == []/' $N/code/small/tools/schedules.py
run "fault with the other spelling" "384 4 14 1 0"
rm -rf $W
