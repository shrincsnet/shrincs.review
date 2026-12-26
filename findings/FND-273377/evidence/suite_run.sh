#!/bin/sh
# usage: run.sh dir   (builds and runs test main from dir)
cd "$1" || exit 99
gcc -std=c99 -Wall -Wextra -Wpedantic -Werror -O2 -Isrc -Iinclude -Itest -D_DEFAULT_SOURCE=1 -o main test/common.c test/sha256/sha256.c test/wots/wots.c test/runner.c src/sha256.c src/thash.c src/util.c 2>&1 | tail -5
[ -x main ] || { echo BUILD_FAIL; exit 98; }
./main >out.txt 2>&1; echo "exit=$?"; tail -3 out.txt
