#!/usr/bin/env bash
# Run dh-rig eval scenarios.
#   evals/run.sh [--model sonnet|opus] [--runs N] [--plugin <dir>] [--no-judge] [filter ...]
# A filter is a skill (spec-full) or a scenario (spec-full/01-refunds); none means all.
# Each run: stage a workspace from the fixture, run claude -p with the plugin, extract the
# transcript, run checks.sh, ask the other model to grade rubric.md, save everything under
# results/<time>-<model>/<skill>-<NN-name>/.
set -uo pipefail

evals=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
plugin=$(cd "$evals/.." && pwd)
model=sonnet; runs=1; judge=yes; filters=()
while [ $# -gt 0 ]; do
  case $1 in
    --model) model=$2; shift 2 ;;
    --runs) runs=$2; shift 2 ;;
    --plugin) plugin=$(cd "$2" && pwd); shift 2 ;;
    --no-judge) judge=no; shift ;;
    -h|--help) sed -n '2,7p' "$0"; exit 0 ;;
    -*) echo "run.sh: unknown option $1" >&2; exit 64 ;;
    *) filters+=("${1%/}"); shift ;;
  esac
done
case $model in sonnet) judge_model=opus ;; opus) judge_model=sonnet ;; *) judge_model=opus ;; esac

# Scenarios to run
scenarios=()
for d in "$evals"/scenarios/*/*/; do
  d=${d%/}; id=${d#"$evals/scenarios/"}
  [ -f "$d/prompt.txt" ] || continue
  if [ ${#filters[@]} -gt 0 ]; then
    keep=no
    for f in "${filters[@]}"; do [ "$id" = "$f" ] || [ "${id%%/*}" = "$f" ] && keep=yes; done
    [ $keep = yes ] || continue
  fi
  scenarios+=("$id")
done
[ ${#scenarios[@]} -gt 0 ] || { echo "run.sh: no scenario matches" >&2; exit 66; }

out="$evals/results/$(date +%Y%m%d-%H%M%S)-$model-$$"
mkdir -p "$out"
summary="$out/summary.md"
{
  echo "# $(date '+%Y-%m-%d %H:%M') · model $model · judge $([ $judge = yes ] && echo "$judge_model" || echo off) · plugin $plugin"
  echo
  echo "| Scenario | Result | Failed | Turns | Seconds |"
  echo "|---|---|---|---|---|"
} > "$summary"

# Run Claude without the variables of the session that may have started run.sh
# and with no cap on waiting for background subagents: the scenario's own timeout bounds the run.
# Scheduling tools are off (--disallowedTools below): a wakeup the model schedules while it waits
# for a subagent keeps claude -p alive long after the run's final answer.
clean_env=(env -u CLAUDECODE -u CLAUDE_CODE_ENTRYPOINT -u CLAUDE_CODE_SESSION_ID
           -u CLAUDE_CODE_CHILD_SESSION -u CLAUDE_PID -u CLAUDE_CODE_SSE_PORT
           CLAUDE_CODE_PRINT_BG_WAIT_CEILING_MS=0)
no_global_plugin='{"enabledPlugins":{"dh-rig@dh-rig":false}}'
# Allowed outright. Everything else that would prompt goes to lib/approve.py, which plays the person
# at the keyboard: it approves what stays inside the workspace, denies the rest, and logs each
# answer to permissions.log. No bare Write/Edit here: that would allow writing anywhere.
base_tools=(Read Glob Grep Skill Agent TodoWrite
            "Bash(git:*)" "Bash(npm:*)" "Bash(node:*)" "Bash(ls:*)" "Bash(mkdir:*)" "Bash(date:*)")
approver="{\"mcpServers\":{\"eval\":{\"command\":\"python3\",\"args\":[\"$evals/lib/approve.py\"]}}}"

setting() { sed -n "s/^$1=//p" "$2/setup" 2>/dev/null | tail -1; }

# changed_files <manifest>: paths added or changed since staging, run in the workspace
changed_files() {
  find . -path ./.git -prune -o -type f -print | sort | while IFS= read -r f; do
    printf '%s  %s\n' "$(shasum "$f" | cut -c1-40)" "${f#./}"
  done | comm -13 "$1" - | cut -c43-
}

judge_prompt() {  # judge_prompt <scenario-dir> <result-dir> <base>, run in the workspace
  local sc=$1 res=$2 base=$3 f
  cat "$evals/judge.md"
  printf '\n\n## Rubric\n\n'; cat "$sc/rubric.md"
  printf '\n\n## Prompt the skill was given\n\n```\n'; cat "$sc/prompt.txt"; printf '\n```\n'
  printf '\n## File tree after the run\n\n```\n'; find . -path ./.git -prune -o -type f -print | sed 's|^\./||' | sort; printf '```\n'
  if [ -n "$base" ]; then
    printf '\n## Commits after the baseline\n\n```\n'; git log --reverse --format='%h %s%n%b' "$base..HEAD"; printf '```\n'
  fi
  printf '\n## Files removed since staging\n\n```\n'
  cut -c43- "$res/manifest.txt" | while IFS= read -r f; do [ -e "$f" ] || echo "$f"; done; printf '```\n'
  printf '\n## Files added or changed since staging, whole\n'
  changed_files "$res/manifest.txt" | while IFS= read -r f; do
    printf '\n### %s\n\n```\n' "$f"
    if file -b --mime "$f" | grep -q 'charset=binary'; then echo "(binary)"; else head -c 60000 "$f"; fi
    printf '\n```\n'
  done
  printf '\n## Other files in the workspace, unchanged (for checking citations)\n'
  local budget=150000 size
  cut -c43- "$res/manifest.txt" | while IFS= read -r f; do
    [ -f "$f" ] || continue
    changed_files "$res/manifest.txt" | grep -qxF "$f" && continue
    file -b --mime "$f" | grep -q 'charset=binary' && continue
    size=$(wc -c < "$f"); [ "$size" -gt 20000 ] && continue
    budget=$((budget - size)); [ "$budget" -lt 0 ] && break
    printf '\n### %s\n\n```\n' "$f"; cat -n "$f"; printf '\n```\n'
  done
  printf '\n## Tool calls\n\n```\n'; head -c 60000 "$res/tools.txt"; printf '```\n'
  if [ -s "$res/gh.log" ]; then  # the fake gh's log, each call's arguments in full
    printf '\n## gh calls, arguments in full\n\n```\n'
    while IFS= read -r line; do
      ( eval "set -- ${line#gh }" 2>/dev/null && { printf 'gh'; for a in "$@"; do printf ' «%s»' "$a"; done; printf '\n'; } )
    done < "$res/gh.log" | head -c 30000
    printf '```\n'
  fi
  if [ -s "$res/gh.log.bodies" ]; then  # each --body-file the fake gh got, whole
    printf '\n## Body files given to gh, in full\n\n```\n'; head -c 30000 "$res/gh.log.bodies"; printf '\n```\n'
  fi
  python3 - "$res/tools.jsonl" <<'PY'  # each dh-rig agent's reply in full: tools.txt shows only its prompt
import json, sys
out = []
for line in open(sys.argv[1]):
    c = json.loads(line)
    if c["name"] in ("Agent", "Task") and c.get("output"):
        out.append(f"### {c['input'].get('subagent_type', '')} (call {c['i']})\n\n```\n{c['output'][:30000]}\n```\n")
if out:
    print("\n## Agent replies, in full\n")
    print("\n".join(out))
PY
  printf '\n## Final message\n\n```\n'; cat "$res/final.md"; printf '\n```\n'
}

total=0; passed=0; errors=0
for id in "${scenarios[@]}"; do
  sc="$evals/scenarios/$id"
  fixture=$(setting fixture "$sc"); max_turns=$(setting max_turns "$sc"); secs=$(setting timeout "$sc")
  branch=$(setting branch "$sc"); extra=$(setting tools "$sc"); use_git=$(setting git "$sc")
  : "${fixture:=node-app}" "${max_turns:=40}" "${secs:=900}"
  for r in $(seq 1 "$runs"); do
    name="${id/\//-}"; [ "$runs" -gt 1 ] && name="$name-r$r"
    res="$out/$name"; mkdir -p "$res"
    tmp=$(mktemp -d); ws="$tmp/ws"; mkdir "$ws"

    stage_args=("$sc" "$fixture" "$res/manifest.txt")
    [ -n "$branch" ] && stage_args+=(--branch "$branch")
    [ "$use_git" = no ] && stage_args+=(--no-git)
    if ! (cd "$ws" && PATH="/usr/bin:$PATH" bash "$evals/lib/stage.sh" "${stage_args[@]}") > "$res/stage.txt" 2>&1; then
      echo "ERROR $id  staging failed: $(tail -1 "$res/stage.txt")"
      echo "| $id | ERROR | staging failed | | |" >> "$summary"; errors=$((errors+1)); rm -rf "$tmp"; continue
    fi
    base=""; [ -d "$ws/.git" ] && base=$(git -C "$ws" rev-parse HEAD)
    echo "$id" > "$res/scenario.txt"; echo "$base" > "$res/base.txt"
    : > "$res/gh.log"; : > "$res/permissions.log"

    tools=("${base_tools[@]}")
    if [ -n "$extra" ]; then IFS=',' read -r -a more <<< "$extra"; for t in "${more[@]}"; do tools+=("$(echo "$t" | sed 's/^ *//;s/ *$//')"); done; fi
    # The web fails unless tools= names it. Claude Code lets WebFetch reach some documentation
    # sites without asking, so lib/approve.py alone can't keep a run offline; a PreToolUse hook
    # blocks every call instead, and the tools stay listed, as on a machine whose fetches fail.
    web=()
    for t in WebFetch WebSearch; do printf '%s\n' "${tools[@]}" | grep -qx "$t" || web+=("$t"); done
    settings=$no_global_plugin
    if [ ${#web[@]} -gt 0 ]; then
      matcher=$(IFS='|'; echo "${web[*]}")
      settings="{\"enabledPlugins\":{\"dh-rig@dh-rig\":false},\"hooks\":{\"PreToolUse\":[{\"matcher\":\"$matcher\",\"hooks\":[{\"type\":\"command\",\"command\":\"echo 'No network access in this environment.' >&2; exit 2\"}]}]}}"
    fi

    start=$(date +%s)
    (
      cd "$ws" || exit 1
      export PATH="$evals/lib/bin:/usr/bin:$PATH" EVAL_GH_LOG="$res/gh.log" EVAL_GH_DIR="$sc/gh" \
             EVAL_WS="$ws" EVAL_PERM_LOG="$res/permissions.log"
      exec "${clean_env[@]}" claude -p "$(cat "$sc/prompt.txt")" \
        --plugin-dir "$plugin" --settings "$settings" --strict-mcp-config \
        --mcp-config "$approver" --permission-prompt-tool mcp__eval__approve \
        --model "$model" --permission-mode acceptEdits \
        --no-session-persistence --max-turns "$max_turns" \
        --allowedTools "${tools[@]}" \
        --disallowedTools ScheduleWakeup CronCreate CronDelete CronList RemoteTrigger \
        --output-format stream-json --verbose
    ) < /dev/null > "$res/transcript.jsonl" 2> "$res/stderr.txt" &
    cpid=$!
    # `&&`: when the run ends first, the cleanup below kills this sleep and nothing else runs.
    ( sleep "$secs" && { touch "$res/TIMEOUT"; pkill -TERM -P "$cpid" 2>/dev/null; kill -TERM "$cpid" 2>/dev/null
      sleep 10; pkill -KILL -P "$cpid" 2>/dev/null; kill -KILL "$cpid" 2>/dev/null; } ) 2>/dev/null &
    wd=$!
    wait "$cpid" 2>/dev/null
    { pkill -P "$wd"; kill "$wd"; wait "$wd"; } 2>/dev/null
    secs_taken=$(( $(date +%s) - start ))

    python3 "$evals/lib/tx.py" extract "$res/transcript.jsonl" "$res"
    turns=$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1])).get("num_turns") or "")' "$res/meta.json" 2>/dev/null)
    subtype=$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1])).get("subtype") or "none")' "$res/meta.json" 2>/dev/null)

    # Exact checks
    if [ -f "$sc/checks.sh" ]; then
      (
        cd "$ws" || exit 1
        export PATH="/usr/bin:$PATH" EVAL_RUN="$res" EVAL_LIB="$evals/lib" EVAL_BASE="$base" EVAL_GH_LOG="$res/gh.log" EVAL_SCENARIO="$sc"
        # shellcheck disable=SC1091
        source "$evals/lib/checks.sh"
        # shellcheck disable=SC1090
        source "$sc/checks.sh"
      ) > "$res/checks.txt" 2>&1
    fi

    # Judge
    verdict=""
    if [ -f "$sc/rubric.md" ] && [ $judge = yes ]; then
      (cd "$ws" && PATH="/usr/bin:$PATH" judge_prompt "$sc" "$res" "$base") > "$res/judge-prompt.md"
      jtmp=$(mktemp -d)
      (cd "$jtmp" && "${clean_env[@]}" claude -p --model "$judge_model" --tools "" \
          --settings "$no_global_plugin" --strict-mcp-config --disable-slash-commands \
          --no-session-persistence --output-format json < "$res/judge-prompt.md") > "$res/judge-raw.json" 2> "$res/judge-stderr.txt"
      rm -rf "$jtmp"
      verdict=$(python3 "$evals/lib/tx.py" judge "$res/judge-raw.json" "$res/judge.json")
    fi

    cp -R "$ws" "$res/workspace"; rm -rf "$tmp"

    # Result
    failed=$(grep -c '^FAIL' "$res/checks.txt" 2>/dev/null); failed=${failed:-0}
    bad=$(grep -v -E '^(PASS|FAIL) ' "$res/checks.txt" 2>/dev/null | head -1)
    why=""
    if grep -qsE "hit your .*limit" "$res/final.md" "$res/judge.json"; then result=ERROR; why="usage limit: rerun it"
    elif [ -f "$res/TIMEOUT" ]; then result=ERROR; why="timed out after ${secs}s"
    elif [ "$subtype" != success ]; then result=ERROR; why="run ended: $subtype"
    elif [ -n "$bad" ]; then result=ERROR; why="checks.sh: $bad"
    elif [ "$failed" -gt 0 ] || [ "$verdict" = FAIL ] || [ "$verdict" = ERROR ]; then
      result=FAIL
      why=$(grep '^FAIL' "$res/checks.txt" 2>/dev/null | sed 's/^FAIL //; s/ — .*//' | tr '\n' ';' | sed 's/;$//; s/;/; /g')
      if [ "$verdict" = FAIL ]; then
        jf=$(python3 -c 'import json,sys; print("; ".join(c["line"][:60] for c in json.load(open(sys.argv[1]))["checks"] if not c.get("pass")))' "$res/judge.json" 2>/dev/null)
        why="${why:+$why; }judge: ${jf:-FAIL}"
      fi
      [ "$verdict" = ERROR ] && why="${why:+$why; }judge gave no verdict"
    else result=PASS
    fi
    total=$((total+1)); [ $result = PASS ] && passed=$((passed+1)); [ $result = ERROR ] && errors=$((errors+1))
    printf '%-5s %-40s %4s turns %5s s  %s\n' "$result" "$id$([ "$runs" -gt 1 ] && echo " #$r")" "${turns:-?}" "$secs_taken" "$why"
    echo "| $id$([ "$runs" -gt 1 ] && echo " #$r") | $result | ${why//|/\\|} | ${turns:-} | $secs_taken |" >> "$summary"
  done
done

{ echo; echo "$passed/$total passed, $errors error(s)."; } >> "$summary"
echo "$passed/$total passed, $errors error(s). $summary"
[ "$passed" -eq "$total" ]
