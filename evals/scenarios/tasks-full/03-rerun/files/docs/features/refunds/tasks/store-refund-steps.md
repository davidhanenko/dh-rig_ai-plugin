---
id: T5
title: "Add the store steps that record a refund and hold a failed one again"
layer: "infra"
deps: ["T3", "T4"]
blocks: ["T7"]
acs: ["AC-04", "AC-04b", "AC-10"]
files_hint: ["src/store.js", "test/store.test.js"]
context_budget: "M"
---

# T5 — Add the store steps that record a refund and hold a failed one again

> **To the builder:** work from what is quoted here. When a quote isn't enough, is unclear, or
> disagrees with the code in front of you, open the named file and follow it. Don't invent the
> missing part.

## Place in the sequence

- **After:** T3 — Move orders onto a SQL store and record the paid amount once; T4 — Move users onto the store with the partner role and API key lookup · **Before:** T7 — Record a refund and ask the payment provider to carry it out · **Wave:** 4.
- **Shares:** `src/store.js` with T3, T4; `test/store.test.js` with T3, run one after another.

## Why (user story)

> **As an** operator
> **I want** to refund a paid order, fully or partly
> **So that** the money is returned and the order shows it, without work in the payment provider's dashboard
>
> — `spec.md §4, US-01, verbatim` · [spec.md](../spec.md)

> **As an** operator
> **I want** to retry a failed refund
> **So that** a payment provider failure doesn't send me back to refunding by hand
>
> — `spec.md §4, US-03, verbatim` · [spec.md](../spec.md)

This task is the one step that checks the refundable amount and writes, so no two requests can exceed what was paid, and a retry is checked the same way.

## Inlined context

> - `src/store.js`, new: the only part that touches the SQL database, for orders, users and refunds;
>   offers two steps that each read the refunds of an order by order id, check the refundable amount
>   and write in one transaction: record a new refund, and hold a failed refund again. Called by
>   `src/orders.js`, `src/users.js`, `src/refunds.js`. Nothing to copy: the modules keep state in
>   memory today (`src/orders.js:5`).
>
> — `sad.md §5, src/store.js, verbatim` · [sad.md](../sad.md)

> - A refund holds its amount from the moment it is recorded until its outcome is known, and the
>   check against the refundable amount and the recording of the refund are one step with nothing
>   between them (why: goal 1, AC-04b). Inline; the storage it relies on is in ADR-0003.
>
> — `sad.md §4, key choice, verbatim` · [sad.md](../sad.md)

> **Chosen:** the SQL database behind one store module. It is the only option that keeps refunds
> across a restart and gives the check-and-record step a transaction to rely on; the schema is
> already how this repo stores data (`docs/architecture.md`, Migrations).
>
> — `docs/adr/0003-record-refunds-in-the-sql-database.md, Decision outcome, verbatim` · [ADR-0003](../../../adr/0003-record-refunds-in-the-sql-database.md)

> ### F-01: Operator or partner system requests a refund (AC-01, AC-02, AC-03, AC-04, AC-04b, AC-05, AC-06, AC-07, AC-13, AC-14, AC-15)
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
>
> — `sad.md §6, F-01 steps 6–6, abridged` · [sad.md](../sad.md)

> ### F-03: Operator or partner system retries a failed refund (AC-09, AC-10, AC-11, AC-12, AC-14, AC-15, AC-17)
> 4. Refunds, through the store's step that holds a failed refund again, reads the refunds of the
>    order (found by order id), checks that a failed refund which no longer holds its amount still
>    fits the refundable amount, counting every other refund, and holds its amount again as pending,
>    all in one transaction. A failed refund that still holds its amount is set back to pending
>    without a new check.
>    - amount no longer fits → blocked with the message that a refund can never exceed what was paid
>      minus earlier refunds, with the refundable amount (AC-10)
>
> — `sad.md §6, F-03 steps 4–4, abridged` · [sad.md](../sad.md)

> - Orders are never deleted, and a refund is never deleted either: it only changes refund state
>   (CLAUDE.md, spec §2 goal 2).
>
> — `sad.md §8, Shared rules, verbatim` · [sad.md](../sad.md)

> - Money is integer cents everywhere, amounts included; an amount that is not a whole number of
>   cents above zero is blocked (CLAUDE.md, AC-03).
>
> — `sad.md §8, Shared rules, verbatim` · [sad.md](../sad.md)

**Copy:** nothing close yet (the repo has no database code before T3); the conditional UPDATE is written in `docs/features/refunds/migrations/02_add_orders_refund_held_cents/NNNN_add_orders_refund_held_cents.up.sql:3`.

## Data delta

| Column | Type | Constraints | Change |
|---|---|---|---|
| `orders.refund_held_cents` | INTEGER | NOT NULL, CHECK ≤ `paid_cents` | changed in the same transaction as every refund write |
| `refunds.amount_cents`, `state`, `holds_amount`, `reason`, `requested_by`, `idempotency_key`, `provider_ref`, `created_at` | see data-model | | written and read |

Refundable amount = `paid_cents - refund_held_cents`. Moving a refund between holding and not holding changes the counter in the same transaction. Total refunded = sum of `amount_cents` of `done` refunds.

— `data-model.md, refunds / orders / Why a counter on orders, abridged` · [data-model.md](../data-model.md)

## API contract

Internal: no API surface.

## Acceptance criteria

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

### AC-10

> **Given** a failed refund that holds no amount because its outcome is known, and whose amount no longer fits within the order's refundable amount because of later refunds
>
> **When** an operator retries it
>
> **Then** the system blocks the retry and says that refunds can never exceed what was paid minus earlier refunds
>
> — `spec.md §5, AC-10, verbatim` · [spec.md](../spec.md)

## Checklist

- [ ] `recordRefund({orderId, amountCents, reason, requestedBy, requestKey})`: in one transaction run the conditional UPDATE on `orders` (0 rows = blocked) and INSERT the refund as pending, holding; return the refundable amount with the block — `src/store.js`
- [ ] When `(requestedBy, requestKey)` already exists, return that refund with a flag `repeat: true` and write nothing — `src/store.js`
- [ ] `holdAgain(orderId, refundId)`: in one transaction, if the failed refund holds, set it pending; if it does not hold, run the same conditional UPDATE for its amount, then set it holding and pending; blocked → no change — `src/store.js`
- [ ] Reads: refunds of an order, one refund by id within an order, one refund by provider key (`refund-<id>`, computed, no column: open point for `data-model-full`), `setState(refundId, state, holds)` that releases or keeps the held amount in the same transaction — `src/store.js`
- [ ] Tests: two requests exceeding the amount, only one recorded (run both without awaiting in between); a repeat request; a retry that fits and one that no longer fits — `test/store.test.js`

## Edge cases

| Case | Behaviour |
|---|---|
| Amount above refundable | nothing written; the answer carries the refundable amount |
| Order never paid (`paid_cents` NULL) | blocked; the UPDATE matches 0 rows |
| Two simultaneous requests | at most one recorded; the other is blocked |
| Transaction fails midway | nothing is written (rolled back) |

## Definition of Done

- [ ] a test records two refunds that together exceed the refundable amount and only one is recorded (AC-04b)
- [ ] a test blocks an over-amount record and an over-amount hold-again, each returning the refundable amount (AC-04, AC-10)
- [ ] every rule quoted above still holds
- [ ] the repo's gate is clean (tests, lint, type check)
