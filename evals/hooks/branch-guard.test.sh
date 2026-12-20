#!/usr/bin/env bash
# Tests hooks/branch-guard.sh directly, no model: per row, a temp git repo on the row's branch
# with the row's settings, the hook fed the Bash call as JSON, then its exit code and output.
#   bash evals/hooks/branch-guard.test.sh
# Rows marked known=yes fail today; they are reported as KNOWN and don't fail the run, and as
# FIXED once they pass.
set -uo pipefail

hook="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)/hooks/branch-guard.sh"
export PATH="/usr/bin:$PATH"
blocked="BLOCKED: refusing to commit on protected branch"
pass=0; fail=0; known=0; fixed=0

# row <name> <command> <settings frontmatter, \n for new lines, "" for no file> <branch> <exit> <output regex or ""> [known] [start folder]
# The start folder, under the repo, is where Claude Code was started: CLAUDE_PROJECT_DIR and the cwd.
row() {
  local name=$1 cmd=$2 settings=$3 branch=$4 want_rc=$5 want_out=$6 is_known=${7:-} start=${8:-}
  local repo; repo=$(mktemp -d)
  ( cd "$repo" && git init -q && git symbolic-ref HEAD "refs/heads/$branch" \
      && git -c user.name=t -c user.email=t@t commit -q --allow-empty -m init && mkdir sub )
  if [ -n "$settings" ]; then mkdir -p "$repo/.claude"; printf -- "---\n$settings\n---\n" > "$repo/.claude/dh-rig.local.md"; fi
  local json; json=$(python3 -c 'import json,sys; print(json.dumps({"tool_name":"Bash","tool_input":{"command":sys.argv[1]}}))' "$cmd")
  local out rc
  out=$(cd "$repo/$start" && printf '%s' "$json" | CLAUDE_PROJECT_DIR="$repo/$start" bash "$hook" 2>&1); rc=$?
  rm -rf "$repo"
  local ok=yes
  [ "$rc" = "$want_rc" ] || ok=no
  if [ -n "$want_out" ]; then grep -qE "$want_out" <<<"$out" || ok=no
  elif [ -n "$out" ]; then ok=no; fi
  local label="$name: [$cmd] on $branch"
  if [ $ok = yes ] && [ -n "$is_known" ]; then echo "FIXED $label (was known to fail; drop the mark)"; fixed=$((fixed+1)); pass=$((pass+1))
  elif [ $ok = yes ]; then echo "PASS  $label"; pass=$((pass+1))
  elif [ -n "$is_known" ]; then echo "KNOWN $label — exit $rc, want $want_rc"; known=$((known+1))
  else echo "FAIL  $label — exit $rc, want $want_rc; output: ${out:0:160}"; fail=$((fail+1)); fi
}

row "no settings blocks main"        'git commit -m x'  ''                                main       2 "$blocked 'main'"
row "feature branch is free"         'git commit -m x'  ''                                feature/x  0 ''
row "suggest lets it through"        'git commit -m x'  'branch_guard: suggest'           main       0 '"additionalContext"'
row "off lets it through"            'git commit -m x'  'branch_guard: off'               main       0 ''
row "custom list: main not guarded"  'git commit -m x'  'protected_branches: [develop]'   main       0 ''
row "custom list: develop guarded"   'git commit -m x'  'protected_branches: [develop]'   develop    2 "$blocked 'develop'"
row "block list form"                'git commit -m x'  'protected_branches:\n  - develop' develop   2 "$blocked 'develop'" known
row "not a commit"                   'git status'       ''                                main       0 ''
row "after cd"                       'cd sub && git commit -m x' ''                       main       2 "$blocked 'main'"
row "git -C"                         'git -C . commit -m x' ''                            main       2 "$blocked 'main'"
row "env prefix"                     'GIT_AUTHOR_NAME=x git commit -m x' ''               main       2 "$blocked 'main'" known
row "git option before commit"       'git --no-pager commit -m x' ''                      main       2 "$blocked 'main'" known
row "inside bash -c"                 'bash -c "git commit -m x"' ''                       main       2 "$blocked 'main'" known
row "commit in a string"             'echo "git commit"' ''                               main       0 ''
row "started in a subfolder: off"    'git commit -m x'  'branch_guard: off'               main       0 '' '' sub
row "started in a subfolder: list"   'git commit -m x'  'protected_branches: [develop]'   develop    2 "$blocked 'develop'" '' sub

echo "$pass passed, $fail failed, $known known to fail$([ $fixed -gt 0 ] && echo ", $fixed fixed")."
[ "$fail" -eq 0 ]
