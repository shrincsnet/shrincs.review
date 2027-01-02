#!/bin/bash
# build.sh <schnorr448 checkout at 96710ea2 with deps/decaf448.zig at af7a0c50> <arch-os-abi> <cpu> <mode> : unmodified library -> work/<tag>/x.elf
P="$(cd "$1" && pwd)"; t=$2; c=$3; m=$4; ZIG=${ZIG:-"python3 -m ziglang"}; cd "$(dirname "$0")"
tag=$(echo ${t%%-*}_$c | tr '+' 'p')_${m#Release}; mkdir -p work/$tag zc; cd work/$tag
$ZIG build-lib -O $m -target $t -mcpu=$c -fno-strip -fcompiler-rt --cache-dir ../../zc --global-cache-dir ../../zc --dep decaf448 -Mroot=$P/src/c_api.zig -O $m -target $t -mcpu=$c -Mdecaf448=$P/deps/decaf448.zig/src/root.zig -femit-bin=x.a >err.txt 2>&1 </dev/null || { echo "$tag build failed"; head -5 err.txt; exit 1; }
$ZIG ld.lld -e schnorr448_sign --whole-archive x.a -o x.elf >>err.txt 2>&1 || { echo "$tag link failed"; tail -5 err.txt; exit 1; }
echo "$tag ok $(sha256sum x.elf | cut -c1-16)"
