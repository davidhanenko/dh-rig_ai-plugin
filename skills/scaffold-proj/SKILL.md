---
name: scaffold-proj
model: inherit
effort: medium
argument-hint: "[--in <module>]"
description: >
  Builds an empty project's skeleton from the foundation init-proj decided: the folders and entry
  point, the test harness and a smoke test, the migration tool when there's a datastore, CI and
  CLAUDE.md. Use after init-proj on an empty repo, when the user says "scaffold the project",
  "build the skeleton", or types /dh-rig:scaffold-proj. Proves it with one smoke test (it builds,
  starts, runs the empty suite, applies and reverts a migration) and commits it as one commit.
  Never re-decides the stack. With --in <module>, builds a new module's skeleton inside the
  module's own paths.
---

# scaffold-proj

Turns the foundation init-proj decided on an empty repo into a repo that builds, starts, tests
and, with a datastore, migrates. After it, features are built into a real skeleton with spec-full
or plan-feature. You decided the foundation in init-proj; this skill only builds it.

For a new module that init-proj planned inside a mapped project
([wrappers](../_shared/wrappers.md)), it builds the module's skeleton the same way, inside the
module's own paths and on the project's stack.

**Contents:** [Rules](#rules) · [Inputs](#inputs) · [Steps](#steps) · [Done when](#done-when) ·
[References](#references)

## Rules

- **Write nothing outside a repo, in Plan Mode, or headless.** Outside a git repo, stop and say why.
  In Plan Mode, or headless with a question your message doesn't answer
  ([headless](../_shared/ask-style.md#headless)), list the files each task would create and the
  smoke test it would run, and write nothing.
- **Build what was decided, never decide.** The map and its ADRs are the only source of the stack,
  the structure and the conventions. When the map leaves something the tasks need open, stop, name
  it, and point to init-proj. Don't fill it in here.
- **One smoke test is the red→green anchor.** The scaffold tasks have no acceptance criteria, so
  the test is structural: red means it doesn't build, start or run its tooling; green means all of
  it does. No test per folder.
- **Inline and in order.** The tasks run one after another in this session: no parallel run,
  no build-full engine. `_scaffold` isn't a feature: it has no spec, no ACs and no
  `.size`.
- **Not done while red.** The smoke test gets at most 2 fix cycles. Still red → no commits, and
  you're told which command failed and how.
- **Asks nothing.** Everything it needs is in the map and the plan.
- **A module's skeleton stays in the module.** Every file it writes is inside the module's `owns`.
  Wiring the module into the hub is a project-level change: it's named in the handoff, never made
  here.

## Inputs

- **Where:** the wrapper per [wrappers](../_shared/wrappers.md#finding-the-wrapper). In a module,
  every `docs/…` path below is in the module's folder, and a key its map leaves out is read from
  the project's map.
- **Required:** `docs/architecture.md` with `mode: greenfield-bootstrap`: the kind of product, the
  stack, the structure, the conventions, and the keys `build_cmd`, `test_cmd`, `lint_cmd`,
  `migration_tool` and `frontend`.
- **Read when it's there:** `docs/features/_scaffold/tasks.json`, the plan of tasks S1–S5 per
  [the contract](../init-proj/references/foundation.md#scaffold-tasksjson). Missing → derived from
  the map.
- `docs/adr/`, for the foundational ADRs behind the picks.
- `.claude/dh-rig.local.md`, for `auto_commit`; missing → defaults. This skill never creates or
  changes the settings file.

## Steps

1. **Check where you are.** Not a git repo → stop (Rules). Plan Mode or headless → no-write mode
   for the rest of the run.

2. **Read the foundation.**
   - No map → stop: nothing has been decided to build; run `/dh-rig:init-proj`. A map with
     `mode: current` → the repo is already built; run `/dh-rig:spec-full <slug>` or
     `/dh-rig:plan-feature <slug>`.
   - `tasks.json` there → check it against the contract. A field missing or wrong → stop and name
     it; your file isn't overwritten. Missing → derive S1–S5 from the map and the contract, S3 only
     with a datastore, and say so in one line. The derived plan isn't written to disk. In a
     module, the contract is [the module's](../init-proj/references/foundation.md#a-new-module):
     S1, S2 and S5, S3 only when modules keep their own migrations, no S4.
   - Something a task needs is open in the map, such as an empty `test_cmd` or a datastore with no
     `migration_tool` → stop (Rules).

3. **Skip what's already built.** A task whose `dod` already holds is skipped and named in the
   handoff. Every task holds and the smoke test is green → say the skeleton is built and stop.

4. **Build the tasks** in `deps` order. For each one, create the files its `files_hint` names, to
   the map's structure and conventions, then check its `dod`. A task that doesn't apply is dropped
   with the reason stated, never skipped in silence. S2 writes the smoke test. S5 writes CLAUDE.md
   with the sections of the [knowledge layout](../_shared/knowledge-layout.md). In a module, S5
   writes the module's own `CLAUDE.md`: at most 80 lines, only what the project's doesn't say.

5. **Run the smoke test** with the map's commands:
   - it builds (`build_cmd`);
   - it starts, by the kind of product: a service starts and answers, a CLI's entry point runs, a
     library imports;
   - the empty test suite runs (`test_cmd`);
   - with S3, the first migration applies and reverts (`migration_tool`).

   In a module: the project still builds (`build_cmd`, when it has one); the module imports, the
   way the project loads its modules; the project's test command runs the module's suite; with
   S3, the module's first migration applies and reverts.

   Red → fix and run it again, at most 2 times. Still red → no commits; the handoff gives the
   failing command and its output, and the files stay on disk for you to look at.

6. **Bring the keys in line.** When a command that worked differs from the map's key (`build_cmd`,
   `test_cmd`, `lint_cmd`, `migration_tool`), update the key. build-full and fix-aid run these
   commands, so a stale key breaks every later feature. In a module, only the module map's keys
   change; a wrong key in the project's map is reported as `Needs project: …`, never edited.

7. **Check, commit, hand off.** Run items 1–4 of **Done when**, and item 6 in a module (fix and
   re-check at most twice).
   Pass → commit per [write-and-commit](../_shared/write-and-commit.md):
   - the skeleton as one commit, `chore: materialize the skeleton` (roadmap-proj looks for this
     message);
   - then the map: `mode: current`, `reflects_commit` = the skeleton commit's short SHA,
     `updated_at` today, as one commit, `docs: architecture.md (reflects <sha>)`. Then check item 5.

   In a module, both take the module's scope: `chore(<module>): materialize the skeleton` (the
   module's roadmap-proj looks for this one), then `docs(<module>): architecture.md (reflects
   <sha>)`.

   Fail → no commits, and say what failed. `auto_commit: off` → the handoff prints both commits'
   commands, and the map change goes last, since it needs the skeleton's SHA.

   Then the [handoff](../_shared/handoff.md), one line each:
   - **What I did:** the tasks built, skipped or dropped (with the reason), the smoke test result,
     the commits with short SHAs, and `self-check: N/N pass` or the items that failed.
   - **Review:** the skeleton commit's diff and `docs/architecture.md`.
   - **Run next,** with `/clear` (recommended) before the command: a product brief and no
     `docs/roadmap.md` → `/dh-rig:roadmap-proj`. Otherwise `/dh-rig:spec-full <slug>` (acceptance
     criteria) or `/dh-rig:plan-feature <slug>` (the quick flow).
   - **In a module:** first the wiring, which is the project level's change:
     `/dh-rig:plan-feature wire-<module> --in /`, naming where the hub registers modules (the
     project map's wiring convention). Then the module's own work with `--in <module>`:
     `/dh-rig:roadmap-proj` when it has a brief, else `/dh-rig:spec-full <slug>` or
     `/dh-rig:plan-feature <slug>`.

   No-write mode: the handoff lists what would be built, with no files and no commits.

## Done when

The structural self-check ([self-check](../_shared/self-check.md)) reads the repo and the command
output, not the plan in memory:

1. The smoke test ran in this session and is green, with its output in hand.
2. Every task in the plan is built, skipped because its `dod` already held, or dropped with a
   reason.
3. The map's keys are the commands that just ran.
4. Every `files_hint` path exists and isn't gitignored.
5. The map says `mode: current`, and `reflects_commit` is the skeleton commit's short SHA.
6. In a module: every file written is inside the module's `owns` (`git status --porcelain`), and
   nothing in the hub changed.

Item 5 is checked after the commits, because the SHA exists only then. It doesn't count when
`auto_commit` is off.

## References

- [init-proj/references/foundation.md](../init-proj/references/foundation.md): the choices, and the
  scaffold `tasks.json` contract (step 2).
- [knowledge-layout](../_shared/knowledge-layout.md): CLAUDE.md's sections (S5).
- [write-and-commit](../_shared/write-and-commit.md) and [handoff](../_shared/handoff.md): step 7.
