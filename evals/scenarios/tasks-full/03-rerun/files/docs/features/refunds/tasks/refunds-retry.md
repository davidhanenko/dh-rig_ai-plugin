---
id: T9
title: "Retry a failed refund with the same idempotency key"
layer: "domain"
deps: ["T8"]
blocks: ["T10"]
acs: ["AC-09", "AC-10", "AC-11", "AC-12"]
files_hint: ["src/refunds.js", "test/refunds.test.js"]
context_budget: "M"
---

# T9 — Retry a failed refund with the same idempotency key

> **To the builder:** work from what is quoted here. When a quote isn't enough, is unclear, or
> disagrees with the code in front of you, open the named file and follow it. Don't invent the
> missing part.

## Place in the sequence

- **After:** T8 — Set a refund to done on the provider confirmation and mark a refunded order · **Before:** T10 — Work out an order's refunds, total refunded and refundable amount · **Wave:** 7.
- **Shares:** `src/refunds.js` with T7, T8, T10; `test/refunds.test.js` with T7, T8, T10, run one after another.

## Why (user story)

> **As an** operator
> **I want** to retry a failed refund
> **So that** a payment provider failure doesn't send me back to refunding by hand
>
> — `spec.md §4, US-03, verbatim` · [spec.md](../spec.md)

This task is the retry: only a failed refund, only within the refundable amount, and the same key so the provider never returns the money twice.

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

> ### F-03: Operator or partner system retries a failed refund (AC-09, AC-10, AC-11, AC-12, AC-14, AC-15, AC-17)
> 3. Refunds finds the refund (`src/store.js`, found by refund id within the order).
>    - no such refund on that order → answered as if the refund did not exist (AC-14)
>    - the refund is pending or done → blocked with the message that only a failed refund can be
>      retried (AC-11)
> 4. Refunds, through the store's step that holds a failed refund again, reads the refunds of the
>    order (found by order id), checks that a failed refund which no longer holds its amount still
>    fits the refundable amount, counting every other refund, and holds its amount again as pending,
>    all in one transaction. A failed refund that still holds its amount is set back to pending
>    without a new check.
>    - amount no longer fits → blocked with the message that a refund can never exceed what was paid
>      minus earlier refunds, with the refundable amount (AC-10)
> 5. Payment provider part asks the provider again, with the same idempotency key and the 10 s limit,
>    so the provider returns the money once even if the first attempt was carried out (AC-12).
>    - provider down, rejects, or no answer in 10 s → refund set to failed as in F-01 step 7 (AC-09)
> 6. Refunds answers the caller with the refund and its refund state (AC-09, AC-17); when the
>    provider confirms, F-02 sets it to done.
>
> — `sad.md §6, F-03 steps 3–6, abridged` · [sad.md](../sad.md)

> **Chosen:** an idempotency key per refund. It makes a repeat safe without a look-up that can itself
> fail or race with the first attempt, which is the case AC-12 describes; the owner chose it over the
> check of our own refund id.
>
> — `docs/adr/0001-send-the-payment-provider-an-idempotency-key-per-refund.md, Decision outcome, verbatim` · [ADR-0001](../../../adr/0001-send-the-payment-provider-an-idempotency-key-per-refund.md)

> - A refund gets its idempotency key when it is recorded and every call to the provider for that
>   refund carries it (ADR-0001).
>
> — `sad.md §8, Shared rules, verbatim` · [sad.md](../sad.md)

> - Domain functions throw an `Error` with a readable message and the server maps it
>   (`docs/architecture.md`, Errors).
>
> — `sad.md §8, Shared rules, verbatim` · [sad.md](../sad.md)

**Copy:** `createRefund` and `confirmRefund` in `src/refunds.js` (T7, T8).

## Data delta

| Column | Type | Constraints | Change |
|---|---|---|---|
| `refunds.state` | TEXT | CHECK | failed → pending → failed or (by T8) done |
| `refunds.holds_amount` | INTEGER | 0 or 1 | 0 → 1 through `store.holdAgain` |

— `data-model.md, refunds, abridged` · [data-model.md](../data-model.md)

## API contract

- `retryRefund` (route in T11) → the refund · errors: "only a failed refund can be retried", "refunds can never exceed what was paid minus earlier refunds" (with `refundableCents`), "not found".

— `contracts/openapi.yaml, retryRefund, abridged` · [contracts/](../contracts/)

## Acceptance criteria

### AC-09

> **Given** a failed refund that still fits within the order's refundable amount
>
> **When** an operator retries it
>
> **Then** the system asks the payment provider again for the same refund, shows it as pending, and shows it as done once the payment provider confirms
>
> — `spec.md §5, AC-09, verbatim` · [spec.md](../spec.md)

### AC-10

> **Given** a failed refund that holds no amount because its outcome is known, and whose amount no longer fits within the order's refundable amount because of later refunds
>
> **When** an operator retries it
>
> **Then** the system blocks the retry and says that refunds can never exceed what was paid minus earlier refunds
>
> — `spec.md §5, AC-10, verbatim` · [spec.md](../spec.md)

### AC-11

> **Given** a refund that is pending or done
>
> **When** an operator retries it
>
> **Then** the system blocks the retry and says that only a failed refund can be retried
>
> — `spec.md §5, AC-11, verbatim` · [spec.md](../spec.md)

### AC-12

> **Given** a refund shown as failed because the payment provider gave no answer in time, although the payment provider did carry it out
>
> **When** an operator retries it
>
> **Then** the money is not returned a second time, and the refund shows as done once the payment provider confirms the first attempt
>
> — `spec.md §5, AC-12, verbatim` · [spec.md](../spec.md)

## Checklist

- [ ] `retryRefund(orderId, refundId)`: find the refund within the order (none → "not found"); pending or done → throws "only a failed refund can be retried" — `src/refunds.js`
- [ ] Call `store.holdAgain`; blocked → throws the exceeds message with `refundableCents` — `src/refunds.js`
- [ ] Call `sendRefund` with the same key `refund-<id>`; set failed again as in T7 if the provider fails; return the refund — `src/refunds.js`
- [ ] Tests: failed that fits goes pending; failed with no hold that no longer fits is blocked; pending and done blocked; a no-answer failure retried sends the same key and the fake provider returns the money once — `test/refunds.test.js`

## Edge cases

| Case | Behaviour |
|---|---|
| Refund pending or done | throws "only a failed refund can be retried"; nothing sent |
| Failed, released, and a later refund took the room | throws the exceeds message with the refundable amount; nothing sent |
| Failed for no answer but the provider carried it out | the same key makes the provider return the first result; one return of money |
| Provider fails again | refund set to failed again |
| Refund not on that order | throws "not found" |

## Definition of Done

- [ ] the tests for AC-09, AC-10, AC-11 and AC-12 pass; the fake provider counts one return of money for a retried no-answer refund
- [ ] every rule quoted above still holds
- [ ] the repo's gate is clean (tests, lint, type check)
