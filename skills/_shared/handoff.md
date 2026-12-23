# The handoff

What every skill prints last: what it did, what to look at, and what to run next. Read by every
skill at its last step, except the quick flow's (see [Variants](#variants)). The skill supplies the
content; the shape and the next commands live here.

**Contents:** [The block](#the-block) · [Filling it](#filling-it) · [Variants](#variants) ·
[Each skill's handoff](#each-skills-handoff)

## The block

````md
## ✅ <skill> — <slug>

**What I did**
- <1–3 lines: what was written or changed>
- self-check: N/N pass
- committed `<sha>` <message>        ← one line per commit, or why there was none

**Review before continuing**
- `docs/features/<slug>/<file>`: <what to look at>

**Run next**
1. `/clear` (recommended: the next skill reads what it needs from disk)
2. then:
   ```
   /dh-rig:<next> <slug>
   ```
   ↳ or `/dh-rig:<optional> <slug>`: <the reason, in one line>
````

## Filling it

- **Printed once, last,** after the commits. A run never ends on a bare "Next: …".
- **The title names the level** when module wrappers exist: `<skill> — <level>/<slug>`, such as
  `spec-full — billing/refunds` or `spec-full — project/checkout`
  ([wrappers.md](./wrappers.md#names)). With none, it's `<skill> — <slug>` as above.
- **What I did** stands on its own: the files written, the self-check line, every commit with its
  short SHA, or why a commit was skipped. A default the skill fell back to (size M with no `.size`,
  medium depth) is named, so it's caught here and not three steps later.
- **Review before continuing** lists every file written or changed, as a real path you can click,
  with what to check in it. In a module the path starts at the git root
  (`app/billing/docs/features/refunds/spec.md`).
- **A write needed at another level** (`Needs <level>: …`,
  [wrappers.md](./wrappers.md#read-up-write-home)) gets its own line in Run next: the command, with
  `--in <level>` (`--in /` for the project level).
- **Run next** puts the command in a fenced block with the real slug, never `<slug>`. Commands use
  the tool's own form on Codex and Cursor ([tool-adapters.md](./tool-adapters.md)). In a module,
  each command carries `--in <module>`, so it works from any folder.
- **`/clear`** is printed before every next command, as recommended, never required. Not printed
  when there's no command, or when control goes back to the skill that called this one.
- **`↳ or` lines** are the optional steps whose trigger holds for this feature, each with its
  reason ([size-matrix.md](./size-matrix.md#triggers--the-optional-steps)). None holds → no line.

## Variants

- **Spec flow:** Run next is the next step in the flow, plus the `↳ or` lines.
- **Loop-back:** only for review-full's big fixes → `/dh-rig:build-full <slug>` for the `R` tasks,
  then `/dh-rig:review-full <slug>` again, which reads only those commits. Small fixes are made in
  the review itself and never loop back.
- **The quick flow** (plan-feature, execute, commit, pr, research, review, security-audit, prime): no
  block. Each skill ends with its own message, as the skill writes it.
- **Utility** (interview-full, config-proj, adr-aid, roadmap-proj, design-system-proj, fix-aid):
  Run next goes back to the step that was in flight, naming it.
- **Called by another skill:** no block; one line, and control goes back to the caller.
- **The end** (ship-full): Run next is **Done**: the PR link or command, and the merge is
  yours. No `/clear`.
- **Stopped for a missing input** (a skill's `stop with "…"` line): no block. That line, word for
  word with the real slug, is the reply's first line; at most a few lines after it say what was
  looked at.

## Each skill's handoff

| Skill | Review before continuing | Run next |
|---|---|---|
| `interview-full` | `docs/features/<slug>/idea-brief.md`, or `docs/idea-brief.md` for a product | `ready-for-roadmap` → `/dh-rig:roadmap-proj`; `ready-for-feature` → `/dh-rig:spec-full <slug>` or `/dh-rig:plan-feature <slug>`; otherwise the evidence to get, the reframe, or stop. `/dh-rig:init-proj` when there's no map |
| `init-proj` | `docs/architecture.md` (+ the ADRs and `docs/features/_scaffold/tasks.json` on an empty repo or a new module; `CLAUDE.md`, `docs/adr/README.md`, `.claude/settings.json` when changed) | A product brief and no roadmap → `/dh-rig:roadmap-proj`; existing code → `/dh-rig:spec-full <slug>`, `/dh-rig:plan-feature <slug>` or `/dh-rig:interview-full`; empty repo or new module → `/dh-rig:scaffold-proj`. A module: the same commands with `--in <module>` |
| `scaffold-proj` | the skeleton commit + `docs/architecture.md` (now `mode: current`) | A product brief and no roadmap → `/dh-rig:roadmap-proj`; else `/dh-rig:spec-full <slug>` or `/dh-rig:plan-feature <slug>`. A new module → first its wiring at the project level, `/dh-rig:plan-feature wire-<module> --in /` |
| `design-system-proj` | `docs/design-system.md` | A UI feature in flight → `/dh-rig:ux-full <slug>`; else `/dh-rig:spec-full <slug>` or `/dh-rig:plan-feature <slug>` |
| `roadmap-proj` | `docs/roadmap.md` (none when you skipped the file) | The first open step → `/dh-rig:spec-full <slug>` or `/dh-rig:plan-feature <slug>`; the skeleton → `/dh-rig:scaffold-proj` (no map → `/dh-rig:init-proj`); fog first → `/dh-rig:interview-full <area>`; a module step → `/dh-rig:roadmap-proj --in <module>` (no module map yet → `/dh-rig:init-proj --in <module>`) |
| `config-proj` | `.claude/dh-rig.local.md` (not committed) + the `.gitignore` change | back to the step in flight |
| `spec-full` | `spec.md`, `.size` (+ `CONTEXT.md`, `docs/roadmap.md` when changed) | `/dh-rig:tasks-full <slug>` ↳ clarify-full · ux-full · design-full · data-model-full · api-full · tests-full; L/XL → the long path in one line |
| `clarify-full` | `spec.md` (+ `CONTEXT.md`, `.size`, `docs/roadmap.md` when changed) | `/dh-rig:tasks-full <slug>` ↳ ux-full · design-full · data-model-full · api-full · tests-full |
| `ux-full` | `screens.md` (+ `CONTEXT.md` when a term was added) | the step in flight, else `/dh-rig:tasks-full <slug>` |
| `design-full` | `sad.md` + new ADRs in `docs/adr/` (+ `CONTEXT.md`) | `/dh-rig:tasks-full <slug>` ↳ data-model-full · api-full · ux-full · tests-full |
| `data-model-full` | `data-model.md` + the staged `migrations/` | `/dh-rig:tasks-full <slug>` ↳ api-full · ux-full · tests-full |
| `api-full` | `contracts/openapi.yaml` or `contracts/api.md` (+ `events.md`) | `/dh-rig:tasks-full <slug>` ↳ ux-full · tests-full |
| `tests-full` | `test-plan.md` | `/dh-rig:tasks-full <slug>` (again, when `tasks.json` exists) |
| `tasks-full` | `tasks/` + `tasks.json` | `/dh-rig:build-full <slug>` ↳ design-full (a new part or service in the design notes) · adr-aid (one hard-to-undo choice); a need at another level → its command with `--in <level>` |
| `build-full` | the commits + the statuses in `tasks.json` / `tasks/tracker.md` (+ `docs/roadmap.md` `building`) | `/dh-rig:review-full <slug>` |
| `review-full` | `_review/review-<date>.md` + the fix commit's diff (+ `spec.md` for deferred findings; `tasks.json`, `tracker.md` and the `R` task files for big fixes) | PASS → `/dh-rig:ship-full <slug>`; big fixes → the loop-back; a spec change waiting → `/dh-rig:spec-full <slug>` first |
| `ship-full` | `changelog.md` (+ the repo's changelog entry) + `docs/roadmap.md` `in review` + the steps to check by hand + the PR | **Done**: the PR link or command; the merge is yours. `/dh-rig:roadmap-proj` after the merge marks it `shipped` |
| `adr-aid` | `docs/adr/NNNN-<title>.md` + `docs/adr/README.md` | Called by another skill → none; alone → the skill waiting for the record, if any |
| `fix-aid` | the diff + `_fixes/<date>-<short>.md` (in the fix commit's body with no spec) + `spec.md` when a criterion changed | Review passed and not shipped → `/dh-rig:ship-full <slug>`, or `/dh-rig:review-full <slug>` first when the fix changed the design, a contract or stored data; no spec and no map → `/dh-rig:init-proj`; else back to the step in flight |

In Plan Mode, or when a skill may write nothing, the Review column is "in the conversation".
