# The cycle: one task from failing test to commit

Every task goes `SELECT → RED → GREEN → REFACTOR → GATE → COMMIT`, the same one at a time or in
parallel. RED carries the method: without it, the code comes first and the test is written to
pass it.

## SELECT

The next task whose `deps` are all `done` in `tasks.json` (on disk, never from memory). Read its
task file first: before anything is written, know which result the test will check.

## RED: the failing test, by test-author

Always dispatched, however small the task: this skill never writes the test itself. Dispatch
`dh-rig:test-author` (model per
[agent-roster](../../_shared/agent-roster.md#override-precedence-highest-wins)) with the task's
`id`, `title`, `acs`, `dod`, `files_hint`, `file` and the commands. It writes a test for each
criterion and for each case the task file quotes, at the kind the case names, where the repo
keeps tests of that kind; runs them; and classifies the first run, in its handover's labels:

| First run | Looks like | Then |
|---|---|---|
| **GOOD red** | runs, fails on an assertion or "not implemented" | on to GREEN |
| **BAD red** | the test won't compile or import, or calls a wrong name | fix the test, run again |
| **false-pass** | green before any code | the test checks nothing real: make it stricter |
| **NON-red** | not run: its setup isn't available | neither; `require_integration` decides |
| **clash** | the criterion contradicts a test already in the repo: both can't pass | the ladder's step 4; the old test stays as it is |

Its handover quotes the failing line (the assertion with expected and actual, or the missing
name). No quote → no GREEN. A task whose only test can't run here also gets a unit test that can,
and the integration test runs where its setup is (CI).

## GREEN, REFACTOR and GATE, by implementer

Always dispatched, after a GOOD red: this skill never writes the code itself. Dispatch
`dh-rig:implementer` with the same task and the red handover. It:

1. writes the least code that turns the quoted line green, inside `files_hint` only;
2. tidies while green, undoing any tidy-up that turns red;
3. runs the gate: unit tests green; integration green, or not run with the reason; lint and type
   check clean when they're on and were found.

It ends with `Status: GREEN-and-gated` or `Status: ESCALATED — <reason>`. Any gate failure means
the task isn't done: try again or climb the ladder.

## The ladder: when it stays red

In order, never skipping to a weaker test:

1. **Try again,** up to `max_red_retries`, re-reading the failing line, the criteria and the
   quoted model and contract.
2. **A stronger model** for the implementer on this task, or more effort on the same one.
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

## COMMIT

**Inside the level first.** In a module with its own level
([wrappers](../../_shared/wrappers.md#read-up-write-home)), every path the task changed
(`git status --porcelain`, new files included) must be inside the module's writable paths. One
outside → roll the task back to the last green commit and set it `blocked` /
`Needs <level>: <path>`; Run next gives the command that does it there. An agent that reports
`OUTSIDE_LEVEL: <path>` gets the same, without the ladder's question. Nothing outside is ever
committed.

With `auto_commit: per_task`, one commit per task, its own paths plus `tasks.json` and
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
("compile-coupled: T3 contract + T4 implementation"). Only for that, never to batch other tasks.

A pre-commit hook that fails: show its output, set the task `blocked` / `COMMIT — <first line>`,
never `--no-verify`.

## Status on disk

Written at each step, not at the end, by this skill only (agents never touch it), in two places:

| File | Holds |
|---|---|
| `tasks.json` | `status`: `todo · in_progress · blocked · done`, absent = `todo`; resumed from |
| `tasks/tracker.md` | **Status** and **Step** per task, for you to read |

**Step** is `SELECT · RED · GREEN · REFACTOR · GATE · COMMIT`, or for `blocked` the reason.

| When | status / step |
|---|---|
| picked | `in_progress` / `SELECT` |
| test-author dispatched | `in_progress` / `RED` |
| good red quoted | `in_progress` / `GREEN` |
| implementer green | `in_progress` / `REFACTOR`, then `GATE` |
| about to commit | `done` / `COMMIT` (rides in the commit) |
| the commit fails | `blocked` / `COMMIT — <first line of the failure>`, never `done` |
| the ladder ran out | `blocked` / `<step> — <reason>` |
| a task it depends on is blocked | `blocked` / `dep T<n> blocked` |

`tdd: false` skips the RED and GREEN rows.

A `blocked` status that gets committed, alone or with another task, carries no `Task:` or `AC:`
trailer for the blocked task: those lines mark delivered work, and review-full traces a task's
commits by them.

**Resuming.** `done` is skipped; `in_progress` goes back to `todo` (never committed: say which,
and whether its changes are still in the tree); `blocked` is asked: retry, or leave it and its
dependents.

**The session's own task list,** when it has one (`TaskCreate` / `TaskUpdate`), mirrors the
status, one item per task with the step in its label. It's a view, never the source: when they
disagree, `tasks.json` wins. No such tools → skip it.
