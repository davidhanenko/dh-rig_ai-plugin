# Refreshing qmd

Brings the qmd index up to date with approved work. Read by commit, pr and ship-full, the only
skills that refresh it, after their commit is made or their PR is open. init-proj does the
first-time setup; no other skill writes to the index.

1. **Check it applies.** qmd is installed (`command -v qmd`) and this repo is indexed (a collection
   in `qmd collection list` whose path, from `qmd collection show <name>`, is this repo's root or a
   folder in it). Otherwise skip this without a word; never add a collection here.
2. **Check the tree is clean:** `git status --short` prints nothing, untracked files included. qmd
   reads the files on disk, not git, so with a draft lying around it would index the draft too. Not
   clean → skip, and say so in one line: `qmd not refreshed: uncommitted files`. The next clean
   commit or PR catches up.
3. **Refresh,** in this order: `qmd update && qmd embed`. `update` reads the new and changed files
   into the index; `embed` only makes vectors for what's already in it, so alone it adds nothing.
   `update` covers every collection on the machine; it can't be limited to one.

A refresh that fails never undoes or blocks the commit or the PR: say it failed in one line and
finish.
