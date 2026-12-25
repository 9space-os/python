#!/bin/bash
# Python in the 9space guest (toolchain/rust's tests/guest.sh, RUST_DIR), as installed in
# /$objtype/python: tests/prog/basic.py, then the named tests of Python's own suite
# (python3 -m test NAME...; -tests of scripts/install.sh, in build/$objtype/test).
# usage: [objtype=amd64|arm64|riscv64] [URL=https://...] tests/run.sh [TEST...]
#   URL: basic.py fetches it too (the guest needs the network)
set -e
TOP=$(cd "$(dirname "$0")/.." && pwd)
. "$TOP/scripts/9space-paths.sh"	# RUST_DIR
A=${objtype:-amd64}
O=$TOP/build/$A/test
objtype=$A "$TOP/scripts/install.sh" ${1:+-tests} "$O"
cp "$TOP/tests/prog/basic.py" "$O/$A/python/"
P=/$A/python
cmds=("$P/bin/python3 $P/basic.py $URL")
[ $# = 0 ] || cmds+=("cd /n/disk/work; $P/bin/python3 -m test -v0 --timeout 120 $*")
log=$(objtype=$A SMP=${SMP:-4} MEM=${MEM:-2048} "$RUST_DIR/tests/guest.sh" -D "$P=$O/$A/python" -- "${cmds[@]}" 2>&1 | tr -d '\r' | tee /dev/stderr)
grep -q '^init: starting' <<<"$log" || { echo "run.sh: the guest did not boot" >&2; exit 1; }
grep -q '^basic: [0-9]* ok, 0 failed$' <<<"$log" || { echo "run.sh: basic failed" >&2; exit 1; }
[ $# = 0 ] || grep -q '^Result: SUCCESS$' <<<"$log" || { echo "run.sh: Python's tests failed" >&2; exit 1; }
echo "run.sh: ok"
