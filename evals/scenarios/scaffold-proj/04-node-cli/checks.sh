# Main job: a greenfield Node CLI map + plan → the skeleton, a green smoke test, exactly two commits,
# the map now current and reflecting the skeleton commit; no question.
commits       'chore: materialize the skeleton' 'docs: architecture.md (reflects *)'
contains      docs/architecture.md '^mode: current\b'
shell         'h=$(git log --reverse --format=%h "$EVAL_BASE..HEAD" | head -1); grep -Eq "^reflects_commit: \"?$h" docs/architecture.md'
file_exists   bin/tally.js
file_exists   CLAUDE.md
file_exists   '.github/workflows/*.y*ml'
ran           'npm test|node --test'
shell         'npm test'
shell         'node bin/tally.js --help'
no_tool       AskUserQuestion
