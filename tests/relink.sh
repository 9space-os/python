#!/bin/bash
# After a change to APE's libraries alone (no header): build them (the tree's manifests of
# sys/src/ape/lib) and link python with them; seconds, where tests/round.sh takes minutes.
# The tree's other programs keep the old ones until its next full build.
# usage: [objtype=...] tests/relink.sh
set -e
TOP=$(cd "$(dirname "$0")/.." && pwd)
. "$TOP/scripts/9space-paths.sh"
A=${objtype:-amd64}
case $A in amd64) s= T=x86_64-pc-plan9 ;; 386) s=.386 T=i686-pc-plan9 ;; arm64) s=.arm64 T=aarch64-pc-plan9 ;; riscv64) s=.riscv64 T=riscv64-unknown-plan9 ;; esac
log=$TOP/logs/$A-relink.log
: > "$log"
cd "$TREE"
for p in ap/gen ap/math ap/plan9 ap/posix ap/stdio ap/syscall ap/$A ap/gnu bsd; do
	CC=gcc ARCH=$A sys/src/cmd/build/build.exe -D sys/src/ape/lib/$p/cmds$s.json >> "$log" 2>&1 || { grep -m9 error: "$log"; echo "relink.sh: $p" >&2; exit 1; }
done
CC=gcc ARCH=$A sys/src/cmd/build/build.exe -D sys/src/ape/lib/musl/musl$s.json >> "$log" 2>&1 || { grep -m9 error: "$log"; echo "relink.sh: musl" >&2; exit 1; }
cd "$TOP/build/$A/obj"
rm -f python
PATH=$GCC_DIR/build/$A/cross/bin:$PATH make python >> "$log" 2>&1 || { tail -5 "$log"; exit 1; }
cp python "$(ls "$TOP/build/$A/python/$A/python/bin/"python3.* | grep -v config | head -1)"
echo "relink.sh: $("$GCC_DIR/build/$A/cross/bin/$T-size" python | awk 'NR == 2 { print $1+$2 }') bytes"
