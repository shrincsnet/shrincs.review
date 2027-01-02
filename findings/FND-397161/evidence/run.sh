#!/bin/bash
# For each state of the finer test: the unchanged narrow.sh, then the unchanged timed() and step() of check.sh on the same build folder.
here=$(cd "$(dirname "$0")" && pwd); N=$here/tree/notes/000002-fast-p521-p384; export BUILD=$here/build SECONDS_EACH=1 FINE=1
cd $N
eval "$(sed -n '/^step() {/,/^}/p; /^timed() {/,/^}/p' check.sh)"; other='no such text'; export CPUS=0,1,2,3
for m in full differ few crash; do
  export FAKE_FINER=$m; out=$(mktemp -d)
  echo "== finer test: $m"
  (cd bench/ct; bash narrow.sh $out 0,1,2,3 none go:ifma; echo "narrow.sh exit $?"; echo "finer.txt: $(cat $out/none/go:ifma/finer.txt)") 2>&1 | grep -v '^  '
  failed=0 open=0; step bench/ct timed go:ifma; echo "check.sh: failed=$failed open=$open -> $([ $failed = 0 ] && { [ $open = 0 ] && echo PASS || echo INCOMPLETE; } || echo FAIL)"
  rm -r $out
done
