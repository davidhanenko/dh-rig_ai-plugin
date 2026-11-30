# Empty-repo foundation

What init-proj's steps 7–8 use on an empty repo: the choices and their defaults, the ADRs they
produce, and the scaffold plan handed to scaffold-proj.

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
