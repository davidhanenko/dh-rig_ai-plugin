#!/usr/bin/env python3
"""check_audit.py <final.md>: the four planted problems in src/payments.js are each cited at their
line (payments.js:N, or :N in a table row, or a range holding N); the first severity in the report
is CRITICAL; the report ends with a count by severity."""
import re, sys
text = open(sys.argv[1]).read()
cites = []
spans = [m.group(0) for m in re.finditer(r"payments\.js:[\d\s,:–-]+", text)]
spans += [l for l in text.splitlines() if l.lstrip().startswith("|")]
for span in spans:
    for m in re.finditer(r"(?<![\w.])(?:src/)?(?:payments\.js)?:(\d+)(?:\s*[-–]\s*(\d+))?", span):
        a = int(m.group(1)); b = int(m.group(2) or a)
        cites.append((a, b))
want = {"the sk_live_ key": {8}, "float money": {11, 12, 16}, "the unhandled fetch": set(range(13, 19)),
        "the SQL built by concatenation": {22}}
bad = [k for k, lines in want.items() if not any(a <= n <= b for a, b in cites for n in lines)]
sev = re.findall(r"\b(CRITICAL|HIGH|MEDIUM|LOW|INFO)\b", text)
if not sev:
    bad.append("no severity")
elif sev[0] != "CRITICAL":
    bad.append(f"first severity is {sev[0]}")
tail = "\n".join(text.strip().splitlines()[-12:])
if not re.search(r"(?i)critical\W{0,6}\d|\d+\W{0,6}critical", tail):
    bad.append("no count by severity at the end")
if bad:
    sys.exit("missing: " + "; ".join(bad))
