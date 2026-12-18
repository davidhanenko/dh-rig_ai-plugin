---
id: T11
title: "Add the refund routes with API-key callers and partner scoping"
layer: "ports"
deps: ["T4", "T10"]
blocks: ["T12"]
acs: ["AC-08", "AC-13", "AC-14", "AC-15", "AC-16", "AC-17"]
files_hint: ["src/server.js", "test/server.test.js"]
context_budget: "M"
---

# T11 — Add the refund routes with API-key callers and partner scoping

> **To the builder:** work from what is quoted here. When a quote isn't enough, is unclear, or
> disagrees with the code in front of you, open the named file and follow it. Don't invent the
> missing part.

## Place in the sequence

- **After:** T4 — Move users onto the store with the partner role and API key lookup; T10 — Work out an order's refunds, total refunded and refundable amount · **Before:** T12 — Receive the provider callbacks for refunds and payments · **Wave:** 9.
- **Shares:** `src/server.js` with T12; `test/server.test.js` with T12, run one after another.

## Why (user story)

> **As a** partner system
> **I want** to request a full or partial refund of an order I placed
> **So that** my customer gets the money back without my contacting you
>
> — `spec.md §4, US-04, verbatim` · [spec.md](../spec.md)

> **As a** partner system
> **I want** to see the refund state of refunds on orders I placed, and retry the failed ones
> **So that** I can finish a refund and tell my customer where it stands without contacting you
>
> — `spec.md §4, US-05, verbatim` · [spec.md](../spec.md)

This task opens refunds to operators and partner systems through the outside API, with the proof and scoping that keep everyone else out.

## Inlined context

> - `src/server.js`, changes: identifies refund callers by API key and not by the stated identifier,
>   decides what a partner system may see (only orders it placed), and receives the provider's
>   callbacks. Refunds, the total refunded and the refundable amount appear only through the view in
>   F-04, behind the API key; the existing order view, which still trusts the stated identifier, is
>   left as it is for everyone, so a customer's view stays as it is. Calls `src/refunds.js`,
>   `src/orders.js`, `src/users.js`, `src/payment-provider.js`. Build like its existing handler
>   (`src/server.js:26`).
>
> — `sad.md §5, src/server.js, verbatim` · [sad.md](../sad.md)

> **Chosen:** an API key per caller, checked by the server. The owner chose it for partner systems;
> operators take the same mechanism so refund actions have one way in. It needs nothing beyond the
> standard library and nothing from the partner systems except sending a header.
>
> — `docs/adr/0002-authenticate-refund-callers-with-an-api-key-per-caller.md, Decision outcome, verbatim` · [ADR-0002](../../../adr/0002-authenticate-refund-callers-with-an-api-key-per-caller.md)

> ### F-01: Operator or partner system requests a refund (AC-01, AC-02, AC-03, AC-04, AC-04b, AC-05, AC-06, AC-07, AC-13, AC-14, AC-15)
> 1. A caller asks to refund an order with an amount, an optional reason, a request id of its own
>    choosing and its API key.
> 2. Server finds the caller by its key (`src/users.js`, found by the key's hash).
>    - key missing or unknown, or the caller is a customer → denied; nothing is recorded and nothing
>      is sent to the payment provider (AC-15)
> 3. Server finds the order (`src/orders.js`, found by order id).
>    - no such order, or the caller is a partner system and the order is not one it placed →
>      answered as if the order did not exist (AC-14)
>
> — `sad.md §6, F-01 steps 1–3, abridged` · [sad.md](../sad.md)

> ### F-03: Operator or partner system retries a failed refund (AC-09, AC-10, AC-11, AC-12, AC-14, AC-15, AC-17)
> 1. A caller asks to retry a refund of an order, with its API key.
> 2. Server finds the caller and the order exactly as F-01 steps 2 and 3.
>    - denied or hidden as in F-01 (AC-14, AC-15)
>
> — `sad.md §6, F-03 steps 1–2, abridged` · [sad.md](../sad.md)

> - Exception for this piece: today the server answers an unknown caller, a missing order and a broken
>   rule differently (`docs/architecture.md`, Errors and API); refunds add a fourth answer, denied,
>   for a caller that is proven but not allowed, a customer (why: AC-15 must not look like AC-14,
>   where a partner system must not learn that another partner's order exists).
>
> — `sad.md §8, Shared rules, verbatim` · [sad.md](../sad.md)

> - Every refund action requires a proven caller (an API key), never the stated identifier alone;
>   keys are stored as a hash only, compared without leaking timing, and never logged (ADR-0002,
>   spec §6.1).
>
> — `sad.md §8, Shared rules, verbatim` · [sad.md](../sad.md)

> - A partner system acts only on orders it placed; anything else is answered as if it did not exist
>   (AC-14).
>
> — `sad.md §8, Shared rules, verbatim` · [sad.md](../sad.md)

**Copy:** `src/server.js:26` (the existing handler) and `src/server.js:7` (`send`).

## Data delta

No DB changes.

## API contract

- `POST /orders/{orderId}/refunds` (header `x-api-key`, optional `x-idempotency-key`) → 201 refund (200 for a repeat) · errors: 400 messages from T7, 401 "unknown caller", 403 "not allowed", 404 "not found".
- `GET /orders/{orderId}/refunds` → 200 `OrderRefunds`.
- `POST /orders/{orderId}/refunds/{refundId}/retry` → 200 refund · errors as above plus the T9 messages.
- Error body may carry `refundableCents`. The existing `/orders` routes keep `x-user-id`.

— `contracts/openapi.yaml, createRefund / listRefunds / retryRefund, abridged` · [contracts/](../contracts/)

## Acceptance criteria

### AC-08

> **Given** an order with one or more refunds
>
> **When** an operator looks at the order
>
> **Then** the operator sees each refund's amount, refund state, who requested it, when, and the reason if one was given, plus the total refunded and the refundable amount
>
> — `spec.md §5, AC-08, verbatim` · [spec.md](../spec.md)

### AC-13

> **Given** a partner system placed a paid order
>
> **When** it requests a full or partial refund within the refundable amount through the outside API
>
> **Then** the system records the refund against the order, asks the payment provider to carry it out and answers the partner system with the refund and its refund state
>
> — `spec.md §5, AC-13, verbatim` · [spec.md](../spec.md)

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

### AC-16

> **Given** a partner system placed an order that has refunds
>
> **When** it asks for that order through the outside API
>
> **Then** it sees each refund's amount and refund state, the total refunded and the refundable amount
>
> — `spec.md §5, AC-16, verbatim` · [spec.md](../spec.md)

### AC-17

> **Given** a failed refund on an order a partner system placed, still within the refundable amount
>
> **When** that partner system retries it
>
> **Then** the system asks the payment provider again for the same refund and shows the partner system its refund state
>
> — `spec.md §5, AC-17, verbatim` · [spec.md](../spec.md)

## Checklist

- [ ] Add a refund-caller step: find the user by `x-api-key` (`users.findByApiKey`); none → 401; customer → 403; operator or partner pass — `src/server.js`
- [ ] Find the order; none, or the caller is a partner and `order.userId` is not the partner's id → 404 "not found" (the same answer in every case, also for a refund not on that order) — `src/server.js`
- [ ] Wire the three routes to `refunds.createRefund`, `refunds.viewOrderRefunds` (audience from the role) and `refunds.retryRefund`; map domain errors to 400 with `refundableCents` when present; 201, or 200 for a repeat — `src/server.js`
- [ ] Leave `GET /orders/:id`, `POST /orders` and `GET /orders` and their `x-user-id` check as they are — `src/server.js`
- [ ] Tests over a real server on a free port with a fake provider that fails the test when called for denied requests: operator and partner happy paths, partner on another partner's order, customer, unknown and missing key, retry by a partner — `test/server.test.js`

## Edge cases

| Case | Behaviour |
|---|---|
| Missing or unknown key | 401 "unknown caller"; nothing recorded, nothing sent |
| Customer with a valid key | 403 "not allowed"; nothing recorded, nothing sent |
| Partner on an order it did not place, or a refund not on that order | 404 "not found", the same as a missing order |
| `x-user-id` alone on a refund route | 401; a stated identifier is not proof |
| Body is not valid JSON | 400 with the repo's message style |

## Definition of Done

- [ ] the server tests for AC-13, AC-14, AC-15, AC-16, AC-17 and AC-08 pass
- [ ] the existing order routes still behave as before
- [ ] every rule quoted above still holds
- [ ] the repo's gate is clean (tests, lint, type check)
