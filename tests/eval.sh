#!/bin/bash
# the outcome of a tests/run.sh log: a line per test file, the time-outs with their place, the failures by kind
# usage: tests/eval.sh LOG
sed -i 's/\x1b\[[0-9;]*m//g' "$1"
grep -aE '^[0-9:]+ \[' "$1" | cut -c1-80 | grep -av ' passed'
python3 -I - "$1" <<'P'
import re, sys
t = open(sys.argv[1], errors='replace').read()
for m in re.finditer(r'\n[0-9:]+ \[\s*\d+/\d+[^\]]*\] (\S+) (?:worker non-zero|crashed|timed out).*?(?=\n[0-9]:[0-9:]+ \[|\Z)', t, re.S):
    b = m.group(0); l = [x for x in b.split('\n') if ' ... ' in x]
    print('==', m.group(1), '|', (l[-1] if l else '')[:150])
    f = [x.strip() for x in b.split('\n') if x.startswith('  File')]
    print('   ', ' <- '.join(re.sub(r'File "[^"]*/([^"/]*)", line (\S+) in ', r'\1:\2 ', x) for x in f[:9])[:420])
P
python3 -I "$(dirname "$0")/failures.py" "$1" | cut -c1-260
grep -a 'Total tests' "$1"
