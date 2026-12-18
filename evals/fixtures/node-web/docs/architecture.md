---
mode: current             # current (existing code) | greenfield-bootstrap (decided foundation, not built yet)
updated_at: "12/01/2026"
reflects_commit: ""       # the baseline commit; filled by init-proj on its next run
build_cmd: ""             # builds the repo
test_cmd: "npm test"      # runs the unit tests; build-full reads it
lint_cmd: ""              # runs the linter; build-full reads it
migration_tool: "plain SQL"   # e.g. "prisma migrate", "alembic"; "" with no datastore
frontend: "react"         # "" = no frontend; else the framework and UI kit, e.g. "react + tailwind"
---

# Architecture: order-service

> What the system is today.
> Written by `init-proj`, kept current by `docs-keeper`, read by the other skills instead of the code.

## Stack

- Language / runtime: Node.js ≥18, CommonJS (`package.json`)
- Frameworks: none; the standard library only (`node:http`, `node:test`) (`package.json`)

## C4: the system as it is

```mermaid
C4Container
    title Containers: order-service
    Person(customer, "Customer", "places and views their own orders")
    Person(operator, "Operator", "staff; can view any order")
    Container(api, "HTTP server", "node:http", "routes requests to the modules")
    Container(orders, "orders", "Node module", "creates orders, totals them in integer cents, applies discounts")
    Container(users, "users", "Node module", "users and their roles")
    ContainerDb(store, "SQL database", "plain SQL migrations", "users and orders tables")
    Rel(customer, api, "HTTP, x-user-id header")
    Rel(operator, api, "HTTP, x-user-id header")
    Rel(api, orders, "direct call")
    Rel(api, users, "direct call")
    Rel(orders, store, "planned; in memory today")
```

## Module inventory

| Module | Path | Layers | Wired at | What it does |
|---|---|---|---|---|
| orders | `src/orders.js` | domain | `src/server.js:4` | create, get and list orders; subtotal and total in integer cents; whole-percent discount |
| users | `src/users.js` | domain | `src/server.js:5` | users with a `customer` or `operator` role |
| api | `src/server.js` | transport | `src/server.js:55` | `node:http` routes for orders; caller from the `x-user-id` header |
| components | `src/components/` | ui | not wired yet | React components: `Button`, `Input`, `List`, `EmptyState` |

## Conventions

- **Wiring / registration:** modules are required directly by the server (`src/server.js:4`)
- **Errors:** domain functions throw `Error` with a readable message; the server maps it to 400 (`src/server.js:50`)
- **API:** plain JSON over `node:http`; caller identified by the `x-user-id` header, unknown caller → 401; no paging, no versioning (`src/server.js:27`)
- **IDs:** orders get an incrementing integer id; users have caller-chosen string ids (`src/orders.js:24`)
- **Tests:** `node:test` with `node:assert/strict`, one file per module under `test/`, state reset in `beforeEach` (`test/orders.test.js:7`)
- **Between modules:** direct calls (`src/server.js:36`)

### Migrations

Plain SQL files in `migrations/`, named `NNNN_<name>.up.sql` with a matching `NNNN_<name>.down.sql`
undo, applied in order by number (`migrations/0001_init.up.sql`). No generator.

## Datastores

| Store | Engine | Accessed via | Notes |
|---|---|---|---|
| SQL database | any SQL engine; schema in `migrations/` | not wired yet: the modules keep state in memory (`src/orders.js:5`) | tables `users`, `orders` |

## Frontend / UI foundation

- React function components in `src/components/`, one per file, `.jsx` (`src/components/Button.jsx:2`).
- No build step and no page wired yet; no UI kit, no design tokens; class names only (`src/components/Button.jsx:6`).
- Reusable: `Button` (primary/secondary, busy), `Input` (label + inline error), `List` (loading, error, empty), `EmptyState` (title, help, action).

## Where things live

- A new domain feature → a module in `src/`, like `orders` (`src/orders.js:1`), wired in the server (`src/server.js:4`).
- A new screen or component → a component in `src/components/`, like `List` (`src/components/List.jsx:4`).

## Constraints and known debt

- Money is integer cents: no float amounts anywhere (`src/orders.js:3`).
- Orders are never deleted: there is no delete path, and new work keeps it that way (`src/orders.js:3`).
- `migrations/0001_*` is applied in production and never edited: add a new numbered migration.
- The modules keep state in memory; the SQL schema is not wired yet (`src/orders.js:5`).

## Reconciliation

Created by init-proj; no earlier doc.
