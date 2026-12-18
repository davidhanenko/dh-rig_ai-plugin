---
id: T3
title: "Move orders onto a SQL store and record the paid amount once"
layer: "infra"
deps: ["T1"]
blocks: ["T4", "T5", "T12"]
acs: ["AC-05"]
files_hint: ["src/store.js", "src/orders.js", "test/orders.test.js", "test/store.test.js", "package.json"]
context_budget: "M"
---

# T3 — Move orders onto a SQL store and record the paid amount once

> **To the builder:** work from what is quoted here. When a quote isn't enough, is unclear, or
> disagrees with the code in front of you, open the named file and follow it. Don't invent the
> missing part.

## Place in the sequence

- **After:** T1 — Apply the staged migrations for paid amount, held amount and refunds · **Before:** T4 — Move users onto the store with the partner role and API key lookup; T5 — Add the store steps that record a refund and hold a failed one again; T12 — Receive the provider callbacks for refunds and payments · **Wave:** 2.
- **Shares:** `src/store.js` with T4, T5; `test/store.test.js` with T5, run one after another.

## Why (user story)

> **As an** operator
> **I want** to refund a paid order, fully or partly
> **So that** the money is returned and the order shows it, without work in the payment provider's dashboard
>
> — `spec.md §4, US-01, verbatim` · [spec.md](../spec.md)

This task makes an order remember what was paid, so an order never paid can be recognised and blocked.

## Inlined context

> - `src/store.js`, new: the only part that touches the SQL database, for orders, users and refunds;
>   offers two steps that each read the refunds of an order by order id, check the refundable amount
>   and write in one transaction: record a new refund, and hold a failed refund again. Called by
>   `src/orders.js`, `src/users.js`, `src/refunds.js`. Nothing to copy: the modules keep state in
>   memory today (`src/orders.js:5`).
>
> — `sad.md §5, src/store.js, verbatim` · [sad.md](../sad.md)

> - `src/orders.js`, changes: adds the paid amount of an order (none until the payment provider has
>   confirmed a payment, which counts as never paid), records it once when F-05 says so, and reads and
>   writes through `src/store.js`. Called by `src/server.js` and `src/refunds.js`. Build like itself.
>
> — `sad.md §5, src/orders.js, verbatim` · [sad.md](../sad.md)

> **Chosen:** the SQL database behind one store module. It is the only option that keeps refunds
> across a restart and gives the check-and-record step a transaction to rely on; the schema is
> already how this repo stores data (`docs/architecture.md`, Migrations).
>
> — `docs/adr/0003-record-refunds-in-the-sql-database.md, Decision outcome, verbatim` · [ADR-0003](../../../adr/0003-record-refunds-in-the-sql-database.md)

> ### F-05: Payment provider confirms that an order was paid (no AC; it supplies the paid amount AC-04 and AC-05 rest on)
> Background flow, started by the provider's callback.
> 1. Payment provider calls us with the order id and the amount paid, in integer cents.
> 2. Payment provider part checks the callback is genuine.
>    - not genuine → rejected; no order changes
> 3. Orders finds the order (`src/store.js`, found by order id). An order that already has a paid
>    amount → it does nothing and answers that it is recorded, so a repeated callback changes
>    nothing.
>    - no such order → rejected; nothing is recorded
> 4. Orders records the paid amount once.
>    - it cannot be stored → the callback is answered as failed so the provider sends it again; we
>      retry nothing ourselves and the provider's number of re-sends is open (§11); after the last
>      failure the order still counts as never paid, so refund requests for it are blocked (AC-05)
>      until the provider's callback is sent again
> Not a flow: none; every acceptance criterion is in F-01 to F-04.
>
> — `sad.md §6, F-05, verbatim` · [sad.md](../sad.md)

> - Money is integer cents everywhere, amounts included; an amount that is not a whole number of
>   cents above zero is blocked (CLAUDE.md, AC-03).
>
> — `sad.md §8, Shared rules, verbatim` · [sad.md](../sad.md)

> - Orders are never deleted, and a refund is never deleted either: it only changes refund state
>   (CLAUDE.md, spec §2 goal 2).
>
> — `sad.md §8, Shared rules, verbatim` · [sad.md](../sad.md)

> - Domain functions throw an `Error` with a readable message and the server maps it
>   (`docs/architecture.md`, Errors).
>
> — `sad.md §8, Shared rules, verbatim` · [sad.md](../sad.md)

> - Tests use `node:test`, one file per module, state reset before each test
>   (`docs/architecture.md`, Tests).
>
> — `sad.md §8, Shared rules, verbatim` · [sad.md](../sad.md)

**Copy:** `src/orders.js:5` (state kept in memory, `_reset` at `src/orders.js:62`) and `test/orders.test.js:7`.

## Data delta

| Column | Type | Constraints | Change |
|---|---|---|---|
| `orders.paid_cents` | INTEGER | NULL, CHECK > 0 | written once by `recordPaid`, read |
| `orders.*` (existing) | | | read and written by the store instead of memory |

— `data-model.md, orders, abridged` · [data-model.md](../data-model.md)

## API contract

Internal: no API surface (the callback route that calls `recordPaid` is T12).

## Acceptance criteria

### AC-05

> **Given** an order that was never paid
>
> **When** an operator or a partner system requests a refund for it
>
> **Then** the system blocks it and says that only a paid order can be refunded
>
> — `spec.md §5, AC-05, verbatim` · [spec.md](../spec.md)

## Checklist

- [ ] Add `src/store.js`: opens the database (`node:sqlite`, path from `ORDER_DB`, default in memory), applies `migrations/*.up.sql` in order when it opens, reads and writes orders, offers `_reset` for tests — `src/store.js`
- [ ] Raise `engines.node` to a release where `node:sqlite` is available without a flag (22.13) — `package.json`
- [ ] Move `createOrder`, `getOrder`, `listOrders` onto the store; keep every existing export and test passing — `src/orders.js`
- [ ] Add `paidCents` (null until paid) to the order and `recordPaid(orderId, paidCents)`: whole cents above zero, throws otherwise; an order that already has a paid amount is left as it is and the call answers that it is recorded; an unknown order throws "not found" — `src/orders.js`
- [ ] Tests: paid once and a repeat changes nothing; an order never paid has `paidCents` null; bad amounts rejected; orders survive reopening the store — `test/orders.test.js`

## Edge cases

| Case | Behaviour |
|---|---|
| Repeated `recordPaid` | nothing changes, answers recorded |
| `paidCents` 0, negative, 12.5 or a string | throws "paidCents must be a whole number of cents greater than zero" |
| Unknown order | throws "not found" |
| Store cannot write | the error reaches the caller; the order still counts as never paid |

## Definition of Done

- [ ] a test shows an order is never paid until `recordPaid`, is paid once after it, and a repeat changes nothing (AC-05 relies on never-paid)
- [ ] every existing order test still passes on the store
- [ ] every rule quoted above still holds
- [ ] the repo's gate is clean (tests, lint, type check)
