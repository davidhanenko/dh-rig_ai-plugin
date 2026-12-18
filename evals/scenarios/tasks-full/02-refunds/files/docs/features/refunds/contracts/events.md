---
status: Draft
owner: "eval"
reviewers: []
updated_at: "12/06/2026"
---

# Events — refunds

## How events travel

- **Carried by:** HTTP callbacks from the payment provider to our server. The repo has no queue or
  scheduler, and makes no outside calls today (`docs/architecture.md`; sad.md §5). Routes:
  `POST /callbacks/payment-provider/refunds` and `POST /callbacks/payment-provider/payments`
  (`contracts/openapi.yaml`).
- **Delivery:** at least once (a callback answered as failed is sent again), **order:** none; every
  handler is safe to run twice (below).

## `refund.confirmed`

**Sent by:** the payment provider — sad.md §6 F-02 step 1.
**Read by:** `src/payment-provider.js` (verifies it), then `src/refunds.js` (sets the refund done).

| Field | Type | Rules | From |
|---|---|---|---|
| `idempotencyKey` | string | required | `data-model.md` `refunds.idempotency_key` (open point: the key we sent the provider) |

- **A repeat is skipped by:** the refund's state; a refund already `done` is left as it is and the
  answer is that it is done (F-02 step 3).
- **Retries:** done by the provider, not by us. How many times and how far apart is not given by the
  flow (sad.md §11), so it is an open point.
- **After the last failure:** a pending refund stays pending and shows as pending to every operator
  and partner system; a refund failed for no answer stays failed, keeps holding its amount, and can
  be retried through `retryRefund`, where the same idempotency key makes the provider return the
  first result (F-02 step 4, AC-06, AC-12).
- **Changing it later:** adding an optional field is fine; removing or renaming a field is a new
  event version, and readers ignore fields they don't know.

## `payment.confirmed`

**Sent by:** the payment provider — sad.md §6 F-05 step 1.
**Read by:** `src/payment-provider.js` (verifies it), then `src/orders.js` (records the paid amount).

| Field | Type | Rules | From |
|---|---|---|---|
| `orderId` | integer | required | `data-model.md` / existing schema `orders.id` |
| `paidCents` | integer | required, whole cents above zero | `data-model.md` `orders.paid_cents` |

- **A repeat is skipped by:** an order that already has a paid amount; nothing changes and the answer
  is that it is recorded (F-05 step 3).
- **Retries:** done by the provider; the count is open (sad.md §11).
- **After the last failure:** the order still counts as never paid, so refund requests for it are
  blocked (AC-05) until the provider sends the callback again (F-05 step 4).
- **Changing it later:** as above.

## Open points

- How many times, and how far apart, does the provider send a callback again? Owner order-service
  team, due before tasks-full.
- What is the callback's real body, and how is it verified (header and secret)? Both bodies above
  are assumptions. Owner order-service team, due before tasks-full.
- Which key does `refund.confirmed` carry: the one we send the provider, which the data model has no
  column for (see `contracts/openapi.yaml` open points)? Owner data-model-full, due before tasks-full.
