#!/usr/bin/env bash
# PreToolUse hook: guard `git commit` on a protected branch.
# Settings in .claude/dh-rig.local.md (frontmatter):
#   branch_guard: block | suggest | off   (default block)
#     block   → the commit is blocked (exit 2; stderr is fed back to Claude)
#     suggest → the commit runs; Claude is told to suggest a feature branch
#     off     → no check
#   protected_branches: [main, master]    (default main, master)

set -euo pipefail

input=$(cat)

cmd=$(printf '%s' "$input" | python3 -c "import sys, json; d = json.load(sys.stdin); print(d.get('tool_input', {}).get('command', ''))" 2>/dev/null || true)

# Only inspect git commit invocations. Tolerate leading whitespace, env vars, and `git -C <path>`.
if grep -qE '(^|[;&|`(])[[:space:]]*git([[:space:]]+-[CcP][[:space:]]*[^[:space:]]+)*[[:space:]]+commit([[:space:]]|$)' <<<"$cmd"; then
  # The settings live at the git root, also when Claude Code was started in a subfolder.
  root=$(git -C "${CLAUDE_PROJECT_DIR:-.}" rev-parse --show-toplevel 2>/dev/null || echo "${CLAUDE_PROJECT_DIR:-.}")
  branch=$(git -C "$root" branch --show-current 2>/dev/null || echo "")
  [ -n "$branch" ] || exit 0

  # Prints: <mode> <protected branch>...
  settings=$(python3 - "$root/.claude/dh-rig.local.md" <<'PY' 2>/dev/null || echo "block main master"
import re, sys
mode, names = "block", ["main", "master"]
try:
    lines = open(sys.argv[1]).read().splitlines()
except OSError:
    lines = []
# Read the YAML frontmatter only; the body explains the keys in prose.
if lines and lines[0].strip() == "---":
    lines = lines[1:]
    if "---" in [l.strip() for l in lines]:
        lines = lines[:[l.strip() for l in lines].index("---")]
for line in lines:
    m = re.match(r"\s*branch_guard\s*:\s*['\"]?(block|suggest|off)\b", line)
    if m:
        mode = m.group(1)
    m = re.match(r"\s*protected_branches\s*:\s*\[([^\]]*)\]", line)
    if m:
        names = [n.strip().strip("'\"") for n in m.group(1).split(",") if n.strip()]
print(" ".join([mode] + names))
PY
)
  mode=${settings%% *}
  protected=" ${settings#* } "
  [ "$mode" = "$settings" ] && protected=" "

  case "$mode" in
    off) exit 0 ;;
  esac

  if grep -qF " $branch " <<<"$protected"; then
    if [ "$mode" = "suggest" ]; then
      msg="Committing on protected branch '$branch' (branch_guard: suggest). Suggest the user move this work to a feature branch (git checkout -b <name>)."
      python3 -c 'import json, sys; print(json.dumps({"hookSpecificOutput": {"hookEventName": "PreToolUse", "additionalContext": sys.argv[1]}}))' "$msg"
      exit 0
    fi
    echo "BLOCKED: refusing to commit on protected branch '$branch' (branch_guard: block). Create a feature branch (git checkout -b <name>) first, or ask the user to confirm explicitly." >&2
    exit 2
  fi
fi

exit 0
