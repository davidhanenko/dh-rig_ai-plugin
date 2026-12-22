# Wrappers: the project level and module levels

Where a run works when some of a project's modules have docs of their own. Read by every skill at
its first step, and by every skill that briefs an agent. A project with no module map has one
wrapper, the repo root, and nothing in this file changes what a skill does or prints there.

**Contents:** [What a wrapper is](#what-a-wrapper-is) · [What it owns](#what-it-owns) ·
[Finding the wrapper](#finding-the-wrapper) · [Read up, write home](#read-up-write-home) ·
[Builds on](#builds-on) · [Repo-wide files](#repo-wide-files) · [Names](#names) ·
[A module is never a feature](#a-module-is-never-a-feature) ·
[How the levels see each other](#how-the-levels-see-each-other)

## What a wrapper is

A folder with its own `docs/`: its own architecture map, brief, roadmap and features.

- **The project level** is the git root. It's always a wrapper.
- **A module level** is any folder whose `docs/architecture.md` has `level: module` in its
  frontmatter. Only init-proj writes that map, when you opt the module in or plan a new one
  ([init-proj](../init-proj/SKILL.md)). A module inside a module can have its own map too: the
  levels nest.

Every path the skills name (`docs/…`, `CONTEXT.md`, `CLAUDE.md`) is read inside the wrapper the run
works in. In the billing module, `docs/features/refunds/spec.md` is
`app/billing/docs/features/refunds/spec.md`.

To list the module wrappers:

```bash
git ls-files -co --exclude-standard -- '*/docs/architecture.md' | xargs grep -l '^level: *module'
```

Nothing listed → the root is the only wrapper, and the rest of this file doesn't apply. To fold a
module back into the project, delete the `level: module` line from its map; its docs stay where
they are until you move them.

## What it owns

The boundary holds for docs and for code. The one opening: a module may change the code and
tests of the modules it [builds on](#builds-on), never their docs.

- **A module** owns the paths in its map's `owns:` list, from the git root: its own folder always,
  plus any path that belongs to it alone, such as its tests kept under a root `tests/` folder
  (`tests/billing/`). Folders end in `/`; globs are allowed. init-proj proposes the list and you
  confirm it.
- **The project** owns everything no module owns: the hub that joins the modules, shared code,
  the dependency manifest and lockfile, root migrations, CI, its own docs.
- **A file belongs to the deepest wrapper that owns it.** Two modules' lists never overlap;
  init-proj refuses a list that would.
- **A wrapper's writable paths** are what it owns minus what the modules inside it own, plus the
  code and tests of the modules it [builds on](#builds-on). That's all a run may write, apart from
  the [repo-wide files](#repo-wide-files).

## Finding the wrapper

Step 1 of every skill, before anything else is read:

1. **You name it.** `--in <module>`: a module's folder name, or its path from the git root;
   `--in /` is the project level. A module your message names in words ("in billing") counts too,
   when it matches a module's folder name. Two modules with that name → ask which. A path that
   isn't a wrapper is taken only by init-proj, to opt it in or plan a new module. Any other skill
   stops with this line: "`<path>` has no map of its own: run `/dh-rig:init-proj --in <path>`
   first."
2. **Where you are.** Walk up from the working folder (`pwd`) to the git root. The first module
   wrapper on the way wins; none → the git root.
3. **The slug corrects it.** A skill that takes an existing slug, when `docs/features/<slug>/`
   isn't in the wrapper from step 2: it's in exactly one other wrapper → work there, and say so in
   one line. In several → ask which; headless → stop and list them.

When module wrappers exist, the run's first line names the wrapper: "Working in `app/billing`
(module)" or "Working in the project root". With none, nothing is said.

## Read up, write home

- **Writes stay home.** A run writes docs and code only inside its wrapper's writable paths. A
  write it needs anywhere else (the parent, a sibling it doesn't build on, a module inside it) is
  never made. The run reports it as `Needs <level>: <what> (<paths>)`, with the command that does
  it there:
  `Needs project: register payments in the hub (app/hub/registry.py)` →
  `/dh-rig:plan-feature register-payments --in /`.
- **Reads go up.** The wrapper first, then each parent up to the root:
  - the same file at several levels → the nearest wins: `CONTEXT.md` terms,
    `docs/design-system.md`, the guides, the map's keys and commands;
  - every Accepted ADR in the chain holds. A module records its own decisions and never overrules
    a parent's;
  - the Key invariants and Do NOT modify paths of every `CLAUDE.md` in the chain hold;
  - code is read wherever it helps: the hub's interface, a sibling's public calls.
- **The chain** is the wrapper and its parents, nearest first. A skill that briefs an agent
  passes it on ([agent-roster](./agent-roster.md#what-every-prompt-carries)). A module the wrapper
  builds on isn't in the chain: its rules hold for the changes in its paths
  ([builds on](#builds-on)).

## Builds on

A module whose code calls another module's code may change that module as its own features need,
instead of filing a feature at that level for each change. A map without the key changes nothing.

- **The key:** `builds_on: [core]` in the module's map, naming the levels it builds on. init-proj
  proposes it from the modules its code imports, and you confirm it.
- **What it opens:** each listed module's code and tests: its `owns` minus its `docs/`,
  `CLAUDE.md` and `CONTEXT.md`. They join the wrapper's writable paths, so a change there is a
  task of the feature like any other, never a `Needs <level>` line.
- **Its rules come along:** for every change in its paths, its `CLAUDE.md` Key invariants and
  Do NOT modify paths hold, and so do its Accepted ADRs. A change that needs a new decision there
  is still that level's to record ([adr](./adr.md)).
- **Its tests run:** a task that changes its paths runs its tests in the task's gate, and the end
  gate's full suite is the project's, since other modules may build on it too
  ([commands](../build-full/references/commands.md#a-module-it-builds-on)).
- **Its docs stay its own.** A map the change leaves behind shows it by its `reflects_commit`, and
  `/dh-rig:init-proj --in <module>` refreshes it there.
- **One way only:** never a parent, a module inside this one, or a module that builds on this
  one, directly or through others.

## Repo-wide files

These belong to the repo, not to a wrapper. Any run reads and writes them at the git root
(`git rev-parse --show-toplevel`), wherever it works:

- `.claude/dh-rig.local.md`, the settings ([settings-file](./settings-file.md));
- `.claude/settings.json`, the deny rules;
- `.gitignore` and `.worktrees/`;
- `docs/research/`, the library notes: the dependencies are the repo's, so one note serves every
  level;
- the repo's own changelog file (`CHANGELOG.md` or the like), for ship-full's entry.

## Names

- **A slug is unique within its wrapper.** Two modules may each have a `refunds`.
- **A level's name:** a module's folder name (its path when two modules share a name); `project`
  for the root.
- **Commit scope in a module:** the module's: the one its `CLAUDE.md` lists, else the root
  `CLAUDE.md`'s scope for that module, else its folder name. A document with no scope at the
  project level gets this one in a module (`docs(billing): architecture.md`), and a feature's
  document names the slug after the colon (`docs(billing): refunds spec.md`)
  ([write-and-commit](./write-and-commit.md#messages)). A commit that changes only a module it
  [builds on](#builds-on) takes that module's scope: `feat(core): …`.
- **A module feature's branch:** `feat/<module>-<slug>`; its worktrees:
  `.worktrees/<module>-<slug>-<id>`.
- **Across levels,** a feature or record in another wrapper carries its level's name:
  `billing/refunds`, `billing/ADR-0002`.
- **The handoff title** names the level when module wrappers exist: `spec-full — billing/refunds`,
  `spec-full — project/checkout` ([handoff](./handoff.md)).

## A module is never a feature

- **A slug that names a module wrapper** ("spec billing" at the project level) gets no
  `docs/features/<module>/`. The skill writes nothing, and the reply's first line is: "`billing` is
  a module with its own level: name one of its features, `/dh-rig:<skill> <feature> --in billing`."
- **An idea that is one module's whole direction** (several features inside one module's folder)
  isn't a feature either. At the project level, interview-full and spec-full say so and suggest
  the module's own level: `/dh-rig:init-proj --in <module>` when it has no map yet, then
  `/dh-rig:roadmap-proj --in <module>` ([size-matrix](./size-matrix.md#triggers--the-optional-steps)).

## How the levels see each other

- **Parents read down; children never write up.** A parent sees a module through the module's own
  files. A module never edits a parent's.
- **The project map** links each module's map from its Module inventory, in the Own docs column,
  filled by init-proj at the project level. The detail lives in the module's map.
- **A module step** in a parent's roadmap stands for a module's whole direction. It links
  `<module>/docs/roadmap.md` (the module's map, until it has a roadmap), is never spec'd as a
  feature, and takes its Status from the module's roadmap whenever roadmap-proj refreshes the
  parent's: `idea` while nothing there is past `idea`, `building` once a step is, `shipped` when
  every step there is shipped and no fog is left ([roadmap-proj](../roadmap-proj/SKILL.md)).
  Its row is the module's name and that link: the parent's roadmap never lists the module's
  parts, and never records its decisions.
- **Work that crosses levels is split:** one feature per wrapper, each planned, built and
  reviewed where it lives. A module feature that needs the hub to register it gets a project-level
  feature for the registration; the edge between the two lives in the project roadmap's graph.
  The one exception: a change to a module it [builds on](#builds-on) stays in the feature.
