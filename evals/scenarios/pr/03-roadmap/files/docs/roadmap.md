---
updated_at: "12/01/2026"
---

# Roadmap: order-service

The idea broken into steps, written by `/dh-rig:roadmap-proj`. Run it again to update. A
decomposition, not a promise: no dates outside Shipped and no scores; the order is the priority,
and each step's solution lives in its spec.

## Destination

Operators settle a problem with an order without leaving the order tools.

## Steps

| # | Step | Source | Size | Status |
|---|---|---|:---:|---|
| 1 | Operators take a fixed amount off an order → [order-discount](features/order-discount/) | owner request, 11/28/2026 | S | building |
| 2 | Operators see why an order was discounted | owner request, 11/28/2026 | S | idea |

## Not yet specified

None.

## Out of scope

- Customer coupons: support gives goodwill discounts by hand.

## Open decisions

None.

## Decisions so far

- Amounts are integer cents, like every amount in the service → [`CLAUDE.md`](../CLAUDE.md)

## Dependency graph

```mermaid
flowchart LR
  s1["1 · fixed discount"] -->|the discount it explains| s2["2 · discount reason"]
```

## Execution path

- Wave 1: 1
- Wave 2: 2
