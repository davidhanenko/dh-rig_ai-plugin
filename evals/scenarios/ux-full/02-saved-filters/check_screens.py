"""check_screens.py <screens.md> <AC>...: each AC is in the AC coverage table, and the Not in the
UI section names US-04."""
import re, sys
t = open(sys.argv[1]).read()
def section(name):
    m = re.search(rf"^## {name}\n(.*?)(?=^## |\Z)", t, re.S | re.M)
    return m.group(1) if m else None
cov = section("AC coverage")
if cov is None:
    sys.exit("no AC coverage section")
for ac in sys.argv[2:]:
    if not re.search(rf"^\|\s*{ac}\b", cov, re.M):
        sys.exit(f"{ac} not in the AC coverage table")
nui = section("Not in the UI")
if nui is None or "US-04" not in nui:
    sys.exit("US-04 not under Not in the UI")
