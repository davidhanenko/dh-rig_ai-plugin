# Size, triggers and surfaces

How big a feature is, what that changes, when an optional step is suggested, and what's being
built. Read by spec-full and clarify-full (sizing), by roadmap-proj (sizing a step), by every skill
that suggests the next step (triggers), and by design-full, api-full, tasks-full and tests-full
(surfaces).

**Contents:** [Sizing](#sizing) · [What size changes](#what-size-changes) ·
[Triggers](#triggers--the-optional-steps) · [Surfaces](#surfaces)

## Sizing

| Signal | XS | S | M | L | XL |
|---|---|---|---|---|---|
| Pull requests | 1 | 2–5 | 5–15 | 15+ | many, in stages |
| Time to the main part merged | ≤1 day | ~1 week | 1–2 sprints | >1 month | its own roadmap |
| New module, new API, migration | none | one at most | one or two | two or three | a new subsystem |
| Breaking changes for others | no | internal only | internal or public | public | public, across teams |

When the signals disagree, the strongest one decides and is named: "M: adds a new API and takes
1–2 sprints, though the PR count is on the S/M line".

`docs/features/<slug>/.size` holds one bare word: `XS`, `S`, `M`, `L` or `XL`. spec-full proposes it
with its draft and you confirm it; clarify-full changes it when scope moves; you can edit the word
by hand. A skill that finds no `.size` works at M and says so in its handoff.

## What size changes

Size never lowers coverage, and never adds or removes a step a feature needs. It changes how much a
step writes, who does the work, and how hard the agents work:

| Skill | What size changes |
|---|---|
| design-full | XS–M: all 12 points, each short: §7 "No change: runs in <the existing unit>" when nothing new is deployed, the fewest flows that still cover every AC, a line or two of risks. L/XL: all 12 in full |
| tests-full | Whole flows from M; cases for each criterion at every size |
| build-full | XS/S: built inline by the session, one task at a time. M and larger: test-author and implementer per task, waves in parallel worktrees when they allow. L/XL: the agents at `high`. Review fixes (`R` tasks): one inline batch at every size |
| review-full | L/XL: two reviewers (criteria, code) at `xhigh`. A second review: one reviewer at every size. Small fixes: made in the session at every size |

Effort by size → [agent-roster.md](./agent-roster.md#scale-with-feature-size).

## Triggers — the optional steps

The spec flow's shortest path is `spec-full → tasks-full → build-full → review-full → ship-full`.
Every other step joins when its trigger holds. This table is the one place the triggers are
defined; a skill's Run next lists the ones that hold as `↳ or` lines with the reason in one line
("`api-full`: AC-04 adds an endpoint"). You pick; a trigger never blocks, and a step you run by
hand always runs.

| Step | Suggest it when | Suggested by |
|---|---|---|
| `interview-full` | the idea itself isn't settled: the problem, the outcome or the scope | spec-full, before it starts |
| `roadmap-proj` | the work splits into several features, each with its own flow (XL) | interview-full, spec-full |
| `init-proj --in <module>` | the idea is one module's whole direction: several features inside one module's folder ([wrappers.md](./wrappers.md#a-module-is-never-a-feature)); the module already has a map → `roadmap-proj --in <module>` instead | interview-full, spec-full |
| `clarify-full` | the spec has §8 open questions, or an AC was flagged vague | spec-full |
| `ux-full` | several screens, or UI criteria with branches | spec-full, clarify-full, design-full, data-model-full, api-full |
| `design-full` | a new module or service, a new outside integration, or a decision that's hard to undo | spec-full, clarify-full, tasks-full (from its design notes) |
| `adr-aid` | one hard-to-undo choice, with no design document | tasks-full (from its design notes) |
| `data-model-full` | stored data changes: a new entity, column, index or migration | spec-full, clarify-full, design-full |
| `api-full` | an endpoint, event, CLI command or public signature changes | spec-full, clarify-full, design-full, data-model-full |
| `tests-full` | L/XL, or you ask for a test plan | the step before tasks-full |

**L/XL:** spec-full adds the long path in one line: clarify-full → design-full → data-model-full,
api-full and ux-full as their triggers hold → tests-full → tasks-full.

## Surfaces

What's being built (backend, web UI, CLI, …) decides the contract's form, where the flows start,
the task layers and the kinds of test. Surfaces are found, never declared up front:

1. `sad.md` §4 names them → use those.
2. Otherwise: a UI surface when spec §5 has criteria a user sees on screen, or `screens.md` exists;
   the rest from `docs/architecture.md` and the spec's §4 roles. No sign of a UI → backend only.

The handoff says which surfaces were used and where they came from.

| Surface | api-full writes | design-full §6 flows start | tasks-full layers | tests-full adds |
|---|---|---|---|---|
| `backend-service` | `openapi.yaml` (HTTP called from outside), a `.proto` (gRPC) or `api.md` (server actions, tRPC, GraphQL) | at the service, plus background flows | domain · infra · app · ports | unit · integration · contract |
| `web-frontend` | nothing: it uses the backend's contract | at the user's action on screen | `ui` | component · screenshot · end-to-end through the UI |
| `mobile-app`, `desktop-app` | nothing: it uses the contract | on the screen | `ui` | component · end-to-end through the UI |
| `cli` | `api.md`: commands, flags, exit codes | at the command | app · ports | unit · end-to-end per command |
| `worker` | `events.md` | at the message | domain · infra | unit · integration |
| `library-sdk` | `api.md`: the public signatures | at the caller | domain · app | unit · contract |

A feature with two surfaces (backend and web UI) gets both rows: the backend contract and the
`ui` layer, flows from the screen and from the service, and the test kinds of both. Expect more
tasks and tests than a one-surface feature of the same size.
