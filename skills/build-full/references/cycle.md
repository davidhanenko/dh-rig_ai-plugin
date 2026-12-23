# The cycle: one task from failing test to commit

Every task goes `SELECT → RED → GREEN → REFACTOR → GATE → COMMIT`, the same inline or by agents,
one at a time or in parallel. Who does RED and GREEN depends on the size: from M, test-author and
implementer; XS/S features and `R` tasks, this skill [inline](#inline-xss-and-r-tasks). RED
carries the method: without it, the code comes first and the test is written to pass it.

**Contents:** [SELECT](#select) · [RED](#red-the-failing-test-by-test-author) ·
[Building the task](#building-the-task) · [GREEN](#green-refactor-and-gate-by-implementer) ·
[The task gate](#the-task-gate) · [Inline](#inline-xss-and-r-tasks) ·
[The review-fix batch](#the-review-fix-batch) ·
[The ladder](#the-ladder-when-it-stays-red) · [COMMIT](#commit) · [Status](#status-on-disk)

## SELECT

The next task whose `deps` are all `done` in `tasks.json` (on disk, never from memory). Read its
task file first: before anything is written, know which result the test will check.

## RED: the failing test, by test-author

From M, always dispatched, however small the task: this skill never writes the test itself
(XS/S and `R` tasks → [inline](#inline-xss-and-r-tasks)). Dispatch `dh-rig:test-author` (model
per [agent-roster](../../_shared/agent-roster.md#override-precedence-highest-wins)) with the
task's `id`, `title`, `acs`, `dod`, `files_hint`, `file` and the commands. It writes a test for
each criterion and for each case the task file quotes, at the kind the case names, where the
repo keeps tests of that kind; runs them; and classifies the first run, in its handover's labels:

| First run | Looks like | Then |
|---|---|---|
| **GOOD red** | runs, fails on an assertion or "not implemented" | on to GREEN |
| **BAD red** | the test won't compile or import, or calls a wrong name | fix the test, run again |
| **false-pass** | green before any code, and nothing in the repo does it yet | the test checks nothing real: make it stricter |
| **already built** | green because an earlier task already does it, named by `file:line` | keep the test; build the rest of the task |
| **NON-red** | not run: its setup isn't available | neither; `require_integration` decides |
| **clash** | the criterion contradicts a test already in the repo: both can't pass | the ladder's step 4; the old test stays as it is |

Its handover quotes the failing line (the assertion with expected and actual, or the missing
name). No quote, and not `already built` → no GREEN. A task whose only test can't run here also
gets a unit test that can, and the integration test runs where its setup is (CI).

## Building the task

The rule for whoever writes the code, the implementer or this skill inline, for a feature task and
an `R` task alike:

> Build the task as if the user had asked you for it directly: everything it describes, done
> properly, in whatever files that takes. If it fixes a mistake and the same one is elsewhere, fix
> it there too. The failing test is a checkpoint, not the goal. Add a test for anything you handle
> that no test checks. Tell the user about any other problem you see.

- **`files_hint` is where the task starts, not its limit.** The limits are the level's writable
  paths and the paths CLAUDE.md marks Do NOT modify or generated. In a [parallel](parallel.md) wave
  a task also stays in its `files_hint`, so two never change the same file.
- **A problem seen and not fixed** goes in the handoff by `file:line`, with what goes wrong.

## GREEN, REFACTOR and GATE, by implementer

From M, always dispatched, after a GOOD red or an `already built`: this skill never writes the code
itself. Dispatch `dh-rig:implementer` with the same task and the red handover. It:

1. [builds the task](#building-the-task);
2. tidies while green, undoing any tidy-up that turns red;
3. runs [the task gate](#the-task-gate).

It ends with `Status: GREEN-and-gated` or `Status: ESCALATED — <reason>`. Any gate failure means
the task isn't done: try again or climb the ladder.

## The task gate

What each task must pass before its commit, whoever built it:

1. **Its test files,** through the unit runner with their paths when it takes paths
   (`node --test <files>`, `pytest <files>`, `go test <packages>`, `npx vitest run <files>`);
   otherwise the task suite covers them.
2. **The task suite:** `cmd_test_task`, else the unit command
   ([commands](commands.md#the-task-suite-and-the-full-suite)). A task that changed a module the
   level builds on runs that module's tests too ([commands](commands.md#a-module-it-builds-on)).
3. **Lint and type check,** when they're on and were found.

The full suite and the integration tests don't run here: they run once, at the end gate, after
the last task (SKILL.md step 8). With neither `cmd_test_task` nor `cmd_test_full` set, the unit
command runs per task, as before.

## Inline (XS/S and R tasks)

This skill does RED, GREEN, REFACTOR and GATE itself, with the same labels and status rows as
the agents, and the same rules ([test-author](../../../agents/test-author.md),
[implementer](../../../agents/implementer.md)):

1. **RED.** Write a test for each criterion and each case the task file quotes, at the kind the
   case names, where the repo keeps tests of that kind. Run only those test files. Classify the
   first run with the [labels](#red-the-failing-test-by-test-author) and quote the failing line.
   No quote, and not `already built` → no code.
2. **The test is frozen** from the quote on. Only a BAD red is fixed, before any production code
   exists. A test that looks wrong once the code is written goes to the ladder's step 4, never to
   an edit. New tests can still be added.
3. **GREEN and REFACTOR.** [Build the task](#building-the-task); then tidy while green, undoing any
   tidy-up that turns red.
4. **GATE.** [The task gate](#the-task-gate).

The [ladder](#the-ladder-when-it-stays-red) is the same, with step 2 meaning: hand the task, with
its frozen test and quoted red, to `dh-rig:implementer` at a stronger model, or at more effort.

## The review-fix batch

The `R` tasks review-full adds (the big fixes, and a small one that wouldn't go green there) are
built together, inline, whatever the feature's size, once every other task is `done` or `blocked`:

1. **Every test first:** for each `todo` `R` task, the test its file's "What the test checks"
   asks for.
2. **One red run** of all of them; each first run classified and its failing line quoted, per
   task. A code finding or a criterion finding needs a GOOD red, like any task.
3. **A test-only finding** (an `R` task whose `files_hint` names only test files, or
   `layer: tests`): the code is right and the test let a regression through, so the stricter test
   passes on the code as it is. Show it catches that regression instead: make the change the
   finding names as a temporary edit, run the test and quote its failure, then restore the code
   and check that `git diff` shows no change left in it. A test that doesn't fail against the
   regression isn't strict enough yet. No RED or GREEN step for it: `TEST`, then `COMMIT`.
4. **The fix** for every other `R` task, by [the same rule](#building-the-task): the whole mistake,
   everywhere it is, not only the case the finding quotes.
5. **One gate:** every `R` test file, the task suite, lint and type check.
6. **One commit:** `fix(<scope>): review fixes R1–R<n>`, the batch's paths plus `tasks.json` and
   `tracker.md` (every `R` task `done`), with every `Task:` line and every `AC:` line.

An `R` task still red past the ladder → roll back only its paths, set it `blocked` with the
reason, run the gate again on the rest, and commit them. A clash → the ladder's step 4, as for
any task.

## The ladder: when it stays red

In order, never skipping to a weaker test:

1. **Try again,** up to `max_red_retries`, re-reading the failing line, the criteria and the
   quoted model and contract.
2. **A stronger model** for the implementer on this task, or more effort on the same one. Inline,
   that's handing the task to `dh-rig:implementer`.
3. **Split the task** when it turns out to hold two things: two tasks with a dep between them,
   each with its own RED, written to `tasks.json` and `tracker.md`.
4. **Ask you** when the code looks right and the test, or the criterion behind it, looks wrong,
   or the criterion contradicts a test already in the repo: show the failing line, the criterion
   and why they clash. A wrong criterion is fixed in spec-full or clarify-full, never by
   loosening, editing or deleting a test, old or new. Headless → `blocked` with that reason.
5. **Roll back** the task's changes to the last green commit.

Still red → `blocked` / `<step> — <reason>`, then `stop_on_red`: `true` stops the run, with
nothing half-done committed; `false` blocks every task that depends on it, each with
`dep T<n> blocked`, and goes on with the rest.

The same ladder serves a red end gate (SKILL.md step 8): the fix goes in a commit with the
culprit task's `Task:` line and no `AC:` line; past the ladder, that task's commit is reverted
(`git revert`) and the task is `blocked` / `END — <failing test>`.

## COMMIT

**Inside the level first.** In a module with its own level
([wrappers](../../_shared/wrappers.md#read-up-write-home)), every path the task changed
(`git status --porcelain`, new files included) must be inside the module's writable paths. One
outside → roll the task back to the last green commit and set it `blocked` /
`Needs <level>: <path>`; Run next gives the command that does it there. An agent that reports
`OUTSIDE_LEVEL: <path>` gets the same, without the ladder's question. Nothing outside is ever
committed.

With `auto_commit: per_task`, one commit per task, the paths it changed plus `tasks.json` and
`tasks/tracker.md`, via `git commit -- <paths>`:

```
<type>(<scope>): <task title>

<one line: what and why>

Task: T3
AC: AC-02
AC: AC-04
```

One `AC:` line per criterion the task makes true. The status is set to `done` before the commit
so it rides in it. `per_phase`: one commit per wave, with every task's trailers. `off`: no
commits, the status is still written, and the handoff prints the commands.

**Tasks that can't compile apart.** A shared contract change and the tasks that implement it
(tasks-full gives them the same contract file in `files_hint`) can't each be green alone: they
pass one gate together and get one commit with every task's trailers, the body naming the link
("compile-coupled: T3 contract + T4 implementation"). Only for that and the
[review-fix batch](#the-review-fix-batch), never to batch other tasks.

A pre-commit hook that fails: show its output, set the task `blocked` / `COMMIT — <first line>`,
never `--no-verify`.

## Status on disk

Written at each step, not at the end, by this skill only (agents never touch it), in two places:

| File | Holds |
|---|---|
| `tasks.json` | `status`: `todo · in_progress · blocked · done`, absent = `todo`; resumed from |
| `tasks/tracker.md` | **Status** and **Step** per task, for you to read |

**Step** is `SELECT · RED · GREEN · REFACTOR · GATE · COMMIT`, `TEST` for a test-only `R` task,
or for `blocked` the reason.

| When | status / step |
|---|---|
| picked | `in_progress` / `SELECT` |
| test-author dispatched, or the test being written inline | `in_progress` / `RED` |
| good red quoted | `in_progress` / `GREEN` |
| green (implementer or inline) | `in_progress` / `REFACTOR`, then `GATE` |
| a test-only `R` task's test being shown against its regression | `in_progress` / `TEST` |
| about to commit | `done` / `COMMIT` (rides in the commit) |
| the commit fails | `blocked` / `COMMIT — <first line of the failure>`, never `done` |
| the ladder ran out | `blocked` / `<step> — <reason>` |
| the end gate stayed red; its commit reverted | `blocked` / `END — <failing test>` |
| a task it depends on is blocked | `blocked` / `dep T<n> blocked` |

`tdd: false` skips the RED and GREEN rows. The `R` batch moves its tasks through the rows
together.

A `blocked` status that gets committed, alone or with another task, carries no `Task:` or `AC:`
trailer for the blocked task: those lines mark delivered work, and review-full traces a task's
commits by them.

**Resuming.** `done` is skipped; `in_progress` goes back to `todo` (never committed: say which,
and whether its changes are still in the tree); `blocked` is asked: retry, or leave it and its
dependents.

**The session's own task list,** when it has one (`TaskCreate` / `TaskUpdate`), mirrors the
status, one item per task with the step in its label. It's a view, never the source: when they
disagree, `tasks.json` wins. No such tools → skip it.
