---
mode: current             # current (existing code) | greenfield-bootstrap (decided foundation, not built yet)
updated_at: "<MM/DD/YYYY>"
reflects_commit: "<short sha of the commit this map describes>"
# Read by other skills. Filled from the scan or the decided foundation; "" = unknown, never a guess.
build_cmd: ""             # builds the repo
test_cmd: ""              # runs the unit tests; build-full reads it
lint_cmd: ""              # runs the linter; build-full reads it
migration_tool: ""        # e.g. "prisma migrate", "alembic"; "" with no datastore
frontend: ""              # "" = no frontend; else the framework and UI kit, e.g. "react + tailwind"
---

# Architecture: <repo name>

> What the system is today (with `mode: greenfield-bootstrap`, the foundation decided for it).
> Written by `init-proj`, kept current by `docs-keeper`, read by the other skills instead of the code.

## Stack

<!-- instruction: runtime, frameworks and versions, each with its file; commands are in the keys. -->

- Language / runtime: <…> (`<file>`)
- Frameworks: <…> (`<file>`)

## C4: the system as it is

<!-- instruction: what exists (for a foundation, what the scaffold builds), with real names. -->

```mermaid
C4Container
    title Containers: <repo>
    Person(user, "<actor>", "<role>")
    Container(mod_a, "<module>", "<tech>", "<what it does>")
    ContainerDb(store, "<datastore>", "<engine>", "<what it holds>")
    Rel(user, mod_a, "<how>")
    Rel(mod_a, store, "<how>")
```

## Module inventory

<!-- instruction: one row per top-level module or package. roadmap-proj and tasks-full read it.
Only when some module has its own level (_shared/wrappers.md): add an "Own docs" column, a link to
that module's map, `—` for the others. -->

| Module | Path | Layers | Wired at | What it does |
|---|---|---|---|---|
| <name> | `<path>` | <layers> | `<file:line>` | <one line> |

## Conventions

<!-- instruction: the patterns new code must match, each with one cited example that exists. -->

- **Wiring / registration:** <pattern> (`<file:line>`)
- **Errors:** <pattern> (`<file:line>`)
- **API:** <how server code is called (HTTP routes, server actions, tRPC, GraphQL, gRPC, CLI,
  library), its auth, paging and versioning; api-full copies it> (`<file:line>`)
- **IDs:** <pattern> (`<file:line>`)
- **Tests:** <unit and integration style, the harness> (`<file:line>`)
- **Between modules:** <direct call / events / HTTP> (`<file:line>`)

### Migrations

<!-- instruction: the tool, the file naming and where migrations live, with one example; when
the tool generates migrations from a model file, the model file and the generate command (e.g.
`prisma/schema.prisma`, `prisma migrate dev --create-only`); and whether the tool makes undo
migrations. data-model-full follows it. No datastore → "None". -->

## Datastores

<!-- instruction: one row per store; "Accessed via" names the pattern and a file. None → "None". -->

| Store | Engine | Accessed via | Notes |
|---|---|---|---|

## Frontend / UI foundation

<!-- instruction: only with a frontend, else "None: no frontend". This is the UI new work reuses
instead of rebuilding; design-system-proj, build-full and review-full read it. Cite a file each. -->

- **Component library:** <in-repo and/or third-party kit> (`<path>`)
- **Tokens:** <colors, spacing, type: where they're defined> (`<file>`)
- **Styling:** <the one approach this repo uses> (`<file>`)
- **Shared primitives:** <Button, Input, Card, Modal, …> (`<path>`)
- **State / data fetching:** <store and server-cache library, if any> (`<file>`)
- **Screen to copy from:** <existing screen or component> (`<file:line>`)

## Where things live

<!-- instruction: where a new feature of each kind goes, and which existing one to copy. -->

- A new <kind> feature → `<path>`, like `<existing feature>` (`<file:line>`).
- A new screen or component → built from §Frontend, like `<existing screen>` (`<file:line>`).

## Constraints and known debt

<!-- instruction: what new work must respect or work around: pinned versions, files no one edits,
a migration in progress, a pattern being phased out. -->

- <constraint or debt>: <what it means for new work>

## Reconciliation

<!-- instruction: created by init-proj → "Created by init-proj; no earlier doc." Adopted doc → one
row per template section the doc already covers (template section | your heading), then where your
text and the scan disagree. Your text is never deleted. -->
