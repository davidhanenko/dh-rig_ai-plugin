---
status: Accepted
owner: "order-service team"
reviewers: []
updated_at: "10/20/2026"
area: "src/orders.js, migrations/"
---

# 0003: Never delete orders

- **Status:** Accepted
- **Date:** 10/20/2026
- **Deciders:** order-service team

## Context

Orders are needed for accounting after they are cancelled.

## Decision drivers

- Accounting needs every order (owner)

## Considered options

1. **Keep every order, marked by status**: a cancelled order keeps its row.
2. **Delete and archive**: move deleted orders to an archive table.

## Decision outcome

**Chosen:** Keep every order, marked by status. One table, nothing to restore.

## Consequences

**Positive**
- History is always there.

**Negative**
- The orders table only grows.

**Neutral**
- An archive can still be added later.

## Links

- Spec: none
- Design: none
