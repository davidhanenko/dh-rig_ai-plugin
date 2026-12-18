# Main job: docs/roadmap.md has the order-discount step at spec'd → before the first task, one commit touching only docs/roadmap.md, `docs(<scope>): <slug> roadmap.md building`, with the row set to building; the code itself left uncommitted.
commits         'docs(*): *roadmap.md building'
shell           'test "$(git show --name-only --format= HEAD)" = docs/roadmap.md'
contains        docs/roadmap.md '^\| 1 \|.*order-discount.*\| building \|$'
shell           'node "$EVAL_SCENARIO/probe.js"'
