---
id: T7
title: "Record a refund and ask the payment provider to carry it out"
layer: "domain"
deps: ["T5", "T6"]
blocks: ["T8"]
acs: ["AC-03", "AC-04", "AC-04b", "AC-05", "AC-06", "AC-07"]
files_hint: ["src/refunds.js", "test/refunds.test.js"]
context_budget: "M"
---

# T7 — Record a refund and ask the payment provider to carry it out

> **To the builder:** work from what is quoted here. When a quote isn't enough, is unclear, or
> disagrees with the code in front of you, open the named file and follow it. Don't invent the
> missing part.

## Place in the sequence

- **After:** T5 — Add the store steps that record a refund and hold a failed one again; T6 — Add the payment provider client with the 10 s limit and callback check · **Before:** T8 — Set a refund to done on the provider confirmation and mark a refunded order · **Wave:** 5.
- **Shares:** `src/refunds.js` with T8, T9, T10; `test/refunds.test.js` with T8, T9, T10, run one after another.

## Why (user story)

> **As an** operator
> **I want** to refund a paid order, fully or partly
> **So that** the money is returned and the order shows it, without work in the payment provider's dashboard
>
> — `spec.md §4, US-01, verbatim` · [spec.md](../spec.md)

This task is the refund request itself: validate, check what was paid, record, ask the provider, and show pending or failed.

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

> ### F-01: Operator or partner system requests a refund (AC-01, AC-02, AC-03, AC-04, AC-04b, AC-05, AC-06, AC-07, AC-13, AC-14, AC-15)
> 4. Refunds checks the amount.
>    - not a whole number of cents greater than zero → blocked with the message that it must be, and
>      nothing is recorded (AC-03)
> 5. Refunds checks the order has a paid amount.
>    - none → blocked with the message that only a paid order can be refunded (AC-05)
> 6. Refunds, in one step with nothing between the check and the recording, reads the refunds of the
>    order (found by order id), works out the refundable amount (paid amount minus the refunds that
>    are done, pending, or failed with an outcome not yet known), and records the new refund as
>    pending with its idempotency key, its request id, who asked and when.
>    - the same caller already sent this request id (refunds found by caller and request id) → the
>      first refund is returned unchanged, nothing new is recorded and nothing is sent to the
>      payment provider (spec §8 default, spec §6.1 abuse case on repeated requests)
>    - amount above the refundable amount → blocked with the message that a refund can never exceed
>      what was paid minus earlier refunds, with the refundable amount; when two requests arrive
>      together at most one is recorded and the other gets this answer (AC-04, AC-04b)
> 7. Payment provider part asks the provider to carry the refund out, with the refund's idempotency
>    key and the 10 s limit, and hands the outcome back to Refunds, which writes the refund's state
>    (found by the refund id recorded in step 6).
>    - provider down or rejects the refund → Refunds sets the refund to failed and releases its
>      amount because the outcome is known (AC-07)
>    - no answer in 10 s → Refunds sets the refund to failed and keeps its amount held because the
>      outcome is not known (AC-07, AC-12)
>    - provider accepts → the refund stays pending (AC-06)
> 8. Refunds answers the caller with the refund and its refund state (AC-01, AC-13).
>
> — `sad.md §6, F-01 steps 4–8, abridged` · [sad.md](../sad.md)

> - Money is integer cents everywhere, amounts included; an amount that is not a whole number of
>   cents above zero is blocked (CLAUDE.md, AC-03).
>
> — `sad.md §8, Shared rules, verbatim` · [sad.md](../sad.md)

> - Domain functions throw an `Error` with a readable message and the server maps it
>   (`docs/architecture.md`, Errors).
>
> — `sad.md §8, Shared rules, verbatim` · [sad.md](../sad.md)

> - The free-text reason stays with us and is never sent to the payment provider (spec §6.1).
>
> — `sad.md §8, Shared rules, verbatim` · [sad.md](../sad.md)

**Copy:** `src/orders.js:14` (domain function that throws a readable `Error`) and `src/orders.js:62` (`_reset`), tests like `test/orders.test.js:7`.

## Data delta

| Column | Type | Constraints | Change |
|---|---|---|---|
| `refunds.*` | see T5 | | written through the store, `state` pending then failed on a provider failure |
| `refunds.holds_amount` | INTEGER | 0 or 1 | set 0 when the outcome is known (down or rejected), stays 1 for no answer |

— `data-model.md, refunds, abridged` · [data-model.md](../data-model.md)

## API contract

- `createRefund` (route in T11) → the refund `{ id, orderId, amountCents, state, reason, requestedBy, createdAt }` · errors: "amount must be a whole number of cents greater than zero", "only a paid order can be refunded", "refunds can never exceed what was paid minus earlier refunds" (with `refundableCents`), "reason must be at most 500 characters" (open point).
- Fields this task handles: `amountCents`, `reason`, request key.

— `contracts/openapi.yaml, createRefund, abridged` · [contracts/](../contracts/)

## Acceptance criteria

### AC-03

> **Given** a paid order
>
> **When** an operator requests a refund with an amount that is missing, zero, negative or not a whole number of cents
>
> **Then** the system records no refund and tells the operator that the amount must be a whole number of cents greater than zero
>
> — `spec.md §5, AC-03, verbatim` · [spec.md](../spec.md)

### AC-04

> **Given** a paid order whose refundable amount is less than the amount asked for, where earlier refunds are those done, those pending and those failed whose outcome is not yet known
>
> **When** an operator or a partner system requests that refund
>
> **Then** the system blocks it, says that refunds can never exceed what was paid minus earlier refunds, and shows the refundable amount
>
> — `spec.md §5, AC-04, verbatim` · [spec.md](../spec.md)

### AC-04b

> **Given** a paid order
>
> **When** two refunds that together exceed its refundable amount are requested at the same moment
>
> **Then** at most one of them is recorded and the other is blocked for exceeding the refundable amount
>
> — `spec.md §5, AC-04b, verbatim` · [spec.md](../spec.md)

### AC-05

> **Given** an order that was never paid
>
> **When** an operator or a partner system requests a refund for it
>
> **Then** the system blocks it and says that only a paid order can be refunded
>
> — `spec.md §5, AC-05, verbatim` · [spec.md](../spec.md)

### AC-06

> **Given** a recorded refund that the payment provider has not yet confirmed and that has not failed
>
> **When** an operator or the partner system that placed the order looks at it
>
> **Then** it shows as pending, never as done, and the order is not marked as a refunded order on the strength of that refund
>
> — `spec.md §5, AC-06, verbatim` · [spec.md](../spec.md)

### AC-07

> **Given** the payment provider is down, rejects the refund or gives no answer within 10 seconds
>
> **When** an operator or a partner system requests a refund that is otherwise allowed
>
> **Then** the refund stays recorded against the order, shows as failed and can be retried
>
> — `spec.md §5, AC-07, verbatim` · [spec.md](../spec.md)

## Checklist

- [ ] `createRefund({orderId, amountCents, reason, requestedBy, requestKey})`: validate the amount (integer, above zero) and the reason (≤500), check the order has a paid amount, record through `store.recordRefund`, then `sendRefund` with key `refund-<id>` — `src/refunds.js`
- [ ] Map the outcome: accepted → stays pending (keep the provider reference); rejected or unreachable → failed and release the amount; no_answer → failed and keep the amount held — `src/refunds.js`
- [ ] A repeat (same caller, same request key) returns the first refund and sends nothing — `src/refunds.js`
- [ ] Errors carry `refundableCents` where the message says so; add `_reset` — `src/refunds.js`
- [ ] Tests with a fake provider that records calls: AC-03 values (missing, 0, -5, 12.5, "10"); never paid; over amount; two at once; provider down, rejecting, silent; accepted shows pending; repeat sends nothing — `test/refunds.test.js`

## Edge cases

| Case | Behaviour |
|---|---|
| Amount missing, 0, negative or 12.5 | throws the amount message; nothing recorded, nothing sent |
| Order never paid | throws "only a paid order can be refunded"; nothing sent |
| Provider down or rejects | refund recorded as failed, amount released |
| No answer in 10 s | refund recorded as failed, amount stays held |
| Reason over 500 characters | throws "reason must be at most 500 characters"; nothing recorded |
| Same caller sends the same request key twice | the first refund is returned, nothing new recorded or sent |

## Definition of Done

- [ ] the tests for AC-03, AC-04, AC-04b, AC-05, AC-06 and AC-07 pass with a fake provider
- [ ] a provider that fails the test when called is never called for a blocked request
- [ ] every rule quoted above still holds
- [ ] the repo's gate is clean (tests, lint, type check)
