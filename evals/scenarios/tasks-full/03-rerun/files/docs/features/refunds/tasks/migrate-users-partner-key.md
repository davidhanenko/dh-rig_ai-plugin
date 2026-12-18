---
id: T2
title: "Add a migration for the partner role and the API key hash on users"
layer: "migration"
deps: ["T1"]
blocks: ["T4"]
acs: ["AC-15"]
files_hint: ["docs/features/refunds/migrations/04_add_users_partner_role_and_api_key_hash", "migrations/"]
context_budget: "M"
---

# T2 — Add a migration for the partner role and the API key hash on users

> **To the builder:** work from what is quoted here. When a quote isn't enough, is unclear, or
> disagrees with the code in front of you, open the named file and follow it. Don't invent the
> missing part.

## Place in the sequence

- **After:** T1 — Apply the staged migrations for paid amount, held amount and refunds · **Before:** T4 — Move users onto the store with the partner role and API key lookup · **Wave:** 2.
- **Shares:** nothing.

## Why (user story)

> **As a** partner system
> **I want** to request a full or partial refund of an order I placed
> **So that** my customer gets the money back without my contacting you
>
> — `spec.md §4, US-04, verbatim` · [spec.md](../spec.md)

This task stores a partner system as a user with its own API key hash, so a refund caller can be proven and a customer denied.

## Inlined context

> **Chosen:** an API key per caller, checked by the server. The owner chose it for partner systems;
> operators take the same mechanism so refund actions have one way in. It needs nothing beyond the
> standard library and nothing from the partner systems except sending a header.
>
> — `docs/adr/0002-authenticate-refund-callers-with-an-api-key-per-caller.md, Decision outcome, verbatim` · [ADR-0002](../../../adr/0002-authenticate-refund-callers-with-an-api-key-per-caller.md)

> - `src/users.js`, changes: adds the role `partner`, an API key per user stored as a hash only, and
>   a check that turns a presented key into its user; reads and writes through `src/store.js`. Called
>   by `src/server.js`. Build like itself (`src/users.js:5`, roles list).
>
> — `sad.md §5, src/users.js, verbatim` · [sad.md](../sad.md)

> - Every refund action requires a proven caller (an API key), never the stated identifier alone;
>   keys are stored as a hash only, compared without leaking timing, and never logged (ADR-0002,
>   spec §6.1).
>
> — `sad.md §8, Shared rules, verbatim` · [sad.md](../sad.md)

> - Orders are never deleted, and a refund is never deleted either: it only changes refund state
>   (CLAUDE.md, spec §2 goal 2).
>
> — `sad.md §8, Shared rules, verbatim` · [sad.md](../sad.md)

**Copy:** the staged pair `docs/features/refunds/migrations/03_create_refunds/NNNN_create_refunds.up.sql:1` and the table in `migrations/0001_init.up.sql:1`.

## Data delta

| Column | Type | Constraints | Change |
|---|---|---|---|
| `users.role` | TEXT | CHECK `role IN ('customer','operator','partner')` | changed: adds `partner` (`migrations/0001_*` is not edited) |
| `users.api_key_hash` | TEXT | NULL, UNIQUE | added: hash only, never the key |

The staged data model has no migration for these two changes: open point for `data-model-full` (see `_epic.md`). This task writes the staged pair itself so the build is not blocked.

— `data-model.md, Notes for build, Open points, abridged` · [data-model.md](../data-model.md)

## API contract

Internal: no API surface.

## Acceptance criteria

### AC-15

> **Given** a paid order
>
> **When** a customer, or a caller that is neither an authenticated operator nor an authenticated partner system, requests or retries a refund
>
> **Then** the system denies it, records no refund and sends nothing to the payment provider
>
> — `spec.md §5, AC-15, verbatim` · [spec.md](../spec.md)

## Checklist

- [ ] Stage `NNNN_add_users_partner_role_and_api_key_hash.up.sql` and `.down.sql`; SQLite cannot change a CHECK in place, so rebuild `users` (create new, copy, drop, rename) and keep `orders.user_id` working — `docs/features/refunds/migrations/04_add_users_partner_role_and_api_key_hash`
- [ ] Copy it into `migrations/` as the next free number (0005); never touch `migrations/0001_*` — `migrations/`
- [ ] Extend the migration test: apply, insert a `partner` user, undo (the undo must also work when no partner row exists) — `test/migrations.test.js`

## Edge cases

| Case | Behaviour |
|---|---|
| Undo while partner users exist | the undo fails with a readable message rather than lose a partner row |
| Existing users | keep their id, name and role; `api_key_hash` is NULL, so they have no key |

## Definition of Done

- [ ] the staged pair applies and reverts on a throwaway database and a `partner` user can be inserted after it (AC-15 needs the role)
- [ ] the staged migration applies and reverts
- [ ] every rule quoted above still holds
- [ ] the repo's gate is clean (tests, lint, type check)
