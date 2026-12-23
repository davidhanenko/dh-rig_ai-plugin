# Agent roster

Which agent does what, at which model and effort, how a skill dispatches one, and what its prompt
carries. Read by every skill at the step where it dispatches an agent.

**Contents:** [The roster](#the-roster) · [Dispatching](#dispatching) ·
[What every prompt carries](#what-every-prompt-carries) ·
[When an agent isn't there](#when-an-agent-isnt-there) ·
[Override precedence](#override-precedence-highest-wins) ·
[Scale with feature size](#scale-with-feature-size) ·
[When the verifier is needed](#when-the-verifier-is-needed) ·
[The shared agent contract](#the-shared-agent-contract-every-spawned-agent)

## The roster

Judgment gets the strongest model, writing code gets a balanced one, searching gets the cheapest.

| Agent | Called by | Its job | `model` | `effort` | Tools |
|---|---|---|---|---|---|
| `explorer` | init-proj, design-system-proj, roadmap-proj, design-full, data-model-full, api-full, ux-full, tests-full, tasks-full, plan-feature, fix-aid | answers questions about the code, by `file:line` (init-proj passes `sonnet`) | haiku | low | Read, Grep, Glob, Bash |
| `researcher` | spec-full, interview-full, roadmap-proj | a competitor table, or one fact checked | sonnet | medium | Read, Grep, Glob, WebSearch, WebFetch |
| `devils-advocate` | clarify-full, spec-full, interview-full | where a spec forks, how an idea fails, which assumption is weak | opus | high | Read, Grep, Glob |
| `strategist` | spec-full (hard) | three different approaches | opus | high | Read, Grep, Glob |
| `analyst` | spec-full (hard) | the three approaches scored from three views | opus | high | Read, Grep, Glob |
| `critic` | spec-full, design-full | a finished draft checked for drift and gaps | opus | high | Read, Grep, Glob |
| `test-author` | build-full, from M | the failing test | sonnet | medium | + Write, Edit |
| `implementer` | build-full, from M, and on an inline task's escalation | the whole task, and its checks | sonnet | high | + Write, Edit |
| `reviewer` | review-full, execute `--full` | criteria and code checked against the diff | opus | high | Read, Grep, Glob, Bash |
| `verifier` | build-full, when the run changed a dependency or the build | the project's install, build, test, lint and type checks | sonnet | medium | Read, Grep, Glob, Bash |
| `docs-keeper` | execute `--full` | CLAUDE.md, the architecture map and the guides kept current | sonnet | medium | + Edit, Write |

The judges are `reviewer`, `critic`, `devils-advocate`, `strategist` and `analyst`.

## Dispatching

- **The name.** Installed as a plugin, an agent is `subagent_type: "dh-rig:<name>"`. Copied into a
  project's `.claude/agents/`, it's the bare `<name>`. Use the one the available-agents list shows.
- **Model and effort go in the call.** `model` takes a tier: `haiku`, `sonnet`, `opus`, `fable`.
  Left out, the agent runs on its frontmatter model, so `inherit` means passing the session's own
  tier. `effort` takes `low`, `medium`, `high`, `xhigh` or `max`; `xhigh` and `max` don't exist on
  haiku, and a level the model rejects becomes `high`.
- **Agents that can run together are sent in one message**, such as spec-full's researcher and
  devils-advocate, or roadmap-proj's explorer and researcher.
- Codex and Cursor dispatch differently → [tool-adapters.md](./tool-adapters.md).

## What every prompt carries

An agent starts with a clean context: it never sees the conversation, the files already read, or
CLAUDE.md, which plugin agents don't load. The prompt is all it gets, so it carries:

- **The task and its paths.** The agent reads the files itself. Inline only what isn't on disk yet:
  a draft not written, your answers.
- **The project's rules that apply to it:** the paths CLAUDE.md marks Do NOT modify or generated,
  and its Key invariants for an agent that writes or judges code. In a module, those of every
  CLAUDE.md in the chain.
- **The level, when module wrappers exist** ([wrappers.md](./wrappers.md)): the wrapper's path;
  its writable paths, outside which an agent that writes never writes and a judge flags any change;
  and the chain, nearest first: each level's `CLAUDE.md`, `CONTEXT.md` and `docs/adr/README.md`.
  When the work changes a module the level builds on, that module's `CLAUDE.md` and
  `docs/adr/README.md` too ([wrappers.md](./wrappers.md#builds-on)).
  Every path a prompt template names (`docs/features/<slug>/spec.md`) is then written from the git
  root, the wrapper's folder in front: `app/billing/docs/features/refunds/spec.md`.
- **The mode,** for an agent that has modes: `devils-advocate`, `researcher`.
- **The output format,** when the skill sets one.

Every agent already carries the rules that hold in any repo: never read `.env*` or other secrets,
cite `file:line`, write `UNKNOWN` rather than guess, and stay read-only unless its tools say
otherwise.

## When an agent isn't there

- **The agent isn't installed:** send the same prompt to the tool's own helper (Claude Code's
  Explore for a lookup, general-purpose otherwise), with the agent file's rules added, since a
  helper never reads `agents/*.md`. No helper → do the work inline.
- **The researcher's stand-in** needs web search and fetch. No web → its result is
  `RESEARCH_LIMITED`, kept as a gap.
- **A model the account can't use:** retry once on the session's model, say so in the handoff, and
  suggest setting `judgment_model` with `/dh-rig:config-proj`.

A missing agent or model never stops a skill.

## Override precedence (highest wins)

The skill decides the model and passes it in the call:

1. `CLAUDE_CODE_SUBAGENT_MODEL`, when set, overrides every agent's model (Claude Code only; the one
   way to use a full model id).
2. `model_<role>` / `effort_<role>` in `.claude/dh-rig.local.md`, for its one role.
3. `judgment_model`, for the five judges.
4. The agent's frontmatter.

`judgment_model` takes a tier or `inherit`; its default, `opus`, is a floor. When the key isn't set
and the session runs a stronger tier (`haiku < sonnet < opus < fable`), the judges run on the
session's tier. A value you set is always used as it is. The keys →
[settings-file.md](./settings-file.md).

## Scale with feature size

A skill that knows the size (`.size`, [size-matrix.md](./size-matrix.md)) sets effort before it
dispatches, and says so:

- **XS/S:** build-full builds inline, without test-author or implementer; the other skills use
  the roster's defaults.
- **M:** the roster's defaults.
- **L/XL:** `test-author` at `high`, like `implementer` at every size; the `reviewer` (review-full)
  and the `critic` at `xhigh`; the other judges stay at `high`. A second review is one `reviewer`
  at the roster's default.

## When the verifier is needed

The one place this rule lives. The `verifier` runs the project's install, build, test, lint and
type checks, plus its rules. It's needed when a change:

- adds, upgrades or removes a dependency (a manifest or lockfile);
- changes the build, the config or the toolchain (CI included).

Otherwise the task gates and the end gate's full suite are enough.

- **Forecast:** `tasks-full` writes `Verifier: needed — <reason>` or `not needed` into
  `tasks/_epic.md`.
- **Run:** `build-full` dispatches it once, after the last task, when the run's own commits
  changed a dependency or the build (`git diff --name-only` over them). The forecast doesn't decide:
  a run of review fixes on a feature whose line says `needed` skips it when they touched neither.
- **Suggest:** when it was needed and didn't run (a run that stopped early), Run next suggests it
  with the reason.

## The shared agent contract (every spawned agent)

1. **The final message is the result.** When the tool runs agents in the background, the prompt
   also asks for the report to be sent to the dispatcher; a completion signal without the report
   isn't a result.
2. **Workers don't delegate.** build-full's parallel run tells each agent: do the work directly,
   spawn no agents, report absolute paths.
3. **Proof before "done".** Run the command that proves it, read the output, then claim it.
4. **Judges cite or drop.** A finding without a `file:line` or a section reference is dropped.
5. **Judges stay independent.** The reviewer, critic and devils-advocate never get the
   conversation; their value is a fresh read.
