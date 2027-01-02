#!/bin/sh
# Stand-in for bench/uarch/reload (not built): FAIL=1 makes it crash; else one line in its CSV format.
[ -z "$FAIL" ] || { echo "reload: simulated crash" >&2; exit 1; }
echo "plain,0,54,other,quiet,one-bit,$2,50,0.1,0.1,0.001" | cut -d, -f1-11
