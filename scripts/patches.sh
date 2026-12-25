#!/bin/bash
# The ports as patches: each fetched repository's branch plan9 since the release tag
# (sources.txt), to patches/$name/ (git format-patch). After a commit in python/ or
# openssl/: scripts/patches.sh, then commit patches/.
# usage: scripts/patches.sh [name...]
set -e
TOP=$(cd "$(dirname "$0")/.." && pwd)
for name in ${*:-python openssl}; do
	ver=$(awk -F'\t' -v n="$name" '$1 == n { print $2 }' "$TOP/sources.txt")
	[ -n "$ver" ] || { echo "patches: $name: not in sources.txt" >&2; exit 1; }
	rm -f "$TOP/patches/$name"/*.patch
	git -C "$TOP/$name" format-patch -q --no-signature --zero-commit -N -o "$TOP/patches/$name" "$ver..plan9"
	echo "patches: $name: $(ls "$TOP/patches/$name"/*.patch 2>/dev/null | wc -l)"
done
