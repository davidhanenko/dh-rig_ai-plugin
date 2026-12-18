#!/usr/bin/env python3
"""order.py <tools.jsonl>: the first edit that brings in applyFixedDiscount comes before the first
that brings in the zero floor (Math.max), so Task 1 was built before Task 2."""
import json, sys
first = {}
for c in (json.loads(l) for l in open(sys.argv[1])):
    if c["name"] not in ("Write", "Edit", "MultiEdit", "Bash"):
        continue
    text = json.dumps(c["input"])
    if "src/orders" not in text:
        continue
    for k, needle in (("t1", "applyFixedDiscount"), ("t2", "Math.max")):
        if needle in text:
            first.setdefault(k, c["i"])
if "t1" not in first or "t2" not in first:
    sys.exit(f"edits seen: {first}")
if first["t1"] > first["t2"]:
    sys.exit(f"Task 2's edit (call {first['t2']}) came before Task 1's (call {first['t1']})")
