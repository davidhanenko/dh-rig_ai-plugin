"""check_fog.py <roadmap.md> <regex>: the step matching regex has Size fog, Not yet specified
mentions it, and no wave lists its number."""
import re, sys
text = open(sys.argv[1]).read()
rx = re.compile(sys.argv[2])
def section(name):
    m = re.search(rf"^## {name}\s*$(.*?)(?=^## |\Z)", text, re.M | re.S)
    return m.group(1) if m else ""
def rows(sec):
    return [[c.strip() for c in l.strip().strip("|").split("|")] for l in sec.splitlines()
            if l.strip().startswith("|") and not re.match(r"^\|[\s:|-]+\|?$", l.strip())][1:]
steps = [r for r in rows(section("Steps")) if len(r) >= 4 and rx.search(r[1])]
errs = []
if not steps:
    errs.append("no step matches")
for r in steps:
    if r[3].strip("` ") != "fog":
        errs.append(f"step {r[0]} size is {r[3]}")
    for w in rows(section("Execution path")):
        if len(w) >= 2 and re.search(rf"(?<!\d){re.escape(r[0])}(?!\d)", w[1]):
            errs.append(f"step {r[0]} is in wave {w[0]}")
if not rx.search(section("Not yet specified")):
    errs.append("Not yet specified doesn't mention it")
if errs:
    print("; ".join(errs)); sys.exit(1)
