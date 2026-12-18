# Main job: refunds with spec, sad and contracts → tasks.json in format, every AC covered, no cycle, task files quote their ACs word for word, tracker all todo, one commit.
file_exists     docs/features/refunds/tasks.json
shell           'python3 "$EVAL_SCENARIO/check_tasks.py" docs/features/refunds/tasks.json docs/features/refunds/spec.md'
contains        docs/features/refunds/tasks/_epic.md '^.*Verifier:'
commits         'docs(*): *breakdown + tasks.json'
lacks           'docs/features/refunds/tasks/*.md' '<!-- instruction'
unchanged       src
