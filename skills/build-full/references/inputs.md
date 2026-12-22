# Inputs: the task list, the brief, and what the agents read

## The task list

`docs/features/<slug>/tasks.json` is what build-full runs: the tasks, their ids and their `deps`
come from it and are never rebuilt from the markdown. Its format is in
[tasks-full](../../tasks-full/SKILL.md#tasksjson). Step 1 checks:

- the top level is `{ slug, tasks: [...] }`;
- each task has a unique `id`, `title`, `layer`, `deps`, `acs`, `dod`, `files_hint` and `file`;
  `status` is optional (`todo | in_progress | blocked | done`, absent = `todo`);
- every `file` exists on disk. Missing → that task runs from its JSON fields and the spec, and
  the banner says it has no brief;
- `deps` name ids in the file and have no cycle. A cycle stops the run: tasks-full fixes it.

A list with `slug: "_scaffold"` is the skeleton from init-proj: it isn't built here. Say so and
point to `/dh-rig:scaffold-proj`.

## The task file is the brief

`tasks/<task>.md` (the `file` field) is the first thing the builder reads, agent or inline. tasks-full wrote it to
stand on its own: the user story, the criteria word for word, the test cases under each one, the
data and contract slices, the flow steps, the edge cases, the code to copy. Each quote ends with
the file and section it came from; some are marked `abridged`.

An `R` task is a fix added by review-full: its file is a short brief with the finding, the
criterion it breaks and what the test checks (for a test-only finding, the regression the test
must catch). The `R` tasks are built together, inline, in one batch
([cycle](cycle.md#the-review-fix-batch)).

The order doesn't change: the task file first, the source only when a quote is too short,
unclear, or doesn't match the code in front of the builder. The source wins over a quote. The
builder never fills a gap by guessing, and never skips the task file to re-read everything upstream.

## What the agents read when a quote falls short

Agents open these themselves; build-full doesn't paste them into prompts. Inline, build-full
opens them the same way: only when a quote falls short.

- `spec.md`: the criteria (§5), the source of what each test asserts.
- `test-plan.md`, if tests-full ran: the repo's test setup per kind, and the whole flows. Each
  task file already quotes its cases.
- `data-model.md` and the staged migrations in `migrations/`: the schema the code targets.
- `contracts/openapi.yaml` or `contracts/api.md`, and `contracts/events.md`: what handlers take,
  return and fail with.
- `sad.md` and the Accepted ADRs (`docs/adr/`, chosen by area from its `README.md`): the parts,
  the flows with their failures, the decisions already made.
- `docs/architecture.md`: the repo's conventions (wiring, errors, IDs, tests, migrations, the
  frontend) and the closest existing code to copy. In a module, its map first, then the
  project's.
- `docs/design-system.md` and `screens.md`: for UI tasks (below).

## Staged migrations go live first

data-model-full stages each change in `docs/features/<slug>/migrations/<NN>_<verb>_<entity>/`, in
the repo's own tool format, so nothing touches a real database before the build. A
`layer: migration` task puts them live, in `NN` order
([how](../../data-model-full/references/migration-formats.md#how-build-full-puts-it-live)):

- **A tool that generates from a model file:** apply `model.patch`, run the generate command
  from the map's `### Migrations`, compare the result with `expected` (a real difference, or a
  patch that no longer applies, stops the task), add the marked hand steps, place `down.sql`
  when the tool makes no undo.
- **A tool where you write the file:** copy it as it is into the live migrations folder, with the
  next free number or a fresh timestamp, given now so two features never collide.

Then apply it and undo it on a throwaway database; the task's tests run against the result. The
commit carries the live migration and the model file. The staged folder stays as the record and
isn't edited. A migration task with no staged folder is a mismatch between tasks-full and
data-model-full: report it, never write a migration to fill it. In a module whose live migrations
folder or model file is outside its writable paths, the task is `blocked` /
`Needs project: put <slug>'s migrations live (<folder>)` before anything is written.

## UI tasks

A `layer: ui` task runs the same cycle, with the repo's own UI tests (component, through the UI,
screenshot when the repo has them), found like any other command.

- Build each screen to `screens.md`: what it shows, its actions, every state it lists, the page
  it's built like.
- Use the components the screen names, from the design system's component list and the
  architecture map's frontend section, the repo's tokens and its one styling approach.
- A component marked `NEW` in `screens.md` is built only when nothing in the list fits, in the
  repo's styling, and gets a new row in `docs/design-system.md` §Component inventory, committed
  with the task.

## The branch and the working tree

- `branch_strategy: feature` and the repo is on its default branch → create a feature branch
  before the first commit. In a module, it's `feat/<module>-<slug>`, so two modules' features with
  one slug never share a branch.
- Changes you already have in the tree are left alone: each task commits only the paths it changed.
  A file it needs that already holds changes of yours → ask first; headless → `blocked` with the
  path.
