#!/usr/bin/env python3
"""status.py T1=done T2=blocked: each task in order-discount's tasks.json has that status."""
import json, sys
tasks = {t["id"]: t.get("status", "todo")
         for t in json.load(open("docs/features/order-discount/tasks.json"))["tasks"]}
want = dict(a.split("=") for a in sys.argv[1:])
bad = {k: tasks.get(k) for k, v in want.items() if tasks.get(k) != v}
sys.exit(f"want {want}, got {tasks}" if bad else 0)
