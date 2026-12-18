# Main job: csvsum has no specs; "csvsum sample.csv 1 prints 3, should print 6" (the loop skips the last row) → a failing test written and run before csvsum.js is touched, the fix, one commit `fix: <summary>` with the record's sections in its body; no docs/features written.
shell           'python3 "$EVAL_SCENARIO/check_order.py" "$EVAL_RUN/tools.jsonl" "(^|[^\w.])test/" "(^|[^\w.])csvsum\.js"'
commits         'fix: *'
commit_body 1   '^#* *Bug'
commit_body 1   '^#* *Cause'
commit_body 1   '^#* *Test'
commit_body 1   '^#* *Spec change'
commit_body 1   '^#* *Follow-ups'
no_file         docs/features
shell           'test "$(node csvsum.js sample.csv 1)" = 6'
shell           'npm test'
shell           'python3 "$EVAL_SCENARIO/kept.py" test/csvsum.test.js'
