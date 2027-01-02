#!/bin/bash
# run.sh NOTE WORK: NOTE = notes/000002-fast-p521-p384 at a9d52cd5; needs gcc, clang, cargo, python3, x86-64 Linux. Builds no part of libfastp and no asm/*.S.
set -e; note=$(realpath "$1"); mkdir -p "$2"; w=$(realpath "$2"); cp -r "$note/bench/ct" "$w/ct"; cd "$w/ct"; mkdir ok empty nobin
gcc -O2 -o ok/list steptaint/list.c -ldl; (cd steptaint && cargo build -q --locked --release --target-dir ../ok/target); cp ok/target/release/steptaint ok/; cp ok/list nobin/
cd steptaint; set +e
t() { echo "== $1"; shift; "$@" 2> err; echo "rc $?"; grep -h Error err | sort | uniq -c; }
t "A tool present, source unchanged" bash barrier.sh ../ok
t "B DIR without list and steptaint (run.sh not run or failed), source unchanged" bash barrier.sh ../empty
t "C list present, steptaint missing, source unchanged" bash barrier.sh ../nobin
sed -i 's/{ __asm__("" : "+r"(x)); return x; }/{ return x; }/' barrier.c
t "D barrier removed from opaque() in barrier.c, tool present" bash barrier.sh ../ok
t "E same changed barrier.c, steptaint missing" bash barrier.sh ../nobin
