#!/bin/bash
# build.sh arch-os-abi cpu mode [srcroot]   -> work/<tag>/{x.s}; prints status
R=/work/s448run; P=${4:-$R/pin}; t=$1; c=$2; m=$3; tag=$(echo ${t%%-*}_$c | tr '+' 'p')_${m#Release}
mkdir -p $R/work/$tag; cd $R/work/$tag; [ -s x.s ] && { echo "$tag cached"; exit; }
timeout 280 $R/bin/zig build-lib -O $m -target $t -mcpu=$c -fno-strip --cache-dir $R/zc --dep decaf448 -Mroot=$P/src/c_api.zig -O $m -target $t -mcpu=$c -Mdecaf448=$P/deps/decaf448.zig/src/root.zig -femit-asm=x.s -femit-bin=x.a >err.txt 2>&1 </dev/null
rc=$?; echo "$tag rc=$rc $( [ -s x.s ] && wc -l < x.s ) $(grep -m1 -iE 'error|LLVM|panic|fatal' err.txt | cut -c1-150)"
