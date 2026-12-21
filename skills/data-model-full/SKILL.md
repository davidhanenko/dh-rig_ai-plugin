---
name: data-model-full
model: inherit
effort: medium
argument-hint: "<slug> [--in <module>]"
description: >
  Designs the stored data a feature adds or changes, in docs/features/<slug>/data-model.md
  (tables, columns, constraints, each index with the query it serves), and writes the migrations
  in the repo's own tool, each with its undo, staged until build-full applies them. Use when the
  user says "data model for {slug}", "schema for {slug}", "migration for {slug}", or types
  /dh-rig:data-model-full. Follows the repo's naming and ID habits and says so when nothing stored
  changes. Needs spec.md.
---

# data-model-full

Writes `data-model.md` and the migrations for the stored data a feature adds or changes. The
migrations are complete and ready to run, in the format the repo's migration tool uses, but they
wait in the feature folder: build-full puts them live when it builds the feature, so nobody can
run a half-designed schema by accident. tasks-full, api-full, tests-full and build-full read the
model.

**Contents:** [Fast path](#fast-path) · [Rules](#rules) · [Inputs](#inputs) · [Steps](#steps) ·
[Done when](#done-when) · [References](#references)

## Fast path

**When:** one column or one index on an existing entity, on a map whose `### Migrations` names the
tool. Anything else → [Steps](#steps).

1. Read the inputs and check it's needed (step 1).
2. The tool and the habits from the map: no scan (step 2).
3. Draft the change (step 3): the column with its type, limit and default from the spec, or the
   index with the query it serves; a change to a live table split per the rules, its fill step
   written out; the code types that read the table compared with it.
4. Review once (step 4); write the model and the staged migration with its undo (step 5); check,
   commit, hand off (step 6).

**Still holds:** the migration staged in the feature folder, never live; an undo for every
migration; one index per real query.

**Read:** [migration-formats](references/migration-formats.md) for the staged folder (steps 2, 5)
and the [template](templates/data-model.md). **Open only when needed:**
[lookup-order](../_shared/lookup-order.md) and the [agent-roster](../_shared/agent-roster.md) when
the map is stale.

## Rules

- **Migrations wait in the feature folder.** Each one goes in
  `docs/features/<slug>/migrations/<NN>_<verb>_<entity>/`, where `NN` is its order within the
  feature. Never in the repo's real migrations folder, never as an edit to the real model file
  (`schema.prisma`, `models.py`, …), and nothing is run against a database. build-full gives it its
  real number or timestamp when it puts it live, so two features never take the same one.
- **The repo's tool, the repo's format.** A tool that writes migrations from a model file gets the
  model edit plus the migration it should produce; a tool where you write the file gets the file.
  Which is which, and what each stages → [migration-formats](references/migration-formats.md).
- **Every migration can be undone.** By the tool's own undo when it has one; otherwise by an undo
  script staged next to it.
- **The repo's habits, not ours.** Names, the ID type, timestamp columns, hard or soft delete, and
  whether the database enforces checks and defaults all follow what the repo already does. A new
  repo with no habits yet → they're asked, never defaulted. A deliberate break is listed in Notes
  for build with why.
- **Every index serves a named query**: a design flow step that reads or writes stored data, or
  an AC. No index "just in case": each one slows every write. Every foreign key has an index,
  unless the database makes one itself.
- **A breaking change to a live table is split** into add, fill, then remove, each its own
  migration, so the running code keeps working between deploys. One migration holds one change.
- **No real-looking personal data** in seed data: `admin@example.test`, `Test User`.
- **A live migration is never rewritten.** Once build-full has put it live, a change gets a new
  migration.
- **Ask only what can't be found out.** What the spec, the design document, the map or the code
  says is read, not asked. Headless runs don't guess.
- **Where it writes.** Plan Mode, or headless with a question your message doesn't answer
  ([headless](../_shared/ask-style.md#headless)): the model and the migrations come back in the
  conversation, with no files and no commits. Outside a git repo: files are written, nothing is
  committed.

## Inputs

- **Where:** the wrapper per [wrappers](../_shared/wrappers.md#finding-the-wrapper); every
  `docs/…` path below is in it, and nothing is written outside it.
- `<slug>`: the feature. Not given → the one with a `spec.md` and no `data-model.md`; several →
  ask which.
- `docs/features/<slug>/spec.md`: required; its ACs name the data and its validation limits.
  Missing → stop, and the reply's first line is this one, word for word:
  ```
  No spec for `<slug>` yet: run `/dh-rig:spec-full <slug>` first.
  ```
- Read when it's there:
  - `docs/features/<slug>/sad.md`: the parts that store data, the flow steps that read or write it
    with the key they find it by, and the shared rules. Missing → the spec and the existing schema
    are enough; the handoff says so;
  - `docs/architecture.md`: the `### Migrations` heading (the tool, the naming, the folder, the
    model file and its generate command, whether it makes undos), the IDs convention and the
    datastores. Missing → one line suggesting `/dh-rig:init-proj`; step 2 scans instead. In a
    module, its Datastores table says where its migrations live, and the project's map gives the
    rest;
  - `docs/adr/README.md`, opening only the Accepted ADRs about storage; in a module, each level's
    index;
  - `docs/features/<slug>/.size`: how much the model holds. Missing → M, said in the handoff;
  - `docs/features/<slug>/data-model.md` and `migrations/` from an earlier run;
  - `.claude/dh-rig.local.md`: `auto_commit` and the explorer's model. Missing → the defaults in
    [settings-file](../_shared/settings-file.md). This skill never creates or changes it.

## Steps

1. **Read, check it's needed.** Read the inputs. Look for data the feature adds or changes: a new
   entity, column, index or constraint in the spec's ACs, the design's parts or its flow steps.
   None → one question: *Stop: `<slug>` changes no stored data, run `/dh-rig:tasks-full <slug>`*
   (Recommended), or *Model it anyway*. *Stop*, or headless → stop, and the reply's first line is
   this one, word for word:
   ```
   `<slug>` changes no stored data: run `/dh-rig:tasks-full <slug>`.
   ```
   api-full works from the existing schema when there's no model.

2. **Know the repo.** A map whose `reflects_commit` is HEAD, or whose changes since don't touch
   storage, gives the tool and the habits: no scan. Absent or stale → the
   [lookup order](../_shared/lookup-order.md) first, then dispatch `dh-rig:explorer` (model per the
   [agent roster](../_shared/agent-roster.md)) for the migration tool, the migrations folder and
   the model file, the naming, the ID type, the timestamp columns, the delete style, whether the
   database enforces checks and defaults, and the code types that read each table this feature
   touches, by `file:line`. Not available → the tool's read-only helper with the same prompt, else
   search inline. The prompt carries what the
   [roster](../_shared/agent-roster.md#what-every-prompt-carries) lists. Map and code disagree →
   follow the code and list it in Notes for build. Then pick the format per
   [migration-formats](references/migration-formats.md). In a module whose live migrations folder
   (or model file) is outside its writable paths, say it now, in one line: the migrations are
   staged here as usual, but putting them live is a project-level change, a
   `Needs project: put <slug>'s migrations live (<folder>)` line in Notes for build and the
   handoff ([wrappers](../_shared/wrappers.md#read-up-write-home)).

3. **Draft the model** per the [template](templates/data-model.md):
   - **Entities.** From the ACs, the design's parts that store data and its flow steps (no design
     → the ACs and the existing schema). Each one names its owner: the entity it's created and
     deleted with, or `root`. Columns follow the repo's habits; a text column takes its length
     from the spec's validation limit.
   - **Indexes.** Each flow step that reads or writes stored data, with the key it's found by, is
     a candidate, and so is each query an AC needs; one index per real query, plus the foreign
     keys. A candidate with no query is dropped.
   - **Changes to live tables.** Split per the rules; the fill step is written out for review.
   - **Seed data.** What the app needs to run goes in a migration; a fixed lookup list gets its
     own migration that can run twice safely; test data goes on the Test fixtures list only, for
     build-full to write.
   - **Code against the database.** For each existing table the feature touches, compare it with
     the code types that read it: a field with no column, a column with no field, a type or
     nullability that differs. A mismatch that blocks the feature becomes one more migration;
     the rest go in Notes for build.
   - What none of the sources settles (on a new repo, the habits; who owns what when the ACs
     don't say) is a question for step 4.

4. **Review with you, once.** Show the whole draft with its open questions, phrased per
   [ask-style](../_shared/ask-style.md): *Accept*, or *Change these* (say which and how). Edits
   are applied and the draft is shown again. A point nobody can settle yet goes in Notes for build
   with an owner. Headless → no question: the open points are listed in the output.

5. **Write.** Copy the template to `docs/features/<slug>/data-model.md` and fill it
   ([write-and-commit](../_shared/write-and-commit.md)); set `updated_at` to today. Then write each
   migration's folder, in order, as soon as it's generated, per
   [migration-formats](references/migration-formats.md). A re-run keeps what's settled and works
   only on what the spec or the design changed since; a staged migration that isn't live yet can
   be rewritten, a live one gets a new migration.

6. **Check, commit, hand off.** Run **Done when** (fix and re-check at most twice). Pass → two
   commits per write-and-commit: `docs(<scope>): <slug> data-model.md`, then `docs(<scope>): <slug>
   migrations` (every staged folder together). Fail → no commits, and the handoff names what failed.
   Then the [handoff](../_shared/handoff.md):
   - **What I did:** the size used, the tool and the format, the tables added or changed, the
     migrations staged, the code-against-database findings, `self-check: N/9 pass`, the commit
     SHAs.
   - **Review:** `data-model.md` and `docs/features/<slug>/migrations/`.
   - **Run next:** `/clear` (recommended), then `/dh-rig:tasks-full <slug>`, plus one `↳ or` line
     per trigger that holds ([size-matrix](../_shared/size-matrix.md#triggers--the-optional-steps)):
     `api-full` (a contract change), `ux-full` (complex UX and no `screens.md`), `tests-full`
     (L/XL, or when you want a test plan). In a module, every command carries `--in <module>`.

## Done when

The structural self-check ([self-check](../_shared/self-check.md)) re-reads the files from disk:

1. Every entity the feature adds or changes has its columns, its constraints and its owner.
2. Every index names the query it serves, and every foreign key has an index or a note that the
   database makes one.
3. Every change has a staged migration in the repo's format, and a way to undo it.
4. Nothing was written to the repo's real migrations folder or its real model file.
5. Every breaking change to a live table is split into add, fill and remove.
6. Names, IDs, timestamps and deletes follow the repo's habits, or each break is listed in Notes
   for build with why.
7. No seed holds real-looking personal data.
8. Notes for build says where the migrations are and how they go live, what the code-against-
   database check found, and every open point with its owner.
9. No `<placeholder>` or template comment is left, and `updated_at` is today, as MM/DD/YYYY.

## References

- [templates/data-model.md](templates/data-model.md): the document (steps 3 and 5).
- [references/migration-formats.md](references/migration-formats.md): how to recognise the
  repo's tool, what each kind stages, and how build-full puts it live (steps 2 and 5).
