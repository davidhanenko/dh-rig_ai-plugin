---
status: Draft
owner: "<git user>"
reviewers: []
updated_at: "<MM/DD/YYYY>"
---

# API contract — <slug>

<!-- instruction: for code the app calls directly (server actions, tRPC procedures, GraphQL
resolvers), CLI commands and library functions. An HTTP API called from outside the app uses
openapi.yaml instead. One sentence on why this API exists, from spec §1. -->

<why this API exists>

## How it's called

<!-- instruction: the repo's habits this contract copies, each with the file:line it was copied
from. Write "None" in a line that has nothing. -->

- **Kind:** <server actions / tRPC / GraphQL / CLI / library>, in `<path>` (like `<file:line>`).
- **Auth:** <how the caller is known, and which operations are open to anyone>.
- **Errors:** <the repo's error shape, and where its codes are defined> (`<file:line>`).
- **Paging:** <the repo's style, or None>.
- **Breaks from the repo's habits:** <what and why, or None>.

## Shared shapes

<!-- instruction: a shape used by more than one operation, written once. Field rules as in the
operations below. -->

### `<Shape>`

| Field | Type | Rules | From |
|---|---|---|---|
| `<field>` | <type> | <required, max 200, one of a/b, nullable> | `data-model.md` `<entity>.<col>` |

## Operations

<!-- instruction: one block per operation, in the order of the user stories. "From" is the
column it comes from (`data-model.md` or the existing schema, e.g. `prisma/schema.prisma`
`<Model>.<field>`), or what a response-only field is computed from. Each error comes from a
failure step in sad.md §6 or an AC; a code the repo doesn't define yet is marked new. -->

### `<operationName>`

**Serves:** US-NN · AC-NN, AC-NN. **Who can call it:** <signed-in user / anyone / admin>.
**Repeats:** <how a retried call is recognised, or "not retried">.

**Input**

| Field | Type | Rules | From |
|---|---|---|---|
| `<field>` | <type> | <rules> | <source> |

**Output:** <the shape, or `<Shape>`>.

**Errors**

| Code | When | From |
|---|---|---|
| `<code in the repo's style>` | <the case> | sad.md §6 <flow> step N / AC-NN (new) |

**Example:** input `{ "<field>": "Test <thing>" }` → output `{ … }`; error `{ … }`.

## Open points

- <question>, owner <skill or person>, due <when>.
