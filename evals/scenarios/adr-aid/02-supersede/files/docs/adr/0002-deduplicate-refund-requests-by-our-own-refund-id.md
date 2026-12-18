---
status: Accepted
owner: "order-service team"
reviewers: []
updated_at: "11/05/2026"
area: "src/refunds.js, payment provider calls"
---

# 0002: Deduplicate refund requests by our own refund id

- **Status:** Accepted
- **Date:** 11/05/2026
- **Deciders:** order-service team

## Context

A refund sent twice to the payment provider would return the money twice.

## Decision drivers

- Money is never returned twice (spec AC-12)

## Considered options

1. **Our own refund id, checked before each provider call**: we look up the refund id and skip the call when it was sent already.
2. **The payment provider's idempotency keys**: each call carries a key the provider uses to drop repeats.

## Decision outcome

**Chosen:** Our own refund id, checked before each provider call. It needed nothing from the provider at the time.

## Consequences

**Positive**
- No dependency on a provider feature.

**Negative**
- A call that times out after the provider acted is still sent again.

**Neutral**
- Moving to idempotency keys later means storing a key per refund.

## Links

- Spec: none
- Design: none
