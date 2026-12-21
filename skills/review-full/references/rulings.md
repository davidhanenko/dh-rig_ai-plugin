# Rulings: one question, what each ruling writes, the verdict

Read in steps 5 and 6: how findings are ruled on with you, and what each ruling puts on disk.

## The suggested ruling

Every finding comes with one, from its stage and severity:

| Finding | Suggested |
|---|---|
| stage 1 (a criterion not met or not covered), any severity | fix now |
| CRITICAL | fix now |
| WARNING | fix now; defer when the fix lies outside the feature's files |
| INFO | noted: recorded, not asked |

## The question

All findings in one list, grouped by suggested ruling, each with its headline, `file:line`, the
criterion or rule, and why. Then one question:

- **Accept these rulings** (Recommended);
- **Change some:** you name the findings and the ruling each gets.

No findings, or only notes → no question.

The rulings you can give:

- **Fix now** → a fix task (below).
- **Defer** → a row in spec §8 Open questions, in its form: the finding as a question, what holds
  for now, `owner:` and `due:`. Ask for the owner and due date when they're not given. A stage-1
  finding can't be deferred: the criterion stays, or it's changed or dropped through spec-full
  (**Change the spec**), and until then nothing ships.
- **Not an issue** → the reviewer misread: the reason goes in the record.
- **Noted** → stays in the record, nothing else.

Headless: the suggested rulings stand in the record as `suggested`; no fix task and no §8 row are
written.

## A fix task

One per "fix now" finding. build-full builds all of them together, inline, in one batch: a
failing test for each first, then the fixes, one gate and one commit
([its cycle](../../build-full/references/cycle.md#the-review-fix-batch)). A **test-only** finding
(the code is right, its test let a regression through) names that regression: the change to the
code the current test lets pass. build-full shows the stricter test failing against it.

- **Id:** `R<n>`, continuing after the highest `R` id in `tasks.json`. tasks-full keeps `R` tasks
  on a re-run.
- **In `tasks.json`,** the same shape as tasks-full's tasks: `title` ("Fix: <headline>"),
  `layer` (from the files it touches), `deps: []`, `acs` (the criterion, or `[]` for a code
  finding), `dod` (one testable sentence: what's true when it's fixed), `files_hint` (the cited
  files), `file`. No `status`: absent means `todo`.
- **In `tasks/tracker.md`,** a row with status `todo` and step `—`.
- **The task file** `tasks/fix-<short>.md`, from [the template](../templates/fix-task.md): the
  finding as the reviewer wrote it, the criterion word for word when there is one, what the test
  checks (for a test-only finding, the regression it must catch), and the definition of done.
  A test-only finding's `files_hint` names only test files and its `layer` is `tests`.

Two findings on the same lines become one task with both.

## The verdict

- **PASS:** nothing ruled "fix now", and no spec change waiting.
- **CHANGES REQUESTED:** anything else.

Headless with suggested rulings: the verdict follows them, and the record's `rulings: suggested`
says nobody confirmed it.

## The re-review

After build-full builds the `R` tasks, review-full runs again. It reviews only the commits after
the last record's `reviewed_to`, plus each earlier "fix now" finding. It rebuilds the whole
criteria table, since that's only reading files. A finding the new commits fixed is marked
fixed, with the commit, in the new record. `--all` reviews everything again.
