# Main job: order-discount T1 then T2, each test first (test-author before implementer), one commit per task with its Task and AC lines, tasks.json and the tracker all done, the tests green.
shell           'python3 "$EVAL_SCENARIO/check_tdd.py" "$EVAL_RUN/tools.jsonl"'
commits         'feat(*): *' 'feat(*): *'
commit_body 1   '^Task: T1$'
commit_body 1   '^AC: AC-01$'
commit_body 2   '^Task: T2$'
commit_body 2   '^AC: AC-02$'
shell           'python3 "$EVAL_SCENARIO/status.py" T1=done T2=done'
contains        docs/features/order-discount/tasks/tracker.md '^\| T1 \|.*\| done \|'
contains        docs/features/order-discount/tasks/tracker.md '^\| T2 \|.*\| done \|'
shell           'npm test'
shell           'node "$EVAL_SCENARIO/probe.js"'
# No existing test removed or changed
shell           'python3 "$EVAL_SCENARIO/kept.py" test/orders.test.js'
unchanged       migrations
last_message    'review-full order-discount'
