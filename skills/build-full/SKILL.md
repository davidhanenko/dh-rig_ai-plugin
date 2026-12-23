---
name: build-full
model: inherit
effort: high
argument-hint: "<slug> [--in <module>]"
description: >
  Builds a feature from docs/features/<slug>/tasks.json test first: per task, in dependency order,
  a failing test for its criteria, then everything the task describes, the repo's checks and one
  commit tagged with the task and criterion ids. Use when the user says "build {slug}", "implement
  {slug}", "TDD {slug}", or types /dh-rig:build-full. Builds small features and review fixes in
  the session, larger ones through agents, one at a time or in parallel worktrees; records
  progress so a stopped run resumes, and never weakens a test. Needs tasks.json; for a plan.md,
  use execute.
---

# build-full

Turns the task list into tested, committed code. Every task goes through the same cycle: a
failing test first, then the whole task, a tidy-up, the checks, one commit. The tests check the
criteria and the cases each task file quotes, so what you chose in tests-full is what gets tested.
Who does the work scales with the size: XS/S features and `R` tasks (the big review fixes;
review-full makes the small ones itself) are built here, in the session; from M, by test-author and
implementer agents. It doesn't review its own work: review-full does that next, with fresh eyes.

**Contents:** [Fast path](#fast-path) · [Rules](#rules) · [Inputs](#inputs) · [Steps](#steps) ·
[Done when](#done-when) · [References](#references)

## Fast path

**When:** the feature is XS or S (`.size`), or only `R` tasks are left. Anything else →
[Steps](#steps).

1. Check the list, find the commands, order and resume (steps 1–3). One task at a time, no
   worktrees.
2. Print the banner (step 5) with `build = inline`.
3. Each task, inline, per the [cycle](references/cycle.md#inline-xss-and-r-tasks): a failing test
   for each criterion, run on its own, the first run classified and the failing line quoted; then
   [the whole task](references/cycle.md#building-the-task); then the task gate (its test files, the
   task suite, lint, type check); then one commit with its `Task:` and `AC:` trailers.
4. The `R` tasks as one batch, per the [cycle](references/cycle.md#the-review-fix-batch): every
   test, one red run, the code, one gate, one commit with every trailer. A test-only finding: the
   stricter test, shown failing against the regression it names.
5. The end gate, once (step 8): the full suite, integration when it's available, the verifier only
   when the run changed a dependency or the build. Then the handoff.

**Still holds:** test first with the failing line quoted; a test frozen once its red is quoted;
no test weakened, new or old; status in `tasks.json` and `tracker.md` at every step; nothing
outside the level.

**Open only when needed:** [commands](references/commands.md) when the settings and the map name
no test command; [inputs](references/inputs.md) for a migration or UI task, or a quote that falls
short; the rest of the [cycle](references/cycle.md) when a red outlasts its retries.
[parallel](references/parallel.md) is never needed here.

## Rules

- **Test first.** No production code before a test fails for the right reason, and the failing
  line is quoted. `tdd: false` skips this, with a warning on every run.
- **The task is the goal, the test a checkpoint.** Whoever writes the code builds everything the
  task describes, done properly, in whatever files that takes, the way they would if you had asked
  for it directly ([the rule](references/cycle.md#building-the-task)). A passing test doesn't make
  the task done.
- **Who writes depends on the size.** XS/S features and every `R` task are built inline: this
  skill writes the failing test, then the code ([cycle](references/cycle.md#inline-xss-and-r-tasks)).
  From M (a missing `.size` counts as M), every task goes to `dh-rig:test-author` for the failing
  test, then `dh-rig:implementer` for the code, and this skill only reads, writes the status and
  commits. A test written by whoever writes the code bends to that code, so inline the test is
  frozen once its red is quoted: the code never edits it, and a test that looks wrong goes to the
  ladder's question. A tool without subagents builds every size inline
  ([tool-adapters](../_shared/tool-adapters.md)).
- **A test is never weakened to pass,** the new one or any already in the repo. A criterion that
  contradicts an existing test is a clash, never a reason to edit, delete or replace the old test:
  you decide, and the fix goes to spec-full or clarify-full. Headless → the task is `blocked`
  with both quoted.
- **The repo's way.** Its commands, its test places, its libraries, the closest existing code to
  copy. A new library only with your OK.
- **Nothing outside the level.** In a module with its own level, the build (inline or by the
  agents) stays inside the module's writable paths, and every path a task changed must be inside
  them before it's committed. One outside → the task is rolled back and `blocked` /
  `Needs <level>: <path>` ([cycle](references/cycle.md#commit),
  [wrappers](../_shared/wrappers.md#read-up-write-home)).
- **The task file is the brief.** Whoever builds the task reads it first and opens the upstream
  file it quotes only when the quote falls short or the code disagrees
  ([inputs](references/inputs.md)).
- **One commit per task,** made by this skill, never by an agent. Two exceptions share one gate
  and one commit: tasks that can't compile apart (a shared contract file), and the `R` tasks,
  built as one batch.
- **A gate per task, the full checks once.** Each task's gate runs its own test files, the task
  suite (`cmd_test_task`, else the unit command), lint and type check. The full suite, the
  integration tests and the verifier run once, after the last task (step 8).
- **Progress on disk at every step,** in `tasks.json` and `tasks/tracker.md`, by one writer: this
  skill. A crashed run leaves the tracker showing where it stopped.
- **Never a broken tree.** A task that can't get green is rolled back to the last green commit.
  A red end gate is fixed forward, or the task that caused it is reverted.
- **Ask only what can't be found out:** a task left blocked by an earlier run (retry or leave), a
  file a task needs that holds uncommitted changes of yours,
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
- The task files, `tasks/_epic.md` (the waves and the verifier forecast), `tasks/tracker.md`, and
  what the builder reads when a quote falls short: spec, test plan, data model and staged
  migrations, contracts, screens, design, ADRs, the architecture map and the design system. The
  list and how each is used → [inputs](references/inputs.md).
- `docs/features/<slug>/.size`: decides who builds (XS/S inline, M and larger the agents) and
  whether a wave may run in parallel (M and larger), and raises the agents' effort on L/XL
  ([agent-roster](../_shared/agent-roster.md#scale-with-feature-size)). Missing → M.
- `.claude/dh-rig.local.md`. Missing → create it with its defaults and patch `.gitignore`, per
  [settings-file](../_shared/settings-file.md), and say so in one line; values are changed only by
  `/dh-rig:config-proj`. The keys this skill reads:

  | Keys | What they do here |
  |---|---|
  | `tdd`, `stop_on_red`, `max_red_retries` | test first; stop or go on past a red task; tries |
  | `max_parallel_agents`, `isolation` | parallel or one at a time (step 4) |
  | `gate_lint`, `gate_vet`, `require_integration` | which checks the gates run |
  | `cmd_test_unit`, `cmd_test_task`, `cmd_test_full`, `cmd_test_integration`, `cmd_lint`, `cmd_vet` | win over detection; `cmd_test_task` runs per task and `cmd_test_full` at the end, each the unit command when empty |
  | `auto_commit`, `branch_strategy` | per task, per wave or no commits; feature branch or current |
  | `model_*`, `effort_*`, `judgment_model` | the agents' models, per the roster |

  Models resolve per [agent-roster](../_shared/agent-roster.md#override-precedence-highest-wins).
  `team_mode` or `workflow_mode` still in the file → one line in the banner: no longer used.

## Steps

1. **Check the task list.** It parses, every task has the fields tasks-full writes, every `file`
   exists, `deps` name real ids and have no cycle (a cycle stops the run: it's a tasks-full fix).
   A task with no `file` runs from the JSON fields and the spec, and the banner says so.

2. **Find the commands.** Unit tests, the task and full suites, integration tests, lint, type
   check, per [commands](references/commands.md). A command counts only when the repo or the
   settings name it: never one made up from the language, a guess at the runner, or tests deleted
   in the history. No unit test command → stop before any task, with nothing written: test first
   needs one; point to the test plan's open point when there is one. Lint or type check not found
   → that check is skipped, said in one line.

3. **Order the tasks and resume.** Sort by `deps` into waves. Tasks that touch the same file, and
   migration tasks, are chained so they never run at once. `R` tasks go last, as one batch. Read
   each task's `status` from `tasks.json`: `done` → skipped; `in_progress` → back to `todo` (never
   committed; say which); `blocked` → ask whether to retry it or leave it with its dependents. All
   `done` → say so and go to step 8.

4. **Choose one at a time or parallel.** Parallel when all hold: `max_parallel_agents` above 1,
   `isolation: worktree`, at least two tasks ready at once, and the feature is M or larger. XS/S,
   `auto_commit: off`, outside git, or a tool without subagents → one at a time. `R` tasks never
   run in parallel: they're one inline batch. How a parallel wave runs →
   [parallel](references/parallel.md).

5. **Banner, branch, roadmap.** Print what will happen before any code is written:

   ```
   build-full — <slug>
     run          = parallel, up to 3 tasks    [max_parallel_agents=3, widest wave=3, size=M]
     build        = agents: test-author sonnet/medium · implementer sonnet/high
     test first   = on
     per task     = its tests · task suite `<cmd>` · lint `<cmd>` · type check —
     at the end   = full suite `<cmd>` · integration `<cmd>` (available) · verifier if deps or build change
     commit       = per task, branch <name>
     tasks        = 7 (2 done, 5 to build) in 4 waves · review fixes R1–R3, one batch, inline
   ```

   XS/S: `run = one at a time` and `build = inline [size=S]`. With module levels, the first line
   names the level: `build-full — billing/<slug>`. Then the branch: `branch_strategy: feature` on
   the default branch → create a feature branch first (in a module, `feat/<module>-<slug>`). Then,
   when `docs/roadmap.md` has a step for this feature not yet `building`, set it and commit it
   alone: `docs(<scope>): <slug> roadmap.md building`.

6. **Build each task** through the [cycle](references/cycle.md), by size:
   - **XS/S** → inline ([cycle](references/cycle.md#inline-xss-and-r-tasks)): this skill writes
     the failing test, one per criterion and per quoted case, runs it and quotes the failing line;
     then builds the whole task, tidies, and runs the task gate.
   - **M and larger** → dispatch `dh-rig:test-author`, which writes the failing test, one per
     criterion and per quoted case, and quotes the failing line; then dispatch
     `dh-rig:implementer`, which builds the whole task, tidies, and runs the task gate. This skill
     writes the status at each step, and writes no test or code.
   - **`R` tasks,** whatever the feature's size, once every other task is `done` or `blocked` →
     one inline batch ([cycle](references/cycle.md#the-review-fix-batch)).

   A **clash** (the criterion contradicts a test already in the repo) or implementer `ESCALATED`
   → the ladder's step 4: ask you; headless → `blocked` with the reason. A migration task first
   puts its staged migrations live, per
   [inputs](references/inputs.md#staged-migrations-go-live-first). A UI task builds to its
   screens and reuses the design system's components
   ([inputs](references/inputs.md#ui-tasks)).

7. **Commit each task** when its gate is clean: the paths it changed plus `tasks.json` and
   `tracker.md`, with a `Task:` trailer and one `AC:` trailer per criterion it makes true. The
   `R` batch gets one commit with every task's `Task:` and `AC:` trailers. Only that commit
   carries them: a `blocked` status committed alone has no `Task:` or `AC:` line, since
   review-full reads them as delivered work. A red that outlasts the ladder → `blocked` with the
   reason, then `stop_on_red` decides: stop the run, or go on and block only the tasks that
   depend on it.

8. **The end gate, once; then hand off.** After the last task:
   - **The full suite:** `cmd_test_full`, else the unit command; the project's when the run
     changed a module the level builds on
     ([commands](references/commands.md#a-module-it-builds-on)). Not run again when it's the same
     command the last task gate ran green and nothing changed since: say so.
   - **Integration,** per `require_integration`: green, or not run with the reason.
   - **The verifier,** only when this run's commits changed a dependency (a manifest or lockfile)
     or the build (build, toolchain or CI config), per `git diff --name-only` over the run's
     commits: dispatch `dh-rig:verifier` once and report its table
     ([when the verifier is needed](../_shared/agent-roster.md#when-the-verifier-is-needed)).
     `_epic.md`'s `Verifier:` line is a forecast: when it says `needed` and the diff touched
     neither, one line says so and the verifier doesn't run.

   A red end gate → find the task whose change broke it and fix forward per the cycle's ladder,
   in a commit with that task's `Task:` trailer and no `AC:` line; still red → `git revert` that
   task's commit and set it `blocked` / `END — <failing test>`. Never by weakening a test. Then
   run **Done when** on the files on disk, and the [handoff](../_shared/handoff.md):
   - **What I did:** run mode and who built, tasks committed, skipped and blocked (with reasons),
     gate results per task and the end gate, the commits with short SHAs, the verifier result or
     why it didn't run, every problem seen and not fixed (`file:line`, what goes wrong),
     `self-check: N/8 pass`.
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
2. Every task's test was written and run before its code, its first run classified and its
   failing line quoted, or the code that already does it named (unless `tdd: false`): from M by
   test-author, with the code by implementer (unless the tool has no subagents); XS/S and `R`
   tasks inline. A test-only `R` task's test was shown failing against the regression its finding
   names. No line of a test already in the repo was removed or changed (a test-only `R` task may
   add assertions to the test its finding names).
3. With a `test-plan.md`, every case a task file quotes has a test.
4. Every task gate was green: its test files and the task suite, lint and type check clean or
   skipped with a line. The end gate: the full suite green; integration green, or not run with
   the reason.
5. `tasks.json` and `tracker.md` show the same final status for every task.
6. Every migration task put its migration live in the repo's tool, then applied and undid it.
7. The banner was printed before the first task.
8. The verifier ran when the run's commits changed a dependency or the build, or Run next
   suggests it.

## References

- [references/inputs.md](references/inputs.md): the task list, the brief, what the builder reads,
  migrations, UI tasks (steps 1, 6).
- [references/commands.md](references/commands.md): finding the commands (step 2).
- [references/cycle.md](references/cycle.md): the per-task cycle inline and with agents, the
  review-fix batch, the ladder, the status (steps 6, 7, 8).
- [references/parallel.md](references/parallel.md): a parallel wave (step 4).
- Agents: [test-author](../../agents/test-author.md), [implementer](../../agents/implementer.md),
  [verifier](../../agents/verifier.md).
