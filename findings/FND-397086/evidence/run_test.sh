#!/bin/bash
# Runs the pinned bench/uarch/run.sh unchanged (sweep part only) with a stub reload in BIN (nothing built).
# Usage: bash run_test.sh <crypto-notes checkout at a9d52cd52f43>   (host here: 2 CPUs, affinity 0,1)
R=$1/notes/000002-fast-p521-p384/bench/uarch/run.sh; W=$(mktemp -d); mkdir -p $W/bin; cp "$(dirname "$0")/reload_stub.sh" $W/bin/reload; chmod +x $W/bin/reload; cd $W
t() { echo "== $1"; shift; rm -rf o; env BIN=$PWD/bin NAME=host "$@" sh $R o sweep; echo "run.sh exit $?"; echo "-- o/sweep.csv:"; cat o/sweep.csv; echo "-- raw sizes: $(wc -c o/raw/* | awk '$2!="total"{printf "%s:%s ", $2, $1}')"; }
echo "host CPUs: $(taskset -pc $$)"
t "all three sets exist" SETS="0 1 0"
t "default SETS 0-1 2-3 4-5 on this host" X=1
t "every process crashes" SETS="0 1 0" FAIL=1
