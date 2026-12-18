---
id: T4
title: "Move users onto the store with the partner role and API key lookup"
layer: "app"
deps: ["T2", "T3"]
blocks: ["T5", "T11"]
acs: ["AC-14", "AC-15"]
files_hint: ["src/users.js", "src/store.js", "test/users.test.js"]
context_budget: "M"
---

# T4 — Move users onto the store with the partner role and API key lookup

> **To the builder:** work from what is quoted here. When a quote isn't enough, is unclear, or
> disagrees with the code in front of you, open the named file and follow it. Don't invent the
> missing part.

## Place in the sequence

- **After:** T2 — Add a migration for the partner role and the API key hash on users; T3 — Move orders onto a SQL store and record the paid amount once · **Before:** T5 — Add the store steps that record a refund and hold a failed one again; T11 — Add the refund routes with API-key callers and partner scoping · **Wave:** 3.
- **Shares:** `src/store.js` with T3, T5, run one after another.

## Why (user story)

> **As a** partner system
> **I want** to request a full or partial refund of an order I placed
> **So that** my customer gets the money back without my contacting you
>
> — `spec.md §4, US-04, verbatim` · [spec.md](../spec.md)

This task lets the server prove who a caller is and tell an operator, a partner system and a customer apart.

## Inlined context

> - `src/users.js`, changes: adds the role `partner`, an API key per user stored as a hash only, and
>   a check that turns a presented key into its user; reads and writes through `src/store.js`. Called
>   by `src/server.js`. Build like itself (`src/users.js:5`, roles list).
>
> — `sad.md §5, src/users.js, verbatim` · [sad.md](../sad.md)

> **Chosen:** an API key per caller, checked by the server. The owner chose it for partner systems;
> operators take the same mechanism so refund actions have one way in. It needs nothing beyond the
> standard library and nothing from the partner systems except sending a header.
>
> — `docs/adr/0002-authenticate-refund-callers-with-an-api-key-per-caller.md, Decision outcome, verbatim` · [ADR-0002](../../../adr/0002-authenticate-refund-callers-with-an-api-key-per-caller.md)

> - Every refund action requires a proven caller (an API key), never the stated identifier alone;
>   keys are stored as a hash only, compared without leaking timing, and never logged (ADR-0002,
>   spec §6.1).
>
> — `sad.md §8, Shared rules, verbatim` · [sad.md](../sad.md)

> - A partner system acts only on orders it placed; anything else is answered as if it did not exist
>   (AC-14).
>
> — `sad.md §8, Shared rules, verbatim` · [sad.md](../sad.md)

> ### F-01: Operator or partner system requests a refund (AC-01, AC-02, AC-03, AC-04, AC-04b, AC-05, AC-06, AC-07, AC-13, AC-14, AC-15)
> 2. Server finds the caller by its key (`src/users.js`, found by the key's hash).
>    - key missing or unknown, or the caller is a customer → denied; nothing is recorded and nothing
>      is sent to the payment provider (AC-15)
> 3. Server finds the order (`src/orders.js`, found by order id).
>    - no such order, or the caller is a partner system and the order is not one it placed →
>      answered as if the order did not exist (AC-14)
>
> — `sad.md §6, F-01 steps 2–3, abridged` · [sad.md](../sad.md)

> - Partner system: requests, retries and views refunds on the orders it placed; proven by an API
>   key, one per partner system.
>
> — `sad.md §3, Partner system, verbatim` · [sad.md](../sad.md)

**Copy:** `src/users.js:5` (roles list) and `test/users.test.js:7`.

## Data delta

| Column | Type | Constraints | Change |
|---|---|---|---|
| `users.role` | TEXT | CHECK incl. `partner` | read and written |
| `users.api_key_hash` | TEXT | NULL, UNIQUE | written (hash only), read to find the caller |

— `data-model.md, Notes for build; T2, abridged` · [data-model.md](../data-model.md)

## API contract

Internal: no API surface (the `x-api-key` header is read by T11).

## Acceptance criteria

### AC-14

> **Given** an order that a partner system did not place
>
> **When** that partner system requests a refund for it, looks at its refunds or retries one of them
>
> **Then** the system does nothing and answers as if the order did not exist
>
> — `spec.md §5, AC-14, verbatim` · [spec.md](../spec.md)

### AC-15

> **Given** a paid order
>
> **When** a customer, or a caller that is neither an authenticated operator nor an authenticated partner system, requests or retries a refund
>
> **Then** the system denies it, records no refund and sends nothing to the payment provider
>
> — `spec.md §5, AC-15, verbatim` · [spec.md](../spec.md)

## Checklist

- [ ] Add the user functions to the store (insert, find by id, find by key hash); `_reset` clears them — `src/store.js`
- [ ] Add `partner` to `ROLES`; `createUser` takes an optional `apiKey` and stores only its SHA-256 hash — `src/users.js`
- [ ] Add `findByApiKey(key)`: hashes the presented key and compares with `crypto.timingSafeEqual`; missing or unknown key → `null`; never log a key — `src/users.js`
- [ ] Add `isPartner(id)` next to `isOperator`; keep `getUser`, `isOperator` and every existing test passing — `src/users.js`
- [ ] Tests: operator, partner and customer found by their keys; a wrong or missing key gives null; the stored value is not the key — `test/users.test.js`

## Edge cases

| Case | Behaviour |
|---|---|
| Key missing, empty or unknown | `findByApiKey` returns null (the server answers 401 in T11) |
| Two users with the same key | `createUser` throws; the hash column is UNIQUE |
| Customer with a key | found as a customer; the server denies it in T11 (AC-15) |

## Definition of Done

- [ ] a test finds an operator, a partner and a customer by API key and gets null for an unknown or missing key (AC-14, AC-15)
- [ ] the stored hash differs from the key
- [ ] every rule quoted above still holds
- [ ] the repo's gate is clean (tests, lint, type check)
