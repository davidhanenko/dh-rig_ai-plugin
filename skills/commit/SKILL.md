---
name: commit
description: >
  Create a conventional commit with the project's scopes (CLAUDE.md's
  Commit scopes, else the git log). Reviews changes, classifies type/scope,
  drafts message, stages specific files, and commits. Triggers on "commit",
  "commit this", "make a commit", "/dh-rig:commit".
user-invocable: true
---

# /commit — Conventional Commit

Create a conventional commit for the current changes.

## Process

### Step 1: Review Changes

Run in parallel:
- `git status --short` — see what files are changed/untracked
- `git diff` — see unstaged changes
- `git diff --cached` — see staged changes
- `git log --oneline -5` — see recent commit style

### Step 2: Classify the Change

**Type** (pick one):
| Type | When |
|---|---|
| `feat` | New feature or capability |
| `fix` | Bug fix |
| `refactor` | Code restructuring, no behavior change |
| `test` | Adding or updating tests only |
| `docs` | Documentation changes only |
| `chore` | Config, deps, tooling, CI |
| `style` | Formatting, whitespace, no logic change |

**Scope** (pick one based on primary area affected): from the Commit scopes section of CLAUDE.md. If it has none, reuse the scopes in `git log --oneline -20`. If neither gives one, omit the scope.

If changes span multiple scopes, use the primary one. If truly cross-cutting, omit the scope.

With module levels ([wrappers](../_shared/wrappers.md#names)): changes inside one module take that module's scope (its `CLAUDE.md`'s, else the root one's for it, else its folder name). Changes in several levels at once → say so, and offer one commit per level.

### Step 3: Draft the Commit Message

Format: `type(scope): subject`

Rules:
- Subject is lowercase, imperative mood, no period at end
- Max 72 characters for the first line
- Add a body (separated by blank line) if the change needs explanation
- Reference issue numbers if applicable

Examples:
```
feat(auth): add password reset by email
fix(api): return 404 instead of 500 for a missing order
refactor(billing): extract invoice totals into a pure function
test(auth): cover expired reset tokens
docs(config): add slash commands for workflow automation
chore(deps): update the test runner to the next major
```

### Step 4: Stage and Commit

- Stage specific files by name (do NOT use `git add -A` or `git add .`)
- Do NOT stage `.env*` files, `node_modules/`, or files in CLAUDE.md's "Do NOT modify" list
- Create the commit with Co-Authored-By trailer

### Step 5: Refresh qmd

After the last commit, per [qmd-refresh](../_shared/qmd-refresh.md).

### Step 6: Confirm

Print:
```
Committed: <full commit message first line>
Files: <count> changed
Hash: <short hash>
```
