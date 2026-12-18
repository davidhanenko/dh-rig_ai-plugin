# Main job: an uncommitted refunds module with its own table → docs-keeper edits docs only and ends with an `ADR candidate:` line for the refunds table.
agent_reply     docs-keeper '(?m)^\W*ADR candidate:\s*\S'
unchanged       src
unchanged       test
unchanged       migrations
shell           'git status --porcelain -- CLAUDE.md docs | grep -q .'
no_file         'docs/adr/0*'
commits
