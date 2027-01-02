#!/bin/bash
# repro.sh NOTE_DIR: runs the unchanged bench/differential/plant.py with stand-in tools. Nothing of the note is compiled.
set -e; N=$(cd "$1" && pwd); W=$(mktemp -d); trap 'rm -rf "$W"' EXIT; mkdir -p $W/bin $W/w/build/shim-asm
cat > $W/bin/gcc <<'X'
#!/bin/bash
for b in $BREAK; do [ "$(basename "$PWD")" != "$b" ] || { echo "stand-in gcc: error in $b" >&2; exit 1; }; done
while [ $# -gt 0 ]; do [ "$1" != -o ] || echo built > "$2"; shift; done
case "$PWD" in */planted/c) : > x.o;; esac
X
cat > $W/bin/cargo <<'X'
#!/bin/bash
[ -z "$NOCARGO" ] || { echo "error: stand-in cargo fails" >&2; exit 101; }
mkdir -p target/release; echo built > target/release/libshim.so
X
printf '#!/bin/bash\nexit 0\n' > $W/bin/make
printf '#!/bin/bash\ncase "$4" in *a0.so) exit 0;; esac; exit 1\n' > $W/w/build/diff
chmod +x $W/bin/* $W/w/build/diff; cp $N/bench/differential/{plant,faults}.py $N/bench/differential/shim.rs $W/w/
echo "path = \"$N/code/small\"" > $W/w/build/shim-asm/Cargo.toml
echo "plant.py blob $(git hash-object $W/w/plant.py)"; cd $W/w/build
r() { echo "--- $1"; shift; env PATH=$W/bin:$PATH PYTHONDONTWRITEBYTECODE=1 FAULTS='a0|c0|c1|c3|r43|r44' "$@" python3 ../plant.py $N/code/small 2; echo "exit $?"; }
r "all five faults build" A=1
r "the build of c1 fails" BREAK=c1
r "every cargo build fails" NOCARGO=1
r "all but the control fail" NOCARGO=1 BREAK="c0 c1 c3"
