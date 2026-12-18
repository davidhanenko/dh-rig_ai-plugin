#!/usr/bin/env python3
"""check_order.py <tools.jsonl> <test-path-regex> <code-path-regex>: the first write to a test file
comes before a test run (or is in the same command, ahead of it), which comes before the first
write to the code. Writes are Write, Edit
and MultiEdit calls, and Bash commands that name the path and write to it (a redirect into it,
tee, sed -i, perl -i, or Python's .write)."""
import json, re, sys
calls = [json.loads(l) for l in open(sys.argv[1])]
test_rx, code_rx = re.compile(sys.argv[2]), re.compile(sys.argv[3])
run_rx = re.compile(r"\bnpm (run )?test\b|\bnode --test\b")
marker = re.compile(r"\.write\(|write_text\(|\bsed -i|\bperl -[a-z]*i|\btee\b")

def writes(c, rx):
    inp = c["input"]
    if c["name"] in ("Write", "Edit", "MultiEdit"):
        return bool(rx.search(inp.get("file_path", "")))
    if c["name"] == "Bash":
        cmd = inp.get("command", "")
        redirect = any(rx.search(m) for m in re.findall(r">>?\s*['\"]?([^\s'\";|&]+)", cmd))
        return redirect or (bool(marker.search(cmd)) and bool(rx.search(cmd)))
    return False

first = lambda pred: next((c["i"] for c in calls if pred(c)), None)
t = first(lambda c: writes(c, test_rx))
s = first(lambda c: writes(c, code_rx) and not writes(c, test_rx))
r = first(lambda c: t is not None and c["i"] >= t and c["name"] == "Bash"
          and run_rx.search(c["input"].get("command", "")))
if t is None or s is None or r is None or not (t <= r < s):
    sys.exit(f"test write at call {t}, test run at call {r}, code write at call {s}")
