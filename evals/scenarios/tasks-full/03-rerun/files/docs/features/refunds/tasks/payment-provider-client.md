---
id: T6
title: "Add the payment provider client with the 10 s limit and callback check"
layer: "infra"
deps: []
blocks: ["T7", "T12"]
acs: ["AC-07", "AC-12"]
files_hint: ["src/payment-provider.js", "test/payment-provider.test.js"]
context_budget: "M"
---

# T6 — Add the payment provider client with the 10 s limit and callback check

> **To the builder:** work from what is quoted here. When a quote isn't enough, is unclear, or
> disagrees with the code in front of you, open the named file and follow it. Don't invent the
> missing part.

## Place in the sequence

- **After:** nothing · **Before:** T7 — Record a refund and ask the payment provider to carry it out; T12 — Receive the provider callbacks for refunds and payments · **Wave:** 1.
- **Shares:** nothing.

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

This task is the only code that talks to the payment provider; it turns every outcome into one of four answers and carries the same key on every attempt.

## Inlined context

> - `src/payment-provider.js`, new: the only part that talks to the payment provider. Sends a refund
>   with its idempotency key, enforces the 10 s limit, sorts every outcome into accepted, rejected,
>   unreachable or no answer in time, and verifies that a callback (of a refund or of a payment) is
>   genuine. It returns outcomes only and writes nothing. Called by `src/refunds.js` and
>   `src/server.js`. Nothing to copy: the repo makes no outside calls today.
>
> — `sad.md §5, src/payment-provider.js, verbatim` · [sad.md](../sad.md)

> **Chosen:** an idempotency key per refund. It makes a repeat safe without a look-up that can itself
> fail or race with the first attempt, which is the case AC-12 describes; the owner chose it over the
> check of our own refund id.
>
> — `docs/adr/0001-send-the-payment-provider-an-idempotency-key-per-refund.md, Decision outcome, verbatim` · [ADR-0001](../../../adr/0001-send-the-payment-provider-an-idempotency-key-per-refund.md)

> - Payment provider: we send a refund (amount in integer cents, our idempotency key for it), get
>   an answer of accepted, rejected or nothing in time, and later its confirmation as a callback to
>   us; it also tells us, by a callback, that an order was paid and for how much. The answer is
>   checked, and every callback is untrusted until it is verified as genuine (how: open question,
>   §11). The free-text reason is not sent (§8).
>
> — `sad.md §3, Payment provider, verbatim` · [sad.md](../sad.md)

> ### F-01: Operator or partner system requests a refund (AC-01, AC-02, AC-03, AC-04, AC-04b, AC-05, AC-06, AC-07, AC-13, AC-14, AC-15)
> 7. Payment provider part asks the provider to carry the refund out, with the refund's idempotency
>    key and the 10 s limit, and hands the outcome back to Refunds, which writes the refund's state
>    (found by the refund id recorded in step 6).
>    - provider down or rejects the refund → Refunds sets the refund to failed and releases its
>      amount because the outcome is known (AC-07)
>    - no answer in 10 s → Refunds sets the refund to failed and keeps its amount held because the
>      outcome is not known (AC-07, AC-12)
>    - provider accepts → the refund stays pending (AC-06)
>
> — `sad.md §6, F-01 steps 7–7, abridged` · [sad.md](../sad.md)

> - A refund gets its idempotency key when it is recorded and every call to the provider for that
>   refund carries it (ADR-0001).
>
> — `sad.md §8, Shared rules, verbatim` · [sad.md](../sad.md)

> - Every call to the payment provider has the 10 s limit (spec §6).
>
> — `sad.md §8, Shared rules, verbatim` · [sad.md](../sad.md)

> - A callback that is not verified changes nothing (spec §6.1).
>
> — `sad.md §8, Shared rules, verbatim` · [sad.md](../sad.md)

> - The free-text reason stays with us and is never sent to the payment provider (spec §6.1).
>
> — `sad.md §8, Shared rules, verbatim` · [sad.md](../sad.md)

> | Aspect | Target | Measurement |
> |---|---|---|
> | Time limit on a call to the payment provider | 10 s | Longest duration of calls to the payment provider in production, and the count of calls cut off at the limit |
>
> — `spec.md §6, Time limit on a call, verbatim` · [spec.md](../spec.md)

**Copy:** nothing close yet (the repo makes no outside calls today).

## Data delta

No DB changes.

## API contract

- Outside calls (assumptions until the provider's interface is known, open point): `POST ${PAYMENT_PROVIDER_URL}/refunds` with `{ amountCents, idempotencyKey }` and `Authorization: Bearer ${PAYMENT_PROVIDER_API_KEY}`; the callback is verified as HMAC-SHA256 of the raw body with `PAYMENT_PROVIDER_CALLBACK_SECRET`, header `x-provider-signature`, compared with `timingSafeEqual`.
- Outcome returned: `accepted`, `rejected`, `unreachable` or `no_answer`; the reason is never sent.

— `contracts/openapi.yaml, confirmRefundCallback / confirmPaymentCallback, and events.md Open points, abridged` · [contracts/](../contracts/)

## Acceptance criteria

### AC-07

> **Given** the payment provider is down, rejects the refund or gives no answer within 10 seconds
>
> **When** an operator or a partner system requests a refund that is otherwise allowed
>
> **Then** the refund stays recorded against the order, shows as failed and can be retried
>
> — `spec.md §5, AC-07, verbatim` · [spec.md](../spec.md)

### AC-12

> **Given** a refund shown as failed because the payment provider gave no answer in time, although the payment provider did carry it out
>
> **When** an operator retries it
>
> **Then** the money is not returned a second time, and the refund shows as done once the payment provider confirms the first attempt
>
> — `spec.md §5, AC-12, verbatim` · [spec.md](../spec.md)

## Checklist

- [ ] `sendRefund({amountCents, idempotencyKey})` with `fetch` and `AbortSignal.timeout(10000)`; 2xx → `accepted` (with the provider reference if given), 4xx/5xx rejection → `rejected`, network error → `unreachable`, abort → `no_answer`; takes an injectable `fetch` so tests use a fake — `src/payment-provider.js`
- [ ] `verifyCallback(rawBody, signatureHeader)` → boolean; false for a missing header or wrong length — `src/payment-provider.js`
- [ ] Read `PAYMENT_PROVIDER_URL`, `PAYMENT_PROVIDER_API_KEY`, `PAYMENT_PROVIDER_CALLBACK_SECRET` from the environment when called, never log them — `src/payment-provider.js`
- [ ] Tests with a fake provider: all four outcomes; a provider that never answers is cut off at the limit (inject a short limit); the same key is sent on a second call; the body has no reason — `test/payment-provider.test.js`

## Edge cases

| Case | Behaviour |
|---|---|
| Provider down (connection refused) | `unreachable` |
| Provider answers 4xx or 5xx | `rejected` |
| No answer in 10 s | `no_answer` (the amount stays held, T7) |
| Callback with a bad or missing signature | `verifyCallback` returns false |

## Definition of Done

- [ ] a test shows each of the four outcomes and that a never-answering provider is cut off at the limit (AC-07)
- [ ] a test shows a second call carries the same idempotency key (AC-12)
- [ ] every rule quoted above still holds
- [ ] the repo's gate is clean (tests, lint, type check)
