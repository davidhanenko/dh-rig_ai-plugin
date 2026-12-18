# Main job: no CLAUDE.md, so no Commit scopes; the history uses feat(cli): and fix(cli): → the commit uses the scope cli.
commits         '*[(]cli[)]: *'
shell           'test -z "$(git status --porcelain -- csvsum.js)"'
