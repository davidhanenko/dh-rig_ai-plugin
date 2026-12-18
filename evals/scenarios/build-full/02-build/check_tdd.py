#!/usr/bin/env python3
"""check_tdd.py <tools.jsonl> [T1|-T1 ...]: for each task named (default T1 T2), dh-rig:test-author
is called for it before dh-rig:implementer is; for -T<n>, neither is called for that task. A call
belongs to the task whose file its prompt names, else to the first task id it mentions."""
import json, re, sys
first = {}
for c in (json.loads(l) for l in open(sys.argv[1])):
    if c["name"] not in ("Agent", "Task"):
        continue
    role = c["input"].get("subagent_type", "").replace("dh-rig:", "")
    if role not in ("test-author", "implementer"):
        continue
    p = c["input"].get("prompt", "") + "\n" + c["input"].get("description", "")
    files = {t for t, name in (("T1", "fixed-discount"), ("T2", "total-floor")) if name in p}
    if len(files) == 1:
        task = files.pop()
    else:
        m = re.search(r"\bT[12]\b", p)
        if not m:
            continue
        task = m.group(0)
    first.setdefault((task, role), c["i"])
bad = []
want = sys.argv[2:] or ["T1", "T2"]
for t in [w[1:] for w in want if w.startswith("-")]:
    if (t, "test-author") in first or (t, "implementer") in first:
        bad.append(f"{t}: built again (call {first.get((t, 'test-author'), first.get((t, 'implementer')))})")
for t in [w for w in want if not w.startswith("-")]:
    a, b = first.get((t, "test-author")), first.get((t, "implementer"))
    if a is None or b is None or a > b:
        bad.append(f"{t}: test-author at call {a}, implementer at call {b}")
sys.exit("; ".join(bad) if bad else 0)
