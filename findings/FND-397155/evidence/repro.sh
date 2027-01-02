#!/bin/sh
# repro.sh BENCH_RUN_SH : runs the pinned bench/run.sh, unmodified, with a stand-in for build/bench that only
# prints the library files it is given and what each holds. No library is built or loaded.
set -eu
src=$(realpath "$1"); w=$(mktemp -d); cd "$w"; cp "$src" run.sh
mkdir -p build old new; echo AWS > build/aws-lc.so
echo "contents OLD" > old/mylib.so; echo "contents NEW" > new/mylib.so
touch -d '2026-01-01' old/mylib.so; touch -d '2026-06-01' new/mylib.so
cat > build/bench <<'X'
#!/bin/sh
n=0; for a; do case $a in *.so|*.so:*) n=$((n+1)); echo "library $n: ${a##*/} holds: $(cat "${a%%:*}")";; esac; done
X
chmod +x build/bench
t() { echo "== $1"; shift; rm -rf results; rc=0; env PROCESSES=1 "$@" sh run.sh m plain || rc=$?; cat results/m/*.csv; echo "exit $rc"; }
t "LIBS='old/mylib.so new/mylib.so'" LIBS="$w/old/mylib.so $w/new/mylib.so"
t "LIBS='new/mylib.so old/mylib.so' (order reversed)" LIBS="$w/new/mylib.so $w/old/mylib.so"
t "default build/aws-lc.so, ALSO=new/aws-lc.so (a second AWS-LC build)" LIBS=" " ALSO="$(cp new/mylib.so new/aws-lc.so; echo $w/new/aws-lc.so)"
cp old/mylib.so old/a.so; cp new/mylib.so new/b.so
t "control: same files under different names" LIBS="$w/old/a.so $w/new/b.so"
