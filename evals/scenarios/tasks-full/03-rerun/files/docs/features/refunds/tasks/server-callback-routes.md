---
id: T12
title: "Receive the provider callbacks for refunds and payments"
layer: "wiring"
deps: ["T3", "T6", "T8", "T11"]
blocks: []
acs: ["AC-01", "AC-02", "AC-12"]
files_hint: ["src/server.js", "test/server.test.js", "docs/architecture.md"]
context_budget: "M"
---

# T12 — Receive the provider callbacks for refunds and payments

> **To the builder:** work from what is quoted here. When a quote isn't enough, is unclear, or
> disagrees with the code in front of you, open the named file and follow it. Don't invent the
> missing part.

## Place in the sequence

- **After:** T3 — Move orders onto a SQL store and record the paid amount once; T6 — Add the payment provider client with the 10 s limit and callback check; T8 — Set a refund to done on the provider confirmation and mark a refunded order; T11 — Add the refund routes with API-key callers and partner scoping · **Before:** nothing · **Wave:** 10.
- **Shares:** `src/server.js` with T11; `test/server.test.js` with T11, run one after another.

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

This task is how a refund becomes done and how an order learns what was paid: the two callbacks, verified before anything changes.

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

> ### F-02: Payment provider confirms a refund (AC-01, AC-02, AC-06, AC-12)
> Background flow, started by the provider's callback.
> 1. Payment provider calls us with the confirmation of a refund and its idempotency key.
> 2. Payment provider part checks the callback is genuine.
>    - not genuine → rejected; no refund changes
> 3. Refunds finds the refund (`src/store.js`, found by idempotency key). A refund already done → it
>    does nothing and answers that it is done, so a repeated callback changes nothing.
>    - no refund has that key → rejected; no refund changes
> 4. Refunds sets the refund to done, from pending or from failed, and it holds its amount for good.
>    When the done refunds of the order add up to its paid amount, the order shows as a refunded
>    order (AC-01, AC-02, AC-12).
>    - the refund cannot be stored → the callback is answered as failed so the provider sends it
>      again; we retry nothing ourselves and the number of times the provider sends again is open
>      (§11); after the last failure a refund that was pending stays pending and shows as pending
>      to every operator and partner system that looks at it (AC-06); a refund that was failed for
>      no answer stays failed and keeps holding its amount, and an operator or partner system can
>      retry it (F-03), where the same idempotency key makes the provider return the first result
>      (AC-12)
>
> — `sad.md §6, F-02, verbatim` · [sad.md](../sad.md)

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

> - A callback that is not verified changes nothing (spec §6.1).
>
> — `sad.md §8, Shared rules, verbatim` · [sad.md](../sad.md)

> - A refund gets its idempotency key when it is recorded and every call to the provider for that
>   refund carries it (ADR-0001).
>
> — `sad.md §8, Shared rules, verbatim` · [sad.md](../sad.md)

**Copy:** `src/server.js:12` (`readJson`) and the route handler of T11 in `src/server.js`.

## Data delta

No DB changes.

## API contract

- `POST /callbacks/payment-provider/refunds` { `idempotencyKey` } → 200 { state: done } · errors: 401 "callback not verified", 404 "not found", 500 "could not store the refund".
- `POST /callbacks/payment-provider/payments` { `orderId`, `paidCents` } → 200 { recorded: true } · errors: 400 "paidCents must be a whole number of cents greater than zero", 401, 404, 500 "could not store the paid amount".
- No `x-api-key`; verified by `payment-provider.verifyCallback` over the raw body.

— `contracts/openapi.yaml, confirmRefundCallback / confirmPaymentCallback, abridged` · [contracts/](../contracts/)

## Acceptance criteria

### AC-01

> **Given** a paid order with no earlier refunds
>
> **When** an operator refunds its whole paid amount, with or without a reason
>
> **Then** the system records the refund against the order, asks the payment provider to carry it out and shows the operator its refund state; once the payment provider confirms, the refund shows as done and the order stays on record, marked as a refunded order
>
> — `spec.md §5, AC-01, verbatim` · [spec.md](../spec.md)

### AC-02

> **Given** a paid order with a refundable amount
>
> **When** an operator refunds only part of that amount and the payment provider confirms
>
> **Then** the refund shows as done, the order shows the amount refunded and the refundable amount that remains, and it is not marked as a refunded order
>
> — `spec.md §5, AC-02, verbatim` · [spec.md](../spec.md)

### AC-12

> **Given** a refund shown as failed because the payment provider gave no answer in time, although the payment provider did carry it out
>
> **When** an operator retries it
>
> **Then** the money is not returned a second time, and the refund shows as done once the payment provider confirms the first attempt
>
> — `spec.md §5, AC-12, verbatim` · [spec.md](../spec.md)

## Checklist

- [ ] Read the raw body, call `paymentProvider.verifyCallback`; not genuine → 401 and nothing changes — `src/server.js`
- [ ] Refund callback → `refunds.confirmRefund`; unknown key 404; store failure 500; done 200 — `src/server.js`
- [ ] Payment callback → `orders.recordPaid`; bad amount 400; unknown order 404; store failure 500; recorded or repeat 200 — `src/server.js`
- [ ] Tests: signed refund callback sets done and a repeat changes nothing; a retried no-answer refund confirmed once is done; a forged callback changes nothing; payment callback records once — `test/server.test.js`
- [ ] Docs: record the new modules, the `partner` role, the API-key header and the database requirement in the map — `docs/architecture.md`

## Edge cases

| Case | Behaviour |
|---|---|
| Signature missing or wrong | 401; no refund and no order changes |
| Callback for a refund already done | 200 done; nothing changes |
| Callback for an unknown key or order | 404; nothing changes |
| Store cannot write | 500 so the provider sends again |

## Definition of Done

- [ ] the server tests for AC-01, AC-02 and AC-12 pass with signed callbacks and a forged one changes nothing
- [ ] the refund and payment callbacks are safe to run twice
- [ ] every rule quoted above still holds
- [ ] the repo's gate is clean (tests, lint, type check)
