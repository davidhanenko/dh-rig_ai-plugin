"""check_serves.py <openapi.yaml> <spec.md>: every operation has x-serves naming at least one AC,
and every id in x-serves exists in the spec."""
import re, sys
y, spec = open(sys.argv[1]).read(), open(sys.argv[2]).read()
ids = set(re.findall(r"^### ((?:AC|US)-\d{2}b?)\b", spec, re.M))
ops = re.findall(r"^\s+(get|post|put|patch|delete):\s*$", y, re.M)
serves = re.findall(r"x-serves:\s*\[([^\]]*)\]", y)
if not ops:
    sys.exit("no operations")
if len(serves) < len(ops):
    sys.exit(f"{len(ops)} operations, {len(serves)} x-serves")
for s in serves:
    got = [x.strip().strip("'\"") for x in s.split(",") if x.strip()]
    if not any(g.startswith("AC-") for g in got):
        sys.exit(f"x-serves without an AC: [{s}]")
    for g in got:
        if g not in ids:
            sys.exit(f"x-serves names {g}, not in the spec")
