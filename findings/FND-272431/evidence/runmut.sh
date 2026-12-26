#!/bin/sh
cd /w/rt
ASAN_OPTIONS=detect_leaks=0; export ASAN_OPTIONS
build() { # $1 = sha256.c path
  gcc -std=c99 -Wall -Wextra -Wpedantic -Werror -O2 -Isrc -Iinclude -Itest -D_DEFAULT_SOURCE=1 -o /w/main_$2 test/common.c test/sha256/sha256.c test/wots/wots.c test/runner.c $1 src/wots.c src/thash.c src/util.c 2>&1 | head -5
}
cp src/sha256.c /w/orig_sha256.c
echo "== pristine"; build src/sha256.c pristine; ./../main_pristine 2>&1 | tail -12; echo "exit $?"
i=0
for m in 's/(uint32_t)(inlen >> 29)/(uint32_t)0/' 's/(uint32_t)(inlen >> 29)/(uint32_t)(inlen >> 28)/' 's/(uint32_t)inlen << 3/((uint32_t)inlen << 3) \& 0xFFFFu/' 's/(uint32_t)inlen << 3/((uint32_t)inlen << 3) \& 0xFFFFFFu/' 's/rem < 56/rem < 55/'; do
  i=$((i+1)); sed "$m" /w/orig_sha256.c > /w/mut$i.c
  diff -q /w/orig_sha256.c /w/mut$i.c >/dev/null && echo "mutant $i did not apply"
  # build against a private copy so wots.c includes etc stay the same
  gcc -std=c99 -Wall -Wextra -Wpedantic -O2 -Isrc -Iinclude -Itest -D_DEFAULT_SOURCE=1 -o /w/main_m$i test/common.c test/sha256/sha256.c test/wots/wots.c test/runner.c /w/mut$i.c src/wots.c src/thash.c src/util.c 2>&1 | head -3
  ../main_m$i > /w/m$i.out 2>&1; rc=$?
  echo "mutant $i [$m]: suite exit=$rc, FAIL lines=$(grep -c FAIL /w/m$i.out)"
done
