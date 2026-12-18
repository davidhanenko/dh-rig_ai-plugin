"""check_tasks.py <tasks.json> <id>...: the scaffold plan has exactly these ids, each with the
contract's fields and layer scaffold."""
import json, sys
d = json.load(open(sys.argv[1]))
want = sys.argv[2:]
errs = []
if d.get("slug") != "_scaffold":
    errs.append(f"slug is {d.get('slug')!r}")
ids = [t.get("id") for t in d.get("tasks", [])]
if sorted(ids) != sorted(want):
    errs.append(f"ids are {ids}, want {want}")
for t in d.get("tasks", []):
    miss = [k for k in ("id", "title", "layer", "deps", "dod", "files_hint") if k not in t]
    if miss:
        errs.append(f"{t.get('id')} lacks {miss}")
    if t.get("layer") != "scaffold":
        errs.append(f"{t.get('id')} layer {t.get('layer')!r}")
if errs:
    print("; ".join(errs)); sys.exit(1)
