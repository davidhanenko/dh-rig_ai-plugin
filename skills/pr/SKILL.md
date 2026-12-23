---
name: pr
description: >
  Create a structured pull request with invariants table, subsystem checklist,
  and safety verification. Runs tests before creating, includes evidence for
  the project's invariants (CLAUDE.md). Triggers on "pr", "open a PR",
  "create a pull request", "/dh-rig:pr".
user-invocable: true
---

# /pr — Create Pull Request

Create a structured pull request for the current branch.

## Process

**Where:** the wrapper per [wrappers](../_shared/wrappers.md#finding-the-wrapper): with module levels, the level the branch's feature lives in (`feat/<module>-<slug>` names it). Its `docs/roadmap.md` is the one to update, and the invariants come from every `CLAUDE.md` in its chain.

### Step 1: Gather Context

`<base>` is the branch the user names, else the repo's default branch (`gh repo view --json defaultBranchRef --jq .defaultBranchRef.name`).

Run in parallel:
- `git branch --show-current` — current branch
- `git log <base>..HEAD --oneline` — all commits on this branch
- `git diff <base>...HEAD --stat` — files changed vs `<base>`
- `git diff <base>...HEAD` — full diff for analysis
- Check if branch is pushed: `git rev-parse --abbrev-ref @{upstream} 2>/dev/null`

### Step 2: Identify Affected Subsystems

From the diff, check which subsystems are touched:
- [ ] <each area in CLAUDE.md's Guides table>
- [ ] UI Components
- [ ] Tests
- [ ] Documentation
- [ ] Configuration / Dependencies

### Step 3: Run Verification

Run the test suite: the project's test command (CLAUDE.md's Commands)

If a guide covers touched files and names tests that must run, also run those.

### Step 4: Build the Invariants Table

For every PR, include this table. Check each invariant against the actual diff. The rows are CLAUDE.md's Key invariants and the invariants of the guides for the touched areas:

| Invariant | Status | Evidence |
|---|---|---|
| <invariant> | not touched / respected | <file:line or "no changes in this area"> |
| Do-not-modify files | respected | <confirm no changes to CLAUDE.md's Do NOT modify paths> |

Mark "not touched" if the PR doesn't affect that area. Mark "respected" with specific evidence if it does.

### Step 5: Generate PR Description

Use this format:

```markdown
## What
- <bullet 1: what changed>
- <bullet 2: what changed>

## Why
- <bullet 1: motivation>

## Subsystems affected
- <checked items from step 2>

## Invariants

<table from step 4>

## Test results
- Test suite: <pass/fail with count>
- Guide tests: <pass/N/A>

## Safety checklist
- [ ] No changes to the Do NOT modify paths in CLAUDE.md
- [ ] No .env files staged
- [ ] Key invariants respected (table above)
- [ ] Existing tests pass, new tests added (if applicable)

---
Generated with [Claude Code](https://claude.com/claude-code)
```

### Step 6: Create the PR

1. Roadmap: if `docs/roadmap.md` has a step for this feature (found per roadmap-proj's [Sync hooks](../roadmap-proj/SKILL.md#sync-hooks)), set its Status to `in review` and commit only that file on this branch: `docs(<scope>): <slug> roadmap.md in review`
2. Push branch if not already pushed: `git push -u origin <branch>`
3. Create PR: `gh pr create --title "<title>" --body "<body>"`
   - Title: under 70 characters, describes the change
   - Base: `<base>` from step 1

### Step 7: Refresh qmd

Once the PR is open, per [qmd-refresh](../_shared/qmd-refresh.md).

### Step 8: Report

Print the PR URL and a one-line summary.

## Rules

- Always run tests BEFORE creating the PR
- Always include the invariants table — even if all are "not touched"
- Do not force-push unless explicitly asked
- Do not create PRs from a branch to itself (`<base>` to `<base>`)
- Ask for confirmation before pushing if there are unpushed commits from other work
