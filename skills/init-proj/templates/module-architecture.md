---
level: module             # this folder is a module's own level (_shared/wrappers.md)
owns: []                  # the paths it owns, from the git root: its folder always, e.g. [app/billing/, tests/billing/]
builds_on: []             # modules whose code and tests its features may change, e.g. [core]
mode: current             # current (existing code) | greenfield-bootstrap (decided, not built yet)
updated_at: "<MM/DD/YYYY>"
reflects_commit: "<short sha of the commit this map describes>"
# Only the keys where this module differs from the project's map; a key left out is read from the
# parent's map. Filled from the scan; "" = unknown, never a guess.
# test_cmd: ""            # e.g. the project's runner limited to this module's tests
# lint_cmd: ""
---

# Architecture: <module> (module of <repo name>)

> This module's own level: what it is, how the rest of the project reaches it, and only what
> differs from the project's map, [`docs/architecture.md`](<relative path to the parent's map>).
> Written by `init-proj`, kept current by `docs-keeper`, read by the skills that work in this
> module.

## Purpose

<!-- instruction: one or two lines: what this module does for the project. -->

<purpose>

## Interface to the project

<!-- instruction: each line with a file:line that exists. A change that has to cross this line
belongs to another level (_shared/wrappers.md). For a new module, what it will expose and use. -->

- **Exposes:** <the calls, routes, events or commands the rest of the project uses> (`<file:line>`)
- **Uses:** <what it calls in the hub or in other modules> (`<file:line>`)
- **Wired at:** <where the hub registers or imports it> (`<file:line>`)

## C4: the module as it is

<!-- instruction: the module's own parts, and the hub or modules it talks to as outside boxes. -->

```mermaid
C4Component
    title Components: <module>
    Container_Ext(hub, "<hub>", "<tech>", "<what it does with this module>")
    Container_Boundary(mod, "<module>") {
        Component(part_a, "<part>", "<tech>", "<what it does>")
    }
    Rel(hub, part_a, "<how>")
```

## Parts

<!-- instruction: one row per sub-package or layer of the module. roadmap-proj and tasks-full read
it, like the project map's Module inventory. -->

| Part | Path | Layers | What it does |
|---|---|---|---|
| <name> | `<path>` | <layers> | <one line> |

## Conventions that differ

<!-- instruction: only where this module breaks from the project map's Conventions, each with one
cited example. Nothing differs → "None: the project's conventions hold." -->

- <convention>: <pattern> (`<file:line>`)

## Datastores

<!-- instruction: the stores this module reads or writes, and which level owns their migrations.
None → "None". -->

| Store | Accessed via | Migrations live in |
|---|---|---|

## Where things live

<!-- instruction: where a new feature of this module goes, and which existing one to copy. -->

- A new <kind> feature → `<path>`, like `<existing feature>` (`<file:line>`).

## Constraints and known debt

<!-- instruction: what new work in this module must respect or work around. -->

- <constraint or debt>: <what it means for new work>

## Reconciliation

<!-- instruction: created by init-proj → "Created by init-proj; no earlier doc." Adopted doc → one
row per template section the doc already covers (template section | your heading), then where your
text and the scan disagree. Your text is never deleted. -->
