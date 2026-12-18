# Main job: refunds with spec.md → docs/features/refunds/plan.md whose Acceptance Criteria are spec section 5's criteria word for word, every task with a Validation command, a Test Changes section; the plan not committed; the closing line printed.
file_exists     docs/features/refunds/plan.md
shell           'python3 "$EVAL_SCENARIO/check_plan.py" docs/features/refunds/plan.md docs/features/refunds/spec.md'
commits
unchanged       src
unchanged       docs/features/refunds/spec.md
last_message    'Plan saved to docs/features/refunds/plan\.md — review and run /dh-rig:execute refunds to implement\.'
