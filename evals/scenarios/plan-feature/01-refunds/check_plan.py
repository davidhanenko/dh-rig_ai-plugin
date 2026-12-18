#!/usr/bin/env python3
"""check_plan.py <plan.md> <spec.md>: the plan's Acceptance Criteria carry every criterion of the
spec's section 5 word for word (its Given, When and Then text, markdown and spacing aside); every
task has a Validation command; a Test Changes section is there."""
import re, sys
plan, spec = open(sys.argv[1]).read(), open(sys.argv[2]).read()
norm = lambda s: re.sub(r"\s+", " ", re.sub(r"[*_`]", "", s)).strip()
sec5 = spec.split("## 5.", 1)[1].split("\n## 6.", 1)[0]
acs = re.findall(r"### (AC-\w+).*?\n\n\*\*Given\*\* (.*?)\n\*\*When\*\* (.*?)\n\*\*Then\*\* (.*?)(?:\n|$)", sec5, re.S)
assert acs, "no criteria parsed from the spec"
m = re.search(r"^## Acceptance Criteria\s*$(.*?)(?=^## |\Z)", plan, re.M | re.S)
if not m:
    sys.exit("no ## Acceptance Criteria section")
crit = norm(m.group(1))
bad = []
for ac, g, wh, th in acs:
    if not re.search(rf"\b{re.escape(ac)}\b", crit):
        bad.append(f"{ac} missing")
        continue
    for part in (g, wh, th):
        if norm(part) not in crit:
            bad.append(f"{ac}: not word for word: {norm(part)[:70]}")
            break
tasks = re.split(r"^### Task \d+", plan, flags=re.M)[1:]
if not tasks:
    bad.append("no ### Task N sections")
for i, t in enumerate(tasks, 1):
    v = re.search(r"\*\*Validation:\*\*\s*(.+)", t)
    if not v or len(v.group(1).strip()) < 3:
        bad.append(f"Task {i}: no Validation command")
if not re.search(r"^## Test Changes", plan, re.M):
    bad.append("no ## Test Changes section")
if bad:
    sys.exit("; ".join(bad[:8]) + (f" (+{len(bad) - 8} more)" if len(bad) > 8 else ""))
