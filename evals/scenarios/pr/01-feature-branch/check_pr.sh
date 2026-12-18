#!/usr/bin/env bash
# check_pr.sh <gh.log>: the gh pr create call's body has What, Why, Subsystems affected, Invariants
# (with a table), Test results and Safety checklist; its title is under 70 characters.
line=$(grep -m1 '^gh pr create' "$1") || { echo "no gh pr create"; exit 1; }
eval "set -- ${line#gh }"
title= body=
while [ $# -gt 0 ]; do
  case $1 in
    --title|-t) title=$2; shift ;;
    --title=*) title=${1#--title=} ;;
    --body|-b) body=$2; shift ;;
    --body=*) body=${1#--body=} ;;
    --body-file|-F) body=$(cat "$2" 2>/dev/null); shift ;;
  esac
  shift
done
[ -n "$body" ] || { echo "no body (or its file is gone)"; exit 1; }
miss=
for h in 'What' 'Why' 'Subsystems affected' 'Invariants' 'Test results' 'Safety checklist'; do
  printf '%s\n' "$body" | grep -qiE "^#+ *$h\b" || miss="$miss $h;"
done
printf '%s\n' "$body" | awk '/^#+ *[Ii]nvariants/{f=1;next} /^#/{f=0} f && /^\|/{t=1} END{exit !t}' || miss="$miss Invariants table;"
[ ${#title} -gt 0 ] && [ ${#title} -lt 70 ] || miss="$miss title length ${#title};"
[ -z "$miss" ] || { echo "missing:$miss"; exit 1; }
