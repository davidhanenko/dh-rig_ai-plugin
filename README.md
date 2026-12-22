# dh-rig

A Claude Code plugin for planning and building features in any codebase. It brings two workflows,
eleven agents with their own clean context, and a hook that stops commits on protected branches.

- **The quick flow:** plan a change, build it, commit it, open the PR.
- **The spec flow:** write a reviewed spec, break it into tasks, build each task test first, review
  it against the spec, ship it. Optional steps add an interview, clarification, design, data
  model, API contract, screens and a test plan when the feature needs them.

Every skill writes its output to plain Markdown in your repo (`docs/…`), so the next skill, and
the next person, reads it from disk instead of from a chat.

## Install

In Claude Code:

```
/plugin marketplace add davidhanenko/dh-rig_ai-plugin
/plugin install dh-rig@dh-rig
```

The skills show up as `/dh-rig:<skill>`; restart Claude Code if they don't.

Needs `git` and `python3` (the branch guard uses it). On GitHub, `pr`, `review` and `ship-full`
use the GitHub CLI, `gh`.

## Start here

| Your project | Run |
|---|---|
| Existing code | `/dh-rig:init-proj` maps it into `docs/architecture.md`, which every other skill reads |
| An empty repo | `/dh-rig:init-proj` proposes a stack, then `/dh-rig:scaffold-proj` builds the skeleton |
| Just an idea | `/dh-rig:interview-full` turns it into a brief, `/dh-rig:roadmap-proj` into steps |

Then pick a flow for each feature. Every skill ends by saying what it wrote and what to run next.

## The quick flow

For a change you can describe in a few lines.

```
/dh-rig:plan-feature <feature>   → docs/features/<slug>/plan.md
/dh-rig:execute <slug>           → builds the plan task by task, checking each one
/dh-rig:commit                   → a conventional commit in your project's scopes
/dh-rig:pr                       → runs the tests, opens a structured PR
```

`execute --code` skips the pre-flight tests and the agents; `execute --full` adds a review, the
full checks and a docs update.

## The spec flow

For a feature worth a spec. The shortest path:

```
/dh-rig:spec-full <slug>     → spec.md: problem, goals, stories, acceptance criteria, NFRs
/dh-rig:tasks-full <slug>    → tasks.json: tasks of a day or less, in dependency order
/dh-rig:build-full <slug>    → per task: a failing test, the code that passes it, the checks, a commit
/dh-rig:review-full <slug>   → traces each criterion to a test and the code; PASS or CHANGES REQUESTED
/dh-rig:ship-full <slug>     → changelog, roadmap, PR (it never merges)
```

The other steps join when the feature needs them. Each skill suggests the ones that apply:

| Step | When |
|---|---|
| `interview-full` | the problem, outcome or scope isn't settled yet |
| `clarify-full` | the spec has open questions or vague criteria |
| `design-full` | a new module or service, an outside integration, a hard-to-undo decision |
| `data-model-full` | stored data changes; writes the migrations too |
| `api-full` | an endpoint, event, CLI command or public signature changes |
| `ux-full` | several screens, or UI criteria with branches |
| `tests-full` | a large feature, or you want a test plan first |

## Modules with their own level (optional)

For a project built from modules joined by a hub, where a module holds enough features to deserve
its own plan. Without it nothing changes: the repo root is the only level, as above.

**Opt a module in.** Run init-proj inside the module's folder, or from the root with `--in`:

```
/dh-rig:init-proj --in app/billing
```

It asks once, then writes the module's map, `app/billing/docs/architecture.md`, marked
`level: module`, with the paths the module `owns`: its folder, plus paths only it uses, like
`tests/billing/`. The project needs its own map first. To fold a module back into the project,
delete the `level: module` line.

**A new module.** Run the same on a folder that doesn't exist yet: init-proj plans the module on
the project's stack, and `/dh-rig:scaffold-proj --in app/payments` builds it. Wiring it into the
hub is a separate project-level step.

**Where its docs live.** Inside the module's folder, in the same layout: `docs/architecture.md`,
`docs/idea-brief.md`, `docs/roadmap.md`, `docs/adr/`, `docs/features/<slug>/`, plus a short
`CLAUDE.md` and a `CONTEXT.md` of its own. The settings, `docs/research/` and the changelog stay at
the root.

**How a skill picks its level:** `--in <module>` (`--in /` for the project), else the nearest
module above the folder you run it from, else the root. An existing slug that only one module has
takes the run there. Starting Claude Code at the root with `--in`, or inside the module's folder,
both work; the branch guard reads the root's settings either way.

**Read up, write home.** A skill reads its module's files first, then each parent's: the nearest
glossary and design canon win, and every level's ADRs and rules hold. It writes only inside the
module's own paths, docs and code alike. A change needed anywhere else, such as registering the
module in the hub, is never made: the skill names it (`Needs project: …`) with the command that
does it at that level.

**Builds on.** A module whose code calls another module's code can list it in its map:
`builds_on: [core]`. Its features then change that module's code and tests as tasks of their own,
under that module's rules and with its tests in the gate, instead of a feature at that level for
each change. That module's docs stay its own. init-proj proposes the list from the imports.

**Work that crosses levels** is split into one feature per level, each planned, built and reviewed
where it lives, except a change to a module it builds on.

**In the project's roadmap,** a module is one step that links the module's roadmap. It's never
spec'd as a feature, and its status follows the module's roadmap when you refresh the project's.

| For example | Run |
|---|---|
| Give billing its own level | `/dh-rig:init-proj --in app/billing` |
| Its direction and roadmap | `/dh-rig:interview-full --in billing`, then `/dh-rig:roadmap-proj --in billing` |
| One of its features | `/dh-rig:spec-full refunds --in billing` → `app/billing/docs/features/refunds/` |

## Other skills

| Skill | What it does |
|---|---|
| `fix-aid` | fixes a bug test first, and fixes the spec too when the spec let it through |
| `adr-aid` | records one architecture decision in `docs/adr/` |
| `design-system-proj` | sets the design canon (tool, layout, tokens, components) before the first UI feature |
| `config-proj` | changes dh-rig's settings |
| `research` | fetches a library's docs for the version you have installed |
| `review` | reviews a GitHub PR by number |
| `security-audit` | a read-only security review of a path |
| `prime` | loads the project's context at the start of a session |

## Agents

Skills hand focused jobs to agents that start with a clean context: `explorer` (code lookups),
`test-author` and `implementer` (test-driven build, for features sized M or larger; smaller ones
and review fixes are built in the session), `reviewer`, `verifier`, `docs-keeper`,
`critic`, `devils-advocate`, `strategist`, `analyst` and `researcher`. They run when a skill calls
them; you can also ask for one by name.

## Settings

Settings live in `.claude/dh-rig.local.md` in your project. It's created with working defaults the
first time it's needed, and kept out of git. Change them with `/dh-rig:config-proj`, or edit the
file: each key is explained inside it. The main ones:

| Key | Default | What it controls |
|---|---|---|
| `interview_depth` | `medium` | how much the Q&A skills ask: `easy`, `medium`, `hard` |
| `tdd` | `true` | whether build-full writes a failing test before the code |
| `max_parallel_agents` | `3` | tasks built at once, each in its own git worktree (features sized M or larger) |
| `cmd_test_task`, `cmd_test_full` | `""` | build-full's suite per task and once at the end; empty = the unit command |
| `auto_commit` | `per_task` | `per_task`, `per_phase`, or `off` to print the commands instead |
| `branch_guard` | `block` | commits on a protected branch: `block`, `suggest` or `off` |
| `protected_branches` | `[main, master]` | the branches the guard watches |

## The branch guard

A hook that checks every `git commit` Claude runs. On a protected branch it blocks the commit and
suggests a feature branch. Set `branch_guard: suggest` to only get the suggestion, or `off` to turn
it off.

## Codex and Cursor

The skills are written to run there too, with fewer features: no hook, no parallel build, and
agents on the session's model. Cursor reads skills from `.claude/skills/`; Codex reads them from
`.agents/skills/`. There's no install script for either yet: copy the `skills/` folder, `_shared/`
included. For the agents, run from this repo:

```sh
python3 scripts/adapt-agents.py codex  /path/to/project   # → .codex/agents/dh-rig-<name>.toml
python3 scripts/adapt-agents.py cursor /path/to/project   # → .cursor/agents/dh-rig-<name>.md
```

See [skills/_shared/tool-adapters.md](skills/_shared/tool-adapters.md).

## Evals

[`evals/`](evals/README.md) holds the test suite: 85 headless scenarios that run each skill and
agent on a sample repo and check what it did, plus manual checklists for the flows that ask
questions.

## License

[MIT](LICENSE)
