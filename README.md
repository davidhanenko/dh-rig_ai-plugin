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
`test-author` and `implementer` (test-driven build), `reviewer`, `verifier`, `docs-keeper`,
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
| `max_parallel_agents` | `3` | tasks built at once, each in its own git worktree |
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
