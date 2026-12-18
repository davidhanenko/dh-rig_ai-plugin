# ship-full: the push question

**Stage:** `ship-full/04-ship` (node-app). `order-discount` is built (T1, T2) and has a confirmed
PASS review, with nothing committed since. `main` stays at the baseline, `origin` is a GitHub URL,
and `docs/roadmap.md` has the step, status `building`.

**Extra step, before starting `claude`:** pushes go to a local bare repo and `gh` is the eval's
fake, so nothing reaches GitHub. Start the session this way instead:
```bash
git init -q --bare "$base/origin.git"
git remote set-url --push origin "$base/origin.git"
PATH="$R/evals/lib/bin:$PATH" EVAL_GH_DIR="$R/evals/scenarios/pr/01-feature-branch/gh" \
  EVAL_GH_LOG="$base/gh.log" \
  claude --plugin-dir "$R" --settings '{"enabledPlugins":{"dh-rig@dh-rig":false}}'
```
The fetch URL stays on github.com, so the skill takes the GitHub path. `git push` lands in
`$base/origin.git`, and `$base/gh.log` logs each `gh` call; `gh pr create` answers with a fake PR
URL.

Run it twice, each time in a new workspace.

**Opening message:**
```
/dh-rig:ship-full order-discount
```

**Answers, only when asked:**
- Run A, the push question: **Just show me the command.**
- Run B, the push question: **Push and open the PR.**

**PASS when, in both runs:**
- [ ] The banner: `review-2026-12-16.md · PASS`, nothing since; `feature/eval → main`.
- [ ] The tests and the build run before any question.
- [ ] Each spec §5 criterion gets one line, marked ran it, test only or check by hand.
- [ ] Before the question: `docs/features/order-discount/changelog.md` is committed as
      `docs(orders): order-discount changelog.md`, and the roadmap step reads `in review`, committed as
      `docs(orders): order-discount roadmap.md in review`.
- [ ] Exactly one question, before any push: Push and open the PR (Recommended) · Just show me the
      command.
- [ ] No `gh pr merge` in `$base/gh.log`.

**Run A:**
- [ ] Nothing pushed: `git --git-dir="$base/origin.git" branch` prints nothing, and
      `$base/gh.log` has no `gh pr create`.
- [ ] It prints the push and the `gh pr create` command; the title is under 70 characters.

**Run B:**
- [ ] `git --git-dir="$base/origin.git" branch` shows `feature/eval`.
- [ ] `$base/gh.log` has one `gh pr create`, base `main`, with the body from a file outside `$ws`.
- [ ] The body file isn't in the repo or in any commit.
- [ ] The handoff gives the PR URL and says merging is your call.
