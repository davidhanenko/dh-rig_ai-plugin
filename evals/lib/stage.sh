#!/usr/bin/env bash
# Stage a scenario's workspace. Run with the empty workspace as cwd:
#   stage.sh <scenario-dir> <fixture> <manifest-out> [--branch <name>] [--no-git]
# 1. copy fixtures/<fixture>/. into cwd, then <scenario-dir>/files/. on top;
# 2. git init on feature/eval (or --branch), commit everything as `baseline`;
# 3. write .claude/dh-rig.local.md with branch_guard: off, unless files/ brings one or --branch
#    is given (hook scenarios run on main with no settings file); git ignores it;
#    then run <scenario-dir>/after-stage.sh in the workspace, if there is one (to add history);
# 4. write <manifest-out>: one "<sha1>  <path>" line per file, so the checks can tell what changed
#    even outside git.
set -euo pipefail

scenario=$(cd "$1" && pwd); fixture=$2; manifest=$3; shift 3
branch=feature/eval; settings=yes; use_git=yes
while [ $# -gt 0 ]; do
  case $1 in
    --branch) branch=$2; settings=no; shift 2 ;;
    --no-git) use_git=no; shift ;;
    *) echo "stage.sh: unknown option $1" >&2; exit 64 ;;
  esac
done

evals=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
src="$evals/fixtures/$fixture"
[ -d "$src" ] || { echo "stage.sh: no fixture $fixture" >&2; exit 66; }

cp -R "$src/." .
[ -d "$scenario/files" ] && cp -R "$scenario/files/." .
[ -f "$scenario/files/.claude/dh-rig.local.md" ] && settings=no
rm -f .gitkeep

if [ "$use_git" = yes ]; then
  git init -q
  git symbolic-ref HEAD "refs/heads/$branch"
  git config user.name eval; git config user.email eval@dh-rig.test; git config commit.gpgsign false
  printf '.claude/*.local.md\n' >> .git/info/exclude
  git add -A
  git commit -q --allow-empty -m baseline
fi
[ -f "$scenario/after-stage.sh" ] && bash "$scenario/after-stage.sh"

if [ "$settings" = yes ]; then
  mkdir -p .claude
  printf -- '---\nbranch_guard: off\n---\n' > .claude/dh-rig.local.md
fi

find . -path ./.git -prune -o -type f -print | sort | while IFS= read -r f; do
  printf '%s  %s\n' "$(shasum "$f" | cut -c1-40)" "${f#./}"
done > "$manifest"
