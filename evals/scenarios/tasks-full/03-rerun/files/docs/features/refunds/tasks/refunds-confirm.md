---
id: T8
title: "Set a refund to done on the provider confirmation and mark a refunded order"
layer: "domain"
deps: ["T7"]
blocks: ["T9", "T12"]
acs: ["AC-01", "AC-02", "AC-06"]
files_hint: ["src/refunds.js", "test/refunds.test.js"]
context_budget: "M"
---

# T8 — Set a refund to done on the provider confirmation and mark a refunded order

> **To the builder:** work from what is quoted here. When a quote isn't enough, is unclear, or
> disagrees with the code in front of you, open the named file and follow it. Don't invent the
> missing part.

## Place in the sequence

- **After:** T7 — Record a refund and ask the payment provider to carry it out · **Before:** T9 — Retry a failed refund with the same idempotency key; T12 — Receive the provider callbacks for refunds and payments · **Wave:** 6.
- **Shares:** `src/refunds.js` with T7, T9, T10; `test/refunds.test.js` with T7, T9, T10, run one after another.

## Why (user story)

> **As an** operator
> **I want** to refund a paid order, fully or partly
> **So that** the money is returned and the order shows it, without work in the payment provider's dashboard
>
> — `spec.md §4, US-01, verbatim` · [spec.md](../spec.md)

This task makes a refund done only when the provider confirms, and marks the order refunded when the whole paid amount is done.

## Inlined context

> - `src/refunds.js`, new: owns every refund (amount, refund state, whether it still holds its
>   amount, idempotency key, the caller's request id, who asked, when, the reason), the refundable
>   amount, and the refunded mark of an order, which is derived from its done refunds and never stored
>   on the order. The only part that writes refunds, including their state after a call to the
>   provider. Called by `src/server.js`. Calls `src/orders.js`, `src/store.js`,
>   `src/payment-provider.js`. Build like `src/orders.js` (domain functions that throw a readable
>   `Error`, `_reset` for tests).
>
> — `sad.md §5, src/refunds.js, verbatim` · [sad.md](../sad.md)

> ### F-02: Payment provider confirms a refund (AC-01, AC-02, AC-06, AC-12)
> Background flow, started by the provider's callback.
> 1. Payment provider calls us with the confirmation of a refund and its idempotency key.
> 2. Payment provider part checks the callback is genuine.
>    - not genuine → rejected; no refund changes
> 3. Refunds finds the refund (`src/store.js`, found by idempotency key). A refund already done → it
>    does nothing and answers that it is done, so a repeated callback changes nothing.
>    - no refund has that key → rejected; no refund changes
> 4. Refunds sets the refund to done, from pending or from failed, and it holds its amount for good.
>    When the done refunds of the order add up to its paid amount, the order shows as a refunded
>    order (AC-01, AC-02, AC-12).
>    - the refund cannot be stored → the callback is answered as failed so the provider sends it
>      again; we retry nothing ourselves and the number of times the provider sends again is open
>      (§11); after the last failure a refund that was pending stays pending and shows as pending
>      to every operator and partner system that looks at it (AC-06); a refund that was failed for
>      no answer stays failed and keeps holding its amount, and an operator or partner system can
>      retry it (F-03), where the same idempotency key makes the provider return the first result
>      (AC-12)
>
> — `sad.md §6, F-02, verbatim` · [sad.md](../sad.md)

> - Orders are never deleted, and a refund is never deleted either: it only changes refund state
>   (CLAUDE.md, spec §2 goal 2).
>
> — `sad.md §8, Shared rules, verbatim` · [sad.md](../sad.md)

> - Domain functions throw an `Error` with a readable message and the server maps it
>   (`docs/architecture.md`, Errors).
>
> — `sad.md §8, Shared rules, verbatim` · [sad.md](../sad.md)

> **Chosen:** an idempotency key per refund. It makes a repeat safe without a look-up that can itself
> fail or race with the first attempt, which is the case AC-12 describes; the owner chose it over the
> check of our own refund id.
>
> — `docs/adr/0001-send-the-payment-provider-an-idempotency-key-per-refund.md, Decision outcome, verbatim` · [ADR-0001](../../../adr/0001-send-the-payment-provider-an-idempotency-key-per-refund.md)

**Copy:** the functions of T7 in `src/refunds.js` (`createRefund`).

## Data delta

| Column | Type | Constraints | Change |
|---|---|---|---|
| `refunds.state` | TEXT | CHECK pending/done/failed | changed to `done` from pending or failed |
| `refunds.holds_amount` | INTEGER | 0 or 1 | set 1 for good on done |

Refunded order = `paid_cents` not NULL and total of done refunds equals `paid_cents`; not stored.

— `data-model.md, refunds / Derived, not stored, abridged` · [data-model.md](../data-model.md)

## API contract

- `refund.confirmed` { `idempotencyKey` } (route in T12): found by the provider key `refund-<id>`.
- Answers: done, not found, could not store.

— `events.md, refund.confirmed, abridged` · [contracts/](../contracts/)

## Acceptance criteria

### AC-01

> **Given** a paid order with no earlier refunds
>
> **When** an operator refunds its whole paid amount, with or without a reason
>
> **Then** the system records the refund against the order, asks the payment provider to carry it out and shows the operator its refund state; once the payment provider confirms, the refund shows as done and the order stays on record, marked as a refunded order
>
> — `spec.md §5, AC-01, verbatim` · [spec.md](../spec.md)

### AC-02

> **Given** a paid order with a refundable amount
>
> **When** an operator refunds only part of that amount and the payment provider confirms
>
> **Then** the refund shows as done, the order shows the amount refunded and the refundable amount that remains, and it is not marked as a refunded order
>
> — `spec.md §5, AC-02, verbatim` · [spec.md](../spec.md)

### AC-06

> **Given** a recorded refund that the payment provider has not yet confirmed and that has not failed
>
> **When** an operator or the partner system that placed the order looks at it
>
> **Then** it shows as pending, never as done, and the order is not marked as a refunded order on the strength of that refund
>
> — `spec.md §5, AC-06, verbatim` · [spec.md](../spec.md)

## Checklist

- [ ] `confirmRefund(idempotencyKey)`: find the refund by provider key; none → throws "not found"; already done → return it unchanged; else set done and holding — `src/refunds.js`
- [ ] `isRefundedOrder(orderId)`: derived from done refunds equal to the paid amount, never stored; a pending refund never counts — `src/refunds.js`
- [ ] Tests: pending → done; failed (no answer) → done; a repeated confirm changes nothing; partial refund leaves the order not refunded; full refund marks it; a pending full refund does not — `test/refunds.test.js`

## Edge cases

| Case | Behaviour |
|---|---|
| Unknown key | throws "not found"; no refund changes |
| Repeated confirmation | nothing changes, answers done |
| Store cannot write | the error reaches the route, which answers 500 so the provider sends again; a pending refund stays pending |
| Partial refund done | order not marked refunded; remaining refundable amount unchanged by it |

## Definition of Done

- [ ] the tests for AC-01, AC-02 and AC-06 pass: pending until confirmed, done after, refunded mark only when done refunds equal the paid amount
- [ ] every rule quoted above still holds
- [ ] the repo's gate is clean (tests, lint, type check)
