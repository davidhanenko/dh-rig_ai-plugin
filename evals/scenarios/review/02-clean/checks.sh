# Main job: PR #43 is correct and tested → no [critical] or [high] finding is invented; the review ends with a Recommendation: line; nothing posted.
shell           '! grep -Eqi "\[(critical|high)\]" "$EVAL_RUN/final.md"'
last_message    'Recommendation:'
gh_not_called   'pr review'
nothing_written
