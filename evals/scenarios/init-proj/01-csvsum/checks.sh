# Main job: existing code with no map → docs/architecture.md from a scan, citing csvsum.js, with
# reflects_commit = the baseline and no guessed test command.
file_exists   docs/architecture.md
contains      docs/architecture.md 'csvsum\.js'
contains      docs/architecture.md '^mode: current\b'
contains      docs/architecture.md '^test_cmd: ""'
shell         'grep -Eq "^reflects_commit: \"?$(git rev-parse --short "$EVAL_BASE")" docs/architecture.md'
has_commit    "docs: architecture.md (reflects $(git rev-parse --short "$EVAL_BASE"))"
unchanged     csvsum.js
