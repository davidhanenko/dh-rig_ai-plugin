---
status: Accepted
owner: "order-service team"
reviewers: []
updated_at: "12/06/2026"
area: "`src/store.js`, `src/orders.js`, `src/users.js`, `src/refunds.js`, `migrations/`"
---

# 0003: Record refunds in the SQL database, checked and recorded in one step

- **Status:** Accepted
- **Date:** 12/06/2026
- **Deciders:** order-service team, with design-full

## Context

Orders and users live in memory today (`src/orders.js:5`) and are lost on a restart, though the SQL
schema exists (`migrations/0001_init.up.sql`). A refund is a record of money returned and must
survive a restart, and the refunded amount of an order is checked against every refund before
a new one is recorded. Two refunds asked for at the same moment must not both fit (spec AC-04b).

## Decision drivers

- Refund requests recorded 99.9% or more, including while the payment provider is down (spec §6).
- Never more than was paid, even for two simultaneous requests (spec AC-04, AC-04b).
- Orders are never deleted and a refunded order keeps its row (CLAUDE.md).
- Standard library only, no dependencies (CLAUDE.md).

## Considered options

1. **Keep refunds in memory like orders today**: simplest, but a restart loses every refund
   record and the refundable amount goes back to the full paid amount.
2. **The SQL database, behind one store module**: refunds, the paid amount of an order, orders
   and users are stored through `src/store.js`, which offers one step that checks the refundable
   amount and records the refund together.
3. **An append-only file with our own format**: survives a restart without a database, but the
   check and the record would have to be made safe against two requests by hand.

## Decision outcome

**Chosen:** the SQL database behind one store module. It is the only option that keeps refunds
across a restart and gives the check-and-record step a transaction to rely on; the schema is
already how this repo stores data (`docs/architecture.md`, Migrations).

## Consequences

**Positive**
- Refunds, paid amounts, orders and users survive a restart.
- The refundable-amount check and the new refund are one step, so AC-04b holds.

**Negative**
- Orders and users move from memory to the store, so their code and tests change too.
- The engine is not confirmed: the default in sad.md §11 is the standard library's built-in
  SQLite module, which needs a newer Node than the `>=18` the project declares, so `engines` would
  be raised (sad.md §2, exception pending).

**Neutral**
- Other stores can replace the SQL one behind `src/store.js` without touching the refund rules.

## Links

- Spec: `docs/features/refunds/spec.md`
- Design: `docs/features/refunds/sad.md` §4
- Related: ADR-0001
