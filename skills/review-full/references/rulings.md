# Rulings: what gets fixed, the question, the fixes, the verdict

Read in steps 5 to 7: which findings are worth a fix, how you rule on them, how the small ones are
fixed in the session, and what each ruling puts on disk. ship-full reads
[What gets fixed](#what-gets-fixed), [Small or big](#small-or-big) and
[Fixing in the session](#fixing-in-the-session) too.

**Contents:** [What gets fixed](#what-gets-fixed) · [Small or big](#small-or-big) ·
[The question](#the-question) · [Fixing in the session](#fixing-in-the-session) ·
[A fix task](#a-fix-task) · [The verdict](#the-verdict) · [The second review](#the-second-review)

## What gets fixed

What can really happen. A problem gets a fix when one of these holds:

- **Normal use can trigger it:** a real user, real data, or an ordinary failure (a timeout, a lost
  connection, a service that's down, a double click, two people at once, a restart halfway).
- **It costs too much to risk,** however unlikely: a security hole, lost or corrupted data, wasted
  money.

Anything else gets one line in the record and no code: a provider breaking its own documented
format, a state no path in the code reaches. So every finding comes with a suggested ruling:

| Finding | Suggested |
|---|---|
| the code does something wrong, and one of the two above holds | fix now |
| the code does something wrong, and neither holds | noted |
| a criterion nobody built, or with no test at all | fix now |
| the code breaks the repo's patterns or rules | fix now |
| test-only: the code is right, its test is weak | fix now when something else is fixed too; otherwise noted |
| nothing is wrong: style, wording, a nicety | noted |

**A weak test never causes a round of its own.** When weak tests are all the review found, it
passes, and the handoff names them.

## Small or big

A fix is **big** when it changes one of these three:

- **the design:** what `sad.md` or an Accepted ADR decided, or a new part or service;
- **a contract:** what `contracts/` says, or an endpoint, event or public signature others use;
- **stored data:** a migration, or the shape or meaning of what's saved.

Every other fix is **small,** however serious the finding and however many files it takes. A small
fix is made in the session. A big one becomes a task for build-full, and gets the second review.

## The question

All findings in one list, grouped by suggested ruling, each with its headline, `file:line`, the
criterion or rule, what triggers it, and small or big. Then one question:

- **Accept these rulings** (Recommended): the small fixes are made right here, now;
- **Change some:** you name the findings and the ruling each gets.

Each big fix is asked by name in the same call: **Fix now** (a task for build-full, then a second
review of that fix only) or **Defer**. No findings, or only notes → no question.

The rulings you can give:

- **Fix now** → small: [fixed in the session](#fixing-in-the-session); big:
  [a fix task](#a-fix-task).
- **Defer** → a row in spec §8 Open questions, in its form: the finding as a question, what holds
  for now, `owner:` and `due:`. Ask for the owner and due date when they're not given. A stage-1
  finding can't be deferred: the criterion stays, or it's changed or dropped through spec-full
  (**Change the spec**), and until then nothing ships.
- **Not an issue** → the reviewer misread: the reason goes in the record.
- **Noted** → one line in the record, nothing else.

Headless: the suggested rulings stand in the record as `suggested`; no fix task and no §8 row are
written.
No code changes either: the fixes wait for your OK.

## Fixing in the session

All the small fixes together, by the session itself: no task files, no agent, no second command.

1. **A failing test first,** for each fix that changes what the code does: the smallest test that
   shows the problem, where the repo keeps tests of that kind. One run for all of them, each
   failing line quoted, classified with
   [build-full's labels](../../build-full/references/cycle.md#red-the-failing-test-by-test-author).
   - A fix that changes no behaviour (a typo, a type, a name, dead code) gets no new test: the
     tests already there must pass.
   - A criterion with no test gets its test. It fails → the code is fixed too.
   - A test-only finding: make the test stricter and show it failing on the mistake it let through
     (change the code for a moment, run it, put the code back).
2. **The fixes.** The whole mistake, and the same one wherever else it is. No tidy-ups along the
   way. No test is weakened, new or old.
3. **The checks, once:** the full suite, lint and type check, found per
   [build-full's commands](../../build-full/references/commands.md); integration tests per
   `require_integration`.
4. **One commit,** `fix(<scope>): <slug> review fixes` (`fix(<slug>): review fixes` when the slug
   is the scope), only the paths the fixes changed, one line per finding in the body, then:

   ```
   Review: review-<date> F1, F3
   AC: AC-02
   ```

   One `AC:` line per criterion a fix makes true, none for the rest. The branch and
   `auto_commit` per [write-and-commit](../../_shared/write-and-commit.md).

A file a fix needs that holds uncommitted changes of yours → ask before touching it: the commit
would take them along.

Two things stop a fix, and only that one:

- **It stays red** after `max_red_retries`, or **it turns out big** once you're in the code → undo
  its changes and make it [a fix task](#a-fix-task). The others go on.
- **It's outside the level's writable paths** (a module) → it isn't made here: the finding stays
  open, and Run next has its `Needs <level>` line
  ([wrappers](../../_shared/wrappers.md#read-up-write-home)).

## A fix task

One per big "fix now" finding, and one per small fix that wouldn't go green. build-full builds
all of them together, inline, in one batch: a failing test for each first, then the fixes, one gate
and one commit ([its cycle](../../build-full/references/cycle.md#the-review-fix-batch)). A
**test-only** finding (the code is right, its test let a regression through) names that
regression: the change to the code the current test lets pass. build-full shows the stricter test
failing against it.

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

- **PASS:** every "fix now" was fixed in the session with green checks, or there was none; no fix
  task, nothing left open, and no spec change waiting.
- **CHANGES REQUESTED:** anything else.

`reviewed_to` is the fix commit when fixes were made, else the last commit reviewed. The fixes are
part of this review, so ship-full goes on without another one.

Headless with suggested rulings: the verdict follows them, and the record's `rulings: suggested`
says nobody confirmed it.

## The second review

Three things start one: a big fix that build-full built, a spec change the last review waited on, or
you asking for it by running review-full again. Small fixes never do. It reads only what changed
([checks](checks.md#a-second-review)): one reviewer, the new commits, the findings they fix and the
criteria they touch. What it finds goes through this same page, so its small findings are fixed in
the session and end there. `--all` reviews everything again.
