# Epic — refunds

> **Spec:** [spec.md](../spec.md) · **Design:** [sad.md](../sad.md) · **Data model:**
> [data-model.md](../data-model.md) · **API:** [contracts/](../contracts/) · **ADRs:**
> [docs/adr/](../../../adr/README.md) · **Status:** [tracker.md](./tracker.md) · **For build-full:**
> [tasks.json](../tasks.json)

## Goal

Operators and partner systems refund a paid order, fully or partly, through our system instead of by hand in the payment provider's dashboard. Every refund is recorded against its order, the order shows what has been refunded, and a refund is never more than was paid, never shown as done before the provider confirms, and can be retried (spec §2).

## Scope

- **In:** `src/store.js` (new), `src/refunds.js` (new), `src/payment-provider.js` (new), `src/orders.js`, `src/users.js`, `src/server.js`, the staged migrations and one new users migration, `package.json` `engines`, `docs/architecture.md`, tests.
- **Out:** chargebacks and disputes, store credit, customer self-service refunds, showing refunds to customers, refunding orders never paid (spec §3).

## Decisions taken at breakdown (owner's answers: take the recommendation)

- **SQL engine:** `node:sqlite`, with `engines.node` raised to 22.13 (sad.md §11, §2 exception). T3.
- **Provider key:** the key sent to the payment provider is computed as `refund-<id>`; no column is added. The caller's own request id stays in `refunds.idempotency_key` (data-model.md). Open point for `data-model-full`: confirm the rule or add a column. T5, T7.
- **Users migration:** the staged data model has no migration for the `partner` role and the API key hash; T2 stages it. Open point for `data-model-full`. T2, T4.
- **Callback shape and check:** assumed HMAC-SHA256 of the raw body, header `x-provider-signature`, secret `PAYMENT_PROVIDER_CALLBACK_SECRET`; settings `PAYMENT_PROVIDER_URL`, `PAYMENT_PROVIDER_API_KEY`. Open until the provider's interface is known (sad.md §11). T6.
- **Two failure steps with no design step:** a reason over 500 characters and a payment callback with a bad amount answer 400 (contract open points). Open points for `design-full`. T7, T3, T12.
- **Header name** `x-api-key` as proposed in the contract. T11.

## Waves

- **Wave 1:** T1 Apply the staged migrations for paid amount, held amount and refunds, T6 Add the payment provider client with the 10 s limit and callback check (at the same time).
- **Wave 2:** T2 Add a migration for the partner role and the API key hash on users, T3 Move orders onto a SQL store and record the paid amount once (at the same time) (after T1).
- **Wave 3:** T4 Move users onto the store with the partner role and API key lookup (after T2, T3).
- **Wave 4:** T5 Add the store steps that record a refund and hold a failed one again (after T3, T4).
- **Wave 5:** T7 Record a refund and ask the payment provider to carry it out (after T5, T6).
- **Wave 6:** T8 Set a refund to done on the provider confirmation and mark a refunded order (after T7).
- **Wave 7:** T9 Retry a failed refund with the same idempotency key (after T8).
- **Wave 8:** T10 Work out an order's refunds, total refunded and refundable amount (after T9).
- **Wave 9:** T11 Add the refund routes with API-key callers and partner scoping (after T4, T10).
- **Wave 10:** T12 Receive the provider callbacks for refunds and payments (after T3, T6, T8, T11).

## Verification

Verifier: needed — `engines` changes, orders and users move from memory to a database (shared interfaces change), and four migrations are applied.

## Rules no task may break

- Money is integer cents everywhere, amounts included; an amount that is not a whole number of cents above zero is blocked (CLAUDE.md, AC-03). — `sad.md §8`
- Orders are never deleted, and a refund is never deleted either: it only changes refund state (CLAUDE.md, spec §2 goal 2). — `sad.md §8`
- Domain functions throw an `Error` with a readable message and the server maps it (`docs/architecture.md`, Errors). — `sad.md §8`
- Exception for this piece: today the server answers an unknown caller, a missing order and a broken rule differently (`docs/architecture.md`, Errors and API); refunds add a fourth answer, denied, for a caller that is proven but not allowed, a customer (why: AC-15 must not look like AC-14, where a partner system must not learn that another partner's order exists). — `sad.md §8`
- Every refund action requires a proven caller (an API key), never the stated identifier alone; keys are stored as a hash only, compared without leaking timing, and never logged (ADR-0002, spec §6.1). — `sad.md §8`
- A partner system acts only on orders it placed; anything else is answered as if it did not exist (AC-14). — `sad.md §8`
- A refund gets its idempotency key when it is recorded and every call to the provider for that refund carries it (ADR-0001). — `sad.md §8`
- Every call to the payment provider has the 10 s limit (spec §6). — `sad.md §8`
- A callback that is not verified changes nothing (spec §6.1). — `sad.md §8`
- The free-text reason stays with us and is never sent to the payment provider (spec §6.1). — `sad.md §8`
- A new refund id is the next integer, like orders (`docs/architecture.md`, IDs). — `sad.md §8`
- Tests use `node:test`, one file per module, state reset before each test (`docs/architecture.md`, Tests). — `sad.md §8`
- Never edit `migrations/0001_*`: add a new migration — `CLAUDE.md`
