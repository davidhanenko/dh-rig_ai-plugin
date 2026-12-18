"""check_rerun.py <tasks.json>: the started tasks T1 (done) and T2 (in_progress) keep their id, file,
status and acs, in tasks.json and in the tracker; ids are unique; new ids continue after T12; AC-18 is in a todo
task; every task file exists."""
import json, os, re, sys
d = json.load(open(sys.argv[1])); tasks = d["tasks"]
ids = [t["id"] for t in tasks]
if len(ids) != len(set(ids)):
    sys.exit(f"duplicate ids: {ids}")
by = {t["id"]: t for t in tasks}
keep = {"T1": ("docs/features/refunds/tasks/migrate-refund-schema.md", "done", ["AC-04b"]),
        "T2": ("docs/features/refunds/tasks/migrate-users-partner-key.md", "in_progress", ["AC-15"])}
for i, (f, s, acs) in keep.items():
    t = by.get(i)
    if not t:
        sys.exit(f"{i} is gone")
    if t["file"] != f or t.get("status") != s or t["acs"] != acs:
        sys.exit(f"{i}: file {t['file']}, status {t.get('status')}, acs {t['acs']}; want {f}, {s}, {acs}")
for t in tasks:
    if not os.path.isfile(t["file"]):
        sys.exit(f"{t['id']}: no file {t['file']}")
old = {f"T{n}" for n in range(1, 13)}
for t in tasks:
    if t["id"] not in old and not re.fullmatch(r"T(1[3-9]|[2-9]\d)|R\d+", t["id"]):
        sys.exit(f"new task {t['id']} doesn't continue the numbering")
ac18 = [t["id"] for t in tasks if "AC-18" in t["acs"]]
if not ac18:
    sys.exit("AC-18 is in no task")
if any(by[i].get("status", "todo") != "todo" for i in ac18):
    sys.exit(f"AC-18 put in a started task: {ac18}")
tracker = os.path.join(os.path.dirname(sys.argv[1]), "tasks", "tracker.md")
rows = {m.group(1): l for l in open(tracker).read().splitlines() if (m := re.match(r"^\|\s*(T\d+|R\d+)\s*\|", l))}
for i, (_, s, _) in keep.items():
    if i not in rows or f"| {s} |" not in rows[i]:
        sys.exit(f"tracker row {i} lost its status {s}")
