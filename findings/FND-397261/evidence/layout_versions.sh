#!/bin/sh
# Same report as layout_table.sh, for several clang releases (taken from the ziglang wheels on PyPI, called as
# "zig clang", i.e. the plain clang driver), target arm64-apple-macos, the Makefile's flags.
# Usage: sh layout_versions.sh <path-to-shrincs-c clone> <dir holding zig-<ver>/ziglang/zig>
S="$1"; T="$2"
export ZIG_GLOBAL_CACHE_DIR=/tmp/zigcache ZIG_LOCAL_CACHE_DIR=/tmp/zigcache
for v in 0.12.1 0.13.0 0.14.1 0.15.2 0.16.0 0.17.1; do
  Z=$T/zig-$v/ziglang; ver=$($Z/zig clang --version 2>/dev/null | head -1 | grep -o "version [0-9.]*")
  for tgt in arm64-apple-macos14 arm64-apple-macos26; do
    for O in -O3 -O2; do for P in B32 B L; do
      $Z/zig clang --target=$tgt $O -g -Wall -std=c17 -Wno-deprecated-declarations -nostdinc -Istubs -isystem $Z/lib/include -I"$S/include" -DSHRINCS_$P -Rpass-analysis=stack-frame-layout -S "$S/src/shrincs.c" -o /tmp/lv.s 2>/tmp/lv.txt || { echo "clang $ver $tgt $O $P: compile failed"; continue; }
      sfa=$(awk '/Function: shrincs_verify_stateful/{f=1} /Function: shrincs_verify_stateless/{f=0} f' /tmp/lv.txt | grep -B1 " sf @" | grep -o "SP-[0-9]*" | head -1)
      sla=$(awk '/Function: shrincs_verify_stateless/{f=1} /Function: shrincs_verify \[/{f=0} /Function: shrincs_verify$/{f=0} f' /tmp/lv.txt | grep -B1 " sf @" | grep -o "SP-[0-9]*" | head -1)
      tail=$(awk '/^_shrincs_verify:/{f=1} f&&/cfi_endproc/{exit} f' /tmp/lv.s | grep -E "^\s+b\s+_shrincs_verify_state(ful|less)" | wc -l)
      same=no; [ -n "$sfa" ] && [ "$sfa" = "$sla" ] && [ "$tail" = 2 ] && same=YES
      printf "clang %-15s %-20s %-3s %-3s stateful_sf=%-7s stateless_sf=%-7s tail_calls=%s same_address=%s\n" "$ver" "$tgt" "$O" "$P" "${sfa:-?}" "${sla:-?}" "$tail" "$same"
    done; done
  done
done
