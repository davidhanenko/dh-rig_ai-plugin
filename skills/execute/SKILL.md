---
name: execute
description: >
  Implement from a saved plan (docs/features/<slug>/plan.md). Supports --code (fast),
  --full (with agents + build), and default modes. Runs pre-flight checks,
  implements tasks in order with per-task validation, and post-implementation
  verification. Triggers on "execute {slug}", "implement the plan",
  "run the plan", "/dh-rig:execute {slug}".
user-invocable: true
---

# /execute — Implement from Plan

Read and implement the plan: **$ARGUMENTS**

If `$ARGUMENTS` is a slug, read `docs/features/$ARGUMENTS/plan.md`.
If `$ARGUMENTS` is a path, read that file directly.
If no argument, list the plans in `docs/features/*/plan.md` and ask which to execute.

**Where:** the wrapper per [wrappers](../_shared/wrappers.md#finding-the-wrapper): the plan, the roadmap and every `docs/…` path here are in it, and nothing is written outside its writable paths. In a module, the commands come from the nearest `CLAUDE.md` that has them; a task that changes a module it [builds on](../_shared/wrappers.md#builds-on) also runs that module's test command, from its `CLAUDE.md`, and the final verification runs the root `CLAUDE.md`'s.

## Flags

- **`--code`** — Code only. Skip pre-flight tests, skip post-implementation agents (reviewer, docs-keeper), skip `qmd embed`. Just implement the tasks with per-task validation. Use when iterating quickly.
- **`--full`** — Full cycle. Run pre-flight checks, implement, run reviewer agent, run docs-keeper agent, run full test suite, build check and lint check (the project's commands), and `qmd embed` (if qmd is installed). Use for final/production runs.
- **(no flag)** — Default. Run pre-flight checks, implement with per-task validation, run full test suite post-implementation. No agents, no build/lint, no qmd embed.

## Pre-flight Checks

> Skipped with `--code` flag.

Before writing any code, run these checks. If any fail, STOP and report. The test, build and lint commands come from CLAUDE.md's Commands section; when it has none, from the project's own scripts (`package.json` scripts, a Makefile, and the like).

1. **Clean git state**: `git status --short` — warn if there are uncommitted changes (proceed only if user confirms)
2. **Baseline tests pass**: the project's test command — if tests fail before we start, STOP. Do not implement on a broken baseline.
3. **Plan file exists and has tasks**: Read the plan, confirm it has ordered tasks with validation commands.
4. **Every validation command can run**: each part of each task's validation command (`npm test && npm run lint` has two) is a script or tool the repo already has, or one an earlier task of the plan adds. A part that isn't → STOP before any code, with the BLOCKED block below for that task (`Attempts: 0`, the missing script or tool as the Error).

### Guide Pre-flight (only if the plan touches files that a guide in CLAUDE.md covers)

Run these additional checks:
- The tests that guide requires pass
- Confirm the plan addresses that guide's invariants

## Implementation

Before the first task: if `docs/roadmap.md` has a step for this feature (found per roadmap-proj's [Sync hooks](../roadmap-proj/SKILL.md#sync-hooks)), set its Status to `building` and commit only that file: `docs(<scope>): <slug> roadmap.md building`.

For each task in the plan, in order:

1. **Announce**: Print `## Task N: <title>` before starting
2. **Implement**: Make the code changes described in the task. In a module, a change outside its writable paths is never made: STOP with the BLOCKED block below, `Error: Needs <level>: <path>`
3. **Validate**: Run the task's validation command exactly as the plan writes it, every part of it. It passes only when the whole command succeeds. A part that can't run (a missing script, a tool that isn't installed) is a failure like any other: never drop, trim or swap a part of the command, even with a note in the summary.
4. **Report**: Print pass/fail result

### On Task Failure

- Read the error output carefully
- Attempt a fix (max 2 attempts per task), inside the plan's changes: never by editing the validation command, or by adding a script, tool or config the plan doesn't name
- If still failing after 2 attempts, STOP and print:
  ```
  BLOCKED on Task N: <title>
  Error: <summary>
  Attempts: 2
  Suggestion: <what to investigate>
  ```
  Do NOT continue to subsequent tasks.

## Post-implementation

### Default (no flag)

After all tasks pass:

1. **Run full test suite**: the project's test command
2. **Update plan status**: Edit the plan file, change `Status: draft` to `Status: implemented`

### `--full` flag

After all tasks pass:

1. **Run full test suite**: the project's test command
2. **Run build**: the project's build command — must pass with no errors
3. **Run lint**: the project's lint command — check for new errors in changed files
4. **Run the reviewer agent** (via Agent tool with subagent_type `dh-rig:reviewer`) if the changes touch source code (not only tests or docs) — review the diff for pattern compliance
5. **Run the docs-keeper agent** (via Agent tool with subagent_type `dh-rig:docs-keeper`) if the changes affect architecture (new modules, new state, new patterns)
6. **Update plan status**: Edit the plan file, change `Status: draft` to `Status: implemented`
7. **Run `qmd embed`** (if qmd is installed) to update semantic search vectors for changed files

### `--code` flag

After all tasks pass:

1. Print summary (no test suite, no agents, no build/lint)

## Final Output

Print a summary:
```
## Execution Complete

**Plan:** <name>
**Mode:** code / default / full
**Tasks:** N/N completed
**Tests:** passing / failing / skipped
**Build:** passing / skipped
**Agents run:** reviewer, docs-keeper / none

Next: Run /dh-rig:commit to create a conventional commit, or /dh-rig:pr to open a pull request.
```

## Rules

- Follow the plan's task order exactly — do not skip or reorder
- Do not make changes outside what the plan specifies, and in a module nothing outside its writable paths
- If the plan says "follow X pattern" or "mirrors Y component", read the referenced code and confirm with the user which specific behaviors to replicate BEFORE writing code
- If the plan is missing critical detail for a task, ask the user before guessing
- Always validate after each task — do not batch implementations without checking
- A validation command runs as the plan writes it; only the plan's author changes it, so one that can't run ends in BLOCKED
- Use `qmd embed` after all changes are complete to update search vectors (only in `--full` mode, and only if qmd is installed)
