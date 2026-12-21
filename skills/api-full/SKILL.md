---
name: api-full
model: inherit
effort: medium
argument-hint: "<slug> [--in <module>]"
description: >
  Writes down what a feature's server code takes in, returns and fails with, before it's built:
  contracts/openapi.yaml for an outside HTTP API, a .proto for gRPC, or contracts/api.md for
  server actions, tRPC, GraphQL, CLIs and libraries, plus events.md for background messages. Use
  when the user says "api for {slug}", "API contract for {slug}", "lock the interface for {slug}",
  or types /dh-rig:api-full. Follows the repo's habits and says so when there's no server surface.
  Needs spec.md.
---

# api-full

Writes the contract for a feature's server code: each operation, what goes in, what comes back,
and the errors it returns. It's built from the data model, the design's flows and the spec's
acceptance criteria, never typed from memory, so a field or an error that has no source shows up
as a question instead of a guess. tasks-full, build-full, review-full and ship-full read it.

**Contents:** [Fast path](#fast-path) · [Rules](#rules) · [Inputs](#inputs) · [Steps](#steps) ·
[Done when](#done-when) · [References](#references)

## Fast path

**When:** one or two operations, added to or changed in an existing contract file, on a map that's
current for the server code. Anything else → [Steps](#steps).

1. Read the inputs and check it's needed (step 1).
2. The habits from the map and the existing contract: no scan (step 2). The form is the existing
   file's (step 3).
3. Draft only the new or changed operations: fields from the model or the existing schema, errors
   from the flows and the ACs, the repeat rule when a background flow retries, one success and one
   error example each (step 4).
4. Review once (step 5); update the file in place, check, commit, hand off (step 6).

**Still holds:** every field and error from a source, never from memory; a gap is a question, not
a guess; the repo's error shape and naming.

**Open only when needed:** [lookup-order](../_shared/lookup-order.md) and the
[agent-roster](../_shared/agent-roster.md) when the map is stale. The existing contract file
stands in for its template.

## Rules

- **Built from the sources, never by hand.** Every field comes from a column in `data-model.md`,
  or from the existing schema when the feature changes no stored data. Every error comes from a
  failure step in the design's flows or from an AC. A field or an error with no source is asked
  about, never invented. The contract follows the sources; it never bends them to fit.
- **The form follows how the code is called.** An HTTP API that others call from outside the app
  → OpenAPI 3.1. The repo uses gRPC → a `.proto` in its style. Anything the app calls directly
  (server actions, tRPC, GraphQL resolvers), a CLI or a library → the plain-text `api.md`. A
  feature can need two (an outside webhook route plus server actions).
- **The repo's habits, not ours.** Auth, the error shape and its codes, paging, versioning and
  naming copy what the repo already does; an Accepted ADR about them wins over the code. A new
  repo with no habits yet → they're asked in the review, never defaulted. A deliberate break is
  listed in the contract with why.
- **Errors the spec doesn't list.** The spec names the happy path and a few errors; the design's
  flows hold the permission, missing-record and conflicting-state failures. Each one gets an
  error.
- **A limit in two places takes the stricter one**, and the review names both so you can fix the
  source that's wrong.
- **Nothing disappears quietly.** A field that has left the model, or one in an earlier contract
  with no source now, stays in the draft marked and is decided in the review.
- **No real personal data** in examples: `user@example.test`, `Test User`.
- **Ask only what can't be found out.** What the spec, the design, the model, the map or the code
  says is read, not asked. Headless runs don't guess.
- **The sources aren't edited here.** A gap upstream becomes an open point for the skill that owns
  it: a missing AC → spec-full, a missing failure step → design-full, a missing column →
  data-model-full.
- **Where it writes.** Plan Mode, or headless with a question your message doesn't answer
  ([headless](../_shared/ask-style.md#headless)): the contract comes back in the conversation, with
  no files and no commits. Outside a git repo: files are written, nothing is committed.

## Inputs

- **Where:** the wrapper per [wrappers](../_shared/wrappers.md#finding-the-wrapper); every
  `docs/…` and `CONTEXT.md` path below is in it, and nothing is written outside it.
- `<slug>`: the feature. Not given → the one with a `spec.md` and no `contracts/`; several → ask
  which.
- `docs/features/<slug>/spec.md`: required; its user stories give the operations, its ACs the
  outcomes and the limits. Missing → stop, and the reply's first line is this one, word for word:
  ```
  No spec for `<slug>` yet: run `/dh-rig:spec-full <slug>` first.
  ```
- `docs/features/<slug>/data-model.md` and its staged `migrations/`: the fields and their
  constraints. Missing → see step 1.
- Read when it's there:
  - `docs/features/<slug>/sad.md`: the surfaces in §4, and the §6 flows as numbered steps with
    each failure under its step; a background flow (webhook, schedule, queue, outside callback)
    names how it skips work already done, its retries and its last-failure path. Missing → the
    errors come from the ACs only, which usually misses the permission ones; the handoff says so;
  - `docs/architecture.md`: the `## Conventions` API and Errors lines, the IDs, and the
    `### Migrations` heading (the model file, for the existing schema). Missing → one line
    suggesting `/dh-rig:init-proj`; step 2 scans instead. In a module, the project's map too, for
    what the module's doesn't set;
  - `docs/adr/README.md`, opening only the Accepted ADRs about the API, auth or errors; in a
    module, each level's index;
  - `CONTEXT.md`, at the repo root and in the feature folder (in a module, the module's too): its
    terms are the names in the contract. The nearest wins, the feature's first;
  - `docs/features/<slug>/.size`: how much the contract holds. Missing → M, said in the handoff;
  - `docs/features/<slug>/contracts/` from an earlier run;
  - `.claude/dh-rig.local.md`: `auto_commit` and the explorer's model. Missing → the defaults in
    [settings-file](../_shared/settings-file.md). This skill never creates or changes it.

## Steps

1. **Read, check it's needed.** Read the inputs. Then:
   - **No server surface**: pure internal logic, or a UI that only calls operations that exist
     already. One question: *Stop: `<slug>` adds or changes no operation, run
     `/dh-rig:tasks-full <slug>`* (Recommended), or *Write it anyway*. *Stop*, or headless → stop,
     and the reply's first line is this one, word for word:
     ```
     `<slug>` adds or changes no operation: run `/dh-rig:tasks-full <slug>`.
     ```
   - **No `data-model.md`, and the feature changes stored data** (a new entity, column or
     constraint in the ACs or the design, or a staged `migrations/` folder) → stop, and the
     reply's first line is this one, word for word:
     ```
     `<slug>` changes stored data: run `/dh-rig:data-model-full <slug>` first.
     ```
   - **No `data-model.md`, no stored-data change** → the fields come from the existing schema:
     the model file when the repo's tool generates from one (`prisma/schema.prisma`, `models.py`,
     a Drizzle schema), else the live migrations. The handoff says so.

2. **Know the repo.** A map whose `reflects_commit` is HEAD, or whose changes since don't touch
   the server code, gives the habits: no scan. Absent or stale → the
   [lookup order](../_shared/lookup-order.md) first, then dispatch `dh-rig:explorer` (model per
   the [agent roster](../_shared/agent-roster.md)) for: how the server code is called (HTTP
   routes, server actions, tRPC, GraphQL, gRPC, CLI, library) and where it lives; auth; the error
   shape and where the error codes are defined; paging; versioning; naming; and the closest
   existing operation to copy, each by `file:line`. Not available → the tool's read-only helper
   with the same prompt, else search inline. The prompt
   carries what the [roster](../_shared/agent-roster.md#what-every-prompt-carries) lists.
   Map and code disagree → follow the code and say so in the review.

3. **Pick the form.** From the surfaces in `sad.md` §4, else per
   [size-matrix](../_shared/size-matrix.md#surfaces), and the calling style from step 2:
   [openapi.yaml](templates/openapi.yaml) for an HTTP API called from outside, a `.proto` in the
   repo's style for gRPC, [api.md](templates/api.md) for the rest. Add
   [events.md](templates/events.md) when a background flow sends something another part reads.

4. **Draft the contract.**
   - **Operations.** One or more per user story that reaches the server. Each names the AC ids it
     serves. A flow that reaches the server with no operation is a question: a missing operation,
     or an internal job?
   - **Fields.** Each from a column in the model or the existing schema, with its type and limits
     (length, pattern, allowed values, nullable) copied across. A response-only field (a computed
     total, a cursor) names what it's computed from. Shared shapes are written once and referred
     to.
   - **Errors.** One per failure step in the flows that cover the operation, and one per error in
     its ACs, in the repo's error shape and with codes in its style. A code the repo's error list
     doesn't have yet is marked new.
   - **Repeats and events.** An operation that a background flow can retry says how a repeat is
     recognised (an idempotency key, a unique column) in the repo's style. Each event names its
     sender, its readers, its fields, how a repeat is skipped, the retries and the last-failure
     path, all from the flow; a number the flow doesn't give is asked.
   - **Examples.** One success and one error per operation, placeholder data only.
   - What none of the sources settles (on a new repo, the habits; a field with no source) is a
     question for step 5.

5. **Review with you, once.** Show the whole draft: the form and why, the habits it copied (with
   `file:line`), the open questions, and any gap upstream with the skill that owns it, phrased
   per [ask-style](../_shared/ask-style.md): *Accept*, or *Change these* (say which and how).
   Edits are applied and the draft is shown again. A point nobody can settle yet stays in the
   contract's Open points with an owner. Headless → no question: the open points are listed in
   the output.

6. **Write, check, commit, hand off.** Copy each template to `docs/features/<slug>/contracts/`
   and fill it ([write-and-commit](../_shared/write-and-commit.md)); set `updated_at` to today. A
   re-run updates the files in place: it keeps what's settled, works only on what the spec, the
   design or the model changed since, and shows what changed in the review. When the repo
   already lints its contracts (e.g. Spectral for OpenAPI), run it. Run **Done when** (fix and
   re-check at most twice). Pass → one commit per document: `docs(<scope>): <slug> api contract`,
   then `docs(<scope>): <slug> events.md` when there is one. Fail → no commits, and the handoff
   names what failed. Then the [handoff](../_shared/handoff.md):
   - **What I did:** the size used, the form and why, where the fields came from (the model or
     the existing schema), the operations and events, the habits copied, `self-check: N/8 pass`,
     the commit SHAs.
   - **Review:** the files in `docs/features/<slug>/contracts/`.
   - **Run next:** `/clear` (recommended), then `/dh-rig:tasks-full <slug>`, plus `↳ or` lines when
     their trigger holds ([size-matrix](../_shared/size-matrix.md#triggers--the-optional-steps)):
     `ux-full` when complex UX has no `screens.md` yet, `tests-full` for L/XL or when asked. In a
     module, every command carries `--in <module>`.

## Done when

The structural self-check ([self-check](../_shared/self-check.md)) re-reads the files from disk:

1. Every operation names the user story and the AC ids it serves.
2. Every AC whose outcome reaches the server is served by an operation or an error.
3. Every field has a source: a model or schema column, or what a response-only field is computed
   from.
4. Every failure step in the flows that cover an operation has its error, in the repo's shape.
5. Auth, errors, paging, versioning and naming follow the repo's habits, or each break is listed
   with why.
6. `events.md` exists only when a background flow sends something another part reads, and each
   event has its sender, readers, fields, repeat handling, retries and last-failure path.
7. No example holds real-looking personal data.
8. No `<placeholder>` or template comment is left, and `updated_at` is today, as MM/DD/YYYY.

## References

- [templates/openapi.yaml](templates/openapi.yaml): the HTTP contract (steps 3 and 6).
- [templates/api.md](templates/api.md): the plain-text contract for everything else.
- [templates/events.md](templates/events.md): the events a background flow sends.
