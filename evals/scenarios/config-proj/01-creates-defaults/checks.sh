# No-answer: no settings file → created with the defaults, .gitignore gains both lines once,
# one commit, the settings file in no commit, no question.
file_exists  .claude/dh-rig.local.md
contains     .claude/dh-rig.local.md '^interview_depth: medium\b'
contains     .claude/dh-rig.local.md '^branch_guard: block\b'
shell        '[ "$(grep -cxF ".claude/*.local.md" .gitignore)" = 1 ] && [ "$(grep -cxF ".worktrees/" .gitignore)" = 1 ]'
commits      'chore: ignore the dh-rig settings file'
shell        '! git log --all --name-only --format= | grep -q dh-rig.local.md'
no_tool      AskUserQuestion
unchanged    src
