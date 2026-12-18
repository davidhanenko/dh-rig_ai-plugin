---
mode: greenfield-bootstrap   # current (existing code) | greenfield-bootstrap (decided foundation, not built yet)
updated_at: "11/28/2026"
reflects_commit: ""
build_cmd: "node --check bin/tally.js"   # builds the repo
test_cmd: "npm test"            # runs the unit tests; build-full reads it
lint_cmd: ""              # no linter: decided, see Constraints
migration_tool: ""        # no datastore
frontend: ""              # no frontend
---

# Architecture: tally

> The foundation decided for tally, not built yet (`mode: greenfield-bootstrap`).
> Written by `init-proj`, kept current by `docs-keeper`, read by the other skills instead of the code.

## Stack

- Language / runtime: Node.js 20+, CommonJS, no dependencies ([ADR-0001](adr/0001-node-cli-no-dependencies.md))
- Frameworks: none; `node:test` for tests, `node:fs` for files

## C4: the system as it is

```mermaid
C4Container
    title Containers: tally
    Person(user, "User", "runs tally in a terminal")
    Container(cli, "tally CLI", "Node.js", "parses arguments, prints the counts")
    Container(count, "count", "Node module", "counts words, lines and characters in a text")
    Rel(user, cli, "shell command: tally <file>...")
    Rel(cli, count, "direct call")
```

## Module inventory

| Module | Path | Layers | Wired at | What it does |
|---|---|---|---|---|
| cli | `bin/tally.js` | entry | (new) | reads the files named on the command line, prints one line per file |
| count | `src/count.js` | domain | (new) | pure functions: words, lines and characters of a string |

## Conventions

- **Wiring / registration:** `bin/tally.js` requires `src/count.js` directly (decided)
- **Errors:** a missing or unreadable file prints `tally: <file>: <reason>` to stderr and exits 1 (decided)
- **API:** a CLI: `tally <file>...`; `--help` prints usage and exits 0 (decided)
- **IDs:** none
- **Tests:** `node:test` with `node:assert/strict`, files `test/*.test.js` (decided)
- **Between modules:** direct calls (decided)

### Migrations

None.

## Datastores

None.

## Frontend / UI foundation

None: no frontend.

## Where things live

- A new count → a function in `src/count.js`, tested in `test/count.test.js`.
- A new screen or component → none: no frontend.

## Constraints and known debt

- No dependencies: only Node's standard library ([ADR-0001](adr/0001-node-cli-no-dependencies.md)).
- No linter for now: `node --check` is the build step.

## Reconciliation

Created by init-proj; no earlier doc.
