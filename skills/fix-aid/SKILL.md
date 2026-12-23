---
name: fix-aid
model: inherit
effort: high
argument-hint: "[<slug>] [--in <module>] <the bug>"
description: >
  Fixes a reported bug test first, and fixes the spec too when the spec let the bug through. Use
  when the user says "fix {bug}", "bug in {feature}", "regression in {slug}", "this is broken", or
  types /dh-rig:fix-aid. States the bug as doing X, expected Y, got Z, finds the criterion that
  covers it and agrees any wording change with you before the test; then a failing test, the
  whole fix and build-full's checks. Writes a fix record and commits the fix, the spec change
  and the record separately. Works without specs.
---

# fix-aid

The way in for "it's broken". A bug is evidence about the spec as well as the code: the code
broke a clear criterion, or the criterion was unclear enough to allow the bug, or nothing
covered it. So a fix can land in two places, the code and the spec, tied together by a short
record.

**Contents:** [Fast path](#fast-path) · [Rules](#rules) · [Inputs](#inputs) · [Steps](#steps) ·
[Done when](#done-when) · [References](#references)

## Fast path

**When:** a regression: the bug breaks a criterion the spec already states clearly, and the cause
is easy to place. Anything else (an unclear or missing criterion, no spec, a cause you can't
place) → [Steps](#steps).

1. The bug as doing X, expected Y, got Z (step 1); the criterion and the cause, and the banner
   with `case = regression · AC-NN` (step 2).
2. No wording question: a regression keeps the spec (step 3 doesn't run).
3. The failing test at the level the bug lives, its failing line quoted (step 4).
4. The whole fix and build-full's checks (step 5).
5. The record (step 6), the commits (step 7), the handoff (step 8).

**Still holds:** a test first, failing on the bug; the whole fix; the same checks as
build-full; the same bug again strengthens the earlier test.

**Open only when needed:** [triage](references/triage.md) when the case or the cause isn't clear;
[build-full's commands](../build-full/references/commands.md) when the settings and the map name
no test command. The [record template](templates/fix-record.md) is always read.

## Rules

- **A test first.** A test that fails because of the bug, with its failing line quoted, then
  passes after the fix. "It works now" without one is a guess. A bug no test can catch (a layout
  glitch, a typo in copy) is fixed without one only on your word, and the record says
  "no test, because …".
- **When the spec allowed the bug, the spec changes too.** An unclear criterion is reworded and
  a missing one is added; otherwise the next build brings the bug back within the rules.
- **You agree on the wording before the test.** A changed or new criterion is shown to you,
  before → after, and your answer sets what the test checks. The spec is never edited silently.
- **The whole fix.** The cause is fixed properly, and the same mistake wherever else it is. No
  tidy-ups in the same diff; beyond that, what the fix exposes goes to the record's
  follow-ups.
- **The same checks as build-full,** even for a one-line fix. A red check means no commits.
- **The same bug again** means the earlier test let it through: strengthen that test rather
  than writing a second one.
- **The fix is made where the code lives.** With module levels, the wrapper that owns the cause's
  `file:line` makes the fix, and its spec and record take it
  ([wrappers](../_shared/wrappers.md#read-up-write-home)). Found from another wrapper → one line
  says so, and the run moves there, as it does for a slug. A cause in two wrappers → one fix per
  wrapper: this run makes one, and the other is a `Needs <level>` line with its command.
- **A repo without specs isn't refused.** The fix runs the same way, with no spec change and the
  record in the commit message.
- **Where it runs.** Plan Mode: the diagnosis comes back in the conversation (the cause, the
  test and the fix it would make), nothing is written. Headless: no questions; a regression runs
  in full, a wording change or a new criterion stops after step 2 with the proposal. Outside a
  git repo: the test and the fix are written, nothing is committed, said once.

## Inputs

- **Where:** the wrapper per [wrappers](../_shared/wrappers.md#finding-the-wrapper), moved by the
  cause (Rules); every `docs/…` path below is in it, and nothing is written outside it.
- The bug, in any form: a sentence, a stack trace, a failing request, what a screen shows.
- `<slug>`: optional. Not given → step 2 finds the feature from the bug.
- When they exist:
  - `docs/features/*/spec.md`: §4 stories and §5 criteria; with module levels, every wrapper's;
  - `_fixes/` (earlier fixes) and `_review/` (whether the feature was reviewed) in the
    feature's folder;
  - `changelog.md` there (whether it's shipped);
  - `docs/architecture.md`: where the code lives.
- `.claude/dh-rig.local.md`: `cmd_*`, `gate_*`, `require_integration`, `max_red_retries`,
  `auto_commit`, `branch_strategy`. Missing → the defaults; this skill doesn't create it.

No size and no depth here: a fix is one size, and the bug report is the interview.

## Steps

1. **State the bug** in one line, "doing X, expected Y, got Z", plus who hits it and since
   when. Ask at most two questions, only for what the report leaves out (phrasing per
   [ask-style](../_shared/ask-style.md)). A bug that can't be stated this way isn't ready to
   fix: say what's missing.

2. **Find the feature and the cause,** per [triage](references/triage.md):
   - the feature whose spec covers it, and the closest §5 criterion;
   - an earlier fix of the same bug;
   - the code path, in the [lookup order](../_shared/lookup-order.md), with
     [`explorer`](../../agents/explorer.md) when it reaches its agent step;
   - the case: **regression**, **unclear criterion**, **not covered** or **no spec**.

   Print the banner:

   ```
   fix-aid — <slug>
     bug      = doing X, expected Y, got Z
     case     = regression · AC-04
     cause    = <file:line>
     before   = none (or _fixes/<date>-<short>.md)
   ```

   With module levels, the first line names the level: `fix-aid — billing/<slug>`.

3. **Agree on the wording** (unclear criterion or not covered only). One question showing the
   criterion before → after, or the new one in the spec's format. Your answer is what the test
   checks. Headless → stop here with the proposal.

4. **The failing test.** The smallest test that shows the bug, at the level the bug lives (a
   unit for a rule, integration for a dependency, end to end for a flow), where the repo keeps
   tests of that kind. Run it and classify the first run per
   [build-full's cycle](../build-full/references/cycle.md#red-the-failing-test-by-test-author):
   go on only on a good red, with the failing line quoted. A false pass means the test doesn't
   catch the bug: make it stricter, or the cause from step 2 is wrong. No test can catch it →
   say why and ask: fix without a test, or stop. Headless → stop.

5. **The fix and the checks.** Fix the cause properly, and the same mistake wherever else it is.
   The test is a checkpoint, not the goal. Then the checks, found per
   [build-full's commands](../build-full/references/commands.md): unit tests; integration tests,
   or not run with the reason (`require_integration` decides); lint and type check when the repo
   has them. Red → fix the code, never the test, up to `max_red_retries`.
   Still red → stop: no commits, the files stay on disk, and the handoff names the failing
   check with its output.

6. **The spec and the record.** Regression → the spec stays; check the criterion still reads
   right. Unclear → the agreed wording. Not covered → the new criterion, with the marker
   ([triage](references/triage.md#a-new-criterion)). Then the record from
   [the template](templates/fix-record.md) at `docs/features/<slug>/_fixes/<date>-<short>.md`
   (date `YYYY-MM-DD`, so the files sort). No spec → no file: the same sections go in the fix
   commit's body, all five under their own headings (`Bug`, `Cause`, `Test`, `Spec change`,
   `Follow-ups`), `Spec change` included: "no spec in this repo".

7. **Commit,** per [write-and-commit](../_shared/write-and-commit.md). First the branch:
   `branch_strategy: feature` on the default branch → create a feature branch. Then, in order:
   - `fix(<scope>): <summary>`, the code and the test, with a `Fix: <date>-<short>` line and an
     `AC: AC-NN` line when a criterion was traced (no spec: the record in the body);
   - `docs(<scope>): <slug> spec.md AC-NN`, when the spec changed;
   - `docs(<scope>): <slug> fix record <date>-<short>`, the record with the fix commit's SHA.

   `auto_commit: off` → print the commands instead.

8. **Hand off** per [handoff](../_shared/handoff.md), the utility variant:
   - **What I did:** the bug line, the case, the test and its failing line (or "no test,
     because …"), the checks, the commits with short SHAs, `self-check: N/5 pass`.
   - **Review:** the diff, the record, the spec change.
   - **Run next,** with `/clear` (recommended) before a command:
     - the feature's newest review record says PASS and there's no `changelog.md` →
       `/dh-rig:ship-full <slug>`, which reads this fix itself; no second review. Only a big fix (it
       changes the design, a contract or stored data,
       [small or big](../review-full/references/rulings.md#small-or-big)) goes to
       `/dh-rig:review-full <slug>` first, which reads only the fix;
     - no spec and no `docs/architecture.md` → `/dh-rig:init-proj`, so the next fix has a map;
     - otherwise → back to what you were doing.

     In a module, every command carries `--in <module>`.

## Done when

The checks in step 5 are this skill's structural self-check
([self-check](../_shared/self-check.md)), with these items added. Item 5 is checked after the
commits:

1. The test failed before the fix, its failing line is quoted, and it passes after; or "no
   test" was your word and the record says why.
2. Every check found ran green in this run, or integration says why it didn't run.
3. The case is named, and the spec matches it: unchanged for a regression or no spec, the agreed
   wording or criterion otherwise.
4. The record has every section of the template, in its file or, with no spec, in the commit
   body: each heading present, none folded into another line.
5. The fix commit has its `Fix:` line, and its `AC:` line when a criterion was traced.

## References

- [references/triage.md](references/triage.md): finding the feature, an earlier fix, the three
  questions, what each case changes, a new criterion, no spec (step 2).
- [templates/fix-record.md](templates/fix-record.md): the fix record (step 6).
- [build-full's cycle](../build-full/references/cycle.md#red-the-failing-test-by-test-author):
  how the first run is classified (step 4).
- [build-full's commands](../build-full/references/commands.md): finding the checks (step 5).
