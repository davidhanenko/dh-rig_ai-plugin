---
id: R1
title: "Fix: <the finding's headline>"
layer: "migration|domain|infra|app|ports|ui|tests|wiring|docs"
deps: []
acs: ["AC-01"]          # the criterion the finding breaks, or [] for a code finding
files_hint: ["<the cited files>"]
---

<!-- instruction: written by review-full for one "fix now" finding (two on the same lines share
one task). The same fields as in tasks.json. Delete every comment when the file is done. -->

# R1 — Fix: <headline>

> **To the builder:** this task comes from a review. Write a test that fails on what the
> finding describes, then fix it. When the quote isn't enough, open the named file and follow
> it. Don't invent the missing part.

## The finding

> <the finding as the reviewer wrote it: problem and suggested fix>
>
> — `_review/review-<date>.md, F<n>` · [review-<date>.md](../_review/review-<date>.md)

- **Where:** `<file:line>`

## The criterion

<!-- instruction: the criterion word for word from spec §5, or "none: a code finding". -->

> **Given** <…> **When** <…> **Then** <…>
>
> — `spec.md §5, AC-01, verbatim` · [spec.md](../spec.md)

## What the test checks

<!-- instruction: the outcome the failing test asserts, in one or two lines: the input and what
must be true, the error code when it's an error. -->

- <given this, the result is that>

## Definition of Done

- <the same sentence as `dod` in tasks.json>
- The test fails before the fix and passes after; the gate is clean.
