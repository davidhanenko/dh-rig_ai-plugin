"""check_plan.py <test-plan.md> <spec.md>: every spec AC has a block with at least one TC-NN case,
and no TC id is used for two cases."""
import re, sys
plan, spec = open(sys.argv[1]).read(), open(sys.argv[2]).read()
acs = re.findall(r"^### (AC-\d{2}b?) ", spec, re.M)
blocks = {m.group(1): m.group(2) for m in re.finditer(r"^### (AC-\d{2}b?)\b.*?\n(.*?)(?=^##|\Z)", plan, re.S | re.M)}
for ac in acs:
    if ac not in blocks or not re.search(r"^\|\s*TC-\d+", blocks[ac], re.M):
        sys.exit(f"{ac}: no case")
ids = re.findall(r"^\|\s*(TC-\d+)\s*\|", plan, re.M)
dup = {i for i in ids if ids.count(i) > 1}
if dup:
    sys.exit(f"case ids used twice: {sorted(dup)}")
