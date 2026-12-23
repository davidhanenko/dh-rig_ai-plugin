# The settings file: `.claude/dh-rig.local.md`

The template, who creates, reads and changes the file, and how it's edited. Read by config-proj
and build-full when they create the file, by config-proj when it changes a value, and by any skill
that reads a key.

One file per repo, at the git root (`git rev-parse --show-toplevel`): every skill reads and creates
it there, whichever folder it runs from and whatever level it works in
([wrappers.md](./wrappers.md#repo-wide-files)).

**Contents:** [Who does what](#who-does-what) · [Creating it](#creating-it) ·
[The template](#the-template) · [What each key does](#what-each-key-does) ·
[Editing it](#editing-it-config-proj-only) · [Reading it](#reading-it)

## Who does what

| Who | What |
|---|---|
| **Create:** `config-proj`, `build-full` | Missing → write the template and patch `.gitignore`. Present → read it, never overwrite it. No other skill creates it. |
| **Change values:** `config-proj` only | Asks, then edits the confirmed keys. No other skill offers to change a value. |
| **Read** `interview_depth` | `spec-full`, `clarify-full`, `design-full`, `ux-full`, `tests-full` (the depth, [interview-depth.md](./interview-depth.md)); `interview-full` (its question ceiling) |
| **Read** `judgment_model`, `model_<role>`, `effort_<role>` | every skill that dispatches an agent ([agent-roster.md](./agent-roster.md)) |
| **Read** `tdd`, `max_parallel_agents`, `isolation`, `stop_on_red`, `max_red_retries`, `gate_*`, `require_integration`, `cmd_*` (`cmd_test_task` and `cmd_test_full` included) | `build-full`; `fix-aid`, and `review-full` for its fixes, read `cmd_*`, `gate_*`, `require_integration` and `max_red_retries`; `ship-full` reads `cmd_*` and `max_red_retries` |
| **Read** `branch_strategy` | `build-full`, `fix-aid`, `review-full` |
| **Read** `auto_commit` | every skill that commits ([write-and-commit.md](./write-and-commit.md)) |
| **Read** `branch_guard`, `protected_branches` | the `branch-guard` hook; every skill that commits ([write-and-commit.md](./write-and-commit.md)) |

A missing file or key means the default below.

## Creating it

1. **The file exists** → read it and stop. Never overwrite it or refresh it from the template.
2. **Missing** → write the template's frontmatter, then "What each key does" as the body, so the
   file explains itself. Keep the inline comments: they list the allowed values.
3. **Patch `.gitignore`** (create it if needed) to hold `.claude/*.local.md` and `.worktrees/`. Add
   neither when it's already there; the glob covers `dh-rig.local.md`.
4. **Say one line** and go on: "`.claude/dh-rig.local.md` created with defaults; run
   `/dh-rig:config-proj` to change them", in the tool's own command form
   ([tool-adapters.md](./tool-adapters.md)).

The settings file is never committed. The `.gitignore` change is: config-proj commits it as
`chore: ignore the dh-rig settings file`, and build-full with its first commit.

## The template

```yaml
interview_depth: medium    # easy | medium | hard; spec-full, clarify-full, design-full, ux-full, tests-full
tdd: true                  # true | false; false skips the failing-test step
max_parallel_agents: 3     # integer ≥1; 1 = one task at a time, more = parallel in worktrees
isolation: worktree        # worktree | inplace; inplace forces one task at a time
stop_on_red: true          # true | false; false blocks the task and its dependents and goes on
max_red_retries: 3         # integer ≥1; attempts to turn a red test green before escalating
gate_lint: true            # true | false; lint in each task's checks
gate_vet: true             # true | false; static analysis / type check in each task's checks
require_integration: auto  # auto | always | never
auto_commit: per_task      # per_task | per_phase | off; off = print the commands, commit nothing
branch_strategy: feature   # feature | current
branch_guard: block        # block | suggest | off; commits on protected_branches
protected_branches: [main, master]   # branches the guard watches; [] = none
cmd_test_unit: ""          # empty = detect from the repo
cmd_test_task: ""          # build-full, each task's gate; empty = cmd_test_unit
cmd_test_full: ""          # build-full, once after the last task; empty = cmd_test_unit
cmd_test_integration: ""
cmd_lint: ""
cmd_vet: ""
# judgment_model: opus     # haiku | sonnet | opus | fable | inherit; the five judging agents.
                           # Unset: opus, or the session's tier when stronger. Uncomment to pin.
model_test_author: sonnet  # haiku | sonnet | opus | fable | inherit
model_implementer: sonnet
# model_reviewer: opus     # unset: judgment_model's rule. Uncomment to pin the reviewer.
effort_test_author: medium # low | medium | high | xhigh | max; raised on escalation
effort_implementer: high
effort_reviewer: high
```

## What each key does

- **`interview_depth`:** how much the Q&A skills ask. `easy`: they decide what can be undone later
  and you veto their assumptions in one question. `medium`: one review question per section.
  `hard`: every decision, plus the extra idea checks in spec-full. `--depth=` overrides it for one
  run. Every acceptance criterion is covered at every depth.
- **`tdd`:** `false` skips the failing test and writes the code directly; the safety net is gone.
- **`max_parallel_agents`:** how many tasks build-full builds at once, each in its own worktree.
  Codex and Cursor always build one at a time.
- **`isolation`:** `worktree` gives each parallel task its own copy under `.worktrees/`; `inplace`
  edits the checkout and forces one task at a time.
- **`stop_on_red`:** `true` stops the run when a test stays red; `false` blocks that task and the
  ones that need it, and builds the rest.
- **`max_red_retries`:** attempts at a red test before a stronger model or more effort is tried.
- **`gate_lint`, `gate_vet`:** lint and static analysis in each task's checks, skipped when the repo
  has no such command.
- **`require_integration`:** `auto` runs the integration tests when their setup is available and
  marks them not run otherwise; `always` stops before the first task when it isn't; `never` skips
  them.
- **`auto_commit`:** `per_task` and `per_phase` commit (build-full commits per task or per
  dependency layer; every other skill commits per document); `off` prints the commands instead.
- **`branch_strategy`:** `feature` moves work off the default branch onto a new feature branch
  first; `current` commits where you are.
- **`branch_guard`:** what happens on a commit to a protected branch. `block` stops it (the
  `branch-guard` hook in Claude Code, the committing skill elsewhere); `suggest` lets it through
  and suggests a feature branch; `off` doesn't check.
- **`protected_branches`:** the branches `branch_guard` watches.
- **`cmd_*`:** a command that replaces detection. Empty is better: detection reads the repo's own
  scripts, so it stays in step with them.
- **`cmd_test_task`, `cmd_test_full`:** build-full's two suites. `cmd_test_task` runs in every
  task's gate, after the task's own test files; `cmd_test_full` runs once, after the last task,
  with the integration tests. Each empty → `cmd_test_unit` (or the detected unit command), so a
  project that sets neither runs as before. Set them when the repo has a quick suite for each task
  and a longer one for the end.
- **`judgment_model`:** one setting for the five judging agents (reviewer, critic,
  devils-advocate, strategist, analyst). `sonnet` for accounts without Opus, `inherit` for the
  session's model. Left unset, a session stronger than opus is used instead. A `model_<role>` key
  wins for its role. A full model id can't be set here: use the `CLAUDE_CODE_SUBAGENT_MODEL`
  environment variable.
- **`model_*`, `effort_*`:** the model and effort of the test writer, the implementer and the
  reviewer. Models only matter in Claude Code; on Codex and Cursor agents use the session's model.

## Editing it (config-proj only)

The file is yours: your comments, your order, maybe keys this version doesn't know.

- **Edit key by key.** Change only the lines you confirmed; never rebuild the file from the
  template.
- **Keep comments, order and unknown keys** exactly as they are.
- **Write values as the template does:** bare `off` and `3`, not `"off"` and `"3"`.
- **A key the template leaves commented out** (`# judgment_model: opus`) is set by removing its
  `# ` and writing the value, never by adding a second line.
- **Show `old → new`** for each key changed, and list apart anything set for you rather than
  chosen, so it never looks like your choice.
- **A file that doesn't parse is never fixed quietly.** Show what failed and offer two ways out:
  rewrite from the template (saying what's lost), or stop so you fix it by hand.

## Reading it

Unknown keys are ignored. A missing key takes the default. A file that doesn't parse → one warning
and all defaults; a reader never rewrites the file.
