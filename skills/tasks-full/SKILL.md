---
name: tasks-full
model: inherit
effort: medium
argument-hint: "<slug> [--in <module>]"
description: >
  Breaks a specified feature into small tasks before it's built: docs/features/<slug>/tasks/ (an
  epic with the waves, a tracker, one self-contained file per task) and tasks.json, the list
  build-full runs. Each task quotes the story, criteria and design pieces it needs and names the
  paths it touches. Use when the user says "tasks for {slug}", "break down {slug}", "plan the work
  for {slug}", or types /dh-rig:tasks-full. Each task is a day or less; shows the breakdown once;
  a re-run keeps started tasks. Needs spec.md.
---

# tasks-full

Turns a feature's spec and design into small tasks that an agent can build one at a time. Each
task file carries the exact slices of the spec, the design, the model and the contract it needs,
each with the place it came from, so the agent building it works from the file instead of
rebuilding the context. `tasks.json` holds the same list for build-full and the agents.

**Contents:** [Fast path](#fast-path) · [Rules](#rules) · [Inputs](#inputs) · [Steps](#steps) ·
[tasks.json](#tasksjson) · [Done when](#done-when) · [References](#references)

## Fast path

**When:** an XS or S feature (`.size`), no `sad.md`, and a map that's current for the code it
touches. Anything else → [Steps](#steps).

1. Read the spec, the map, `CONTEXT.md`, and the test plan, model or contract when they exist.
   Design notes in `_epic.md`: a few lines, the files touched and the rules not to break (step 1).
2. No scan: the map gives the layout (step 2). The explorer runs only if the map turns out stale
   for these files.
3. Draft the tasks (step 3): usually one to three, each a day or less, every AC in one, with
   `deps`, `blocks`, the waves, a DoD sentence and the verifier forecast.
4. Review once (step 4), write the files from the three templates read from disk (step 5), check
   and commit (step 6).

**Still holds:** every AC in a task; each task file quotes its slices with their sources; tests
belong to their task; a re-run never rewrites a started task.

**Open only when needed:** [lookup-order](../_shared/lookup-order.md) and the
[agent-roster](../_shared/agent-roster.md) when the map is stale;
[size-matrix](../_shared/size-matrix.md#triggers--the-optional-steps) when the design notes show a
new part or a hard-to-undo choice. The templates are always read.

## Rules

- **A task file stands on its own.** It quotes what the task needs (its user story, its ACs word
  for word, the columns and operations it touches, the flow steps it builds, the rules it must
  not break) and ends each quote with where it came from:
  `<file> §<section>, <id>, verbatim|abridged`, plus the link. Never "see the spec". Only this
  task's slice: a task carrying another task's context is as broken as one carrying none. The
  source always wins over the quote.
- **The work sets the number of tasks.** No minimum and no target. A task is split when it's over
  a day of work, or when the quotes it needs go past the `context_budget` bands
  ([task template](templates/task.md)). A task that can't be committed without breaking the build
  is merged into the one that needs it: a change to a shared type that existing code must satisfy
  goes in with its first user. When several users still need their own tasks, they all list the
  shared file in `files_hint`, so build-full runs them one after another and may commit them
  together.
- **The repo's layout, not ours.** `files_hint` names real paths from the map and the code (a
  migration task names its staged folder `docs/features/<slug>/migrations/<NN>_*`). Each task
  names the existing code closest to what it builds, by `file:line`, or says there is none. The
  `layer` label says what kind of work it is; build-full uses it to order work: `migration` tasks
  run one at a time, `ui` tasks may run side by side, and tasks that share a path run one after
  another.
- **Tasks stay in their level.** In a module with its own level, every `files_hint` is inside the
  module's writable paths ([wrappers](../_shared/wrappers.md#read-up-write-home)). Work the feature
  needs anywhere else (the hub registering it, a root dependency, a shared type) is no task:
  `_epic.md` lists it under Needs from other levels, with the command that plans it there. An AC
  that also needs that work keeps a task for the module's side, and the need names the AC. A
  module this one [builds on](../_shared/wrappers.md#builds-on) is no need: its code and tests are
  writable paths, so its change is a task, which quotes that module's Key invariants and the
  Accepted ADRs it must keep.
- **Tests belong to their task.** build-full writes each task's test first, so there's no separate
  test task for one task's code. A `tests` task is only for tests no single task owns, like an
  end-to-end run through the UI.
- **`ui` tasks only with a UI.** The `ui` layer appears only when the feature has a screen
  ([size-matrix](../_shared/size-matrix.md#surfaces)). A `ui` task names the components and
  tokens it reuses from `docs/design-system.md`, a new component only when none fits, and the
  `SCR-NN` ids and states from `screens.md` when it exists.
- **A started task is never rewritten.** On a re-run, a task that is in progress, blocked or
  done (its `status` in `tasks.json`) keeps its id, file and status; a change that touches it
  becomes a new task.
- **Ask only what can't be found out.** What the spec, the design, the model, the contract, the
  map or the code says is read, not asked. A gap upstream becomes an open point for the skill
  that owns it: a missing AC → spec-full, a missing failure step → design-full, a missing column
  → data-model-full, a missing operation → api-full.
- **Where it writes.** Plan Mode, or headless with a question your message doesn't answer
  ([headless](../_shared/ask-style.md#headless)): the breakdown (the task list, the waves and
  `tasks.json`) comes back in the conversation, with no files and no commits. Outside a git repo:
  files are written, nothing is committed.

## Inputs

- **Where:** the wrapper per [wrappers](../_shared/wrappers.md#finding-the-wrapper); every
  `docs/…` and `CONTEXT.md` path below is in it, and nothing is written outside it.
- `<slug>`: the feature. Not given → the one with a `spec.md` and no `tasks.json`; several → ask
  which.
- `docs/features/<slug>/spec.md`: required. Its user stories (§4), ACs (§5) and NFRs (§6) are
  what the tasks build. Missing → stop, and the reply's first line is this one, word for word:
  ```
  No spec for `<slug>` yet: run `/dh-rig:spec-full <slug>` first.
  ```
- Read when it's there:
  - `docs/features/<slug>/sad.md`: the parts (§5), the flows with their failures (§6), the rules
    (§2, §8), the decisions (§9). Missing → step 1 writes design notes;
  - the Accepted ADRs that apply, picked by area from `docs/adr/README.md`; in a module, from each
    level's index;
  - `docs/features/<slug>/data-model.md` and its staged `migrations/`;
  - the API contract: `docs/features/<slug>/contracts/openapi.yaml` or `contracts/api.md`, and
    `events.md`;
  - `docs/features/<slug>/screens.md` and `docs/design-system.md` (in a module, the nearest
    level's), for `ui` tasks;
  - `docs/features/<slug>/test-plan.md`: the test cases you chose, by `TC-NN` id;
  - `docs/architecture.md`: the repo's layout, conventions and commands. Missing → one line
    suggesting `/dh-rig:init-proj`; step 2 scans instead. In a module, its map (with its `owns`),
    then the project's for what it doesn't set;
  - `CONTEXT.md`: its terms are the names in the tasks. In a module, each level's, nearest first;
  - `docs/features/<slug>/tasks.json` and `tasks/` from an earlier run;
  - `.claude/dh-rig.local.md`: `auto_commit` and the explorer's model. Missing → the defaults in
    [settings-file](../_shared/settings-file.md). This skill never creates or changes it.

## Steps

1. **Read, check.** Read the inputs. No `sad.md` → write a short `## Design notes` section in
   `tasks/_epic.md` (one screen at most): the files and parts the change touches, their
   boundaries, the steps at runtime with their failures, and the rules it must not break (spec §6,
   CLAUDE.md). Tasks quote it as `_epic.md §Design notes`. Notes that show a new part, a new
   outside service or a hard-to-undo choice → the handoff suggests `/dh-rig:design-full <slug>`
   (a new part or service) or `/dh-rig:adr-aid <title>` (one choice); never a stop.

2. **Know the repo.** A map whose `reflects_commit` is HEAD, or whose changes since don't touch
   the code this feature touches, gives the layout: no scan. Absent or stale → the
   [lookup order](../_shared/lookup-order.md) first, then dispatch `dh-rig:explorer` (model per
   the [agent roster](../_shared/agent-roster.md)) for: where each kind of work in this feature
   lives (stored data, server code, UI, background jobs, tests), and the closest existing code
   for each, by `file:line`. Not available → the tool's read-only helper with the same prompt,
   else search inline. The prompt carries what the
   [roster](../_shared/agent-roster.md#what-every-prompt-carries) lists. Map and code disagree →
   follow the code and say so in the review.

3. **Draft the breakdown.** In memory, before any file:
   - **The tasks.** From the user stories and ACs, through the model, the contract, the flows and
     the screens: each task with its title (imperative, specific), `layer`, `acs`, `files_hint`
     and the code it copies. Every AC lands in at least one task. In a module, work outside its
     writable paths becomes a need, not a task (Rules).
   - **The test cases**, when there's a `test-plan.md`: each case goes to the task that builds
     what it checks; a case that spans tasks (a whole flow) goes to the `tests` task.
   - **The order.** `deps` for each task and its exact reverse, `blocks`. The waves: a task sits
     in a later wave than everything it depends on; tasks in one wave can run at the same time.
   - **The size check.** Each task a day or less; its quotes measured against `context_budget`;
     split or merge per the rules. An `L` that stays gets its reason on the frontmatter line.
   - **The DoD.** One testable sentence per task: "the handler returns `NAME_TAKEN` for AC-03",
     "the staged migration applies and reverts", never "done when it works".
   - **The verifier.** Whether the feature needs it, per
     [when the verifier is needed](../_shared/agent-roster.md#when-the-verifier-is-needed): a
     forecast. It isn't a task: build-full runs it after the last one when the run changed a
     dependency or the build.
   - **A re-run.** Keep every started task as it is. Update, add or remove only `todo` tasks, from
     what changed upstream; a change that touches a started task becomes a new task that depends
     on it. Ids are never reused: new ones continue the numbering.

4. **Review with you, once.** Show the breakdown: the tasks by wave (id, title, layer, `acs`, the
   code it copies), the AC coverage, the verifier decision, the open points, and on a re-run what
   changed, phrased per [ask-style](../_shared/ask-style.md): *Accept*, or *Change these* (say
   which and how). Edits are applied and the breakdown is shown again. Headless → no question:
   the open points are listed in the output.

5. **Write the files.** Read the templates from disk first, never from memory:
   [task.md](templates/task.md), [_epic.md](templates/_epic.md),
   [tracker.md](templates/tracker.md). Into `docs/features/<slug>/` per
   [write-and-commit](../_shared/write-and-commit.md):
   - `tasks/<task-slug>.md` per task, each section filled from its source as the template's
     comments say. A long quote keeps the sentences that change what gets built (a rule, a number,
     a branch, an error code), drops the rest and is marked `abridged`. Count the quoted lines for
     `context_budget`.
   - `tasks/_epic.md`: the goal, the scope, the design notes when there's no `sad.md`, the waves,
     the verifier line, the rules no task may break, and in a module the needs from other levels.
   - `tasks/tracker.md`: one row per task, status `todo`.
   - `tasks.json` per [the format below](#tasksjson), each task's `file` pointing at its markdown.

6. **Check, commit, hand off.** Run **Done when** (fix and re-check at most twice). Pass → one
   commit for the whole `tasks/` folder and `tasks.json`: `docs(<scope>): <slug> breakdown +
   tasks.json`. Fail → no commit, and the handoff names what failed. Then the
   [handoff](../_shared/handoff.md):
   - **What I did:** the number of tasks and waves, where the design came from (`sad.md` or the
     design notes), where the layout came from (the map or the scan), the verifier decision,
     `self-check: N/9 pass`, the commit SHA.
   - **Review:** `docs/features/<slug>/tasks/` and `tasks.json`.
   - **Run next:** `/clear` (recommended), then `/dh-rig:build-full <slug>`, plus `↳ or` lines when
     their trigger holds ([size-matrix](../_shared/size-matrix.md#triggers--the-optional-steps)):
     `design-full` or `adr-aid` from the design notes (step 1). Each need from another level gets
     its own line, with `--in <level>`, and in a module every command carries `--in <module>`.
   - After the commit, when an issue tracker is connected (Jira, Linear, GitHub Issues or another),
     offer once to create tickets from `_epic.md` and the task files. Never without your OK.

## tasks.json

build-full builds its run from this file, and the agents read it too. Keep its shape:

```json
{
  "slug": "<slug>",
  "tasks": [
    {
      "id": "T1",
      "title": "imperative, specific",
      "layer": "migration|domain|infra|app|ports|ui|tests|wiring|docs",
      "deps": ["T0"],
      "acs": ["AC-01", "AC-02"],
      "dod": "one testable sentence",
      "files_hint": ["path/or/dir/the/task/touches"],
      "file": "docs/features/<slug>/tasks/<task-slug>.md",
      "status": "todo"
    }
  ]
}
```

- **`file`** is the repo-relative path of the task's markdown, like `files_hint`. It's the only way
  build-full reaches the quotes, so every task has one and it must exist.
- The markdown frontmatter and the JSON use the same field names, written from one draft; neither
  side renames or drops one.
- **Markdown only:** `blocks` (the reverse of `deps`) and `context_budget` (a check at breakdown
  time). They stay out of the JSON.
- **JSON only:** `status`, `todo | in_progress | blocked | done`; absent means `todo`. This skill
  writes `todo`; build-full keeps it current here and in `tracker.md`, with the step.
- `deps` has no cycles and names only ids in the file.
- **`R` tasks** (`R1`, `R2`…) are fixes added by review-full in the same shape, each with a short
  file from its [fix-task template](../review-full/templates/fix-task.md). A re-run keeps them.

## Done when

The structural self-check ([self-check](../_shared/self-check.md)) re-reads the files from disk:

1. Every spec §5 AC is in at least one task's `acs`, and every id in `acs` exists in the spec;
   with a `test-plan.md`, every case is quoted in exactly one task.
2. `deps` has no cycles and names only real tasks, and each task's `blocks` is its exact reverse.
3. Every task is a day or less and can be committed without breaking the build, or shares the
   file it can't land without with the tasks that need it.
4. Every `files_hint` names a real path or the staged migration folder, and every task names the
   code it copies or says there is none. In a module, every `files_hint` is inside its writable
   paths.
5. Every task file has the template's sections: Inlined context and Acceptance criteria not empty,
   Data delta and API contract a slice or their "none" line, the ACs word for word, and every
   quote ending with its source.
6. Every task's quoted lines fit its `context_budget`, and every `L` carries its reason.
7. `tasks.json` has the format above, matches the markdown, and every `file` exists.
8. `_epic.md` has the waves matching `deps` and the `Verifier:` line.
9. No `<placeholder>` or template comment is left.

## References

- [templates/task.md](templates/task.md): one task file (steps 3 and 5).
- [templates/_epic.md](templates/_epic.md): the goal, the waves and the verifier line.
- [templates/tracker.md](templates/tracker.md): the status table build-full keeps current.
