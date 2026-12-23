# What is checked: the criteria table and the reviewer's brief

Read in steps 2 and 3: how the table is built from the files, what counts as a gap, and what the
reviewer is given and asked.

## The criteria table

Built by this skill before the reviewer runs, by reading the files. No judgment goes into it, so a
gap it shows is a fact.

One row per criterion in spec §5 (or `plan.md` when there's no spec):

| Column | Filled from | By |
|---|---|---|
| Criterion | its `AC-NN` id in §5 | this skill |
| Story | the `(US-NN)` after the id | this skill |
| Tasks | the tasks whose `acs` include it in `tasks.json`, with their `status` | this skill |
| Commits | the commits in scope with an `AC: AC-NN` line, short SHAs | this skill |
| Test | the test that proves it, `file:line` | reviewer |
| Code | where the code does it, `file:line` | reviewer |
| Result | `ok`, or the gap in a few words | both |

A criterion added by fix-aid (marked `added-by-fix` in §5) gets a row like any other. Its task
can be the fix commit with an `AC:` line for it, so no task claiming it isn't a gap. Its pinning
test is the least it needs, not proof that it's covered.

## Gaps the files show

Each is a stage-1 finding, written by this skill with the file it read:

- a criterion no task claims;
- a criterion whose tasks aren't all `done`;
- a criterion no commit in scope carries, when its task is `done`;
- a user story in §4 with no criterion;
- an `AC:` line, or a task's `acs`, naming an id the spec doesn't have;
- with `screens.md`: a screen (`SCR-NN`) no `ui` task names;
- with `test-plan.md`: a test case (`TC-NN`) no task file quotes.

## What the reviewer is asked

Dispatch `dh-rig:reviewer` with the slug, the commits (SHAs, or the range), the feature's
`docs/features/<slug>/` path, and the table. It reads every file itself. On top of its own
checks (correctness, the project's rules, conventions, error and edge cases), it's asked:

- **What triggers it:** each problem in the code says what a real user, real data or an ordinary
  failure does to cause it, or "not in normal use". Security, lost data and wasted money are
  reported whatever the odds; any other problem normal use can't trigger is one INFO line
  ([what gets fixed](rulings.md#what-gets-fixed)).
- **The table:** for each row, the test that proves the criterion and the code that does it, by
  `file:line`. A test that passes without checking the outcome the criterion names is a gap. A
  UI criterion that has only a backend test is a gap. A gap where the code is right and only the
  test is weak names the regression it lets through: the change to the code that would still
  pass, so its fix can prove the stricter test catches it.
- **The flows,** when there's a `sad.md`: each step and failure in §6 that this feature builds is
  handled in the code.
- **The contracts:** the code matches `data-model.md`, `contracts/openapi.yaml` or
  `contracts/api.md`, and `contracts/events.md`: names, types, the errors it returns, what it
  sends.
- **The decisions:** nothing contradicts an Accepted ADR whose area the change touches; in a
  module, one from any level in the chain.
- **The screens,** when there's a `screens.md`: every state it lists is built, the components it
  names are the ones used, a `NEW` component has its row in `docs/design-system.md`, and nothing
  rebuilds a component the design system already has.
- **Security:** who the user is comes from the session, never from the input; no new way in for
  injection or a data leak; no secret in a log.
- **The tests:** they cover the failure paths the criteria and flows name, not only the happy
  path.
- **Its boundaries:** no test was weakened. A changed file outside a task's `files_hint` isn't a
  finding by itself: a task changes whatever it takes to be done properly. In a module, a changed
  path outside its writable paths is CRITICAL: writes outside its level
  ([wrappers](../../_shared/wrappers.md#read-up-write-home)). The prompt lists those paths.

It returns the table filled, its findings, and its project-rules table, in the format of its
agent file. With nothing found: `REVIEW_CLEAN: <scope>`, with the table still filled.

## Two reviewers on L and XL

A large feature splits the work so each reviewer reads less: one gets the table, the flows, the
contracts, the decisions and the screens; the other the code checks. Both run at `xhigh`. Their
findings are merged; when both report the same line, keep one. First review only.

## A second review

[When it runs](rulings.md#the-second-review). Only what changed is read, by one reviewer at every
size, at the roster's default effort:

- **The table is copied** from the last record. Only the rows the new commits touch are filled
  again: a criterion in their `AC:` lines or their findings, and one the spec added or reworded
  since.
- **The reviewer gets** the new commits, those rows and the findings the commits should have fixed.
  It's asked whether each finding is fixed, and whether the new commits are right and broke
  anything around them. From the list above, only what the new commits touch. The prompt says so:
  don't go through the rest of the feature again.
- **It returns** those rows, each finding "fixed in <sha>" or "still open", any new finding, and
  only the project rules the new commits touch.
