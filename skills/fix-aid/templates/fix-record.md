---
slug: <slug>
date: <MM/DD/YYYY>
case: <regression | unclear | not-covered | no-spec>
acs: [<AC-NN>]            # the criteria traced; empty with no spec
commit: <short SHA>       # the fix commit
recurrence_of: <none | _fixes/<date>-<short>.md>
---

<!-- instruction: written in step 6 to docs/features/<slug>/_fixes/<YYYY-MM-DD>-<short>.md.
With no spec, the sections below (without the frontmatter) are the fix commit's body, each under
its own heading, `Spec change` included. Delete every comment when done. -->

# Fix: <the bug in one line>

## Bug

<!-- instruction: the bug line from step 1, "doing X, expected Y, got Z", then who hits it and
since when (a release, a commit, a date). -->

## Cause

<!-- instruction: 2–4 sentences: what goes wrong, at which file:line, and why the existing tests
missed it (no test at that level, an assertion too weak, a branch never run). -->

## Test

<!-- instruction: the test's name, its level (unit, integration, end to end) and the failing
line quoted from its first run. Or "no test, because <why>", when you said to fix without one. -->

## Spec change

<!-- instruction: one of, per the case:
regression: "none: AC-NN was right"
unclear: the criterion's wording, before → after
not covered: the new criterion, as added to §5
no spec: "no spec in this repo" -->

## Follow-ups

<!-- instruction: what the fix exposed and deliberately left alone, one line each, or "none". -->
