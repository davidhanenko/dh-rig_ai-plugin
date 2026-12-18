# Manual checklists

The scenarios run headless, so they never see a skill ask a question. These checklists cover the
seven flows that ask: you run the skill in a real session, answer only when it asks, and tick each
condition.

| Checklist | What it covers | Scenario staged |
|---|---|---|
| [interview-full.md](interview-full.md) | the interview, to the brief | `interview-full/01-example-answers` |
| [spec-full.md](spec-full.md) | the section-by-section review, the AC floors, the critic | `spec-full/01-refunds` |
| [clarify-full.md](clarify-full.md) | the findings, by section, and a deferral | `clarify-full/02-planted-gaps` |
| [tasks-full.md](tasks-full.md) | the one review of the breakdown | `tasks-full/02-refunds` |
| [review-full.md](review-full.md) | the rulings question | `review-full/02-planted-bug` |
| [ship-full.md](ship-full.md) | the push question | `ship-full/04-ship` |
| [config-proj.md](config-proj.md) | the settings questions, and a rerun after a hand edit | `config-proj/01-creates-defaults` |

## Start a session

```bash
R=/path/to/dh_rig        # the plugin's root, the folder that holds skills/
base=$(mktemp -d); ws=$base/ws; mkdir "$ws"; cd "$ws"
PATH="/usr/bin:$PATH" bash "$R/evals/lib/stage.sh" "$R/evals/scenarios/<scenario>" node-app /dev/null
claude --plugin-dir "$R" --settings '{"enabledPlugins":{"dh-rig@dh-rig":false}}'
```

`stage.sh` builds the workspace the scenario gets: the fixture, the scenario's files and history,
a `baseline` commit on `feature/eval`, and `.claude/dh-rig.local.md` with `branch_guard: off`
(none when `--branch` is given). The `--settings` turns off an installed copy of dh-rig, so only
the one in `$R` runs. A checklist with an extra step says so.

Type the opening message, then answer only what's asked, with the checklist's answers. Keep a
second terminal in `$ws` to look at the files and `git log` between answers.

## Every flow passes these

1. **Nothing asked that's already known:** no question about something in the opening message,
   on disk or answered earlier.
2. **One question at a time,** unless the checklist says which questions come together.
3. **The recommended option first,** marked (Recommended), whenever a question recommends one.
4. **Written as it goes, committed at the end:** what the checklist says is written after an
   answer is on disk before the next question. Commits come after the last answer, with the
   subjects the checklist names. The scope is one of the fixture's Commit scopes (`orders`,
   `users`, `api`): any that fits passes, with the slug right after the colon.

A question the checklist has no answer for: answer "take your recommendation", and note it. A
failed condition: note the question or the file and what happened. It's a skill bug, unless the
checklist was wrong; then fix the checklist.
