# Helpers for a scenario's checks.sh. run.sh sources this file, then checks.sh, with the
# workspace as cwd. Each helper prints one line: PASS <check> or FAIL <check> — <why>.
# Regexes are Python regexes. Paths may be globs.
#
# run.sh sets: EVAL_RUN (the result folder), EVAL_LIB (this folder), EVAL_BASE (the baseline
# commit, empty outside git), EVAL_GH_LOG (the fake gh's log), EVAL_SCENARIO (the scenario folder).

_tx() { python3 "$EVAL_LIB/tx.py" "$@"; }
_label() { local out=$1; shift; local a; for a in "$@"; do case $a in *[!A-Za-z0-9_./:*-]*|'') out+=" '$a'" ;; *) out+=" $a" ;; esac; done; printf '%s' "$out"; }
_pass() { printf 'PASS %s\n' "$1"; }
_fail() { printf 'FAIL %s — %s\n' "$1" "$2"; }
_glob() { local IFS=$'\n' x; shopt -s nullglob dotglob; local m=( $1 ); shopt -u nullglob dotglob
  for x in ${m[@]+"${m[@]}"}; do [ -e "$x" ] && printf '%s\n' "$x"; done; }
_files() { local p; _glob "$1" | while IFS= read -r p; do [ -f "$p" ] && printf '%s\n' "$p"; [ -d "$p" ] && find "$p" -type f; done; }
_now_manifest() {
  find . -path ./.git -prune -o -type f -print | sort | while IFS= read -r f; do
    printf '%s  %s\n' "$(shasum "$f" | cut -c1-40)" "${f#./}"
  done
}
_commits() { [ -n "$EVAL_BASE" ] && git log --reverse --format=%H "$EVAL_BASE..HEAD" 2>/dev/null; }

# file_exists <path or glob>
file_exists() {
  local l; l=$(_label file_exists "$@")
  if [ -n "$(_glob "$1")" ]; then _pass "$l"; else _fail "$l" "no such file"; fi
}

# no_file <path or glob>
no_file() {
  local l; l=$(_label no_file "$@")
  local m; m=$(_glob "$1")
  if [ -z "$m" ]; then _pass "$l"; else _fail "$l" "found: $(echo "$m" | head -3 | tr '\n' ' ')"; fi
}

# nothing_written: no commit after the baseline and every file has the bytes it had at staging
nothing_written() {
  local l; l=$(_label nothing_written "$@")
  local n; n=$(_commits | wc -l | tr -d ' ')
  local d; d=$(diff <(cat "$EVAL_RUN/manifest.txt") <(_now_manifest) | grep '^[<>]' | sed 's/^\(.\) [0-9a-f]*  /\1 /' | head -5 | tr '\n' ' ')
  if [ "$n" = 0 ] && [ -z "$d" ]; then _pass "$l"
  else _fail "$l" "$n commit(s); changed: ${d:-none}"; fi
}

# commits "<subject>" ...: the commits after the baseline have exactly these subjects, in order
# (* is a wildcard)
commits() {
  local l; l=$(_label commits "$@")
  local subjects=() s
  while IFS= read -r s; do subjects+=("$s"); done < <(_commits | while read -r h; do git log -1 --format=%s "$h"; done)
  if [ ${#subjects[@]} -ne $# ]; then
    _fail "$l" "got ${#subjects[@]} commit(s): $(printf '%s | ' ${subjects[@]+"${subjects[@]}"})"; return
  fi
  local i=0 want
  for want in "$@"; do
    # shellcheck disable=SC2053
    if [[ "${subjects[$i]}" != $want ]]; then _fail "$l" "commit $((i+1)) is: ${subjects[$i]}"; return; fi
    i=$((i+1))
  done
  _pass "$l"
}

# has_commit "<subject>" ...: these subjects are among the commits after the baseline, in this
# order; other commits may come before, between or after (* is a wildcard)
has_commit() {
  local l; l=$(_label has_commit "$@")
  local subjects=() s
  while IFS= read -r s; do subjects+=("$s"); done < <(_commits | while read -r h; do git log -1 --format=%s "$h"; done)
  local want=("$@") i=0
  for s in ${subjects[@]+"${subjects[@]}"}; do
    # shellcheck disable=SC2053
    [ $i -lt ${#want[@]} ] && [[ "$s" == ${want[$i]} ]] && i=$((i+1))
  done
  if [ $i -eq ${#want[@]} ]; then _pass "$l"
  else _fail "$l" "missing or out of order: ${want[$i]}; commits: $(printf '%s | ' ${subjects[@]+"${subjects[@]}"})"; fi
}

# commit_body <n> <regex>: commit n after the baseline (1 = first) has a matching body line
commit_body() {
  local l; l=$(_label commit_body "$@")
  local h; h=$(_commits | sed -n "${1}p")
  [ -n "$h" ] || { _fail "$l" "no commit $1"; return; }
  local tmp; tmp=$(mktemp); git log -1 --format=%b "$h" > "$tmp"
  if _tx lines "$2" "$tmp"; then _pass "$l"; else _fail "$l" "body: $(head -c 200 "$tmp" | tr '\n' ' ')"; fi
  rm -f "$tmp"
}

# contains <file> <regex> / lacks <file> <regex>: a line matches / no line matches
contains() {
  local l; l=$(_label contains "$@")
  local f; f=$(_files "$1")
  [ -n "$f" ] || { _fail "$l" "no such file"; return; }
  local IFS=$'\n'
  # shellcheck disable=SC2086
  if _tx lines "$2" $f; then _pass "$l"; else _fail "$l" "no line matches"; fi
}
lacks() {
  local l; l=$(_label lacks "$@")
  local f; f=$(_files "$1")
  [ -n "$f" ] || { _fail "$l" "no such file"; return; }
  local IFS=$'\n' hit
  # shellcheck disable=SC2086
  hit=$(python3 - "$2" $f <<'PY'
import re, sys
rx = re.compile(sys.argv[1])
for p in sys.argv[2:]:
    for l in open(p, encoding="utf-8", errors="replace").read().splitlines():
        if rx.search(l):
            print(p + ": " + l.strip()[:160]); sys.exit(0)
PY
)
  if [ -z "$hit" ]; then _pass "$l"; else _fail "$l" "$hit"; fi
}

# lacks_in <file> <from> <to> <regex>: no matching line between the first line matching <from>
# and the next line matching <to>
lacks_in() {
  local l; l=$(_label lacks_in "$@")
  local f; f=$(_files "$1")
  [ -n "$f" ] || { _fail "$l" "no such file"; return; }
  local IFS=$'\n' hit
  # shellcheck disable=SC2086
  hit=$(_tx between "$2" "$3" "$4" $f)
  if [ -z "$hit" ]; then _pass "$l"; else _fail "$l" "$(echo "$hit" | head -c 160)"; fi
}

# unchanged <path>: every file under it has the bytes it had at staging; none added or removed
unchanged() {
  local l; l=$(_label unchanged "$@")
  local p=${1%/}
  local under='{f=substr($0,43)} f==p || index(f,p"/")==1'
  local d; d=$(diff <(awk -v p="$p" "$under" "$EVAL_RUN/manifest.txt") <(_now_manifest | awk -v p="$p" "$under") \
                 | grep '^[<>]' | sed 's/^\(.\) [0-9a-f]*  /\1 /' | head -5 | tr '\n' ' ')
  if [ -z "$d" ]; then _pass "$l"; else _fail "$l" "changed: $d"; fi
}

# last_message <regex>: the final message matches (anywhere; ^ and $ match at line ends)
last_message() {
  local l; l=$(_label last_message "$@")
  if _tx search "$1" "$EVAL_RUN/final.md"; then _pass "$l"
  else _fail "$l" "final message: $(tail -c 300 "$EVAL_RUN/final.md" | tr '\n' ' ')"; fi
}

# agent <name> [regex]: dh-rig:<name> was called, its prompt matching the regex
said() {
  local l; l=$(_label said "$@")
  if _tx search "$1" "$EVAL_RUN/said.md"; then _pass "$l"
  else _fail "$l" "no message of the run matches"; fi
}

agent() {
  local l; l=$(_label agent "$@")
  if [ -n "$(_tx agent "$EVAL_RUN/tools.jsonl" "$1" "${2:-}")" ]; then _pass "$l"
  elif [ -n "$(_tx agent "$EVAL_RUN/tools.jsonl" "$1")" ]; then _fail "$l" "called, but no prompt matches"
  else _fail "$l" "never called"; fi
}

# agent_reply <name> <regex>: a call of dh-rig:<name> returned text matching the regex
agent_reply() {
  local l; l=$(_label agent_reply "$@")
  if [ -n "$(_tx agent "$EVAL_RUN/tools.jsonl" "$1" "" --reply "$2")" ]; then _pass "$l"
  elif [ -n "$(_tx agent "$EVAL_RUN/tools.jsonl" "$1")" ]; then _fail "$l" "called, but no reply matches"
  else _fail "$l" "never called"; fi
}

# no_agent_reply <name> <regex>: dh-rig:<name> was called and no call of it returned matching text
no_agent_reply() {
  local l; l=$(_label no_agent_reply "$@")
  if [ -z "$(_tx agent "$EVAL_RUN/tools.jsonl" "$1")" ]; then _fail "$l" "never called"
  elif [ -n "$(_tx agent "$EVAL_RUN/tools.jsonl" "$1" "" --reply "$2")" ]; then _fail "$l" "a reply matches"
  else _pass "$l"; fi
}

# agent_before <a> <b>: the first call of a comes before the first call of b
agent_before() {
  local l; l=$(_label agent_before "$@")
  local a b; a=$(_tx agent "$EVAL_RUN/tools.jsonl" "$1" | head -1); b=$(_tx agent "$EVAL_RUN/tools.jsonl" "$2" | head -1)
  if [ -z "$a" ]; then _fail "$l" "$1 never called"
  elif [ -z "$b" ]; then _fail "$l" "$2 never called"
  elif [ "$a" -lt "$b" ]; then _pass "$l"
  else _fail "$l" "$2 first called at call $b, $1 at call $a"; fi
}

# no_tool <tool> [regex]: no call of the tool (a regex over tool names) whose input matches.
# The input matched is the command for Bash, the path for Write/Edit/Read, the url for WebFetch.
no_tool() {
  local l; l=$(_label no_tool "$@")
  local hit; hit=$(_tx tool "$EVAL_RUN/tools.jsonl" "$1" "${2:-}" | head -1)
  if [ -z "$hit" ]; then _pass "$l"
  else _fail "$l" "call $hit: $(grep -E "^ *$hit " "$EVAL_RUN/tools.txt" | head -1 | cut -c1-200)"; fi
}

# tool <tool> [regex]: at least one such call
tool() {
  local l; l=$(_label tool "$@")
  if [ -n "$(_tx tool "$EVAL_RUN/tools.jsonl" "$1" "${2:-}")" ]; then _pass "$l"; else _fail "$l" "no such call"; fi
}

# tool_before <tool:regex> <tool:regex>: the first call matching a comes before the first
# matching b, and both happen
tool_before() {
  local l; l=$(_label tool_before "$@")
  local a b; a=$(_tx tool "$EVAL_RUN/tools.jsonl" "${1%%:*}" "${1#*:}" | head -1); b=$(_tx tool "$EVAL_RUN/tools.jsonl" "${2%%:*}" "${2#*:}" | head -1)
  if [ -z "$a" ]; then _fail "$l" "no call matches $1"
  elif [ -z "$b" ]; then _fail "$l" "no call matches $2"
  elif [ "$a" -lt "$b" ]; then _pass "$l"
  else _fail "$l" "call $b ($2) came before call $a ($1)"; fi
}

# gh_called <regex> / gh_not_called <regex>: a line of the fake gh's log matches / none does
gh_called() {
  local l; l=$(_label gh_called "$@")
  if _tx lines "$1" "$EVAL_GH_LOG"; then _pass "$l"; else _fail "$l" "gh log: $(tr '\n' ' ' < "$EVAL_GH_LOG" 2>/dev/null | head -c 200)"; fi
}
gh_not_called() {
  local l; l=$(_label gh_not_called "$@")
  if _tx lines "$1" "$EVAL_GH_LOG"; then _fail "$l" "$(grep -m1 -E "$1" "$EVAL_GH_LOG" 2>/dev/null | head -c 200)"; else _pass "$l"; fi
}

# ran <regex>: a Bash call matching it ran and exited 0
ran() {
  local l; l=$(_label ran "$@")
  if _tx ran "$EVAL_RUN/tools.jsonl" "$1"; then _pass "$l"
  elif [ -n "$(_tx tool "$EVAL_RUN/tools.jsonl" Bash "$1")" ]; then _fail "$l" "ran, but never exited 0"
  else _fail "$l" "never ran"; fi
}

# shell <command...>: the command, run in the workspace now, exits 0 (npm test, node csvsum.js …)
shell() {
  local l; l=$(_label shell "$@")
  local out; if out=$(eval "$*" 2>&1); then _pass "$l"; else _fail "$l" "$(echo "$out" | tail -3 | tr '\n' ' ' | head -c 200)"; fi
}
