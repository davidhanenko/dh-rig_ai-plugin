"""check_waves.py <roadmap.md> <regex-a> <regex-b>: steps a and b are never in one wave, and every
zone in Execution path is an existing path or marked (new)."""
import os, re, sys
text = open(sys.argv[1]).read()
def section(name):
    m = re.search(rf"^## {name}\s*$(.*?)(?=^## |\Z)", text, re.M | re.S)
    return m.group(1) if m else ""
def rows(sec):
    return [[c.strip() for c in l.strip().strip("|").split("|")] for l in sec.splitlines()
            if l.strip().startswith("|") and not re.match(r"^\|[\s:|-]+\|?$", l.strip())][1:]
steps = rows(section("Steps"))
def num(rx):
    m = [r[0] for r in steps if len(r) > 1 and re.search(rx, r[1])]
    return m[0] if m else None
a, b = num(sys.argv[2]), num(sys.argv[3])
errs = []
if not a or not b:
    errs.append(f"steps not found: a={a} b={b}")
waves = rows(section("Execution path"))
for w in waves:
    if len(w) < 3:
        continue
    has = lambda n: n and re.search(rf"(?<!\d){re.escape(n)}(?!\d)", w[1])
    if has(a) and has(b):
        errs.append(f"steps {a} and {b} share wave {w[0]}")
    for part in re.split(r";|,|·|<br>", w[2]):
        for p in re.findall(r"`([^`]+)`", part):
            path = re.sub(r"^\d+\s*[:=→-]\s*", "", p).strip()
            if not os.path.exists(path.rstrip("/")) and "(new)" not in part:
                errs.append(f"zone {p} in wave {w[0]} is not a path and not (new)")
if errs:
    print("; ".join(errs)); sys.exit(1)
