#!/bin/bash
# After a change to APE: the tree and python anew, the tree's guest suite, then tests/run.sh
# with the tests of tests/suite1.txt (or those named).
# usage: tests/round.sh [TEST...]
cd "$(dirname "$0")/.." || exit 1
TOP=$PWD
. scripts/9space-paths.sh
export objtype=${objtype:-amd64}
[ $# -gt 0 ] || set -- $(cat tests/suite1.txt)
mkdir -p logs
"$TREE/../dist/bin/build-all" $objtype > logs/tree-$objtype.log 2>&1 || { grep -m9 error: logs/tree-$objtype.log; echo "round.sh: tree"; exit 1; }
scripts/build.sh cross || exit 1
[ -n "$NOAPE" ] || { bash "$TREE/sys/src/build/host/tests/guest/run.sh" > logs/ape-$objtype.log 2>&1; grep -E 'FAIL|^  --' logs/ape-$objtype.log | cut -c1-200; }
GUEST_TIMEOUT=${GUEST_TIMEOUT:-1800} tests/run.sh "$@" > logs/suite-$objtype.log 2>&1; r=$?
echo "tests/run.sh: $r"
sed -i 's/\x1b\[[0-9;]*m//g' logs/suite-$objtype.log
grep -aE '^basic:|^FAIL' logs/suite-$objtype.log | cut -c1-160 | head -20
grep -aE '^(ERROR|FAIL):' logs/suite-$objtype.log | sort -u | wc -l
grep -aE '^[0-9:]+ .*(failed|crashed|timed out|worker)' logs/suite-$objtype.log | grep -v running: | cut -c1-160
grep -aA6 '^Total duration' logs/suite-$objtype.log
exit $r
