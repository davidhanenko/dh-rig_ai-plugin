#!/usr/bin/env bash
# Re-run a scenario's checks.sh against a saved result, without running Claude again:
#   evals/recheck.sh results/<time>/<skill>-<NN-name> ...
# Uses the result's workspace/, manifest and transcript, and the scenario's current checks.sh.
set -uo pipefail
evals=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
for res in "$@"; do
  res=$(cd "$res" && pwd)
  id=$(cat "$res/scenario.txt" 2>/dev/null) || { echo "$res: no scenario.txt" >&2; continue; }
  echo "== $id"
  (
    cd "$res/workspace" || exit 1
    export PATH="/usr/bin:$PATH" EVAL_RUN="$res" EVAL_LIB="$evals/lib" EVAL_BASE="$(cat "$res/base.txt")" \
           EVAL_GH_LOG="$res/gh.log" EVAL_SCENARIO="$evals/scenarios/$id"
    # shellcheck disable=SC1091
    source "$evals/lib/checks.sh"
    # shellcheck disable=SC1090
    source "$EVAL_SCENARIO/checks.sh"
  )
done
