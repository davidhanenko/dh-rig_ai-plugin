---
status: Draft
owner: "eval"
reviewers: []
updated_at: "12/06/2026"
---

# Data model — refunds

## Entities

### `refunds`

| Column | Type | Constraints | Notes |
|---|---|---|---|
| `id` | INTEGER | PK | incrementing, like `orders.id` |
| `order_id` | INTEGER | NOT NULL, FK → `orders(id)` | indexed below |
| `amount_cents` | INTEGER | NOT NULL, CHECK > 0 | integer cents; AC-03 |
| `state` | TEXT | NOT NULL, DEFAULT `'pending'`, CHECK IN (`pending`, `done`, `failed`) | the refund state in CONTEXT.md |
| `holds_amount` | INTEGER | NOT NULL, DEFAULT 1, CHECK IN (0, 1); CHECK `state = 'failed' OR holds_amount = 1` | 1 = counts in the order's `refund_held_cents`. A pending or done refund always holds. A failed one holds until its outcome is known (AC-10, AC-12) |
| `reason` | TEXT | NOT NULL, DEFAULT `''`, CHECK `length(reason) <= 500` | optional free text, empty = none; 500 from the owner's answer; same habit as `orders.note` |
| `requested_by` | TEXT | NOT NULL | who asked, for AC-08. No FK, see Open points |
| `idempotency_key` | TEXT | NULL | the caller's key; a repeat of the same request is recorded once (spec §8) |
| `provider_ref` | TEXT | NULL | the payment provider's reference, used to check the outcome before a retry (AC-12) |
| `created_at` | TEXT | NOT NULL | ISO timestamp, as in `orders` |

**Owner:** `orders` (a refund belongs to one order; orders are never deleted, so refunds never are either).
**Change:** new table.

### `orders` (live table, two additive changes)

| Column | Type | Constraints | Notes |
|---|---|---|---|
| `paid_cents` | INTEGER | NULL, CHECK `paid_cents IS NULL OR paid_cents > 0` | what the payment provider confirmed, in cents. NULL = never paid (AC-05) |
| `refund_held_cents` | INTEGER | NOT NULL, DEFAULT 0, CHECK `refund_held_cents >= 0 AND refund_held_cents <= COALESCE(paid_cents, 0)` | cents held by refunds that are pending, done, or failed with the outcome unknown. Refundable amount = `paid_cents - refund_held_cents` |

**Owner:** root (`orders` is already live).
**Change:** two columns added, each in its own migration. Both are additive (nullable, or NOT NULL with a default), so nothing breaks while the old code runs and no fill or remove step is needed. Existing rows get NULL and 0, so they count as never paid.

**Derived, not stored:**
- *Total refunded* = `SUM(amount_cents)` of the order's refunds with `state = 'done'` (AC-02, AC-08, AC-16).
- *Refunded order* = `paid_cents IS NOT NULL` and that total equals `paid_cents` (AC-01). A pending refund never counts (AC-06). The order's `status` column is not touched.

**Why a counter on `orders`:** AC-04b needs the refundable check and the new refund to be one atomic step. The conditional `UPDATE` in migration 02 does that on any SQL engine, with no triggers or row locks. The CHECK stops an overshoot even if the code is wrong. It must run in the same transaction as the `refunds` INSERT, and again on a retry of a failed refund with `holds_amount = 0`. Moving a refund from holding to not holding, or back, changes the counter in the same transaction.

## Indexes

| Index | Columns | Query it serves |
|---|---|---|
| `refunds_order_id_idx` | `refunds(order_id)` | AC-08 and AC-16 (list an order's refunds), the total-refunded sum, and the FK to `orders` |
| `refunds_requested_by_idempotency_key_uq` (UNIQUE) | `refunds(requested_by, idempotency_key)` | AC-13 and AC-17: find the earlier refund when the same request is sent again (spec §8, repeated request). NULL keys are not compared, so callers without a key are unaffected |

No index on `orders.paid_cents` or `refunds.state`: no AC finds rows by them. Orders are looked up by `id`, which is the PK.

## Test fixtures

- `orders`: a paid order (`paid_cents` = 10000, `refund_held_cents` = 0); an order never paid (`paid_cents` NULL); a paid order with one done refund and one pending refund.
- `refunds`: one per state (`pending`, `done`, `failed` holding, `failed` not holding); one with a 500-character reason and one with 501.
- Callers: an operator `operator-1`, a partner system `partner-a` that placed an order, a second partner `partner-b` that did not, a customer. Names and ids only as example values, e.g. `Test Operator`.

## Notes for build

- **Migrations:** `docs/features/refunds/migrations/01_add_orders_paid_cents/`, `02_add_orders_refund_held_cents/`, `03_create_refunds/`, in that order. Each holds one `NNNN_*.up.sql` and one `NNNN_*.down.sql` file.
- **How they go live:** the tool is plain SQL with no generator (`docs/architecture.md`, `### Migrations`). build-full copies each pair into `migrations/` under their own names, replacing `NNNN` with the next free number (likely `0002`, `0003`, `0004`). It never touches `migrations/0001_*`. Then it applies and undoes them on a throwaway database. The `down` files drop columns with `ALTER TABLE ... DROP COLUMN` (SQLite 3.35+, PostgreSQL, MySQL 8): on an older engine, build-full rebuilds the table instead.
- **Code against the database:** `src/orders.js` and `src/users.js` keep state in memory, so the SQL schema isn't read by any code yet (`docs/architecture.md`, known debt). The order object has no `paidCents` and no `refundHeldCents`; the code uses camelCase for the snake_case columns. `orders.status` has no CHECK in SQL, and the code only ever writes `placed`. None of these blocks the migrations. Persisting orders is in the feature's scope (spec §8), so the refund code's first task is a database-backed orders module. No migration is added for it.
- **Breaks from the repo's habits:** None. `requested_by` has no FK only because of an open point below.
- **Seed data:** None.
- **Open points:**
  - Is a partner system a `users` row? If yes, `requested_by` becomes an FK to `users(id)` with an index, and `users.role` needs a `partner` value (a new migration; `0001` stays as it is). If not, it stays free text. Owner: order-service team (spec §8, authentication), due: before tasks-full.
  - Who sets `paid_cents`, and when? Nothing in the repo records a payment. Owner: order-service team (spec §8, paid amount), due: before tasks-full.
  - How refunds made by hand before launch are recorded: they must be added to `refunds` as `done` and counted in `refund_held_cents` before the order can be refunded here (spec §8). That's data entry, not a migration. Owner: order-service team, due: before launch.
  - `idempotency_key` and `provider_ref` are recommendations: the spec default says "a repeat is recorded once" and "a retry checks the outcome first", but doesn't name the mechanism. Owner: order-service team, due: before tasks-full.
