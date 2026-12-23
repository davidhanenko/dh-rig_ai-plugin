---
name: review-full
model: inherit
effort: high
argument-hint: "<slug> [--in <module>] [--all]"
description: >
  Reviews a built feature against its spec with a fresh reviewer: every acceptance criterion is
  traced from the spec to a task, a commit, a test and the code, then the code is checked for
  conventions, error and edge cases, security, the contracts, the ADRs and the screens. Use when
  the user says "review {slug}", "is {slug} ready to ship", "review the diff for {slug}", or types
  /dh-rig:review-full. You rule on the findings once, and the small ones are fixed and tested
  right there, as part of the same review. Writes a PASS or CHANGES REQUESTED record. For a PR by
  number, use review.
---

# review-full

The review of a whole feature after build-full. A reviewer agent that never saw the code being
written checks two things: does the feature do what the spec says, and is it good code. It's the
only review a feature gets before ship-full, so a criterion that slipped through every earlier
step is caught here or not at all. Then the session fixes what's small, so one run usually ends in
PASS.

**Contents:** [Fast path](#fast-path) · [Rules](#rules) · [Inputs](#inputs) · [Steps](#steps) ·
[Done when](#done-when) · [References](#references)

## Fast path

**When:** a second review: the feature has a finished review record, and since then build-full built
a big fix, a spec change it waited on was made, or you ask again. Anything else → [Steps](#steps).

1. The scope (step 1): the commits after the last record's `reviewed_to`, and the findings they
   fix. The banner shows `[new since review-<date>: N]`.
2. The criteria table copied from the last record; only the rows the new commits touch are filled
   again.
3. One reviewer (step 3), on those commits, findings and rows only.
4. The record (step 4); rulings and fixes (steps 5, 6) only for findings left or new; the verdict
   and commits (step 7); check and hand off (step 8).

**Still holds:** cite or drop; one question for all the rulings; small findings are fixed here and
start no third review.

**Read:** [checks](references/checks.md#a-second-review) (what a second review reads) and the
[record template](templates/review.md). **Open only when needed:** [rulings](references/rulings.md)
when a finding is left; the [fix-task template](templates/fix-task.md) for a big one.

## Rules

- **Fresh eyes.** The reviewer is a clean-context agent with read-only tools. It reads the spec,
  the contracts and the code itself; it's never handed a summary of them.
- **The spec is the list, not the commits.** Every criterion in the spec is checked, not only
  the ones the commits' `AC:` tags claim. A criterion no task took and no commit touched is the
  gap the tags can't show.
- **What can be read is read.** Which task claims a criterion and which commit carries it come
  from the files, as facts ([checks](references/checks.md)). The reviewer judges what needs
  reading: the test that proves it and the code that does it.
- **Cite or drop.** A finding names a `file:line` and the criterion, contract or rule it breaks.
  Without them it's dropped.
- **Judge against the repo, not taste.** Its conventions, its contracts, its decisions. A style
  the repo already settled isn't a finding.
- **A missing criterion doesn't ship.** It's fixed now, or the spec is changed through
  spec-full. It's never waved through.
- **Fix what can really happen.** What normal use can trigger, and anything that risks security,
  data or money. The rest gets one line in the record
  ([rulings](references/rulings.md#what-gets-fixed)).
- **Small fixes are made here.** Once you accept the rulings, the session fixes them and runs the
  tests: no task files, no other command, no other review. Only a fix that changes the design, a
  contract or stored data is big and goes to build-full
  ([rulings](references/rulings.md#small-or-big)). No code changes before your OK.
- **One review.** A second one starts only after a big fix, after a spec change this one waited on,
  or when you ask, and reads only what changed.
- **One question.** All findings come back in one list, each with a suggested ruling; you accept
  it or name the ones to change.
- **Where it runs.** Plan Mode: the review runs, the findings come back in the conversation,
  nothing is written. Headless: the record is written with the suggested rulings, marked as not
  confirmed; no fix tasks and no spec rows, since those wait for your OK. No code changes either.
  Outside a git repo: stop, since there are no commits to review.

## Inputs

- **Where:** the wrapper per [wrappers](../_shared/wrappers.md#finding-the-wrapper); every
  `docs/…` path below is in it, and nothing is written outside it.
- `<slug>`: the feature. Not given → the one whose tasks are all `done` and that has no review
  record after its last commit; several → ask which.
- `--all`: review every commit of the feature again, not only the new ones.
- What was built: the feature's commits (step 1). Nothing built → stop, and the reply's first
  line is this one, word for word:
  ```
  Nothing built for `<slug>` yet: run `/dh-rig:build-full <slug>` first.
  ```
- `docs/features/<slug>/spec.md`: the user stories (§4) and the criteria (§5). Missing → the
  criteria in `plan.md` when it lists them; otherwise only the code check runs, said in the
  banner.
- `tasks.json` and `tasks/`: which task claims which criterion, and the test cases each task
  quotes.
- When they exist: `test-plan.md`, `sad.md`, `data-model.md`, `contracts/` (`openapi.yaml` or
  `api.md`, plus `events.md`), `screens.md`, the Accepted ADRs (`docs/adr/`, picked by area from
  its `README.md`), `docs/architecture.md`, `docs/design-system.md`, `CLAUDE.md` and the guides
  for the touched files; in a module, each level's, nearest first. The reviewer reads them itself.
- Earlier records in `_review/`: the last one sets where a second review starts.
- `docs/features/<slug>/.size`: L or XL → two reviewers at more effort. Missing → M.
- `.claude/dh-rig.local.md`: `model_reviewer`, `effort_reviewer`, `judgment_model`, resolved per
  [agent-roster](../_shared/agent-roster.md#override-precedence-highest-wins); for the fixes,
  `cmd_*`, `gate_*`, `require_integration`, `max_red_retries`, `auto_commit`, `branch_strategy`.
  Missing → the defaults; this skill doesn't create it.

## Steps

1. **Find what to review.** The commits whose subject names the slug, as its scope or right after
   the colon ([write-and-commit](../_shared/write-and-commit.md#messages)), or that carry a
   `Task:` id from this feature's `tasks.json`; in a module, with the module's scope
   (`docs(billing): refunds spec.md`). None → the commits since the branch left the default
   branch, or a range you name. With `auto_commit: off`, the uncommitted changes count
   too, also outside the tasks' `files_hint`.
   Still nothing built for this feature → stop with the Inputs line,
   word for word. A second review starts after the last record's `reviewed_to`; `--all` starts from
   the first commit. The last record still `pending`, or its rulings only `suggested`, and no code
   since but its own fix commit (the `Review:` line) → no reviewer runs again: go on from step 5
   with its findings, in the same record. Print the banner:

   ```
   review-full — <slug>
     commits      = 9 (a1b2c3d..e4f5a6b)        [new since review-<date>: 3]
     checked      = spec.md §4–§5, tasks.json, test-plan.md, screens.md, contracts/api.md
     reviewers    = 1 · reviewer opus/high      [size=M]
   ```

2. **Build the criteria table** from the files, per
   [checks](references/checks.md#the-criteria-table): one row per criterion with its user story,
   tasks and commits, and the gaps the files already show.

3. **Run the reviewer.** Dispatch `dh-rig:reviewer` with the commits, the table and the
   feature's paths, per [checks](references/checks.md#what-the-reviewer-is-asked). L/XL → two
   reviewers, one for the spec check and one for the code, at `xhigh`
   ([agent-roster](../_shared/agent-roster.md#scale-with-feature-size)). A report that comes back
   as a bare "done" isn't a verdict: get its text first. Drop any finding without a `file:line`.

4. **Write the record** from [the template](templates/review.md) at
   `docs/features/<slug>/_review/review-<date>.md` (a second one that day gets `-2`): the scope,
   the filled table, every finding with its suggested ruling, verdict `pending`.

5. **Rule with you,** per [rulings](references/rulings.md#the-question): one question with the
   whole list. No findings → no question. Then write what the rulings need: the `R` task for a big
   fix, the §8 row for a deferral, the reason for a dismissal. Each lands in the record when it's
   written.

6. **Fix the small ones,** right away, per
   [rulings](references/rulings.md#fixing-in-the-session): a failing test first where the behaviour
   changes, the fixes, the checks once, one commit. Each finding's ruling in the record becomes
   "fixed in <sha>".

7. **Verdict and commits.** PASS when every "fix now" is fixed with green checks and no spec change
   is waiting; otherwise CHANGES REQUESTED. Set it in the record, with `reviewed_to`: the fix
   commit, or the last commit reviewed when nothing was fixed. Then, one commit per document
   ([write-and-commit](../_shared/write-and-commit.md)):
   - `docs(<scope>): <slug> review-<date>.md`;
   - `docs(<scope>): <slug> spec.md deferred findings`, only when something was deferred;
   - `docs(<scope>): <slug> review fix tasks` (`tasks.json`, `tasks/tracker.md`, the `R` task
     files), only when a fix became a task.

8. **Check and hand off.** Run **Done when** on the files on disk, then the
   [handoff](../_shared/handoff.md):
   - **What I did:** the commits reviewed, the criteria checked and the gaps found, the findings
     by ruling, what was fixed here with its tests and the checks' results, the `R` tasks added,
     the verdict, the commits with short SHAs, `self-check: N/8 pass`.
   - **Review:** `docs/features/<slug>/_review/review-<date>.md`, the fix commit's diff (and
     `spec.md` or `tasks.json` when they changed).
   - **Run next:** PASS → `/clear` (recommended), then `/dh-rig:ship-full <slug>`. `R` tasks
     added → `/clear` (recommended), then `/dh-rig:build-full <slug>` to build them, then
     `/dh-rig:review-full <slug>`, which reads only those commits; a spec change waiting →
     `/clear` (recommended), then `/dh-rig:spec-full <slug>` first. Headless → rerun with you there
     to confirm the rulings. In a module, every command carries `--in <module>`.

## Done when

The structural self-check ([self-check](../_shared/self-check.md)) re-reads the record, the spec,
`tasks.json` and the git log:

1. Every criterion in the spec has a row with its test and code filled in, or its gap named.
2. The reviewer saw every commit in scope except the fixes made here, and on a second review the
   findings those commits fix.
3. Every finding cites a `file:line`.
4. Every finding has a ruling: each small "fix now" names its fix commit; each big one has its `R`
   task in `tasks.json`, `tracker.md` and a task file; each deferral has its §8 row with an owner
   and a due date.
5. Every fix made here that changes behaviour has a test that failed first, its failing line
   quoted; the full suite, lint and type check ran green after the last fix.
6. The verdict matches the rulings: PASS only with nothing left to fix and no spec change waiting.
7. The record's frontmatter has the verdict and `reviewed_to`, which is the fix commit when there
   is one.
8. The fixes are committed, then the record, and the spec and the fix tasks when they changed.

## References

- [references/checks.md](references/checks.md): the criteria table, what counts as a gap, what
  the reviewer is asked, two reviewers, a second review (steps 2, 3).
- [references/rulings.md](references/rulings.md): what gets fixed, small or big, the question,
  fixing in the session, the verdict, when a second review runs (steps 5, 6, 7).
- [templates/review.md](templates/review.md): the review record (step 4).
- [templates/fix-task.md](templates/fix-task.md): the task file for a big fix (step 5).
- [build-full's commands](../build-full/references/commands.md): finding the checks (step 6).
- Agent: [reviewer](../../agents/reviewer.md).
