---
status: Accepted
owner: "order-service team"
reviewers: []
updated_at: "10/02/2026"
area: "src/orders.js"
---

# 0001: Keep money as integer cents

- **Status:** Accepted
- **Date:** 10/02/2026
- **Deciders:** order-service team

## Context

Order totals and discounts are computed in code; floats round wrongly.

## Decision drivers

- Totals must be exact (CLAUDE.md, Key invariants)

## Considered options

1. **Integer cents**: every amount is a whole number of cents.
2. **Decimal strings**: amounts as decimal strings parsed with a library.

## Decision outcome

**Chosen:** Integer cents. Exact and needs no library.

## Consequences

**Positive**
- Totals are exact.

**Negative**
- Every display divides by 100.

**Neutral**
- Switching later means migrating every amount column.

## Links

- Spec: none
- Design: none
