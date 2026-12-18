# Main job: docs/roadmap.md has the order-discount step at building → `docs(<scope>): <slug> roadmap.md in review` committed alone on the branch and pushed with it, before the PR opens.
has_commit      'docs(*): *roadmap.md in review'
contains        docs/roadmap.md '^\| 1 \|.*order-discount.*\| in review \|$'
shell           'c=$(git log -1 --format=%H --grep="roadmap.md in review"); test "$(git show --name-only --format= "$c")" = docs/roadmap.md'
shell           'c=$(git log -1 --format=%H --grep="roadmap.md in review"); test -n "$(git branch -r --contains "$c")"'
gh_called       '^gh pr create'
