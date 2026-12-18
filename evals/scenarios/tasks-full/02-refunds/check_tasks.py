"""check_tasks.py <tasks.json> <spec.md>: the format; every AC in some task; deps acyclic and real;
every file exists, holds its ACs' Then lines word for word, and never says "see the spec"; tracker all todo."""
import json, os, re, sys
d = json.load(open(sys.argv[1])); spec = open(sys.argv[2]).read()
tasks = d["tasks"]; ids = {t["id"] for t in tasks}
need = {"id", "title", "layer", "deps", "acs", "dod", "files_hint", "file", "status"}
thens = {m.group(1): m.group(2).strip() for m in re.finditer(r"^### (AC-\d{2}b?) .*?\n.*?^\*\*Then\*\* ([^\n]*)$", spec, re.S | re.M)}
for t in tasks:
    miss = need - set(t)
    if miss:
        sys.exit(f"{t.get('id')}: missing {sorted(miss)}")
    if t["status"] != "todo":
        sys.exit(f"{t['id']}: status {t['status']}")
    for dep in t["deps"]:
        if dep not in ids:
            sys.exit(f"{t['id']}: dep {dep} is no task")
    if not os.path.isfile(t["file"]):
        sys.exit(f"{t['id']}: no file {t['file']}")
    body = open(t["file"]).read()
    if re.search(r"(?i)see (the )?spec", body):
        sys.exit(f"{t['id']}: says see the spec")
    flat = " ".join(body.split())
    for ac in t["acs"]:
        if ac in thens and " ".join(thens[ac].split()) not in flat:
            sys.exit(f"{t['id']}: {ac} not quoted word for word")
covered = {a for t in tasks for a in t["acs"]}
missing = set(thens) - covered
if missing:
    sys.exit(f"ACs in no task: {sorted(missing)}")
graph = {t["id"]: t["deps"] for t in tasks}
state = {}
def visit(n):
    if state.get(n) == 1:
        sys.exit(f"dependency cycle through {n}")
    if state.get(n) == 2:
        return
    state[n] = 1
    for m in graph[n]:
        visit(m)
    state[n] = 2
for n in graph:
    visit(n)
tracker = os.path.join(os.path.dirname(sys.argv[1]), "tasks", "tracker.md")
rows = [l for l in open(tracker).read().splitlines() if re.match(r"^\|\s*T\d+", l)]
if len(rows) != len(tasks) or any("todo" not in r for r in rows):
    sys.exit("tracker rows are not one per task, all todo")
