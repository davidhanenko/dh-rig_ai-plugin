"""check_cites.py <design-system.md> <component>...: the Component inventory table has a row for
each named component, and every row's Source cites path:line."""
import re, sys
text = open(sys.argv[1]).read()
m = re.search(r"^## Component inventory\n(.*?)(?=^## |\Z)", text, re.S | re.M)
if not m:
    sys.exit("no Component inventory section")
rows = [l for l in m.group(1).splitlines() if l.startswith("|") and not re.match(r"^\|\s*:?-", l)][1:]
if not rows:
    sys.exit("no inventory rows")
for r in rows:
    if not re.search(r"[\w./-]+\.\w+:\d+", r):
        sys.exit(f"row without file:line: {r}")
for c in sys.argv[2:]:
    if not any(re.search(rf"\b{c}\b", r) for r in rows):
        sys.exit(f"no row for {c}")
