# The questions

The questions config-proj asks, their choices, and the keys each choice writes. Read at steps 3 and 5.

## Contents

- [How the questions are asked](#how-the-questions-are-asked)
- [Which question writes which keys](#which-question-writes-which-keys)
- [Q0 Keep the defaults or tune](#q0--keep-the-defaults-or-tune) · [Q1 The tool](#q1--the-tool-only-when-the-signals-disagree) · [Q2 Model tier](#q2--model-tier) · [Q3 Tests and gates](#q3--tests-and-gates) · [Q4 Running and committing](#q4--running-and-committing) · [Q5 Interview depth](#q5--interview-depth) · [Q6 The task and full suites](#q6--the-task-and-full-suites-only-when-named)

## How the questions are asked

- **One question per decision, not per key.** One answer can write several keys, and `old → new` names each of them.
- **Three calls at most:** Q1 + Q2, then Q3 + Q4, then Q5. Q1 is asked only on a conflict, and Q2 only in Claude Code ([detection.md](./detection.md)). If the user named the change, ask only that question.
- **On a repeat run, the current value is the first choice,** marked (Recommended). A rerun then changes nothing by accident.
- **When the current values match no choice** (after a clamp or a hand edit), the first choice becomes «Keep as is». It lists the actual values, is marked (Recommended), and the question names the odd key. A hand edit is never folded back into a preset.
- **Without `AskUserQuestion`,** ask the same questions as numbered text, one at a time, and wait for each answer.

## Which question writes which keys

| # | Call | Decision | Keys |
|---|---|---|---|
| 0 | opening | keep the defaults or tune | none |
| 1 | 1 | the tool (only on a conflict) | none directly; on Codex/Cursor sets `max_parallel_agents` for you |
| 2 | 1 | model tier (Claude Code only) | `judgment_model` · `model_test_author` · `model_implementer` · `model_reviewer` · `effort_test_author` · `effort_implementer` · `effort_reviewer` |
| 3 | 2 | tests and gates | `tdd` · `stop_on_red` · `max_red_retries` · `gate_lint` · `gate_vet` · `require_integration` |
| 4 | 2 | running and committing | `max_parallel_agents` · `isolation` · `auto_commit` · `branch_strategy` |
| 5 | 3 | interview depth | `interview_depth` |
| 6 | only when named | the task and full suites | `cmd_test_task` · `cmd_test_full` |

That's 20 keys. Two more are asked only when you name them: `cmd_test_task` and `cmd_test_full`, build-full's per-task and end-of-run suites ([Q6](#q6--the-task-and-full-suites-only-when-named)). The other six are never asked: `cmd_test_unit`, `cmd_test_integration`, `cmd_lint` and `cmd_vet` stay empty so each run reads the commands from the repo, and `branch_guard` and `protected_branches` are changed by editing the file.

## Q0 — keep the defaults or tune

> The settings file is in place with working defaults: medium interviews, TDD on, judges on opus, one commit per task. Do you want to go through the settings now? You can change any of them later: rerun `/dh-rig:config-proj` or edit the file, where every key explains itself.

- **«Keep the defaults» (Recommended):** nothing changes; the file already works.
- **«Go through the questions»:** up to five questions. After each answer I patch its keys and show `old → new`; comments and unknown keys stay.

## Q1 — the tool (only when the signals disagree)

> I can't tell for sure which tool runs this session: <signals, and which ones conflict>. It matters because parallel builds run only in Claude Code. Switched on anywhere else, they look set but don't work, and you'd only find out at `build-full`. Which tool is this?

- **«Claude Code»:** nothing is set for you; Q2 and Q4 offer every choice.
- **«Codex CLI»:** Q2 is skipped, because agents there run on the session's model. `max_parallel_agents: 1` is set for you and listed apart. The build runs one agent, one task at a time.
- **«Cursor»:** the same as Codex, for the same reasons.

## Q2 — model tier

*Claude Code only. On Codex and Cursor the agents run on the session's model, so this question is skipped and the output says so in one line.*

> Two kinds of agents do the work. Executors (`test-author`, `implementer`) write the tests and the code. Judges (`reviewer`, `critic`, `devils-advocate`, `strategist`, `analyst`) check specs and diffs. `judgment_model` sets all five judges at once; `model_<role>` sets one executor. I ask instead of guessing because I can't see which models your account has. If a chosen model isn't available, the agent retries once on the session's model.

- **«Judges on opus, executors on sonnet» (Recommended):** `judgment_model` and `model_reviewer` stay unset (commented out), which means opus, or the session's model when it's stronger; `model_test_author` and `model_implementer: sonnet`; effort `medium` for the test writer, `high` for the implementer and the reviewer.
- **«Everything on sonnet»:** `judgment_model` and all three `model_*` set to `sonnet`. For accounts without Opus; cheaper and faster, with slightly shallower reviews.
- **«Use the session's model»:** `judgment_model` and all three `model_*` set to `inherit`; the `effort_*` keys stay as they are. The cost is predictable, but a review can't be stronger than the work it checks.
- **«Judges on fable»:** `judgment_model: fable`; the executors stay on `sonnet`. For when review quality is the pain point. Without Fable access, agents fall back once to the session's model.

## Q3 — tests and gates

> After each task, the build runs gates: unit tests, integration tests (when their setup is available), lint (style checks) and vet (static analysis that finds suspect code without running it). With TDD, a failing test comes first, then everything the task describes. Stricter gates catch more but cost time on every task, and they can block a repo where lint isn't set up. A gate with no command found is skipped, not failed.

- **«Full gates, stop on red» (Recommended):** `tdd: true`, `stop_on_red: true`, `max_red_retries: 3`, `gate_lint: true`, `gate_vet: true`, `require_integration: auto`. A test still red after three tries stops the run.
- **«Don't stop on red»:** the same, but `stop_on_red: false`: a task that stays red is dropped, the tasks that depend on it are blocked, and the rest go on. For long unattended runs.
- **«Light gates»:** `gate_lint: false`, `gate_vet: false`, `require_integration: never`; the rest stays default. Only unit tests run.
- **«No TDD»:** `tdd: false`: code is written without a failing test first. Faster, but nothing proves each test checks something, and every run warns about it.

## Q4 — running and committing

> `build-full` runs the tasks from `tasks.json` in dependency order. It can work one task at a time, or build independent tasks in parallel. Each parallel task gets its own git worktree (a separate copy of the repo) so two agents never edit the same files. Parallel runs save time on wide work but make the log harder to read. How often it commits decides how finely you can roll back.
> <On Codex/Cursor: say the first two choices can't run here, and put «One task at a time» first, marked (Recommended).>

- **«Let the build decide, one commit per task» (Recommended):** `max_parallel_agents: 3`, `isolation: worktree`, `auto_commit: per_task`, `branch_strategy: feature`. Up to three agents when the work allows. Each task gets its own commit with `Task` and `AC` trailers, on a feature branch.
- **«One task at a time»:** `max_parallel_agents: 1`, `isolation: inplace`. The easiest to follow and debug, and what Codex and Cursor always get.
- **«I'll commit myself»:** `auto_commit: off`; the rest stays default. Nothing is committed; document steps print the commit commands instead. You lose the `Task`/`AC` trailers that link each criterion to its commit.

## Q5 — interview depth

> Depth sets how many questions `spec-full`, `clarify-full`, `design-full`, `ux-full` and `tests-full` ask, and how much they decide on their own; for `interview-full` it caps how many questions it asks. It never removes coverage: every acceptance criterion is required at every depth. This is the default; `--depth=` overrides it for one run.

- **«Medium» (Recommended):** `interview_depth: medium`. One review question per part of the draft (a spec section, a screen, a criterion), and the defaults it takes are named.
- **«Easy»:** `interview_depth: easy`. It decides what can be undone later, lists those assumptions, and you veto them in one question.
- **«Deep»:** `interview_depth: hard`. One question per item, with the trade-off spelled out, and `spec-full` also runs its strategist and analyst agents. For features where a mistake is costly.

## Q6 — the task and full suites (only when named)

Asked only when you name it («faster per-task tests», «set the task suite», «the full suite at the end»). Before asking, read the repo's own scripts (`package.json`, `Makefile`, `justfile`, `Taskfile`) for ones that fit: a quicker suite (`test:fast`, `test:quick`, `test:unit`) for the task, a fuller one (`test:all`, `test:full`, `test`) for the end.

> build-full runs a test suite in every task's gate, and once more after the last task. Both are the unit command unless you set them. Which commands should it use?

- **«Keep the unit command for both» (Recommended when no script fits):** both keys stay `""`.
- **«<script> per task, <script> at the end»:** one choice per pairing of the scripts found; writes `cmd_test_task` and `cmd_test_full`, each with the package manager the lockfile shows (`npm run test:fast`).
- **«Type the commands»:** you give one or both; an empty answer leaves that key `""`.

Show `old → new` for each key. A command is written as you gave it or as the repo's script names it, never made up.

