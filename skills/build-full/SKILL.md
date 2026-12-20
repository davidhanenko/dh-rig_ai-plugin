---
name: build-full
model: inherit
effort: medium
argument-hint: "<slug> [--in <module>]"
description: >
  Builds a feature from docs/features/<slug>/tasks.json test first: per task, in dependency order,
  a failing test for its criteria, the least code that passes, the repo's checks and one commit
  tagged with the task and criterion ids. Use when the user says "build {slug}", "implement
  {slug}", "TDD {slug}", or types /dh-rig:build-full. Runs tasks one at a time or in parallel
  worktrees, records progress so a stopped run resumes, and never weakens a test. Needs
  tasks.json; for a plan.md, use execute.
---

# build-full

Turns the task list into tested, committed code. Every task goes through the same cycle: a
failing test first, the least code that passes it, a tidy-up, the checks, one commit. The tests
check the criteria and the cases each task file quotes, so what you chose in tests-full is what
gets tested. It doesn't review its own work: review-full does that next, with fresh eyes.

**Contents:** [Rules](#rules) · [Inputs](#inputs) · [Steps](#steps) · [Done when](#done-when) ·
[References](#references)

## Rules

- **Test first.** No production code before a test fails for the right reason, and the failing
  line is quoted. `tdd: false` skips this, with a warning on every run.
- **The agents write the tests and the code.** Every task, however small, goes to
  `dh-rig:test-author` for the failing test, then `dh-rig:implementer` for the code: this skill
  never writes a test or a line of production code itself. It reads, writes the status and
  commits. A test written by whoever writes the code bends to that code. Inline is only the
  fallback for a tool without subagents ([tool-adapters](../_shared/tool-adapters.md)).
- **A test is never weakened to pass,** the new one or any already in the repo. A criterion that
  contradicts an existing test is a clash, never a reason to edit, delete or replace the old test:
  you decide, and the fix goes to spec-full or clarify-full. Headless → the task is `blocked`
  with both quoted.
- **The repo's way.** Its commands, its test places, its libraries, the closest existing code to
  copy. A new library only with your OK. Nothing outside the task's `files_hint`.
- **Nothing outside the level.** In a module with its own level, the agents get the module's
  writable paths, and every path a task changed must be inside them before it's committed. One
  outside → the task is rolled back and `blocked` / `Needs <level>: <path>`
  ([cycle](references/cycle.md#commit), [wrappers](../_shared/wrappers.md#read-up-write-home)).
- **The task file is the brief.** Agents read it first and open the upstream file it quotes only
  when the quote falls short or the code disagrees ([inputs](references/inputs.md)).
- **One commit per task,** made by this skill, never by an agent. Tasks that can't compile apart
  (a shared contract file) share one gate and one commit.
- **Progress on disk at every step,** in `tasks.json` and `tasks/tracker.md`, by one writer: this
  skill. A crashed run leaves the tracker showing where it stopped.
- **Never a broken tree.** A task that can't get green is rolled back to the last green commit.
- **Ask only what can't be found out:** a task left blocked by an earlier run (retry or leave),
  the commands when nothing in the repo shows them, a test or criterion that may be wrong (a
  clash with an existing test included), a new library. Everything else is read from disk.
- **Where it runs.** Plan Mode: the run plan (banner, task order, commands) comes back in the
  conversation, nothing is written. Headless: no questions; what would ask you marks the task
  `blocked` with the reason. Outside a git repo: one task at a time, no commits, said once.

## Inputs

- **Where:** the wrapper per [wrappers](../_shared/wrappers.md#finding-the-wrapper); every
  `docs/…` path below is in it, and nothing is written outside its writable paths.
- `<slug>`: the feature. Not given → the one with a `tasks.json` that has tasks not `done`;
  several → ask which.
- `docs/features/<slug>/tasks.json`: required. Missing or not valid JSON → stop with "No task
  list for `<slug>` yet: run `/dh-rig:tasks-full <slug>` first." A `_scaffold` list goes to
  `/dh-rig:scaffold-proj` instead.
- The task files, `tasks/_epic.md` (the waves and the verifier line), `tasks/tracker.md`, and what
  the agents read when a quote falls short: spec, test plan, data model and staged migrations,
  contracts, screens, design, ADRs, the architecture map and the design system. The list and how
  each is used → [inputs](references/inputs.md).
- `docs/features/<slug>/.size`: raises the agents' effort on L/XL
  ([agent-roster](../_shared/agent-roster.md#scale-with-feature-size)). Missing → M.
- `.claude/dh-rig.local.md`. Missing → create it with its defaults and patch `.gitignore`, per
  [settings-file](../_shared/settings-file.md), and say so in one line; values are changed only by
  `/dh-rig:config-proj`. The keys this skill reads:

  | Keys | What they do here |
  |---|---|
  | `tdd`, `stop_on_red`, `max_red_retries` | test first; stop or go on past a red task; tries |
  | `max_parallel_agents`, `isolation` | parallel or one at a time (step 4) |
  | `gate_lint`, `gate_vet`, `require_integration` | which checks the gate runs |
  | `cmd_test_unit`, `cmd_test_integration`, `cmd_lint`, `cmd_vet` | win over detection |
  | `auto_commit`, `branch_strategy` | per task, per wave or no commits; feature branch or current |
  | `model_*`, `effort_*`, `judgment_model` | the agents' models, per the roster |

  Models resolve per [agent-roster](../_shared/agent-roster.md#override-precedence-highest-wins).
  `team_mode` or `workflow_mode` still in the file → one line in the banner: no longer used.

## Steps

1. **Check the task list.** It parses, every task has the fields tasks-full writes, every `file`
   exists, `deps` name real ids and have no cycle (a cycle stops the run: it's a tasks-full fix).
   A task with no `file` runs from the JSON fields and the spec, and the banner says so.

2. **Find the commands.** Unit tests, integration tests, lint, type check, per
   [commands](references/commands.md). A command counts only when the repo or the settings name
   it: never one made up from the language, a guess at the runner, or tests deleted in the
   history. No unit test command → stop before any task, with nothing written: test first needs
   one; point to the test plan's open point when there is one. Lint or type check not found →
   that check is skipped, said in one line.

3. **Order the tasks and resume.** Sort by `deps` into waves. Tasks that touch the same file, and
   migration tasks, are chained so they never run at once. Read each task's `status` from
   `tasks.json`: `done` → skipped; `in_progress` → back to `todo` (never committed; say which);
   `blocked` → ask whether to retry it or leave it with its dependents. All `done` → say so and
   go to step 8.

4. **Choose one at a time or parallel.** Parallel when all hold: `max_parallel_agents` above 1,
   `isolation: worktree`, at least two tasks ready at once, and the feature is M or larger or has
   four or more tasks. `auto_commit: off`, outside git, or a tool without subagents → one at a
   time. How a parallel wave runs → [parallel](references/parallel.md).

5. **Banner, branch, roadmap.** Print what will happen before any code is written:

   ```
   build-full — <slug>
     run          = parallel, up to 3 tasks    [max_parallel_agents=3, widest wave=3, size=M]
     test first   = on
     commands     = unit `<cmd>` · integration `<cmd>` (available) · lint `<cmd>` · type check —
     agents       = test-author sonnet/medium · implementer sonnet/medium
     commit       = per task, branch <name>
     tasks        = 7 (2 done, 5 to build) in 4 waves
   ```

   With module levels, the first line names the level: `build-full — billing/<slug>`. Then the
   branch: `branch_strategy: feature` on the default branch → create a feature branch first (in
   a module, `feat/<module>-<slug>`). Then, when `docs/roadmap.md` has a step for this feature not yet `building`, set it and
   commit it alone: `docs(<scope>): <slug> roadmap.md building`.

6. **Build each task** through the [cycle](references/cycle.md), for every task whatever its
   size: dispatch `dh-rig:test-author`, which writes the failing test, one per criterion and per
   quoted case, and quotes the failing line; then dispatch `dh-rig:implementer`, which writes the
   least code that passes, tidies, and runs the gate; this skill writes the status at each step,
   and writes no test or code. test-author reports a **clash** (the criterion contradicts a test
   already in the repo) or implementer `ESCALATED` → the ladder's step 4: ask you; headless →
   `blocked` with the reason. A migration task first puts its staged migrations live, per
   [inputs](references/inputs.md#staged-migrations-go-live-first). A UI task builds to its
   screens and reuses the design system's components
   ([inputs](references/inputs.md#ui-tasks)).

7. **Commit each task** when its gate is clean: its own paths plus `tasks.json` and
   `tracker.md`, with a `Task:` trailer and one `AC:` trailer per criterion it makes true. Only
   that commit carries them: a `blocked` status committed alone has no `Task:` or `AC:` line,
   since review-full reads them as delivered work. A red
   that outlasts the ladder → `blocked` with the reason, then `stop_on_red` decides: stop the
   run, or go on and block only the tasks that depend on it.

8. **Check, verify, hand off.** Run **Done when** on the files on disk. When `_epic.md` says
   `Verifier: needed` and every task is `done`, dispatch `dh-rig:verifier` once and report its
   table ([when the verifier is needed](../_shared/agent-roster.md#when-the-verifier-is-needed)).
   Then the [handoff](../_shared/handoff.md):
   - **What I did:** run mode, tasks committed, skipped and blocked (with reasons), gate results
     per task, the commits with short SHAs, the verifier result, `self-check: N/8 pass`.
   - **Review:** the committed diff and `docs/features/<slug>/tasks/tracker.md`.
   - **Run next:** `/clear` (recommended), then `/dh-rig:review-full <slug>`. Tasks left blocked →
     name what unblocks them first; the verifier needed but not run → suggest it with the reason.
     A `Needs <level>` block → the command that does it there, with `--in <level>`. In a module,
     every command carries `--in <module>`.

## Done when

The structural self-check ([self-check](../_shared/self-check.md)) re-reads the files and the git
log:

1. Every task is committed test first, with a clean gate and its `Task` and `AC` trailers, or is
   `blocked` with a reason. In a module, no commit touches a path outside its writable paths and
   the repo-wide files.
2. Every task's test came from test-author and its code from implementer (unless the tool has no
   subagents), its first test run was classified and its failing line quoted (unless
   `tdd: false`), and no test already in the repo was edited or deleted.
3. With a `test-plan.md`, every case a task file quotes has a test.
4. Unit tests green; integration green, or not run with the reason; lint and type check clean, or
   skipped with a line.
5. `tasks.json` and `tracker.md` show the same final status for every task.
6. Every migration task put its migration live in the repo's tool, then applied and undid it.
7. The banner was printed before the first task.
8. The verifier ran when `_epic.md` says it's needed, or Run next suggests it.

## References

- [references/inputs.md](references/inputs.md): the task list, the brief, what agents read,
  migrations, UI tasks (steps 1, 6).
- [references/commands.md](references/commands.md): finding the commands (step 2).
- [references/cycle.md](references/cycle.md): the per-task cycle, the ladder, the status
  (steps 6, 7).
- [references/parallel.md](references/parallel.md): a parallel wave (step 4).
- Agents: [test-author](../../agents/test-author.md), [implementer](../../agents/implementer.md),
  [verifier](../../agents/verifier.md).
