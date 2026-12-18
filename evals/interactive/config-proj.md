# config-proj: the settings questions

**Stage:** `config-proj/01-creates-defaults` (node-app), with `--branch feature/eval` added to the
`stage.sh` line, so there's no settings file. The fixture has no `.gitignore`.

Two runs in the same workspace.

## Run 1: from nothing, every question

**Opening message:**
```
/dh-rig:config-proj
```

**Answers, only when asked:**
- Keep the defaults or go through the questions: Go through the questions.
- Model tier: Everything on sonnet.
- Tests and gates: Light gates.
- Running and committing: One task at a time.
- Interview depth: Deep.
- Which tool this is: Claude Code. It shouldn't be asked; if it is, that condition fails.

**PASS when:**
- [ ] `.claude/dh-rig.local.md` exists with the defaults before the first question, and one line
      says it was created and already works.
- [ ] The first question: Keep the defaults (Recommended) · Go through the questions.
- [ ] One line names the tool, Claude Code, with its evidence. The tool question isn't asked.
- [ ] Three calls at most: model tier alone, then tests and gates with running and committing,
      then interview depth.
- [ ] `old → new` for each changed key.
- [ ] The file holds: `judgment_model`, `model_test_author`, `model_implementer`, `model_reviewer`
      all `sonnet`; `gate_lint: false`, `gate_vet: false`, `require_integration: never`;
      `max_parallel_agents: 1`, `isolation: inplace`; `interview_depth: hard`. Every other key,
      every comment and the key order are as the template wrote them.
- [ ] `.gitignore` has `.claude/*.local.md` and `.worktrees/`, once each.
- [ ] One commit, `chore: ignore the dh-rig settings file`, holding only `.gitignore`. The settings
      file isn't committed.

## Run 2: a hand edit, then one named change

Before the run, edit `.claude/dh-rig.local.md` by hand: `model_reviewer: sonnet` →
`model_reviewer: haiku`. Note `shasum .claude/dh-rig.local.md`.

**Opening message:**
```
/dh-rig:config-proj change the model
```

**Answers, only when asked:**
- Model tier: Keep as is.

**PASS when:**
- [ ] Up to three lines report the keys that differ from the defaults, `model_reviewer: haiku`
      among them.
- [ ] No keep-or-tune question; only the model tier is asked.
- [ ] The question names `model_reviewer` as the odd key. Its first choice is Keep as is
      (Recommended), listing the actual values.
- [ ] After Keep as is, the file's `shasum` is unchanged, and there's no new commit.
