#!/bin/sh
# One-step check on an Apple-silicon Mac: is the repository's own build (the Makefile's clang command) affected?
# It clones shrincs-c at the pinned commit into a temporary folder, builds it with the Makefile's flags together
# with sf_reuse.c (the local two-call test), and runs it. Nothing is installed and nothing leaves the machine.
# Needs: git, clang (Xcode command line tools) and Homebrew OpenSSL (the Makefile needs the same).
#
#   sh mac_check.sh
#
# This builds and runs the pinned shrincs-c code on this machine, in a temporary folder.
# Reading the line that starts with RESULT:
#   second_call_accepted_for_m2=6  -> affected: the second call returned 1 for a message the signature was not made for
#   second_call_accepted_for_m2=0  -> this compiler places the two arrays at different addresses; not affected
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
W=$(mktemp -d)
cd "$W"
git clone -q https://github.com/BlockstreamResearch/shrincs-c.git
cd shrincs-c
git checkout -q 345b0a64ce8d00c16c35952375dea6d13ec48c85
cp "$HERE/sf_reuse.c" .
OP=$(brew --prefix openssl)
echo "compiler: $(clang --version | head -1)   machine: $(uname -m)   macOS: $(sw_vers -productVersion 2>/dev/null)"
# the Makefile's command (CFLAGS line 7, command line 14) with the test file in place of example_main.c
clang -O3 -Wall -std=c17 -Wno-deprecated-declarations -Iinclude -I"$OP/include" -DSHRINCS_B32 src/*.c sf_reuse.c -o sf_reuse -L"$OP/lib" -lssl -lcrypto
./sf_reuse
# where this compiler puts the two arrays (needs clang 17 or later; harmless if the option is unknown)
clang -O3 -g -std=c17 -Wno-deprecated-declarations -Iinclude -I"$OP/include" -DSHRINCS_B32 -Rpass-analysis=stack-frame-layout -c src/shrincs.c -o /dev/null 2>layout.txt || true
grep -B1 " sf @" layout.txt | grep -o "SP-[0-9]*" | tr '\n' ' ' | sed 's/^/positions of the two sf arrays (stateful, stateless): /'
echo
echo "work folder: $W"
