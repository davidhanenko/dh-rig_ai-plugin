---
name: config-proj
model: inherit
effort: medium
description: >
  Sets up and changes dh-rig's settings in .claude/dh-rig.local.md: interview depth, the agents'
  models, how strict the tests and gates are, how tasks run and commit. Use when the user wants to
  configure dh-rig, change a setting or the model, set the interview depth, loosen or tighten the
  gates, or types /dh-rig:config-proj. Creates the file with working defaults first and asks only
  what it needs, one question when you name the change. Edits only the keys you confirm.
---

# config-proj

Sets up the project's settings file, `.claude/dh-rig.local.md`, and changes its values when you ask.
Other skills create the file with defaults when it's missing; only this skill changes what's in it.
The template, the keys and the editing rules are in [`../_shared/settings-file.md`](../_shared/settings-file.md).
This skill is the conversation on top of them.

## Fast path

**When:** you name one change («set the depth», «use sonnet», «faster per-task tests»). Anything
else → [Steps](#steps).

1. The file exists, or is created with the defaults (step 1); the report in up to three lines
   (step 2).
2. Straight to the named question (step 3), from [interview](references/interview.md) (step 5);
   the tool is detected only for Q2 or Q4 (step 4).
3. Write the confirmed keys and show `old → new` (step 6); check, commit, hand off (step 7).

**Still holds:** change only what was confirmed; comments, order and unknown keys kept.

**Open only when needed:** [detection](references/detection.md) for Q2 or Q4;
[settings-file](../_shared/settings-file.md) to create the file or check a key's spelling.

## Rules

- **The file comes first.** It's on disk with working defaults before the first question, so stopping
  at any point still leaves a working setup.
- **Change only what was confirmed.** Edit key by key; never rebuild the file from the template.
  Comments, key order and keys we don't know stay exactly as they are.
- **Keep your choices apart from what was set for you.** A value set because of the tool (the
  Codex/Cursor clamp) or left empty for autodetect is listed separately, never as if you picked it.
- **Ask only what can't be found out.** The tool is detected. The `cmd_*` commands are read from the
  repo, and `branch_guard` and `protected_branches` are changed by editing the file; none is asked.
  The one exception: `cmd_test_task` and `cmd_test_full`, build-full's per-task and end-of-run
  suites, are asked when you name them, with the repo's scripts that fit as the choices.
- **Where it runs.** Plan Mode: the file and each change come back in the conversation, nothing is
  written. Headless: no questions; a missing file is created with the defaults, and no existing
  value changes. Outside a git repo: the file is written, nothing is committed.

## Inputs

Nothing is required; an empty repo works. If the file exists, it's read and edited in place. The
file and `.gitignore` are at the git root (`git rev-parse --show-toplevel`), whichever folder this
runs from: one settings file serves every level ([settings-file](../_shared/settings-file.md)).

## Steps

1. **Make sure the file exists.** Missing → create it from the template and add `.claude/*.local.md`
   and `.worktrees/` to `.gitignore` (the procedure is in settings-file.md). Say in one line that it
   was created and already works. Present → read it, never overwrite it.

2. **Report what's there,** in up to three lines:
   - keys that differ from the defaults, with both values;
   - unknown keys and comments, which will be kept;
   - whether the frontmatter parsed.

   If it didn't parse, show the broken lines and offer two ways out: rewrite from the template
   (saying what gets lost), or stop so you fix it by hand. Never repair it silently.

3. **Find out what to change.**
   - You already named it («change the model», «set the depth») → ask only that question in step 5.
   - Otherwise ask Q0: keep the defaults, or go through the questions. Keep → step 7.

4. **Detect the tool, only when Q2 (model tier) or Q4 (running and committing) will be asked.** The
   other questions don't depend on it. Check the signals in [`references/detection.md`](./references/detection.md)
   and state the result in one line with its evidence, e.g. «Claude Code: invoked as
   `/dh-rig:config-proj`, `AskUserQuestion` present».
   - The signals agree → that's the answer.
   - The signals disagree → name the conflict and ask Q1.

   What each answer sets is in detection.md.

5. **Ask the questions** in [`references/interview.md`](./references/interview.md): only the named one if
   a change was named, Q1 only on a conflict, and Q2 only in Claude Code.

6. **Write the confirmed keys.** Change only the confirmed lines, in their documented spelling (`off`,
   not `"off"`). Print `old → new` for each one, then a separate list of what was set for you. No
   other file is touched.

7. **Check, commit, hand off.** Re-read the file from disk and check that:
   1. it exists and parses;
   2. every confirmed key holds its new value;
   3. every key from before is still there, unknown ones included;
   4. every comment from before is still there;
   5. `.gitignore` has `.claude/*.local.md` and `.worktrees/`, once each;
   6. `git status --short` shows no other changed file.

   Fix and re-check at most twice, and report anything still wrong. Commit `.gitignore` only if it
   changed: `chore: ignore the dh-rig settings file`, per [`write-and-commit.md`](../_shared/write-and-commit.md).
   The settings file itself is never committed. Then print the handoff per [`handoff.md`](../_shared/handoff.md):
   - what changed and the check result;
   - the commit, or «nothing to commit»;
   - the file to review;
   - the stage to go back to, with `/clear` first (recommended).

## Done when

- The file exists and parses, whether you kept the defaults or tuned it.
- Confirmed keys hold the new values; every other key is byte-for-byte unchanged.
- Comments, key order and unknown keys survived.
- Values set for you were named separately from your choices.
- `.gitignore` covers `.claude/*.local.md` and `.worktrees/`.
- Only the settings file and `.gitignore` were written.

## References

- [`../_shared/settings-file.md`](../_shared/settings-file.md): the template, the keys, the editing rules.
- [`./references/detection.md`](./references/detection.md): the tool signals and what each answer sets.
- [`./references/interview.md`](./references/interview.md): the questions, the choices, and which keys each choice sets.
- [`../_shared/ask-style.md`](../_shared/ask-style.md): how questions are worded.
- [`../_shared/agent-roster.md`](../_shared/agent-roster.md): what the model tier changes.
- [`../build-full/SKILL.md`](../build-full/SKILL.md#inputs): how `build-full` reads the keys.
