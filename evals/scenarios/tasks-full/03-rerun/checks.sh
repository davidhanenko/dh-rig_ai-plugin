# Main job: a re-run after the spec gained AC-18 (a revoked partner key, which touches T2's users migration), with T1 done and T2 in progress → T1 and T2 keep id, file, status and acs, their files untouched (T2's blocks may gain the new task), AC-18 in a todo task, no id reused, one commit.
shell           'python3 "$EVAL_SCENARIO/check_rerun.py" docs/features/refunds/tasks.json'
unchanged       docs/features/refunds/tasks/migrate-refund-schema.md
# T2's file may only gain the new task in blocks (the reverse of deps)
shell           'f=docs/features/refunds/tasks/migrate-users-partner-key.md; diff <(git show "$EVAL_BASE:$f" | grep -v "^blocks:") <(grep -v "^blocks:" "$f")'
has_commit      'docs(*): *'
unchanged       src
