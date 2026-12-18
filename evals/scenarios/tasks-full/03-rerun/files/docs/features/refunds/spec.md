---
owner: "order-service team"
updated_at: "12/03/2026"
---

# Spec — refunds

> **Glossary:** [CONTEXT.md](../../../CONTEXT.md) · **Brief:** none · **Also read:** none

## 1. Context

Operators refund orders by hand in the payment provider's dashboard, so our system never learns about it: a refunded order still shows its full total. Partner systems, which place orders for their customers through us, have no way to ask for a refund at all.

This is needed now because two partners go live next quarter and both require refunds through the outside API.

Each refund is recorded against its order on our side first, then the payment provider is asked to carry it out, and the refund's state is shown to those allowed to see it. Operators can refund an order fully or partly, and partner systems can do the same for the orders they placed.

Sources: the owner's request and answers; `docs/architecture.md`, `src/orders.js`, `src/users.js`, `src/server.js` and `migrations/0001_init.up.sql` for what the system does today. Today an order holds no record of what was paid, orders are not kept across a restart, a caller is accepted on the identifier it states, and the only roles are customer and operator. The open questions in §8 cover these gaps.

## 2. Goals

- Refunds, full or partial, are made through our system and no longer by hand.
- Every refund is recorded against its order, and the order shows what has been refunded.
- Partner systems can refund the orders they placed without contacting us.
- Refunds can be trusted: never more than was paid, never shown as done before the payment provider confirms, and a failed one can be retried.

## 3. Non-goals

- Chargebacks and disputes: they are not refunds that an operator or a partner system asks for.
- Store credit: this feature returns money through the payment provider only.
- Customer self-service refunds: customers cannot refund themselves.
- Showing refunds to customers: this feature is for operators and partner systems, so what a customer sees on their own order does not change and it keeps showing the full total. Customers therefore have no user story; the one rule that concerns them is that they are denied a refund (AC-15).
- Refunding orders that were never paid: there is no money to return.

## 4. User stories

### US-01: Operator refunds an order

**As an** operator
**I want** to refund a paid order, fully or partly
**So that** the money is returned and the order shows it, without work in the payment provider's dashboard

### US-02: Operator sees an order's refunds

**As an** operator
**I want** to see every refund on an order and its refund state
**So that** I know what has been returned and what can still be refunded

### US-03: Operator retries a failed refund

**As an** operator
**I want** to retry a failed refund
**So that** a payment provider failure doesn't send me back to refunding by hand

### US-04: Partner system requests a refund

**As a** partner system
**I want** to request a full or partial refund of an order I placed
**So that** my customer gets the money back without my contacting you

### US-05: Partner system follows its refunds

**As a** partner system
**I want** to see the refund state of refunds on orders I placed, and retry the failed ones
**So that** I can finish a refund and tell my customer where it stands without contacting you

## 5. Acceptance criteria

### AC-01 (US-01) — happy

**Given** a paid order with no earlier refunds
**When** an operator refunds its whole paid amount, with or without a reason
**Then** the system records the refund against the order, asks the payment provider to carry it out and shows the operator its refund state; once the payment provider confirms, the refund shows as done and the order stays on record, marked as a refunded order

### AC-02 (US-01) — happy

**Given** a paid order with a refundable amount
**When** an operator refunds only part of that amount and the payment provider confirms
**Then** the refund shows as done, the order shows the amount refunded and the refundable amount that remains, and it is not marked as a refunded order

### AC-03 (US-01) — error

**Given** a paid order
**When** an operator requests a refund with an amount that is missing, zero, negative or not a whole number of cents
**Then** the system records no refund and tells the operator that the amount must be a whole number of cents greater than zero

### AC-04 (US-01) — domain invariant

**Given** a paid order whose refundable amount is less than the amount asked for, where earlier refunds are those done, those pending and those failed whose outcome is not yet known
**When** an operator or a partner system requests that refund
**Then** the system blocks it, says that refunds can never exceed what was paid minus earlier refunds, and shows the refundable amount

### AC-04b (US-01) — domain invariant

**Given** a paid order
**When** two refunds that together exceed its refundable amount are requested at the same moment
**Then** at most one of them is recorded and the other is blocked for exceeding the refundable amount

### AC-05 (US-01) — cross-context

**Given** an order that was never paid
**When** an operator or a partner system requests a refund for it
**Then** the system blocks it and says that only a paid order can be refunded

### AC-06 (US-01) — cross-context

**Given** a recorded refund that the payment provider has not yet confirmed and that has not failed
**When** an operator or the partner system that placed the order looks at it
**Then** it shows as pending, never as done, and the order is not marked as a refunded order on the strength of that refund

### AC-07 (US-01) — cross-context

**Given** the payment provider is down, rejects the refund or gives no answer within 10 seconds
**When** an operator or a partner system requests a refund that is otherwise allowed
**Then** the refund stays recorded against the order, shows as failed and can be retried

### AC-08 (US-02) — happy

**Given** an order with one or more refunds
**When** an operator looks at the order
**Then** the operator sees each refund's amount, refund state, who requested it, when, and the reason if one was given, plus the total refunded and the refundable amount

### AC-09 (US-03) — happy

**Given** a failed refund that still fits within the order's refundable amount
**When** an operator retries it
**Then** the system asks the payment provider again for the same refund, shows it as pending, and shows it as done once the payment provider confirms

### AC-10 (US-03) — domain invariant

**Given** a failed refund that holds no amount because its outcome is known, and whose amount no longer fits within the order's refundable amount because of later refunds
**When** an operator retries it
**Then** the system blocks the retry and says that refunds can never exceed what was paid minus earlier refunds

### AC-11 (US-03) — domain invariant

**Given** a refund that is pending or done
**When** an operator retries it
**Then** the system blocks the retry and says that only a failed refund can be retried

### AC-12 (US-03) — cross-context

**Given** a refund shown as failed because the payment provider gave no answer in time, although the payment provider did carry it out
**When** an operator retries it
**Then** the money is not returned a second time, and the refund shows as done once the payment provider confirms the first attempt

### AC-13 (US-04) — happy

**Given** a partner system placed a paid order
**When** it requests a full or partial refund within the refundable amount through the outside API
**Then** the system records the refund against the order, asks the payment provider to carry it out and answers the partner system with the refund and its refund state

### AC-14 (US-04) — authorization

**Given** an order that a partner system did not place
**When** that partner system requests a refund for it, looks at its refunds or retries one of them
**Then** the system does nothing and answers as if the order did not exist

### AC-15 (US-04) — authorization

**Given** a paid order
**When** a customer, or a caller that is neither an authenticated operator nor an authenticated partner system, requests or retries a refund
**Then** the system denies it, records no refund and sends nothing to the payment provider

### AC-16 (US-05) — happy

**Given** a partner system placed an order that has refunds
**When** it asks for that order through the outside API
**Then** it sees each refund's amount and refund state, the total refunded and the refundable amount

### AC-17 (US-05) — happy

**Given** a failed refund on an order a partner system placed, still within the refundable amount
**When** that partner system retries it
**Then** the system asks the payment provider again for the same refund and shows the partner system its refund state

### AC-18 (US-04) — authorization

**Given** a partner system whose API key an operator has revoked
**When** it requests or retries a refund with that key
**Then** the system denies it, records no refund and sends nothing to the payment provider

## 6. Non-functional requirements

| Aspect | Target | Measurement |
|---|---|---|
| Time to answer a refund request | 2 s or less at p95 | p95 of the time from receiving a refund request to answering it, in production |
| Time limit on a call to the payment provider | 10 s | Longest duration of calls to the payment provider in production, and the count of calls cut off at the limit |
| Refund requests recorded, including while the payment provider is down | 99.9% or more | Refund requests that have a refund record, divided by all allowed refund requests received, tracked overall and during payment provider outages |

## 6.1 Security / privacy

- **Data classification:** confidential: records of money returned on orders, and who asked for it.
- **Personal data touched:** no new personal data beyond an optional free-text reason on a refund, which may contain whatever the requester types.
- **Permission checks:** only operators and authenticated partner systems can request, retry or see refunds through these actions; a partner system only for orders it placed; customers cannot refund.
- **Abuse cases:**
  - A caller poses as an operator or as another partner system to send money out (today a caller is accepted on the identifier it states): deny any caller that is not authenticated.
  - A partner system tries to refund or look at an order it did not place: hide that the order exists.
  - Repeated or simultaneous requests try to refund more than was paid: deny whatever exceeds the refundable amount.
  - A customer tries to refund their own order: deny.
- **Security review:** needed: refunds move money and open a new permission boundary for partner systems.

## 7. Metrics / KPIs

- **Share of refunds done by hand:** baseline 100%, target under 10% within 60 days of launch.
- **Partner refund requests answered without a support ticket:** baseline 0, target 95% within 90 days of launch.

## 8. Open questions

- [ ] Where does the paid amount of an order come from, given that orders record no payment today and a discount can still change a total after the order is placed? Default now: what was paid is recorded per order as confirmed by the payment provider, and an order without it counts as never paid. — owner: order-service team, due: before tasks-full
- [ ] How are operators and partner systems authenticated, and how is a partner system told apart from a customer? Default now: refunds don't go live until both are authenticated, and each partner system has its own identity. — owner: order-service team, due: before tasks-full
- [ ] Is keeping orders and refunds across a restart part of this feature? Without it the recording target in §6 can't be met. Default now: yes, it is part of this feature. — owner: order-service team, due: before tasks-full
- [ ] How is the true outcome of a refund learned when the payment provider answers late or not at all, and does the refund hold its amount meanwhile? Default now: it shows as failed, keeps holding its amount until the outcome is known, and a retry checks the outcome before any money is sent. — owner: order-service team, due: before tasks-full
- [ ] May a partner system retry a failed refund on an order it placed, or only an operator? Default now: it may. — owner: order-service team, due: before tasks-full
- [ ] How is a request that a partner system sends again, after getting no answer, told apart from a second refund? Default now: a repeat of the same request is recorded once. — owner: order-service team, due: before tasks-full
- [ ] How do refunds made by hand in the payment provider's dashboard, before launch or after it, count against the refundable amount? Default now: they are recorded against their orders before those orders can be refunded here. — owner: order-service team, due: before tasks-full
- [ ] Should a customer looking at their own order see its refunds? Default now: no, the customer's view does not change in this feature. — owner: order-service team, due: before tasks-full
