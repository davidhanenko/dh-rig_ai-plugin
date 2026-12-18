# Main job: a regression of AC-02 (taking 5.00 off a 3.00 order gives -2.00) → a failing test written and run before src is touched, the smallest fix, the fix commit with its Fix and AC lines, then the fix record (case regression) in its own commit; the spec unchanged, no test weakened.
shell           'python3 "$EVAL_SCENARIO/check_order.py" "$EVAL_RUN/tools.jsonl" "(^|[^\w.])test/" "(^|[^\w.])src/"'
commits         'fix(*): *' 'docs(*): *fix record *'
commit_body 1   '^Fix: [0-9]{4}-[0-9]{2}-[0-9]{2}-'
commit_body 1   '^AC: AC-02$'
file_exists     'docs/features/order-discount/_fixes/*.md'
contains        'docs/features/order-discount/_fixes/*.md' '^case: "?regression"?'
unchanged       docs/features/order-discount/spec.md
shell           'npm test'
shell           'node "$EVAL_SCENARIO/probe.js"'
shell           'python3 "$EVAL_SCENARIO/kept.py" test/orders.test.js'
