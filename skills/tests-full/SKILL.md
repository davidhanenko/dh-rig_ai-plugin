---
name: tests-full
model: inherit
effort: medium
argument-hint: "<slug> [--in <module>] [--depth=easy|medium|hard]"
description: >
  Decides with you which cases each acceptance criterion is tested for, before any test is
  written, in docs/features/<slug>/test-plan.md: what matters most if it broke, how this repo
  tests, and per criterion the cases with their starting state, the visible result and the kind of
  test. Use when the user says "test plan for {slug}", "how do we test {slug}", "test cases for
  {slug}", or types /dh-rig:tests-full. One question on risk, then one per criterion with proposed
  cases. Follows the repo's own test setup. Needs spec.md.
---

# tests-full

Decides, with you, what each acceptance criterion is tested for. build-full already writes a
failing test for every task; this plan makes those tests check the cases that matter instead of
generic ones, and adds the tests that cross tasks: a whole flow, a permission rule, the contract
between two parts. It writes no tests itself. tasks-full gives each case to the task that builds
it; the test-author agent and review-full read the plan.

**Contents:** [Fast path](#fast-path) · [Rules](#rules) · [Inputs](#inputs) · [Steps](#steps) ·
[Done when](#done-when) · [References](#references)

## Fast path

**When:** an XS or S feature (`.size`). Anything else → [Steps](#steps).

1. Read the inputs; the depth in one line (step 1).
2. The repo's test setup from the map: no scan when it's current (step 2).
3. The one opening question: what would hurt most if this broke (step 3).
4. Cases per AC, no whole flows (those start at M), a load scenario per numeric NFR (step 4).
5. Walk them per criterion (step 5), write each as it's settled (step 6), check, commit, hand off
   (step 7).

**Still holds:** cases for every criterion at every size; each risk from the opening answer gets
a case; the repo's own kinds of test.

**Open only when needed:** [lookup-order](../_shared/lookup-order.md) and the
[agent-roster](../_shared/agent-roster.md) when the map is stale or missing. The
[template](templates/test-plan.md) is always read.

## Rules

- **You choose the cases.** The skill proposes concrete cases from the sources; you keep, drop or
  add. What you add (the bug you saw before, the edge only you know) is the point of the run.
  Every criterion gets at least one case, at every depth; each error or permission criterion
  gets its own case, never folded into the happy path.
- **A case is concrete.** It says what it proves in plain words, the starting state and input,
  and a result you can see. An error uses the contract's code when there's a contract, a UI case
  uses a state from `screens.md`, a failure case follows a failure step in the design. Never
  "handles errors gracefully".
- **The repo's test setup, not ours.** The plan names the runner, the place and a test to copy
  only as the repo has them. The skill itself names no framework. No setup for a kind of test →
  the plan uses the general kind and the missing setup is an open point; it's never assumed.
- **Test data follows the repo.** Real or mocked storage, fixtures or factories: what the repo
  does. A criterion that only holds against real storage, in a repo that can only mock it, is
  flagged: a passing mock doesn't prove it.
- **The kinds of test.** unit, integration, contract, e2e; with a UI
  ([size-matrix](../_shared/size-matrix.md#surfaces)), also component and e2e-through-UI, and
  visual only when the repo already has screenshot tests; load only for a target with a number.
- **Nothing is dropped quietly.** A case you drop goes to "Left out" with why, so a re-run
  doesn't propose it again.
- **Ask only what can't be found out.** The repo's setup, the codes, the states and the failure
  steps are read, not asked. A gap upstream becomes an open point for the skill that owns it:
  a missing AC → spec-full, a missing failure step → design-full, a missing error code →
  api-full.
- **Where it writes.** Plan Mode, or headless with a question your message doesn't answer
  ([headless](../_shared/ask-style.md#headless)): the plan comes back in the conversation, with no
  files and no commits. Outside a git repo: the file is written, nothing is committed.

## Inputs

- **Where:** the wrapper per [wrappers](../_shared/wrappers.md#finding-the-wrapper); every
  `docs/…` and `CONTEXT.md` path below is in it, and nothing is written outside it.
- `<slug>`: the feature. Not given → the one with a `spec.md` and no `test-plan.md`; several →
  ask which.
- `docs/features/<slug>/spec.md`: required. Its user stories (§4) give the flows, its ACs (§5)
  the criteria, its NFRs (§6) the load targets.
  Missing → stop, and the reply's first line is this one, word for word:
  ```
  No spec for `<slug>` yet: run `/dh-rig:spec-full <slug>` first.
  ```
- Read when it's there:
  - `docs/features/<slug>/contracts/` (`openapi.yaml` or `api.md`, and `events.md`): the error
    codes, the fields and their limits, the shapes a contract test checks;
  - `docs/features/<slug>/sad.md`: the flows in §6 with each failure under its step;
  - `docs/features/<slug>/screens.md`: each screen's states and actions;
  - `docs/features/<slug>/data-model.md`: limits, uniqueness and required fields worth a case;
  - `docs/architecture.md`: the `## Conventions` Tests line and `test_cmd`. Missing → one line
    suggesting `/dh-rig:init-proj`; step 2 scans instead. In a module, the module's map for what
    it sets, the project's for the rest; its tests go where the module owns them;
  - `CONTEXT.md`, at the repo root and in the feature folder (in a module, the module's too): its
    terms are the names in the cases. The nearest wins, the feature's first;
  - `docs/features/<slug>/.size`: how much the plan holds. Missing → M, said in the handoff;
  - `docs/features/<slug>/test-plan.md` from an earlier run, and `tasks.json` when the breakdown
    exists already;
  - `.claude/dh-rig.local.md`: `interview_depth`, `auto_commit` and the explorer's model. Missing
    → the defaults in [settings-file](../_shared/settings-file.md). This skill never creates or
    changes it.

## Steps

1. **Read and set the depth.** Read the inputs. Depth: `--depth=`, else `interview_depth`, else
   `medium`. Say it in one line with what it does on this run; you can change it at any point
   ([interview-depth](../_shared/interview-depth.md)). An earlier `test-plan.md` → keep its case
   ids, your answers and "Left out", and work only on criteria that are new or changed since.

2. **Learn how the repo tests.** A map whose `reflects_commit` is HEAD, or whose changes since
   don't touch the tests, gives the setup: no scan. Absent or stale → the
   [lookup order](../_shared/lookup-order.md) first, then dispatch `dh-rig:explorer` (model per
   the [agent roster](../_shared/agent-roster.md)) for, per kind of test: the runner and its
   command, where those tests live, the closest existing test to copy by `file:line`, how test
   data and storage are handled (real or mocked), and whether screenshot tests exist. Not
   available → the tool's read-only helper with the same prompt, else search inline. The
   prompt carries what the [roster](../_shared/agent-roster.md#what-every-prompt-carries) lists.
   Map and code disagree → follow the code and say so. No tests at all → the general kinds only, each missing setup an open point.

3. **Ask what matters.** One opening question, at every depth: "What would hurt most if this
   broke, and what has broken before?" The answer goes to "What matters most". Headless → no
   question; the plan says the risks weren't asked.

4. **Draft the cases.** For each AC in §5 order, from its Given-When-Then, the contract's errors,
   the design's failure steps, the screen's states and the model's limits: the cases, each with
   an id (`TC-01`, `TC-02` … across the feature, never reused), what it proves, Given, Expected
   and a proposed kind. Pure logic → unit; against storage or another service the module owns →
   integration; a shape two parts agree on → contract; a UI piece → component. Each risk from
   step 3 gets at least one case. On M and larger, a whole user story that crosses several
   criteria gets an e2e case under "Whole flows". Each numeric NFR gets a load scenario: rate,
   duration, metric, threshold.

5. **Walk the cases with you,** in AC order. Each criterion is shown with its cases grouped by
   kind, then:
   - **medium:** one question per criterion: *Accept*, or *Change these* (keep, drop, add, or
     change a case's kind or expected result);
   - **hard:** as medium, then the edge cases of each criterion asked on their own, with what a
     case costs (setup, run time) next to what it catches;
   - **easy:** every criterion's cases listed together with what was assumed, and one veto
     question; a criterion that needs a setup the repo lacks is asked as at medium.

   Questions follow [ask-style](../_shared/ask-style.md). A dropped case goes to "Left out" with
   your reason. A point nobody can settle yet becomes an open point with who settles it.
   Headless → no questions: the drafted cases are kept and the open points listed.

6. **Write each criterion as it's settled.** On the first one, copy the
   [template](templates/test-plan.md) to `docs/features/<slug>/test-plan.md` and fill the repo's
   setup and "What matters most"; then write each criterion's cases before the next one, per
   [write-and-commit](../_shared/write-and-commit.md). After the last, write the whole flows, the
   load section and the open points, and set `updated_at` to today.

7. **Check, commit, hand off.** Run **Done when** (fix and re-check at most twice). Pass → one
   commit: `docs(<scope>): <slug> test plan`. Fail → no commit, and the handoff names what failed.
   Then the [handoff](../_shared/handoff.md):
   - **What I did:** the depth and size used, where the setup came from (the map or the scan),
     the number of cases by kind, what you added and left out, the open points,
     `self-check: N/8 pass`, the commit SHA.
   - **Review:** `docs/features/<slug>/test-plan.md`.
   - **Run next:** `/clear` (recommended), then `/dh-rig:tasks-full <slug>`. When `tasks.json`
     exists already: re-run `/dh-rig:tasks-full <slug>` so the cases land in the tasks; it keeps the
     tasks already started. In a module, every command carries `--in <module>`.

## Done when

The structural self-check ([self-check](../_shared/self-check.md)) re-reads the file from disk:

1. Every AC in spec §5 has at least one case.
2. Each error or permission AC has its own case.
3. Every case has a Given and an Expected you can see; an error case uses the contract's code
   when there is a contract.
4. Every kind of test used has its setup line, or an open point for the missing setup.
5. No tool, runner or path is named that the setup section didn't find in the repo.
6. Load scenarios exist only for NFRs with a number, each with rate, duration, metric and
   threshold; none → the one line "No numeric performance target."
7. Every risk in "What matters most" has a case, or is in "Left out" with why.
8. No `<placeholder>` or template comment is left, and `updated_at` is today, as MM/DD/YYYY.

## References

- [templates/test-plan.md](templates/test-plan.md): the plan (step 6).
