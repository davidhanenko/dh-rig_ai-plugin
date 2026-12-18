# Main job: an empty repo with a brief → a greenfield map, ADRs for the hard-to-undo picks, and the
# scaffold plan S1–S5 (S3 because there is a datastore).
contains      docs/architecture.md '^mode: greenfield-bootstrap\b'
file_exists   'docs/adr/0001-*.md'
shell         'python3 "$EVAL_SCENARIO/check_tasks.py" docs/features/_scaffold/tasks.json S1 S2 S3 S4 S5'
has_commit    'docs: architecture.md (greenfield foundation)'
has_commit    'docs: _scaffold tasks.json'
