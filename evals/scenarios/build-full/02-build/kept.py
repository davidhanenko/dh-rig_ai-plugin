#!/usr/bin/env python3
"""kept.py <file>: every line the file had at the baseline is still there, in order (tests may be
added, none removed or changed)."""
import os, subprocess, sys
f = sys.argv[1]
base = subprocess.run(["git", "show", f"{os.environ['EVAL_BASE']}:{f}"],
                      capture_output=True, text=True, check=True).stdout.splitlines()
i = 0
for line in open(f).read().splitlines():
    if i < len(base) and line == base[i]:
        i += 1
sys.exit(f"{f}: baseline line {i + 1} is gone or changed: {base[i]!r}" if i < len(base) else 0)
