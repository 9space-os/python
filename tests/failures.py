#!/usr/bin/env python3
"""The failures in a log of tests/run.sh (python3 -m test -W), grouped by class and error.
usage: tests/failures.py LOG"""
import re
import sys

text = open(sys.argv[1], encoding='utf-8', errors='replace').read()
text = re.sub(r'\x1b\[[0-9;]*m', '', text)
groups = {}
for m in re.finditer(r'^(?:ERROR|FAIL): ([^\n]*)\n(?:[^\n]*\n)?-{20,}\n(.*?)(?=\n={20,}|\n-{20,})', text, re.S | re.M):
    body = [l for l in m[2].split('\n') if l.strip()]
    err = next((l for l in reversed(body) if re.match(r'[\w.]*(Error|Exception|Unsupported|Expired|Interrupt)\w*\b', l)), body[-1])
    files = [l.strip() for l in body if l.startswith('  File')]
    where = re.search(r'\(([^)]*)\)', m[1])
    where = where[1].split('.')[1] if where and '.' in where[1] else ''
    groups.setdefault((where, err[:170]), []).append((m[1].split()[0], files[-1][-80:] if files else ''))
for (where, err), v in sorted(groups.items(), key=lambda x: x[0]):
    names = sorted({n for n, _ in v})
    print(f'{where} x{len(v)} | {err} | {", ".join(names[:4])}{"..." if len(names) > 4 else ""} | {v[0][1]}')
