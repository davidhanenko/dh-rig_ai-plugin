---
id: T10
title: "Work out an order's refunds, total refunded and refundable amount"
layer: "domain"
deps: ["T9"]
blocks: ["T11"]
acs: ["AC-08", "AC-16"]
files_hint: ["src/refunds.js", "test/refunds.test.js"]
context_budget: "M"
---

# T10 — Work out an order's refunds, total refunded and refundable amount

> **To the builder:** work from what is quoted here. When a quote isn't enough, is unclear, or
> disagrees with the code in front of you, open the named file and follow it. Don't invent the
> missing part.

## Place in the sequence

- **After:** T9 — Retry a failed refund with the same idempotency key · **Before:** T11 — Add the refund routes with API-key callers and partner scoping · **Wave:** 8.
- **Shares:** `src/refunds.js` with T7, T8, T9; `test/refunds.test.js` with T7, T8, T9, run one after another.

## Why (user story)

> **As an** operator
> **I want** to see every refund on an order and its refund state
> **So that** I know what has been returned and what can still be refunded
>
> — `spec.md §4, US-02, verbatim` · [spec.md](../spec.md)

> **As a** partner system
> **I want** to see the refund state of refunds on orders I placed, and retry the failed ones
> **So that** I can finish a refund and tell my customer where it stands without contacting you
>
> — `spec.md §4, US-05, verbatim` · [spec.md](../spec.md)

This task produces what operators and partner systems see of an order's refunds, with the operator-only fields kept off the partner view.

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

> ### F-04: Operator or partner system views an order's refunds (AC-08, AC-14, AC-15, AC-16)
> 3. Refunds reads the refunds of the order (`src/store.js`, found by order id) and works out the total
>    refunded (done refunds only) and the refundable amount.
> 4. Server answers an operator with each refund's amount, refund state, who asked, when and the
>    reason if one was given, plus the total refunded and the refundable amount (AC-08); it answers a
>    partner system with each refund's amount and refund state, the total refunded and the
>    refundable amount (AC-16).
>
> — `sad.md §6, F-04 steps 3–4, abridged` · [sad.md](../sad.md)

> - A partner system acts only on orders it placed; anything else is answered as if it did not exist
>   (AC-14).
>
> — `sad.md §8, Shared rules, verbatim` · [sad.md](../sad.md)

**Copy:** the functions of T7 to T9 in `src/refunds.js`.

## Data delta

| Column | Type | Constraints | Change |
|---|---|---|---|
| `refunds.*`, `orders.paid_cents`, `orders.refund_held_cents` | see T5 | | read only |

Total refunded = sum of done refunds; refundable = `paid_cents - refund_held_cents`; a never-paid order shows 0.

— `data-model.md, Derived, not stored, abridged` · [data-model.md](../data-model.md)

## API contract

- `listRefunds` (route in T11) → `{ orderId, paidCents, totalRefundedCents, refundableCents, refundedOrder, refunds[] }`. Operator refunds carry `reason`, `requestedBy`, `createdAt`; partner refunds only `id`, `orderId`, `amountCents`, `state`.

— `contracts/openapi.yaml, listRefunds, Refund, OrderRefunds, abridged` · [contracts/](../contracts/)

## Acceptance criteria

### AC-08

> **Given** an order with one or more refunds
>
> **When** an operator looks at the order
>
> **Then** the operator sees each refund's amount, refund state, who requested it, when, and the reason if one was given, plus the total refunded and the refundable amount
>
> — `spec.md §5, AC-08, verbatim` · [spec.md](../spec.md)

### AC-16

> **Given** a partner system placed an order that has refunds
>
> **When** it asks for that order through the outside API
>
> **Then** it sees each refund's amount and refund state, the total refunded and the refundable amount
>
> — `spec.md §5, AC-16, verbatim` · [spec.md](../spec.md)

## Checklist

- [ ] `viewOrderRefunds(orderId, audience)` with audience `operator` or `partner`: returns the shape above; an empty list when there are none — `src/refunds.js`
- [ ] Never include `holds_amount`, the provider key or the provider reference — `src/refunds.js`
- [ ] Tests: operator view has the extra fields, partner view does not; totals count done refunds only; refundable counts pending and held failed — `test/refunds.test.js`

## Edge cases

| Case | Behaviour |
|---|---|
| Order without refunds | empty list, total 0, refundable = paid amount |
| Order never paid | `paidCents` 0, refundable 0 |
| Pending refund | shows pending, does not count in the total refunded |

## Definition of Done

- [ ] the tests for AC-08 and AC-16 pass for both audiences and the partner view carries no `reason`, `requestedBy` or `createdAt`
- [ ] every rule quoted above still holds
- [ ] the repo's gate is clean (tests, lint, type check)
