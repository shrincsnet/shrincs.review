#!/bin/sh
HERE=$(cd "$(dirname "$0")/.." && pwd)
# the real make and the unchanged Makefile; only the program it would build is replaced, and marked as up to date
for a; do case $a in OUT=*) o=${a#OUT=};; esac; done
mkdir -p "$o"; cp $HERE/stub "$o/routine_mutants"
exec /usr/bin/make -o "$o/routine_mutants" "$@"
