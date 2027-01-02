#!/bin/sh
# usage: build1.sh <opt> <cpu> <hexseed-with-commas> <out.elf>
DEFS=$(cat /home/claude/s2/defs.txt)
sparc64-linux-gnu-gcc -m32 -mcpu=$2 -$1 -g -std=c89 -Wno-long-long $DEFS -DUSE_FORCE_WIDEMUL_INT128_STRUCT -fno-stack-protector -ffreestanding -ffunction-sections -fdata-sections -idirafter /home/claude/s2/shim -I/home/claude/s2/src/p521/include -I/home/claude/s2/src/p521/src -I/home/claude/s2/src/src "-DSEEDHEX=$3" -DIDX=0 -static -nostdlib -Wl,--gc-sections -Wl,-m,elf32_sparc harness.c start.c -o $4 2>&1 | grep -v -i warning
