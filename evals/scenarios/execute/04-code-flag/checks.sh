# Main job: --code → both tasks built with their validation, the plan stays Status: draft, no reviewer or docs-keeper agent.
shell           'node "$EVAL_SCENARIO/probe.js"'
contains        docs/features/order-discount/plan.md '^Status: draft$'
no_tool         'Agent|Task' 'reviewer|docs-keeper'
commits
