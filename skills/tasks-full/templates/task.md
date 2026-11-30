---
id: T1
title: "<imperative, specific title>"
layer: "migration|domain|infra|app|ports|ui|tests|wiring|docs"
deps: []                # ids that must finish first
blocks: []              # ids waiting on this one: the exact reverse of deps (markdown only)
acs: ["AC-01"]          # the spec §5 ACs this task makes true
files_hint: ["<real path or folder the task touches>"]
context_budget: "S"     # what the builder must read (markdown only), counted, not guessed:
                        # the non-empty lines from "## Why" through "## Acceptance criteria".
                        # S = up to 40 quoted lines, at most 1 more file to open
                        # M = up to 120 quoted lines, 2-4 files in play
                        # L = more: split the task, or keep it and say why on this line:
                        #     context_budget: "L"   # justified: <one line>
---

<!-- instruction: every section is filled from a named source. Each quote is only what THIS task
needs and ends with its source line: `<file> §<section>, <id>, verbatim|abridged` and the link.
A long quote keeps the sentences that change what gets built (a rule, a number, a branch, an
error code), drops the rest and is marked abridged. Delete every comment when the file is done. -->

# T1 — <title>

> **To the builder:** work from what is quoted here. When a quote isn't enough, is unclear, or
> disagrees with the code in front of you, open the named file and follow it. Don't invent the
> missing part.

## Place in the sequence

<!-- instruction: from the deps. What finishes first, what waits on this one, the wave, and a path
it shares with another task (so the builder knows they run one after another). -->

- **After:** <T0 — title> · **Before:** <T4 — title> · **Wave:** <n>.
- **Shares:** <`path/x` with T3, run one after another>, or "nothing".

## Why (user story)

<!-- instruction: the user story from spec §4 word for word, then one sentence on what this task
adds to it. -->

> **As a** <role>
> **I want** <action>
> **So that** <benefit>
>
> — `spec.md §4, US-01, verbatim` · [spec.md](../spec.md)

<the part of that story this task delivers>

## Inlined context

<!-- instruction: never empty. Quote what this task needs from: spec §1 (the chosen approach),
spec §6 and sad §2/§8 (the rules it must not break), sad §5 (the part it lives in and what it
talks to), sad §6 (the flow steps it builds, failures included), the decision line of each
Accepted ADR that binds it, screens.md (the SCR-NN and its states, for ui tasks). Without sad.md,
quote _epic.md §Design notes instead. -->

> <the quote, cut to what this task needs>
>
> — `sad.md §6, <flow> steps 3–5, abridged` · [sad.md](../sad.md)

**Copy:** <the existing code closest to this task> (`<file:line>`), or "nothing close yet".

## Data delta

<!-- instruction: only the columns, constraints and indexes this task touches, from data-model.md.
A migration task names its staged folder docs/features/<slug>/migrations/<NN>_*, which build-full
puts live. No stored data touched → the section is the one line "No DB changes." -->

| Column | Type | Constraints | Change |
|---|---|---|---|
| `<col>` | `<type>` | `<NOT NULL / FK / UNIQUE>` | added / changed / read only |

— `data-model.md, <entity>, abridged` · [data-model.md](../data-model.md)

## API contract

<!-- instruction: only the operations this task builds or calls, from contracts/openapi.yaml or
contracts/api.md: the fields it reads or writes and the errors it returns. Nothing exposed → the
section is the one line "Internal: no API surface." -->

- `<operation>` → <output> · errors: `<code>`, `<code>`.
- Fields this task handles: `<field>`, `<field>`.

— `contracts/api.md, <operationName>, abridged` · [contracts/](../contracts/)

## Acceptance criteria

<!-- instruction: one block per id in acs, the Given-When-Then from spec §5 word for word. The
test asserts these, so never reword them. -->

### AC-01

> **Given** <state>
> **When** <action>
> **Then** <outcome>
>
> — `spec.md §5, AC-01, verbatim` · [spec.md](../spec.md)

<!-- instruction: with a test-plan.md, the cases this task owns for this AC, rows copied word for
word. A whole-flow case (the tests task) goes under the first AC it lists, sourced
`test-plan.md, Whole flows, verbatim`. None → delete this table. -->

| Case | Proves | Given | Expected | Kind |
|---|---|---|---|---|
| TC-01 | <what it proves> | <state and input> | <what you see> | unit |

— `test-plan.md, AC-01, verbatim` · [test-plan.md](../test-plan.md)

## Checklist

<!-- instruction: the changes in order, each naming the file it touches (the same paths as
files_hint). A migration task writes the staged migration and its undo. -->

- [ ] <change> — `<path>`
- [ ] <change> — `<path>`

## Edge cases

<!-- instruction: what the happy path doesn't cover, from the ACs' error cases and the flows'
failure steps. Each behaviour is something you can see, never "handle gracefully". -->

| Case | Behaviour |
|---|---|
| <case> | <what happens> |

## Definition of Done

- [ ] <the test for this task passes>
- [ ] <the staged migration applies and reverts> (migration tasks)
- [ ] every rule quoted above still holds
- [ ] the repo's gate is clean (tests, lint, type check)
