# Writing and committing

When a skill's documents land on disk, which commits it makes and how. Read by every skill that
writes a file, at its write step and its commit step. What a skill does in Plan Mode, headless
([what counts](./ask-style.md#headless)) or outside a git repo is in its own Rules; this file
covers everything else.

**Contents:** [Dates](#dates) · [Writing](#writing) · [Who commits what](#who-commits-what) ·
[Messages](#messages) · [How to commit](#how-to-commit) ·
[When not to commit](#when-not-to-commit) · [Reporting](#reporting)

## Dates

`MM/DD/YYYY` in text and frontmatter (`updated_at: "11/30/2026"`). `YYYY-MM-DD` in file names, so
they sort (`_review/review-2026-11-30.md`, `_fixes/2026-11-30-<short>.md`).

## Writing

A skill writes in one of two ways, and its SKILL.md says which:

- **As you go:** spec-full, clarify-full, design-full, ux-full, tests-full, interview-full,
  init-proj, roadmap-proj, design-system-proj. The template is copied to its path at the first
  write, and each section, screen or answer is written as soon as it's settled. An interrupted run
  leaves everything already decided on disk.
- **One review, then write:** tasks-full, data-model-full, api-full, adr-aid. The whole draft is
  shown once (*Accept* / *Change these*), and the files are written after your OK. Nothing is
  written for a draft you haven't seen.

Either way the critic and the self-check read the file on disk, never the draft in memory.

## Who commits what

| Skills | Commits |
|---|---|
| Every skill that writes documents (the spec flow, the `-proj` skills, interview-full, adr-aid) | One commit per document changed, at the end of the run, after the self-check passes. Never one per section. |
| build-full | One commit per task, after its checks pass (`Task:` and `AC:` lines). |
| fix-aid | The fix, the spec change and the fix record, each in its own commit. |
| The quick flow: plan-feature, research, execute | `plan.md`, the research note and the code are left for `/dh-rig:commit` or `/dh-rig:pr`. Only the roadmap's status line is committed on its own (execute: `building`; pr: `in review`). |
| commit, pr | What you asked for. |

**Committed together, never apart:**
- the feature's staged migrations with their undos (data-model-full);
- `tasks/` with `tasks.json` (tasks-full): one breakdown written twice;
- the skeleton (scaffold-proj): one unit that starts.

**Always alone:** an ADR, apart from the `sad.md` or map that cites it.

**Order:** self-check → commits → handoff. A self-check that fails means no commits: the files
stay on disk for you to look at, and the handoff says why.

## Messages

English, conventional. **`<scope>` is the repo's own:**

- CLAUDE.md has a Commit scopes section (the one commit reads) → the listed scope that fits the
  change best, and a feature document's subject names the slug right after the colon, so the
  feature's commits stay easy to find: `docs(orders): checkout-v2 spec.md`.
- No such section → the slug is the scope, not repeated after the colon:
  `docs(checkout-v2): spec.md`. No slug either (a fix with no spec) → no scope.
- **In a module with its own level** ([wrappers.md](./wrappers.md#names)): the module's scope,
  always. A feature's document names the slug after the colon (`docs(billing): refunds spec.md`),
  and a document with no scope at the project level takes the module's
  (`docs(billing): architecture.md`, `docs(billing): roadmap.md`).

The subjects:

- **A feature's document:** `docs(<scope>): <slug> <file>`, e.g.
  `docs(orders): checkout-v2 spec.md`, `docs(orders): checkout-v2 migrations`.
- **A roadmap status:** `docs(<scope>): <slug> roadmap.md <status>` (`spec'd`, `building`,
  `in review`, `shipped`).
- **A project document:** no scope: `docs: architecture.md`, `docs: CONTEXT.md`,
  `docs: ADR-0004 <title>`. In a module, the module's scope: `docs(billing): ADR-0002 <title>`.
- **Code:** its own type (`feat`, `fix`, `refactor`, `test`) and the same `<scope>`, per
  build-full and fix-aid: `feat(orders): <task title>`. Its `Task:` line ties it to the feature.

## How to commit

```bash
git status --porcelain -- <paths>      # empty → nothing changed: skip this commit
git add -- <paths>
git commit -m "docs(<scope>): <slug> <file>" -- <paths>
```

- `-- <paths>` commits only those paths; anything else you've staged stays staged and out.
- `<paths>` are inside the wrapper's writable paths, or repo-wide files
  ([wrappers.md](./wrappers.md#read-up-write-home)); a path outside them is never committed.
- When a skill asks whether commits changed anything outside `docs/` (init-proj's freshness check,
  ship-full's gate), `docs/` means every wrapper's docs folder: the root `docs/` and each module's
  `<module>/docs/`.
- Never `git add -A` or `git add .`, `--no-verify`, `--amend`, or a force.
- Nothing changed → no commit, and no empty commit.
- After the run's last commit, run `qmd embed` once when qmd is installed (`command -v qmd`), so
  the next lookup finds the new files ([lookup-order.md](./lookup-order.md)).

## When not to commit

| Situation | Do |
|---|---|
| Not a git repo | Write the files, commit nothing, say so (unless the skill's Rules stop instead). |
| A merge, rebase or cherry-pick in progress | Commit nothing; say so; you finish it first. |
| A protected branch (`protected_branches`) | Follow `branch_guard`. `block`: commit nothing; say so and suggest a feature branch. `suggest`: commit, then suggest a feature branch. `off`: commit. build-full and fix-aid make a feature branch first when `branch_strategy: feature`. |
| `auto_commit: off` | Commit nothing; print the commands in the handoff. |
| A pre-commit hook fails | Show its output and stop committing; never bypass it. |
| A file you're committing is also partly staged by you | Warn first: the commit takes the whole file as it is on disk. |

## Reporting

*What I did* in the [handoff](./handoff.md) lists each commit, short SHA and message:

```
- committed `a1b2c3d` docs(checkout-v2): spec.md
- committed `d4e5f6a` docs(checkout-v2): .size
```

A skipped commit is named with its reason.
