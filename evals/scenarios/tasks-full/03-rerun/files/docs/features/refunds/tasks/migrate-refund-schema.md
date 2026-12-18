---
id: T1
title: "Apply the staged migrations for paid amount, held amount and refunds"
layer: "migration"
deps: []
blocks: ["T2", "T3"]
acs: ["AC-04b"]
files_hint: ["docs/features/refunds/migrations/01_add_orders_paid_cents", "docs/features/refunds/migrations/02_add_orders_refund_held_cents", "docs/features/refunds/migrations/03_create_refunds", "migrations/"]
context_budget: "M"
---

# T1 — Apply the staged migrations for paid amount, held amount and refunds

> **To the builder:** work from what is quoted here. When a quote isn't enough, is unclear, or
> disagrees with the code in front of you, open the named file and follow it. Don't invent the
> missing part.

## Place in the sequence

- **After:** nothing · **Before:** T2 — Add a migration for the partner role and the API key hash on users; T3 — Move orders onto a SQL store and record the paid amount once · **Wave:** 1.
- **Shares:** nothing.

## Why (user story)

> **As an** operator
> **I want** to refund a paid order, fully or partly
> **So that** the money is returned and the order shows it, without work in the payment provider's dashboard
>
> — `spec.md §4, US-01, verbatim` · [spec.md](../spec.md)

This task puts the storage in place that lets the refunded total stay within what was paid, even for two simultaneous requests.

## Inlined context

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

> - Orders are never deleted, and a refund is never deleted either: it only changes refund state
>   (CLAUDE.md, spec §2 goal 2).
>
> — `sad.md §8, Shared rules, verbatim` · [sad.md](../sad.md)

**Copy:** the migration pair `migrations/0001_init.up.sql:1` and `migrations/0001_init.down.sql`.

## Data delta

| Column | Type | Constraints | Change |
|---|---|---|---|
| `orders.paid_cents` | INTEGER | NULL, CHECK `paid_cents IS NULL OR paid_cents > 0` | added |
| `orders.refund_held_cents` | INTEGER | NOT NULL DEFAULT 0, CHECK `refund_held_cents >= 0 AND refund_held_cents <= COALESCE(paid_cents, 0)` | added |
| `refunds.*` | table | PK `id`; FK `order_id` → `orders(id)`; CHECK `amount_cents > 0`; CHECK `state IN ('pending','done','failed')`; CHECK `state = 'failed' OR holds_amount = 1`; CHECK `length(reason) <= 500` | new table |
| index `refunds_order_id_idx` | `refunds(order_id)` | lists an order's refunds | added |
| index `refunds_requested_by_idempotency_key_uq` | UNIQUE `refunds(requested_by, idempotency_key)` | a repeat of one request is recorded once | added |

— `data-model.md, orders / refunds / Indexes, abridged` · [data-model.md](../data-model.md)

## API contract

Internal: no API surface.

## Acceptance criteria

### AC-04b

> **Given** a paid order
>
> **When** two refunds that together exceed its refundable amount are requested at the same moment
>
> **Then** at most one of them is recorded and the other is blocked for exceeding the refundable amount
>
> — `spec.md §5, AC-04b, verbatim` · [spec.md](../spec.md)

## Checklist

- [ ] Copy each staged pair into `migrations/` under the next free numbers (0002, 0003, 0004), in the order 01, 02, 03; never touch `migrations/0001_*` — `migrations/`
- [ ] Add a test that applies all migrations and then all undos, in reverse, on a throwaway in-memory SQLite database (`node:sqlite`) — `test/migrations.test.js`
- [ ] Add a test that the CHECK on `refund_held_cents` rejects a value above `paid_cents` (the backstop for AC-04b) — `test/migrations.test.js`

## Edge cases

| Case | Behaviour |
|---|---|
| Undo of migration 02 or 01 on an engine without `DROP COLUMN` | rebuild the table instead; the test on SQLite 3.35+ uses `DROP COLUMN` as staged |
| Existing orders | get `paid_cents` NULL and `refund_held_cents` 0, so they count as never paid |

## Definition of Done

- [ ] the staged migrations are live as `migrations/0002_*` to `0004_*`, apply in order and revert in reverse order on a throwaway database
- [ ] a `refund_held_cents` above `paid_cents` is rejected by the CHECK (AC-04b)
- [ ] the staged migration applies and reverts
- [ ] every rule quoted above still holds
- [ ] the repo's gate is clean (tests, lint, type check)
