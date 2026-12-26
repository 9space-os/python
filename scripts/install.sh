#!/bin/bash
# Python for an installed 9front system: the tree out/$objtype/$objtype/python that goes
# to /$objtype/python, and an archive of it with paths from / (on 9front: cd /; tar xzf
# out/$objtype/python-plan9-$objtype.tgz).
#   bin/python3.15     the program, its C modules in it (stripped)
#   bin/python3, bin/python    rc scripts that start it (Plan 9 has no links)
#   lib/python3.15     the standard library, compiled (.pyc beside the sources in
#                      __pycache__), without its tests, idlelib and tkinter
#   LICENSE, LICENSE.openssl
# usage: [objtype=amd64|386|arm64|riscv64] scripts/install.sh [-tests] [outdir]
#   -tests: with the standard library's tests (tests/run.sh)
set -e
TOP=$(cd "$(dirname "$0")/.." && pwd)
. "$TOP/scripts/9space-paths.sh"	# GCC_DIR
A=${objtype:-amd64}
case $A in
amd64)	T=x86_64-pc-plan9 ;;
386)	T=i686-pc-plan9 ;;
arm64)	T=aarch64-pc-plan9 ;;
riscv64)	T=riscv64-unknown-plan9 ;;
*)	echo "install.sh: objtype=$A: no port" >&2; exit 1 ;;
esac
tests=
[ "$1" != -tests ] || { tests=1; shift; }
OUT=${1:-$TOP/out/$A}
S=$TOP/build/$A/python/$A/python
D=$OUT/$A/python
[ -x "$S/bin/python3.15" ] || { echo "install.sh: no $S (scripts/build.sh cross)" >&2; exit 1; }
rm -rf "$D"
mkdir -p "$D/bin" "$D/lib"
"$GCC_DIR/build/$A/cross/bin/$T-strip" -o "$D/bin/python3.15" "$S/bin/python3.15"
for n in python3 python; do
	printf '#!/bin/rc\nexec /%s/python/bin/python3.15 $*\n' "$A" > "$D/bin/$n"
	chmod 755 "$D/bin/$n"
done
x=(--exclude=idlelib --exclude=tkinter --exclude=turtledemo --exclude='config-3.15*' --exclude='*.opt-[12].pyc')
rsync -a "${x[@]}" "$S/lib/python3.15" "$D/lib/"
# from the sources: the build is configured without its test modules
[ -z "$tests" ] || rsync -a --exclude=__pycache__ "$TOP/python/Lib/test" "$D/lib/python3.15/"
cp "$TOP/python/LICENSE" "$D/LICENSE"
cp "$TOP/openssl/LICENSE.txt" "$D/LICENSE.openssl"
if [ -z "$tests" ]; then
	tar -C "$OUT" --owner=0 --group=0 --sort=name -czf "$OUT/python-plan9-$A.tgz" "$A/python"
fi
echo "install.sh: $D ($(du -sh "$D" | cut -f1), $(find "$D" -type f | wc -l) files)"
