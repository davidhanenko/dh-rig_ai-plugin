---
id: R1
title: "Fix: <the finding's headline>"
layer: "migration|domain|infra|app|ports|ui|tests|wiring|docs"
deps: []
acs: ["AC-01"]          # the criterion the finding breaks, or [] for a code finding
files_hint: ["<the cited files>"]
---

<!-- instruction: written by review-full for one big "fix now" finding, or a small one that wouldn't
go green in the review (two on the same lines share one task). The same fields as in tasks.json. Delete every comment when the file is done. -->

# R1 — Fix: <headline>

> **To the builder:** this task comes from a review. Write a test that fails on what the
> finding describes, then fix the whole mistake, everywhere it is, not only the case quoted here. A
> test-only finding: write the stricter test and show it fails
> against the regression named below; the code doesn't change. When the quote isn't enough, open
> the named file and follow it. Don't invent the missing part.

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
must be true, the error code when it's an error. A test-only finding (the code is right, the
test is too weak) also names the regression: the change to the code that today's test lets
pass. -->

- <given this, the result is that>
- Regression it must catch (test-only finding): <the change to the code today's test lets pass>

## Definition of Done

- <the same sentence as `dod` in tasks.json>
- The test fails before the fix and passes after; the gate is clean. A test-only finding: the
  test fails against the named regression and passes on the code as it is.
