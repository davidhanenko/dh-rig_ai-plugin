---
status: Accepted
owner: "order-service team"
reviewers: []
updated_at: "12/06/2026"
area: "`src/refunds.js`, `src/payment-provider.js`, refunds"
---

# 0001: Send the payment provider an idempotency key per refund

- **Status:** Accepted
- **Date:** 12/06/2026
- **Deciders:** order-service team, with design-full

## Context

A refund request to the payment provider can fail in a way that hides the outcome: the provider
carries the refund out but its answer arrives after our 10 s limit. The operator or partner system
then retries a refund shown as failed (spec AC-12), and the money must not go out twice. Both the
refund request and every retry go through the same outside call, so the way a repeat is made safe
is seen by `src/refunds.js` and `src/payment-provider.js` and, through the provider, by every refund
ever made.

## Decision drivers

- Money is never returned twice, whatever is retried (spec AC-12, spec §2 goal 4).
- A retry after no answer must be safe without us learning the outcome first. This is the owner's
  choice over the spec §8 default for the question on late or missing answers, where a retry
  checks the outcome before any money is sent.
- Partner systems retry without contacting us (spec US-05, AC-17).

## Considered options

1. **An idempotency key per refund**: we make one key when the refund is recorded and send it with
   every call for that refund; the provider carries the refund out once however many times it
   gets the key.
2. **A check of our own refund id**: before each retry we ask the provider whether it has a refund
   carrying our refund id, and send again only if it has none.

## Decision outcome

**Chosen:** an idempotency key per refund. It makes a repeat safe without a look-up that can itself
fail or race with the first attempt, which is the case AC-12 describes; the owner chose it over the
check of our own refund id.

## Consequences

**Positive**
- A retry is one more call with the same key, so a timed-out refund that did go through is
  never paid twice.
- No status look-up call, so the provider interface is one call plus one confirmation.

**Negative**
- Safety now depends on the provider honouring the key, and for how long it remembers it; the
  provider's interface is not known yet (sad.md §11).
- Whether a refund the provider rejected can be sent again under the same key is not known
  either; if it cannot, a retry of a rejected refund needs a new key.

**Neutral**
- Switching to option 2 later means a new provider call and a change to every retry in
  `src/refunds.js`; the stored refunds keep their keys.

## Links

- Spec: `docs/features/refunds/spec.md`
- Design: `docs/features/refunds/sad.md` §4
- Related: ADR-0003
