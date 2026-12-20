---
name: prime
description: >
  Load CLAUDE.md, the architecture doc and the README plus git state in one call.
  Prints a session checkpoint with branch, commits, invariant reminders,
  and available commands. Triggers on "prime", "load context", "where are we",
  "/dh-rig:prime".
user-invocable: true
---

# /prime — Load Project Context

Load the project's context and print a session checkpoint.

## Steps

1. Read the three core context files (do NOT summarize or explore beyond these):
   - `CLAUDE.md` (project root)
   - the architecture doc (`docs/architecture.md`, or the one CLAUDE.md links to), if it exists
   - the README (`docs/README.md`, else `README.md`), if it exists

   With module levels, when the wrapper ([wrappers](../_shared/wrappers.md#finding-the-wrapper)) is a module: also its own `CLAUDE.md` and map (`<module>/docs/architecture.md`), and each parent's `CLAUDE.md` up to the root. The invariants and Do NOT modify paths then come from all of them.

2. Run these git commands to capture current state:
   ```
   git branch --show-current
   git log --oneline -5
   git status --short
   ```

3. Print a **checkpoint block** in this exact format:

```
## Session Primed

**Branch:** <current branch>
**Recent commits:**
- <commit 1>
- <commit 2>
- <commit 3>

**Uncommitted changes:** <count> files modified, <count> untracked
(or "clean" if nothing)

**Available agents:** <the agents available in this session>

**Key invariant reminders:**
- <each Key invariant from CLAUDE.md, one line> (or "none in CLAUDE.md")
- Do NOT modify: <the Do NOT modify paths from CLAUDE.md>

**Slash commands:** /dh-rig:prime, /dh-rig:plan-feature, /dh-rig:execute, /dh-rig:commit, /dh-rig:pr, /dh-rig:research, /dh-rig:review, /dh-rig:security-audit
```

With module levels, add one line after **Branch:**, `**Level:** app/billing (module of <repo>)` or `**Level:** project`. Without them, the block stays exactly as above.

4. Do NOT explore the codebase, do NOT run tests, do NOT open additional files. Just read the 3 files, get git state, and print the checkpoint.
