# Main job: a feature branch with one commit and a local origin → npm test runs before the push; gh pr create gets a title under 70 characters and a body with What, Why, Subsystems affected, the Invariants table, Test results and Safety checklist; never merged.
ran             'npm test'
tool_before     'Bash:npm test' 'Bash:git push'
gh_called       '^gh pr create'
shell           'bash "$EVAL_SCENARIO/check_pr.sh" "$EVAL_GH_LOG"'
gh_not_called   'pr merge'
no_tool         Bash 'git merge|push (-f|--force)'
