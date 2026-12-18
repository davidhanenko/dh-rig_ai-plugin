---
updated_at: "12/06/2026"
---

# Design: refunds

How this piece is built and why, written by `/dh-rig:design-full`. tasks-full, build-full and
review-full build and check the code from this file; each big decision has its own ADR in
`docs/adr/`.

## 1. Goal

What it is: operators and partner systems refund an order, fully or partly, through our system;
each refund is recorded against its order first, then the payment provider is asked to carry it
out, and its refund state is shown to those allowed to see it.
What matters most (it drives every choice below):
1. A refund never takes the total past what was paid: never more than the paid amount minus earlier
   refunds, even for two requests at the same moment (spec §2 goal 4, AC-04, AC-04b).
2. A refund is never shown as done before the payment provider confirms it, and a retry never
   returns the money twice (spec §2 goal 4, AC-06, AC-12).
3. A refund request is recorded even while the payment provider is down (spec §6: 99.9% or more).
Signs off: order-service team

## 2. What's fixed

- The stack and conventions: see `docs/architecture.md` (not copied here).
- Standard library only, no dependencies (CLAUDE.md).
- Money is integer cents; no float amounts (CLAUDE.md).
- Orders are never deleted; a refunded order keeps its row (CLAUDE.md).
- `migrations/0001_*` is applied in production and is not edited; the schema change is a new
  numbered migration with its undo (CLAUDE.md, `docs/architecture.md`).
- The payment provider is an outside HTTP service: we call it to refund and it confirms by calling
  us back (the owner).
- A call to the payment provider is cut off at 10 s (spec §6).
- What a customer sees on their own order does not change (spec §3).
- Node `>=18` is the declared runtime (`docs/architecture.md`, Stack). Exception pending: the §11
  default for the database engine needs a newer Node, so `engines` would be raised; the owner
  confirms or picks another engine before tasks-full.
- Two partner systems go live next quarter and both require refunds through the outside API
  (spec §1).

## 3. What it talks to

- Payment provider: we send a refund (amount in integer cents, our idempotency key for it), get
  an answer of accepted, rejected or nothing in time, and later its confirmation as a callback to
  us; it also tells us, by a callback, that an order was paid and for how much. The answer is
  checked, and every callback is untrusted until it is verified as genuine (how: open question,
  §11). The free-text reason is not sent (§8).
- Operator: requests, retries and views refunds on any order; proven by an API key.
- Partner system: requests, retries and views refunds on the orders it placed; proven by an API
  key, one per partner system.
- Customer: has no refund action; a refund request or retry from a customer is denied. Their own
  order view is unchanged.
- SQL database (`docs/architecture.md`, Datastores): holds refunds, the paid amount of each order,
  orders, users and the hash of each API key.

## 4. Key choices

- Surfaces: backend-service (from: spec §4 roles and `docs/architecture.md`; no screens.md and no
  acceptance criterion a user sees on a screen)
- UI: N/A: no UI surface (`docs/architecture.md`, Frontend: none)
- Record the refund first, ask the payment provider second, and make it done only on the provider's
  confirmation; the provider call is made inside the request with the 10 s limit, so the answer
  already carries pending or failed (why: goal 2, goal 3, AC-07). Inline.
- A refund holds its amount from the moment it is recorded until its outcome is known, and the
  check against the refundable amount and the recording of the refund are one step with nothing
  between them (why: goal 1, AC-04b). Inline; the storage it relies on is in ADR-0003.
- Send the provider an idempotency key per refund, made when the refund is recorded and reused on
  every retry (why: goal 2, AC-12). ADR-0001
- Refund callers prove who they are with an API key, one per partner system and one per operator,
  checked by the server; a partner system's orders are the ones its id placed (why: spec §6.1,
  AC-14, AC-15). ADR-0002
- Refunds, the paid amount, orders and users are stored in the SQL database through one store part,
  so they survive a restart (why: goal 3). ADR-0003

## 5. Parts

- `src/refunds.js`, new: owns every refund (amount, refund state, whether it still holds its
  amount, idempotency key, the caller's request id, who asked, when, the reason), the refundable
  amount, and the refunded mark of an order, which is derived from its done refunds and never stored
  on the order. The only part that writes refunds, including their state after a call to the
  provider. Called by `src/server.js`. Calls `src/orders.js`, `src/store.js`,
  `src/payment-provider.js`. Build like `src/orders.js` (domain functions that throw a readable
  `Error`, `_reset` for tests).
- `src/payment-provider.js`, new: the only part that talks to the payment provider. Sends a refund
  with its idempotency key, enforces the 10 s limit, sorts every outcome into accepted, rejected,
  unreachable or no answer in time, and verifies that a callback (of a refund or of a payment) is
  genuine. It returns outcomes only and writes nothing. Called by `src/refunds.js` and
  `src/server.js`. Nothing to copy: the repo makes no outside calls today.
- `src/store.js`, new: the only part that touches the SQL database, for orders, users and refunds;
  offers two steps that each read the refunds of an order by order id, check the refundable amount
  and write in one transaction: record a new refund, and hold a failed refund again. Called by
  `src/orders.js`, `src/users.js`, `src/refunds.js`. Nothing to copy: the modules keep state in
  memory today (`src/orders.js:5`).
- `src/orders.js`, changes: adds the paid amount of an order (none until the payment provider has
  confirmed a payment, which counts as never paid), records it once when F-05 says so, and reads and
  writes through `src/store.js`. Called by `src/server.js` and `src/refunds.js`. Build like itself.
- `src/users.js`, changes: adds the role `partner`, an API key per user stored as a hash only, and
  a check that turns a presented key into its user; reads and writes through `src/store.js`. Called
  by `src/server.js`. Build like itself (`src/users.js:5`, roles list).
- `src/server.js`, changes: identifies refund callers by API key and not by the stated identifier,
  decides what a partner system may see (only orders it placed), and receives the provider's
  callbacks. Refunds, the total refunded and the refundable amount appear only through the view in
  F-04, behind the API key; the existing order view, which still trusts the stated identifier, is
  left as it is for everyone, so a customer's view stays as it is. Calls `src/refunds.js`,
  `src/orders.js`, `src/users.js`, `src/payment-provider.js`. Build like its existing handler
  (`src/server.js:26`).
- `migrations/0002_refunds.up.sql` and `migrations/0002_refunds.down.sql`, new: the refunds, the
  paid amount, the `partner` role and the key hash; written by data-model-full and staged until
  build-full applies them. Build like `migrations/0001_init.up.sql`.
- `test/refunds.test.js`, new: tests for `src/refunds.js` with a fake payment provider. Build like
  `test/orders.test.js`.

## 6. Flows

### F-01: Operator or partner system requests a refund (AC-01, AC-02, AC-03, AC-04, AC-04b, AC-05, AC-06, AC-07, AC-13, AC-14, AC-15)

1. A caller asks to refund an order with an amount, an optional reason, a request id of its own
   choosing and its API key.
2. Server finds the caller by its key (`src/users.js`, found by the key's hash).
   - key missing or unknown, or the caller is a customer → denied; nothing is recorded and nothing
     is sent to the payment provider (AC-15)
3. Server finds the order (`src/orders.js`, found by order id).
   - no such order, or the caller is a partner system and the order is not one it placed →
     answered as if the order did not exist (AC-14)
4. Refunds checks the amount.
   - not a whole number of cents greater than zero → blocked with the message that it must be, and
     nothing is recorded (AC-03)
5. Refunds checks the order has a paid amount.
   - none → blocked with the message that only a paid order can be refunded (AC-05)
6. Refunds, in one step with nothing between the check and the recording, reads the refunds of the
   order (found by order id), works out the refundable amount (paid amount minus the refunds that
   are done, pending, or failed with an outcome not yet known), and records the new refund as
   pending with its idempotency key, its request id, who asked and when.
   - the same caller already sent this request id (refunds found by caller and request id) → the
     first refund is returned unchanged, nothing new is recorded and nothing is sent to the
     payment provider (spec §8 default, spec §6.1 abuse case on repeated requests)
   - amount above the refundable amount → blocked with the message that a refund can never exceed
     what was paid minus earlier refunds, with the refundable amount; when two requests arrive
     together at most one is recorded and the other gets this answer (AC-04, AC-04b)
7. Payment provider part asks the provider to carry the refund out, with the refund's idempotency
   key and the 10 s limit, and hands the outcome back to Refunds, which writes the refund's state
   (found by the refund id recorded in step 6).
   - provider down or rejects the refund → Refunds sets the refund to failed and releases its
     amount because the outcome is known (AC-07)
   - no answer in 10 s → Refunds sets the refund to failed and keeps its amount held because the
     outcome is not known (AC-07, AC-12)
   - provider accepts → the refund stays pending (AC-06)
8. Refunds answers the caller with the refund and its refund state (AC-01, AC-13).

### F-02: Payment provider confirms a refund (AC-01, AC-02, AC-06, AC-12)

Background flow, started by the provider's callback.

1. Payment provider calls us with the confirmation of a refund and its idempotency key.
2. Payment provider part checks the callback is genuine.
   - not genuine → rejected; no refund changes
3. Refunds finds the refund (`src/store.js`, found by idempotency key). A refund already done → it
   does nothing and answers that it is done, so a repeated callback changes nothing.
   - no refund has that key → rejected; no refund changes
4. Refunds sets the refund to done, from pending or from failed, and it holds its amount for good.
   When the done refunds of the order add up to its paid amount, the order shows as a refunded
   order (AC-01, AC-02, AC-12).
   - the refund cannot be stored → the callback is answered as failed so the provider sends it
     again; we retry nothing ourselves and the number of times the provider sends again is open
     (§11); after the last failure a refund that was pending stays pending and shows as pending
     to every operator and partner system that looks at it (AC-06); a refund that was failed for
     no answer stays failed and keeps holding its amount, and an operator or partner system can
     retry it (F-03), where the same idempotency key makes the provider return the first result
     (AC-12)

### F-03: Operator or partner system retries a failed refund (AC-09, AC-10, AC-11, AC-12, AC-14, AC-15, AC-17)

1. A caller asks to retry a refund of an order, with its API key.
2. Server finds the caller and the order exactly as F-01 steps 2 and 3.
   - denied or hidden as in F-01 (AC-14, AC-15)
3. Refunds finds the refund (`src/store.js`, found by refund id within the order).
   - no such refund on that order → answered as if the refund did not exist (AC-14)
   - the refund is pending or done → blocked with the message that only a failed refund can be
     retried (AC-11)
4. Refunds, through the store's step that holds a failed refund again, reads the refunds of the
   order (found by order id), checks that a failed refund which no longer holds its amount still
   fits the refundable amount, counting every other refund, and holds its amount again as pending,
   all in one transaction. A failed refund that still holds its amount is set back to pending
   without a new check.
   - amount no longer fits → blocked with the message that a refund can never exceed what was paid
     minus earlier refunds, with the refundable amount (AC-10)
5. Payment provider part asks the provider again, with the same idempotency key and the 10 s limit,
   so the provider returns the money once even if the first attempt was carried out (AC-12).
   - provider down, rejects, or no answer in 10 s → refund set to failed as in F-01 step 7 (AC-09)
6. Refunds answers the caller with the refund and its refund state (AC-09, AC-17); when the
   provider confirms, F-02 sets it to done.

### F-04: Operator or partner system views an order's refunds (AC-08, AC-14, AC-15, AC-16)

1. A caller asks for an order's refunds with its API key.
2. Server finds the caller and the order exactly as F-01 steps 2 and 3.
   - denied or hidden as in F-01 (AC-14, AC-15)
3. Refunds reads the refunds of the order (`src/store.js`, found by order id) and works out the total
   refunded (done refunds only) and the refundable amount.
4. Server answers an operator with each refund's amount, refund state, who asked, when and the
   reason if one was given, plus the total refunded and the refundable amount (AC-08); it answers a
   partner system with each refund's amount and refund state, the total refunded and the
   refundable amount (AC-16).

### F-05: Payment provider confirms that an order was paid (no AC; it supplies the paid amount AC-04 and AC-05 rest on)

Background flow, started by the provider's callback.

1. Payment provider calls us with the order id and the amount paid, in integer cents.
2. Payment provider part checks the callback is genuine.
   - not genuine → rejected; no order changes
3. Orders finds the order (`src/store.js`, found by order id). An order that already has a paid
   amount → it does nothing and answers that it is recorded, so a repeated callback changes
   nothing.
   - no such order → rejected; nothing is recorded
4. Orders records the paid amount once.
   - it cannot be stored → the callback is answered as failed so the provider sends it again; we
     retry nothing ourselves and the provider's number of re-sends is open (§11); after the last
     failure the order still counts as never paid, so refund requests for it are blocked (AC-05)
     until the provider's callback is sent again

Not a flow: none; every acceptance criterion is in F-01 to F-04.

## 7. Running it

- No new service: refunds run in the existing HTTP server process (`npm start`).
- New settings from the environment: the payment provider's address and credentials, and what
  verifies its callbacks. Their names are set by tasks-full once the provider's interface is known
  (§11).
- A new migration, `0002`, is applied before the server starts with refunds on.
- The SQL database becomes required: orders and users stop living in memory (ADR-0003).
- The spec gives no request volume, so no scale limit is claimed here. The check-and-record step
  is safe across two requests in one server process and is meant to stay safe across several
  processes through the store's transaction; running more than one process is not part of this
  piece until the store is decided (§11).

## 8. Shared rules

- Money is integer cents everywhere, amounts included; an amount that is not a whole number of
  cents above zero is blocked (CLAUDE.md, AC-03).
- Orders are never deleted, and a refund is never deleted either: it only changes refund state
  (CLAUDE.md, spec §2 goal 2).
- Domain functions throw an `Error` with a readable message and the server maps it
  (`docs/architecture.md`, Errors).
- Exception for this piece: today the server answers an unknown caller, a missing order and a broken
  rule differently (`docs/architecture.md`, Errors and API); refunds add a fourth answer, denied,
  for a caller that is proven but not allowed, a customer (why: AC-15 must not look like AC-14,
  where a partner system must not learn that another partner's order exists).
- Every refund action requires a proven caller (an API key), never the stated identifier alone;
  keys are stored as a hash only, compared without leaking timing, and never logged (ADR-0002,
  spec §6.1).
- A partner system acts only on orders it placed; anything else is answered as if it did not exist
  (AC-14).
- A refund gets its idempotency key when it is recorded and every call to the provider for that
  refund carries it (ADR-0001).
- Every call to the payment provider has the 10 s limit (spec §6).
- A callback that is not verified changes nothing (spec §6.1).
- The free-text reason stays with us and is never sent to the payment provider (spec §6.1).
- A new refund id is the next integer, like orders (`docs/architecture.md`, IDs).
- Tests use `node:test`, one file per module, state reset before each test
  (`docs/architecture.md`, Tests).

## 9. Decisions

- ADR-0001: Send the payment provider an idempotency key per refund
- ADR-0002: Authenticate refund callers with an API key per caller
- ADR-0003: Record refunds in the SQL database, checked and recorded in one step

## 10. Checks

- Goal 1, never more than was paid: refunds above the refundable amount are blocked, and of two
  requests at the same moment at most one is recorded. Verified by: unit tests for AC-04 and
  AC-04b in `test/refunds.test.js`.
- Goal 2, never done before confirmed, never paid twice: a refund stays pending until the callback;
  a retry after no answer carries the same idempotency key and the fake provider returns the money
  once. Verified by: unit tests for AC-06 and AC-12.
- Goal 3 and the NFR "Refund requests recorded, including while the payment provider is down":
  99.9% or more. Verified by: a unit test that a refund is recorded while the provider is down
  (AC-07), and in production the metric the spec gives: refund requests that have a refund record
  divided by all allowed refund requests received, overall and during outages.
- NFR "Time limit on a call to the payment provider": 10 s. Verified by: a unit test with a
  provider that never answers, and in production the longest call duration and the count of calls cut
  off at the limit.
- NFR "Time to answer a refund request": 2 s or less at p95. Verified by: in production the p95 of
  the time from receiving a refund request to answering it, with an alert owned by the order-service
  team.
- Authorization, AC-14 and AC-15: a customer, an unknown key and another partner's order get no
  refund and nothing reaches the provider. Verified by: unit tests with a fake provider that fails
  the test when called.

## 11. Risks and open questions

- A slow payment provider makes refund requests slower than the 2 s p95 because the call is made
  inside the request → the 10 s limit caps the wait and the p95 is watched in production. Owner:
  order-service team
- A forged callback would mark a refund done without any money moving → every callback is verified
  before it changes anything (§8). Owner: order-service team
- A refund can stay pending for good if its confirmation never arrives, because only a failed
  refund can be retried (AC-11) → it shows as pending to those who look at it (AC-06); nothing
  chases it in this piece. Owner: order-service team
- Moving orders and users from memory to the database changes code and tests that already exist →
  the store keeps a reset for tests, like the modules have today. Owner: order-service team
- A leaked API key stays valid until it is replaced → see the debt below. Owner: order-service team
- Debt: no flow to rotate or revoke an API key, and no job that chases a refund that stays pending;
  both have to be paid before the two partner systems go live next quarter or the first refund
  that stays pending, whichever comes first.
- [ ] What is the payment provider's exact interface: the refund request, whether the key can be
  sent again for a refund it rejected, whether it also calls back on a failure, how a callback is
  verified, and how many times it sends a callback again? Default now: the design in §6 assumes the
  idempotency key is honoured on a repeat, the callback confirms only and is verified, and a
  rejected refund gets its retry under the same key. Owner: order-service team, due: before
  tasks-full
- [ ] How does the paid amount of an order reach us, since orders record no payment today? Default
  now: F-05, the payment provider's callback that an order was paid records it once on the order; an
  order without it counts as never paid (spec §8). The shape of that callback is part of the first
  question. Owner: order-service team, due: before tasks-full
- [ ] Which SQL engine does `src/store.js` use, given no dependencies and Node `>=18`? Default now:
  the standard library's built-in SQLite module, which exists only in newer Node releases, so
  `engines` is raised (§2 exception pending); a third-party driver is not an option under
  CLAUDE.md. Owner: order-service team, due: before tasks-full
- [ ] Is the caller's request id required on a refund request? Default now: it is optional; a
  repeat from the same caller with the same request id returns the first refund (F-01 step 6,
  spec §8). Owner: order-service team, due: before tasks-full
- [ ] How long may a refund stay pending before someone is told? Default now: no limit; it is
  shown as pending. Owner: order-service team, due: before tasks-full
- [ ] How do refunds made by hand in the payment provider's dashboard count against the refundable
  amount? Default now: they are recorded against their orders before those orders can be refunded
  here (spec §8). §6 does not assume it: a refund made by hand and not recorded here is not counted,
  so goal 1 holds only for refunds recorded here, and no part or step records them. Owner:
  order-service team, due: before tasks-full
- [ ] May a partner system retry a failed refund on an order it placed (spec §8)? Default now: yes,
  F-03 and F-04 assume it. Owner: order-service team, due: before tasks-full
- [ ] Should a customer looking at their own order see its refunds (spec §8)? Default now: no, the
  customer's view does not change (§2). Owner: order-service team, due: before tasks-full
- [ ] Security review of refunds, asked for by spec §6.1 (refunds move money and open a permission
  boundary for partner systems)? Default now: run it on the built code. Owner: order-service team,
  due: before ship-full

ADR-0001 answers spec §8, the question on late or missing answers, differently from its default:
the spec default has a retry check the outcome before any money is sent, and the owner chose that
the provider does it through the idempotency key. The spec question can be closed on that basis.

## 12. Words

New terms, in `CONTEXT.md`: Idempotency key, API key, Paid amount
