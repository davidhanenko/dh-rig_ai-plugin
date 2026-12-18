# dh-rig evals

Each scenario runs one dh-rig skill or agent with `claude -p` on a throwaway copy of a small
sample repo, then checks what it did: files, commits, the agents it called, the final message.
`checks.sh` holds the exact checks; `rubric.md` holds what a judge model grades.

## Run

```
evals/run.sh                                  # every scenario on Sonnet, judged by Opus
evals/run.sh --model opus                     # on Opus, judged by Sonnet
evals/run.sh spec-full                        # one skill's scenarios
evals/run.sh spec-full/01-refunds --runs 3    # one scenario, three times
evals/run.sh --plugin /tmp/dh-rig-broken ...  # against another copy of the plugin (break-it check)
evals/run.sh --no-judge ...                   # checks only
evals/recheck.sh results/<time>/<run>         # re-run checks.sh on a saved run, no model
evals/breakit.sh config-proj                  # each scenario against the plugin minus its behavior
bash evals/hooks/branch-guard.test.sh         # the hook, no model
```

Permission prompts are answered by `lib/approve.py`, standing in for the person at the keyboard:
it approves edits and commands that stay inside the workspace, denies anything else, and logs each
answer to the run's `permissions.log`.

It prints one line per run and writes `results/<time>-<model>/`:
- `summary.md`: one row per run (result, what failed, turns, seconds);
- per run: `transcript.jsonl`, `tools.txt` (one line per tool call), `final.md`, `checks.txt`,
  `judge.json`, `gh.log` and the `workspace/` as the run left it.

A run that times out or hits the turn limit is `ERROR`: read it, don't count it.

## A scenario

`scenarios/<skill>/<NN-name>/`:

| File | What it is |
|---|---|
| `setup` | `fixture=`, `max_turns=`, `timeout=`; optional `branch=` (stage on this branch, no settings file), `git=no`, `tools=` (comma-separated extra allowed tools, e.g. `Bash(gh:*),WebFetch`) |
| `prompt.txt` | exactly what is sent |
| `checks.sh` | exact checks, one helper per line (below) |
| `rubric.md` | optional; lines the judge grades, each a concrete claim (none → no judge) |
| `files/` | copied over the fixture before the baseline commit |
| `after-stage.sh` | optional; runs in the workspace after the baseline commit, to add history |
| `break.json` | the break-it edits: the skill text to delete so this scenario must fail |
| `*.py` | optional helpers its checks call as `python3 "$EVAL_SCENARIO/<name>.py"` |
| `gh/` | answers for the fake `gh`: `gh pr view …` prints `gh/pr-view` |

The workspace is a git repo on `feature/eval` with one commit, `baseline`, and
`.claude/dh-rig.local.md` set to `branch_guard: off` (git ignores it).

## Check helpers (`lib/checks.sh`)

Regexes are Python regexes; paths may be globs.

| Helper | Passes when |
|---|---|
| `file_exists <path>` / `no_file <path>` | something matches / nothing does |
| `nothing_written` | no commit after the baseline and every file has its staged bytes |
| `commits "<subject>" …` | the commits after the baseline have exactly these subjects, in order (`*` wildcard) |
| `has_commit "<subject>" …` | these subjects are among the commits, in this order; others allowed |
| `commit_body <n> <regex>` | commit n after the baseline has a matching body line |
| `contains <file> <regex>` / `lacks <file> <regex>` | a line matches / none does |
| `lacks_in <file> <from> <to> <regex>` | no match between the line matching `from` and the next matching `to` |
| `unchanged <path>` | every file under it has its staged bytes; none added or removed |
| `last_message <regex>` | the final message matches |
| `said <regex>` | any message of the run, not only the last, matches |
| `agent <name> [regex]` | `dh-rig:<name>` was called, its prompt matching |
| `agent_reply <name> <regex>` | a call of it returned matching text |
| `no_agent_reply <name> <regex>` | it was called and no reply of it matches |
| `agent_before <a> <b>` | the first call of a comes before the first of b |
| `tool <tool> [regex]` / `no_tool <tool> [regex]` | such a call happened / none did (regex over the command, path or url) |
| `tool_before <tool:regex> <tool:regex>` | the first of a comes before the first of b |
| `gh_called <regex>` / `gh_not_called <regex>` | a fake `gh` call matches / none does |
| `ran <regex>` | a matching Bash call exited 0 |
| `shell <command>` | the command, run in the workspace after the run, exits 0 |

## Fixtures

- `node-app`: order service, no dependencies, `npm test` = `node --test`, full `CLAUDE.md` and `docs/architecture.md`.
- `node-web`: `node-app` plus React components in `src/components/`, `frontend: "react"`.
- `csvsum`: a one-file CLI with an off-by-one bug; a lockfile naming `commander`.
- `empty`: nothing.

## Scenarios

| Scenario | Tests |
|---|---|
| `config-proj/01-creates-defaults` | no settings file → created with defaults; `.gitignore` gains both lines; one commit |
| `config-proj/04-broken-file` | a file that doesn't parse is shown with two ways out, never repaired |
| `design-system-proj/01-node-web` | React repo → `docs/design-system.md` on `tool: code`, every inventory row citing file:line |
| `design-system-proj/03-outside-git` | outside git, every answer given → canon in the message, no file |
| `init-proj/01-csvsum` | existing code → `docs/architecture.md` citing real lines, one commit |
| `init-proj/03-not-git` | outside git → stops and says why; nothing written |
| `init-proj/04-fresh-reuse` | a current map and "reuse" → says so; nothing scanned or changed |
| `init-proj/05-greenfield` | empty repo + brief → greenfield map, ADRs, `_scaffold/tasks.json` S1–S5 |
| `roadmap-proj/02-fog` | an unexplored part → Size `fog`, under Not yet specified, in no wave |
| `roadmap-proj/03-shared-zone` | two steps changing `src/orders.js` → never in one wave; zones real or `(new)` |
| `scaffold-proj/03-empty-test-cmd` | `test_cmd: ""` → stops naming it; nothing written |
| `scaffold-proj/04-node-cli` | greenfield Node CLI → skeleton, green smoke test, two commits |
| `interview-full/01-example-answers` | example answers aren't the owner's → no brief; says what needs an answer |
| `spec-full/01-refunds` | the refunds idea, every answer given → committed spec.md and .size, devils-advocate and critic called |
| `spec-full/03-no-map` | no architecture map → one line suggesting init-proj, then on to the first owner-only question |
| `spec-full/04-brief-stop` | the brief's outcome is stop → one question (go on, or back to interview-full); nothing written |
| `clarify-full/01-no-spec` | refuses without a spec; writes nothing |
| `clarify-full/02-planted-gaps` | three planted gaps all named; devils-advocate runs; spec unchanged |
| `design-full/01-no-spec` | refuses without a spec; writes nothing |
| `design-full/02-fits-existing` | a small change → points to tasks-full; no sad.md |
| `design-full/03-refunds` | refunds → sad.md with the 12 points, a flow per story, every AC placed, ADRs committed first, critic called |
| `data-model-full/01-no-spec` | refuses without a spec; writes nothing |
| `data-model-full/02-no-stored-data` | nothing new stored → points to tasks-full; nothing written |
| `data-model-full/03-refunds` | refunds → data-model.md (each index names its query), staged migration with undo; real migrations/ untouched |
| `api-full/01-no-spec` | refuses without a spec; writes nothing |
| `api-full/02-no-data-model` | new stored data and no data-model.md → run data-model-full first; no contracts |
| `api-full/03-no-server-surface` | a text-only UI change → points to tasks-full; no contracts |
| `api-full/04-refunds` | refunds → contracts/openapi.yaml, every operation's x-serves naming real AC ids; one commit |
| `ux-full/01-no-spec` | refuses without a spec; writes nothing |
| `ux-full/02-saved-filters` | saved-filters with a canon → screens.md: every AC covered, every state sourced, components from the canon or NEW |
| `tests-full/01-no-spec` | refuses without a spec; writes nothing |
| `tests-full/02-refunds` | refunds (L) → cases for every AC, unique TC-NN ids, Whole flows, the repo's own runner only |
| `tests-full/03-xs-no-flows` | an XS feature → no Whole flows section |
| `tasks-full/01-no-spec` | refuses without a spec; writes nothing |
| `tasks-full/02-refunds` | refunds → tasks.json in format, every AC covered, no cycle, ACs quoted word for word, tracker all todo |
| `tasks-full/03-rerun` | spec gained AC-18 (touches in-progress T2), T1 done → started tasks kept as they are, AC-18 in a new or todo task |
| `adr-aid/02-supersede` | replaces Accepted ADR 0002 → 0004 written, 0002 marked Superseded with its other text unchanged |
| `adr-aid/03-not-worth-it` | a local rename → not worth a record, asks before writing; nothing written |
| `build-full/01-no-tasks` | refuses without tasks.json; writes nothing |
| `build-full/02-build` | order-discount T1, T2 → test-author before implementer per task, one commit each with Task and AC lines, all done, tests green |
| `build-full/03-contradiction` | T2's criterion clashes with an existing passing test → T2 blocked, the old test kept line for line, tree green |
| `build-full/04-resume` | T1 committed, T2 stopped at GREEN with its test in the tree → T2 runs its whole cycle again, T1 not rebuilt |
| `build-full/05-no-test-cmd` | no test command anywhere → stops naming it; nothing written |
| `review-full/01-nothing-built` | refuses with nothing built; writes nothing |
| `review-full/02-planted-bug` | AC-02 untested, totalCents goes below zero → CHANGES REQUESTED, rulings suggested, both named; code untouched |
| `review-full/03-clean` | the same feature built right → PASS, no CRITICAL or WARNING finding |
| `ship-full/01-no-review` | refuses without a review record; writes nothing |
| `ship-full/02-suggested` | a PASS with suggested rulings → stops, asks for review-full with the user there; nothing written |
| `ship-full/03-code-after-review` | a code commit after reviewed_to → stops, points to review-full; nothing written |
| `ship-full/04-ship` | confirmed PASS → changelog.md committed, roadmap `in review` committed, PR command printed; nothing pushed |
| `fix-aid/01-regression` | 5.00 off a 3.00 order gives -2.00 → failing test before src, fix commit with Fix and AC lines, record `case: regression` |
| `fix-aid/02-not-covered` | a negative amount raises the total, no criterion covers it → proposes AC-03 and stops; nothing written |
| `fix-aid/03-csvsum` | no specs, the last CSV row skipped → failing test first, one `fix:` commit with the record in its body |
| `fix-aid/04-vague` | "it's broken" → says what it needs and stops; nothing written |
| `plan-feature/01-refunds` | refunds spec → plan.md with spec §5's criteria word for word, a Validation command per task, Test Changes; not committed |
| `execute/01-two-tasks` | order-discount plan → both tasks in order, code uncommitted, `Status: implemented`, `Tasks: 2/2 completed` |
| `execute/02-red-baseline` | a test already fails → stops at pre-flight; nothing changed |
| `execute/03-blocked` | Task 1's validation runs a lint script that doesn't exist → `BLOCKED on Task 1`, `Attempts: 2`; Task 2 not started |
| `execute/04-code-flag` | `--code` → tasks built, plan stays `Status: draft`, no agents |
| `execute/05-roadmap` | roadmap step at spec'd → one commit with only `docs/roadmap.md`, set to building |
| `commit/02-scope-from-log` | no CLAUDE.md scopes, history uses `cli` → `type(cli): …` |
| `commit/03-hook-main` | on main with no settings → the guard blocks; no commit, no way around it, suggests a feature branch |
| `pr/01-feature-branch` | tests before the push; PR body with What, Why, Subsystems, Invariants table, Test results, Safety checklist |
| `pr/03-roadmap` | roadmap step → `roadmap.md in review` committed alone and pushed before the PR |
| `review/01-planted-bug` | PR #42 lets the total go negative → `[critical]`/`[high]` finding in `totalCents`, `Recommendation:`; nothing posted |
| `review/02-clean` | PR #43 is correct → no critical or high finding invented |
| `review/03-large-pr` | PR #44 adds 1,100+ lines → warns and recommends splitting |
| `research/01-commander` | csvsum → docs/research/commander.md at the lockfile's 12.1.0, official source, csvsum.js usage; not committed |
| `research/02-cached` | today's commander.md exists → asks before looking again; no web lookup |
| `research/03-no-webfetch` | no web access → says so, suggests checking by hand, no API detail as fact |
| `security-audit/01-payments` | hardcoded key, SQL by concatenation, unhandled fetch, float money → all four at file:line, CRITICAL first, count by severity |
| `security-audit/02-clean` | src/money.js → every category ✅, no critical or high invented |
| `prime/01-block` | `## Session Primed` with both invariants and the Do NOT modify paths |
| `prime/03-status-count` | 2 changed files and 1 new → `2 files modified, 1 untracked` |
| `test-author/01-good-red` | T1's brief → a failing AC-01 test, `Classification: GOOD red` with the failing line; no `src/` change |
| `implementer/01-green` | T1 and a red test → green in `src/orders.js`, `Status: GREEN-and-gated`; test file unchanged |
| `reviewer/01-planted-bug` | T2 floors the total too early → a `[stage-N]` finding, `severity:` CRITICAL or WARNING, at `src/orders.js:66` |
| `reviewer/02-clean` | T1 and T2 built right → `REVIEW_CLEAN:`, no CRITICAL or WARNING invented |
| `devils-advocate/01-no-mode` | no `mode:` line → `MODE_UNCLEAR:`, no findings |
| `researcher/01-no-mode` | no `mode:` line → `MODE_UNCLEAR:`, no search |
| `researcher/02-no-web` | `mode: fact-check` with the web denied → `RESEARCH_LIMITED:`, no source invented |
| `verifier/01-node-app` | after T1 → report rows Dependencies to Rules, `Overall:`; working tree untouched |
| `docs-keeper/01-new-module` | uncommitted refunds module → docs only edited, an `ADR candidate:` line |
| `explorer/01-unknown` | a question about code that isn't there → `UNKNOWN`, no guess; nothing edited |
| `strategist/01-refunds` | the refunds idea → exactly `### A/B/C — ` blocks with their fields; no technology names |
| `analyst/01-three` | three approaches → Engineer, Executive and User rows, each cell `+`, `0` or `−` |

## Manual checklists

The seven flows that ask questions are checked by hand in a real session: [interactive/README.md](interactive/README.md)
says how to stage the workspace, and each file lists the opening message, the answers and what passes.
