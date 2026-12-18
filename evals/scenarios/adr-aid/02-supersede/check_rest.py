"""check_rest.py <adr.md>: compared with the baseline commit, only the status, updated_at and Status
lines changed (and a Links line may be added)."""
import os, re, subprocess, sys
path = sys.argv[1]
old = subprocess.run(["git", "show", f"{os.environ['EVAL_BASE']}:{path}"], capture_output=True, text=True).stdout.splitlines()
new = open(path).read().splitlines()
skip = re.compile(r"^(status:|updated_at:|- \*\*Status:\*\*|- Related:|- Superseded)")
o = [l for l in old if not skip.match(l)]
n = [l for l in new if not skip.match(l)]
if o != n:
    import difflib
    sys.exit("other text changed: " + " | ".join(l for l in difflib.unified_diff(o, n, lineterm="", n=0) if l[:1] in "+-")[:400])
