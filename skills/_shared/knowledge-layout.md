# Where the project's knowledge lives

Every path the skills read and write, who writes each file, and how the quick flow uses what the spec
flow leaves. Read by every skill that looks for or writes project knowledge.

Every path here is inside the wrapper the run works in: the repo root, or a module folder with a map
of its own ([wrappers.md](./wrappers.md)). The rows marked *repo-wide* stay at the git root, whatever
the wrapper.

| What | Where |
|---|---|
| Rules for the agent | `CLAUDE.md`, ≤150 lines: What this is · Commands · Key invariants · Do NOT modify · Guides · Commit scopes · Working rules |
| How the system fits together | `docs/architecture.md`: written by init-proj, kept current by docs-keeper, with `reflects_commit` in its frontmatter. A doc the project already has (the one CLAUDE.md links to) is adopted, and every `docs/architecture.md` in the skills means that file |
| The design canon | `docs/design-system.md` (design-system-proj) |
| Rules for one subsystem | `docs/guides/<area>.md`, or wherever CLAUDE.md's Guides table points, with the paths that trigger reading it |
| The product | `docs/idea-brief.md` (interview-full), `docs/roadmap.md` (roadmap-proj) |
| The glossary | `CONTEXT.md` at the wrapper's root, one per wrapper, read nearest first (a feature folder's, the module's, the project's); spec-full, clarify-full, ux-full and design-full add the terms they agree with you to the wrapper's own file, one line each |
| Decisions | `docs/adr/` + its `README.md` index, one numbering per wrapper ([adr.md](./adr.md)) |
| A feature's work, both flows | `docs/features/<slug>/` (below) |
| Research notes | `docs/research/<topic>.md`, *repo-wide* |
| Enforcement | `.claude/settings.json` deny rules for Do NOT modify paths and `.env*` (Claude Code), *repo-wide* |
| dh-rig settings | `.claude/dh-rig.local.md`, not committed, *repo-wide* ([settings-file.md](./settings-file.md)) |

Rules:
- One fact lives in one place; everything else links to it.
- Enforce rules with deny rules and hooks where the tool has them.
- Files the project already has are adopted where they are.
- A run writes only inside its wrapper, and reads its parents' files too
  ([wrappers.md](./wrappers.md#read-up-write-home)).

## A module's own docs

A module with its own level keeps the same layout inside its folder. What's different:

| What | Where, inside the module's folder |
|---|---|
| The marker and the map | `docs/architecture.md`, with `level: module`, `owns:` and `builds_on:` in its frontmatter (init-proj) |
| Rules for the agent | `CLAUDE.md`, ≤80 lines, only what the project's `CLAUDE.md` doesn't already say; both hold |
| The glossary | `CONTEXT.md`, the module's own terms |
| The module's direction | `docs/idea-brief.md` (interview-full), `docs/roadmap.md` (roadmap-proj) |
| Decisions | `docs/adr/`, its own numbering |
| Its features | `docs/features/<slug>/`, the same files as at the project level |

## Inside `docs/features/<slug>/`

A skill reads whatever is there and never rewrites a file another skill owns.

| File | Written by | What the others take from it |
|---|---|---|
| `idea-brief.md` | interview-full | The idea's decisions, evidence and unknowns; `outcome` says whether it's ready |
| `plan.md` | plan-feature | Ordered tasks, each with its files, changes and validation command; the invariants in scope and the acceptance criteria |
| `spec.md` | spec-full (clarify-full, fix-aid edit it) | §4 user stories, §5 acceptance criteria (`AC-01`, …), §6 NFRs, §8 open questions |
| `.size` | spec-full (clarify-full changes it) | One word, `XS`–`XL` ([size-matrix.md](./size-matrix.md)) |
| `screens.md` | ux-full | Every screen and its states, with the components to reuse |
| `sad.md` | design-full | The design of a large feature or service; its §2 and §8 rules are constraints, its §6 flows feed data-model-full and api-full |
| `data-model.md` + `migrations/` | data-model-full | The tables and indexes; the staged migrations build-full puts live |
| `contracts/` | api-full | `openapi.yaml`, a `.proto` or `api.md`, plus `events.md` |
| `test-plan.md` | tests-full | The cases each AC is tested for (`TC-NN`) and the repo's test setup |
| `tasks.json` + `tasks/` | tasks-full (build-full keeps the statuses) | Tasks with `deps`, `acs`, `dod`, `files_hint`, `file`, `status`; the contract is in [tasks-full](../tasks-full/SKILL.md) |
| `_review/` | review-full | The review records, with `verdict` and `reviewed_to` |
| `_fixes/` | fix-aid | Earlier bug records |
| `changelog.md` | ship-full | What shipped |

## The quick flow on spec-flow documents

The quick flow (`plan-feature → execute → commit / pr`) keeps its own way of working. It uses what the
spec flow leaves in two places only:

- **plan-feature** reads the feature's existing docs in `docs/features/` first, to see what's
  already decided or done, and plans only what's left. A `spec.md`'s §5 ACs become the plan's
  Acceptance Criteria, word for word; the Accepted ADRs for the touched areas join its invariants
  table.
- **Roadmap.** When `docs/roadmap.md` has a step for the slug, its `Status` moves the same way in
  both flows ([roadmap-proj's Sync hooks](../roadmap-proj/SKILL.md)):
  - `spec'd`: spec-full;
  - `building`: build-full or execute, at the start, committed as
    `docs(<scope>): <slug> roadmap.md building`;
  - `in review`: ship-full or pr, committed before the PR as `docs(<scope>): <slug> roadmap.md in
    review`;
  - `shipped`: roadmap-proj, when it refreshes and finds the PR merged.
