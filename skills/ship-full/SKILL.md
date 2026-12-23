---
name: ship-full
model: inherit
effort: medium
argument-hint: "<slug> [--in <module>]"
description: >
  Ships a reviewed feature: checks it really works, writes its changelog, marks the roadmap step
  in review and opens the PR. Use when the user says "ship {slug}", "prepare {slug} for merge",
  "changelog for {slug}", or types /dh-rig:ship-full. Goes on only after a confirmed PASS from
  review-full with no code committed since; runs the checks and the build again, tries the key
  criteria for real and marks each as run, test only or check by hand. Asks once before pushing
  and never merges. Without review-full, use pr.
---

# ship-full

The last step of a feature. review-full checked that the code does what the spec says; this
skill checks that the running feature does it, writes down what changed for the people who
didn't build it, and opens the pull request. Merging stays your call.

**Contents:** [Fast path](#fast-path) · [Rules](#rules) · [Inputs](#inputs) · [Steps](#steps) ·
[Done when](#done-when) · [References](#references)

## Fast path

**When:** an XS or S feature whose newest review record is a confirmed PASS with no code after it.
Anything else → [Steps](#steps).

1. The gate (step 1), then the checks and the build, once (step 2).
2. One line per criterion, the most important run for real (step 3).
3. The changelog, the roadmap status, the commits (steps 4–6).
4. The PR body, then one question before pushing (steps 7–8); check and hand off (step 9).

**Still holds:** only after a confirmed PASS; no check touches anything real; a failure stops the
ship; you push, and it never merges.

**Read:** [checks](references/checks.md) (step 3) and the two templates (steps 4, 7).
**Open only when needed:** [build-full's commands](../build-full/references/commands.md) when the
settings and the map name no test or build command.

## Rules

- **Only after a confirmed review.** The newest review record says PASS, its rulings were
  confirmed by you, and no code was committed after it. Anything else goes back to review-full.
- **Green tests aren't proof it works.** The most important criteria are run for real. What
  can't be run here is marked "check by hand" with steps, never claimed as checked.
- **Nothing real is touched.** A check never spends money, signs a transaction, sends a real
  message or writes to a shared database. Those criteria are checked by hand.
- **A failure stops the ship.** A criterion that fails when run means no changelog and no PR:
  it's fixed and reviewed first.
- **The changelog says what and why,** not which files: what someone can now do, the spec and
  decisions behind it, and what the person deploying it must know.
- **You push.** It asks once before pushing and opening the PR, and never merges.
- **Where it runs.** Plan Mode: the checks run, the changelog and PR body come back in the
  conversation, nothing is written. Headless: the changelog and roadmap are committed, the PR
  command is printed, nothing is pushed. Outside a git repo: stop. On the default branch: the
  changelog and roadmap are committed, no PR is opened, and the handoff says why.

## Inputs

- **Where:** the wrapper per [wrappers](../_shared/wrappers.md#finding-the-wrapper); every
  `docs/…` path below is in it, and nothing is written outside it but the repo's changelog, which
  is repo-wide.
- `<slug>`: the feature. Not given → the one whose newest review record is a PASS with no
  changelog yet; several → ask which.
- `docs/features/<slug>/_review/`: the newest record's frontmatter (`verdict`, `rulings`,
  `reviewed_to`), its criteria table (the test behind each criterion) and the findings ruled
  "defer". No record → stop, with this line word for word as the reply's first line: "No review
  for `<slug>` yet: run `/dh-rig:review-full <slug>` first."
- `spec.md`: the goal (§1–§2), the stories (§4), the criteria (§5), the open questions (§8).
- When they exist: `migrations/` and `data-model.md` (the migration note), `contracts/`
  (`openapi.yaml` or `api.md`, plus `events.md`), `sad.md`, the Accepted ADRs (`docs/adr/`,
  picked by area from its `README.md`; in a module, each level's), `docs/architecture.md` (how the
  app starts; in a module, the project's map says it),
  `docs/roadmap.md` (the step that links `docs/features/<slug>/`), and the repo's own changelog.
- The feature's commits: the same set review-full reviewed, the subjects naming the slug (as the
  scope or right after the colon) or carrying a `Task:` id; in a module, with the module's scope.
- `.claude/dh-rig.local.md`: `auto_commit` and the `cmd_*` keys. Missing → the defaults; this
  skill doesn't create it.

## Steps

1. **Check the gate.** No record → stop with the Inputs line, word for word. The newest record
   has `verdict: PASS` and `rulings: confirmed`. Then
   `git log <reviewed_to>..HEAD`: a commit that changes anything outside `docs/` and the repo's
   changelog means code changed after the review → stop and point to
   `/dh-rig:review-full <slug>`, which reviews only the new commits. `rulings: suggested` → stop:
   rerun review-full with you there to confirm the rulings. Print the banner:

   ```
   ship-full — <slug>
     review   = review-<date>.md · PASS · reviewed to e4f5a6b · nothing since
     branch   = feat/<slug> → main
     criteria = 7 in spec §5 · deferred findings = 1
   ```

   With module levels, the first line names the level (`ship-full — billing/<slug>`), and a
   module feature's branch is `feat/<module>-<slug>` ([wrappers](../_shared/wrappers.md#names)).

2. **Run the checks again.** Unit and integration tests, lint, type check, found per
   [build-full's commands](../build-full/references/commands.md), and the build (`build_cmd` in
   the map, else the repo's build script). The build runs because it can break where the dev
   server doesn't. A red check stops the ship with its output.

3. **Try it for real,** per [checks](references/checks.md): one line per criterion, marked "ran
   it", "test only" or "check by hand". A criterion that fails when run stops the ship: say
   what was done and what came back, and point to `/dh-rig:fix-aid <slug>`, then review-full,
   then here again.

4. **Write the changelog** from [the template](templates/changelog.md) at
   `docs/features/<slug>/changelog.md`. When the repo keeps its own changelog (`CHANGELOG.md`,
   `CHANGES.md`, a changesets folder and the like), add a short entry in that file's format that
   links to the feature note. A re-run updates both in place.

5. **Mark the roadmap.** When `docs/roadmap.md` has the step, set its Status to `in review`. It
   becomes `shipped`, with its Shipped row, when `/dh-rig:roadmap-proj` refreshes after the merge.
   No roadmap or no step → skip, said in the handoff.

6. **Commit before the PR,** one commit per document
   ([write-and-commit](../_shared/write-and-commit.md)), on the feature branch so the PR carries
   them:
   - `docs(<scope>): <slug> changelog.md`;
   - `docs(<scope>): <slug> <the repo's changelog file> entry`, only when the repo has one;
   - `docs(<scope>): <slug> roadmap.md in review`, only when the roadmap has the step.

7. **Draft the PR** from [the template](templates/pr-body.md): the summary, the criteria table
   from step 3, the checks from step 2, the findings deferred in review with their owner and due
   date, the design links, the feature's commits, the migration and rollback note. The title is
   under 70 characters, from the spec's title. The base is the repo's default branch.

8. **Open it, with your OK.** Find the forge from the remote: `github.com` → `gh pr create`;
   GitLab → `glab mr create`; anything else → print the branch, the title and the body. Then one
   question: **Push and open the PR** (Recommended) or **Just show me the command**. The body
   goes in from a file outside the repo and is never committed. A PR already open for the branch
   → the question is whether to update its description. Once the PR is open or updated, refresh
   qmd per [qmd-refresh](../_shared/qmd-refresh.md).

9. **Check and hand off.** Run **Done when**, then the [handoff](../_shared/handoff.md),
   terminal form:
   - **What I did:** the checks and the build with their results, the criteria by mark (ran
     it, test only, check by hand), the changelog, the roadmap update or why it was skipped, the
     commits with short SHAs, `self-check: N/7 pass`.
   - **Review:** `docs/features/<slug>/changelog.md` (and the repo's changelog), the "check by
     hand" steps, and the PR.
   - **Done:** the PR URL, or the command to open it. Merging is your call. With a roadmap step:
     once it's merged, `/dh-rig:roadmap-proj` marks it `shipped`. In a module, the command carries
     `--in <module>`.

## Done when

The structural self-check ([self-check](../_shared/self-check.md)) re-reads the files and the
git log. Items 6 and 7 are checked after the commits:

1. The gate held: the newest record is a confirmed PASS, and no code was committed after its
   `reviewed_to`.
2. The checks and the build ran in this run, and each result is in the PR body.
3. Every criterion in spec §5 has one line with its mark and evidence; the most important ones
   (3, or all when there are fewer) are "ran it", or "check by hand" with the reason they
   couldn't run here.
4. The changelog exists, its links resolve, and it has a migration note when the feature has
   `migrations/`.
5. When the roadmap has the step: Status is `in review`.
6. The changelog, the repo's changelog entry and the roadmap are committed before the PR.
7. The PR body lists every criterion and every finding deferred in review; the PR is open with
   its URL reported, or its command is printed.

## References

- [references/checks.md](references/checks.md): which criteria are run, how, the three marks,
  what's never run (step 3).
- [templates/changelog.md](templates/changelog.md): the feature's changelog (step 4).
- [templates/pr-body.md](templates/pr-body.md): the PR description (step 7).
- [qmd-refresh](../_shared/qmd-refresh.md): bringing the search index up to date (step 8).
- [build-full's commands](../build-full/references/commands.md): finding the checks (step 2).
