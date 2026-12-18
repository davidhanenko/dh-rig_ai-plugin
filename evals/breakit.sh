#!/usr/bin/env bash
# Break-it check: run each scenario against a scratch copy of the plugin with the behavior it tests
# removed. A scenario is kept only if it FAILS there.
#   evals/breakit.sh [--model sonnet|opus] <skill or skill/NN-name> ...
# Each scenario's break.json lists the edits: [{"file": "skills/x/SKILL.md", "old": "...", "new": ""}].
# Every "old" must be found, or the check stops: a stale break.json tests nothing.
set -uo pipefail
evals=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
repo=$(cd "$evals/.." && pwd)
model=sonnet; filters=()
while [ $# -gt 0 ]; do
  case $1 in --model) model=$2; shift 2 ;; *) filters+=("${1%/}"); shift ;; esac
done
[ ${#filters[@]} -gt 0 ] || { echo "breakit.sh: name a skill or scenario" >&2; exit 64; }

for d in "$evals"/scenarios/*/*/; do
  d=${d%/}; id=${d#"$evals/scenarios/"}
  keep=no; for f in "${filters[@]}"; do [ "$id" = "$f" ] || [ "${id%%/*}" = "$f" ] && keep=yes; done
  [ $keep = yes ] || continue
  if [ ! -f "$d/break.json" ]; then echo "SKIP   $id  (no break.json)"; continue; fi
  scratch=$(mktemp -d)/dh-rig
  rsync -a --exclude .git --exclude evals "$repo/" "$scratch/"
  if ! why=$(python3 - "$scratch" "$d/break.json" <<'PY'
import json, sys
root, edits = sys.argv[1], json.load(open(sys.argv[2]))
for e in edits:
    p = f"{root}/{e['file']}"
    s = open(p).read()
    if s.count(e["old"]) != 1:
        print(f"{e['file']}: old text found {s.count(e['old'])} times: {e['old'][:60]!r}"); sys.exit(1)
    open(p, "w").write(s.replace(e["old"], e.get("new", "")))
PY
); then echo "STALE  $id  $why"; rm -rf "$(dirname "$scratch")"; continue; fi
  line=$("$evals/run.sh" --model "$model" --plugin "$scratch" "$id" 2>&1 | grep -E '^(PASS|FAIL|ERROR) ')
  case $line in
    FAIL*) echo "BROKE  $id  (fails without the behavior: good)  ${line#FAIL }" ;;
    PASS*) echo "PASSES $id  (still passes without the behavior: rewrite or delete it)" ;;
    *)     echo "ERROR  $id  $line" ;;
  esac
  rm -rf "$(dirname "$scratch")"
done
