# Empty-repo foundation

What init-proj's steps 7–8 use on an empty repo: the choices and their defaults, the ADRs they
produce, and the scaffold plan handed to scaffold-proj. Step 10 uses the last section for a new
module inside a mapped project.

## How the set is shown

By default, the whole set is one recommendation: each piece in one plain sentence, then one confirm.
"Walk me through it" → one question per choice, each option explained. "Let me pick" → the same
choices, kept short, any override accepted. The same decisions are made either way. When unsure,
explain more, not less.

## Choices

The pieces have to fit each other; recommend them as one set.

| Decision | What it settles | Default |
|---|---|---|
| Stack | Language, framework, datastore | Follows the kind: an HTTP API → a mainstream web framework and a relational database; a CLI → the language's standard CLI library and no database |
| Style | How the code is organized | What fits the stack: a modular service → layered modules (domain → app → infra → ports); a CLI or library → the ecosystem's usual layout. Any style works; don't force one |
| Structure | The top-level folders | The stack's usual layout, e.g. `src/`, `modules/<m>/`, `migrations/` and `docs/` for a modular service |
| Data | Migration tool, IDs | Only with a datastore: the stack's standard migration tool, IDs the app generates that sort by time, and the database used as plain storage (data-model-full's baseline) |
| Conventions | Errors, tests, CI | One error shape across the app; unit tests, plus integration tests against a real throwaway dependency; one CI workflow that builds, tests and lints |

## Foundational ADRs

The stack, the style and, with a datastore, the persistence approach each get an ADR. Changing one
later means a rewrite, so the reason is written down before anyone argues it again. The other picks
live only in the map.

## Scaffold tasks.json

`docs/features/_scaffold/tasks.json` is a task set for the repo, not for a feature, in the
tasks-full shape with `layer: scaffold`. scaffold-proj reads `slug` and each task's `id`, `title`,
`layer`, `deps`, `dod` and `files_hint`.

```json
{
  "slug": "_scaffold",
  "tasks": [
    { "id": "S1", "title": "Create the folder structure and the entry point", "layer": "scaffold", "deps": [],
      "acs": [], "dod": "the empty project builds", "files_hint": ["src/"] },
    { "id": "S2", "title": "Set up the test harness and a smoke test", "layer": "scaffold", "deps": ["S1"],
      "acs": [], "dod": "the empty suite runs green; the app-boots smoke test passes", "files_hint": ["tests/"] },
    { "id": "S3", "title": "Set up the migration tool and an empty first migration", "layer": "scaffold", "deps": ["S1"],
      "acs": [], "dod": "the migration applies and reverts cleanly", "files_hint": ["migrations/"] },
    { "id": "S4", "title": "Add the CI workflow: build, test, lint", "layer": "scaffold", "deps": ["S2"],
      "acs": [], "dod": "the CI config is valid and runs the map's commands", "files_hint": [".github/workflows/"] },
    { "id": "S5", "title": "Write CLAUDE.md from the foundation", "layer": "scaffold", "deps": ["S1"],
      "acs": [], "dod": "CLAUDE.md matches the map and has the knowledge-layout sections", "files_hint": ["CLAUDE.md"] }
  ]
}
```

- S3 is written only when the foundation has a datastore.
- The `files_hint` paths come from the chosen structure; the ones above are examples.
- S5's CLAUDE.md has the sections listed in the
  [knowledge layout](../../_shared/knowledge-layout.md).

Every `dod` is proven by the skeleton smoke test, which [scaffold-proj](../../scaffold-proj/SKILL.md)
owns: the project builds and boots, the empty test suite runs, and, with a datastore, the migration
tool applies and reverts.

## A new module

What init-proj's new-module mode uses: a module with its own level, planned inside a project that
already has a map ([wrappers.md](../../_shared/wrappers.md)). The project's map settled the stack,
the style and the conventions, so nothing under [Choices](#choices) is asked again.

**What's asked:** at most 3 questions, only what the project's map and your message leave open:

- what the module is for, in a line or two;
- its interface: what it will expose to the rest of the project, and what it needs from the hub or
  from other modules;
- anything hard to undo that is the module's own, such as a datastore of its own or a pattern that
  breaks from the project's conventions. Each one gets an ADR in the module's `docs/adr/`.

**Where it goes:** the folder follows the project map's Where things live, laid out like an
existing module that the skeleton copies. Its tests go where the project keeps a module's tests
(`tests/<module>/`, say), and that path joins `owns` with the module's folder.

**The module's skeleton plan,** `<module>/docs/features/_scaffold/tasks.json`, in the same shape:

```json
{
  "slug": "_scaffold",
  "tasks": [
    { "id": "S1", "title": "Create the module's package, laid out like <existing module>", "layer": "scaffold", "deps": [],
      "acs": [], "dod": "the module imports", "files_hint": ["app/payments/"] },
    { "id": "S2", "title": "Add the module's smoke test", "layer": "scaffold", "deps": ["S1"],
      "acs": [], "dod": "the project's test command runs the module's suite green", "files_hint": ["tests/payments/"] },
    { "id": "S5", "title": "Write the module's CLAUDE.md", "layer": "scaffold", "deps": ["S1"],
      "acs": [], "dod": "CLAUDE.md holds only the module's rules, at most 80 lines", "files_hint": ["app/payments/CLAUDE.md"] }
  ]
}
```

- **S3** only when the project keeps migrations inside each module (the map's `### Migrations`):
  the module's empty first migration, in its own folder. Migrations kept at the project level →
  no S3, and the module's first stored data is a change at the project level.
- **No S4:** CI belongs to the project.
- **Every `files_hint` is inside `owns`.** No task touches the hub: wiring the module in is a
  change at the project level, which the handoff names (`/dh-rig:plan-feature wire-<module> --in /`).
- The ids keep their project-level meaning (S5 is always CLAUDE.md), so a gap in the numbering is
  expected.
