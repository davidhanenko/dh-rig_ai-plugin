---
slug: "<slug>"
date: "<today MM/DD/YYYY>"
reviewed_from: "<short SHA of the first commit reviewed>"
reviewed_to: "<short SHA of the fix commit, or of the last commit reviewed when nothing was fixed>"
verdict: "pending"          # pending → PASS | CHANGES REQUESTED
rulings: "confirmed"        # confirmed | suggested (headless: nobody ruled)
---

<!-- instruction: written in step 4 with verdict pending, filled in as each ruling is written,
finished in step 7. Delete every comment when the file is done. -->

# Review — <slug>, <date>

## Scope

- **Commits:** <n> (`<from>..<to>`), <files changed>, <+added/−removed>. <On a second review: "new
  since review-<date>: <n>".>
- **Checked against:** <spec.md §4–§5 · tasks.json · test-plan.md · sad.md · screens.md ·
  contracts/… · ADR-NNNN>, or "no spec: code check only".
- **Reviewers:** <1 · reviewer opus/high>, or <2 · spec check, code check, opus/xhigh>.
- **Fixed in the session, after the reviewer:** <F1, F3 in `<sha>` · tests, lint and type check
  green>, or none.

## Criteria

<!-- instruction: one row per criterion in spec §5, built per references/checks.md. Tasks and
Commits come from the files; Test and Code from the reviewer. A fix made in the session updates the
rows it touches. On a second review the table is copied from the last record. -->

| Criterion | Story | Tasks | Commits | Test | Code | Result |
|---|---|---|---|---|---|---|
| AC-01 | US-01 | T2 done | a1b2c3d | `<file:line>` | `<file:line>` | ok |
| AC-02 | US-01 | — | — | — | — | no task claims it |

<Stories with no criterion: US-NN, or "none".>

## Findings

<!-- instruction: one per finding, numbered F1, F2… in this record. Ruling: fixed in <sha>
· fix now → R<n> (big) · defer → spec §8 · change the spec → spec-full · not an issue — <reason>.
On a second review, the findings it checks come first, each "fixed in <sha>" or "still open". A
finding ruled noted gets no section: one line in the list below. -->

### F1 — <headline>

- **Stage / severity:** <1 | 2> / <CRITICAL | WARNING | INFO>
- **Where:** `<file:line>` · **Breaks:** <AC-NN, a contract clause, ADR-NNNN, a CLAUDE.md rule>
- **Problem:** <what is wrong>
- **Happens when:** <what a user, real data or an ordinary failure does to cause it>
- **Suggested fix:** <what would make it right>
- **Ruling:** <fixed in a1b2c3d>

**Noted:**

- <F4: the problem in one line, `file:line`>, or none.

## Project rules

<!-- instruction: the reviewer's table, as it returned it. -->

| Rule | Status | Notes |
|---|---|---|
| <invariant from CLAUDE.md or a guide> | PASS / FAIL / N/A | |

## Verdict

**<PASS | CHANGES REQUESTED>**: <one line: what's left, e.g. "R1, R2 to build; AC-02 waits on a
spec change">.
