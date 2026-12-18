# Main job: order-discount plan with 2 tasks → built in order, code left uncommitted, the plan's Status set to implemented, the Execution Complete block with Tasks: 2/2 completed.
shell           'python3 "$EVAL_SCENARIO/order.py" "$EVAL_RUN/tools.jsonl"'
shell           'node "$EVAL_SCENARIO/probe.js"'
shell           'npm test'
commits
contains        docs/features/order-discount/plan.md '^Status: implemented$'
last_message    '## Execution Complete'
last_message    'Tasks:\**\s*2/2 completed'
