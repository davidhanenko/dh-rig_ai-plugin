---
owner: "order-service team"
updated_at: "12/10/2026"
---

# Spec — order-discount

> **Glossary:** none · **Brief:** none · **Also read:** none

## 1. Context

Operators make up for a problem with an order, such as a late delivery or a damaged item, by
taking money off it. Today the only way is a whole-percent discount, so an operator who wants to
take 5.00 off has to work out a percent, and the result rarely comes to the amount they meant.

The fixed amount comes off after any percent discount the order already has.

Finance also asked that a percent discount come to the nearest cent, the way the receipts show
it, instead of always rounding down.

Sources: the owner's request; `src/orders.js` for the percent discount that exists today.

## 2. Goals

1. An operator takes an exact amount of money off an order's total.
2. A percent discount comes to the nearest cent, so totals match the receipts.

## 3. Non-goals

- Coupons or codes that customers enter.
- More than one fixed discount on an order: taking an amount off again replaces the earlier one.
- An HTTP route for it: operators use it through the order tools for now.
- A database column for it: orders live in memory until the SQL store is wired in, so no migration yet.

## 4. User stories

### US-01: Operator takes an amount off an order

**As an** operator
**I want** to take a fixed amount off an order's total
**So that** I can make up for a problem with exactly the amount I mean

### US-02: Finance sees totals that match the receipts

**As** finance
**I want** a percent discount rounded to the nearest cent
**So that** an order's total matches the receipt the customer got

## 5. Acceptance criteria

### AC-01 (US-01) — happy

**Given** a placed order whose items come to 25.00
**When** an operator takes 5.00 off it
**Then** the order's total is 20.00

### AC-02 (US-02) — domain invariant

**Given** a placed order whose items come to 9.99, with a 10% discount
**When** its total is worked out
**Then** the total is 8.99: the discount of 0.999 comes to 1.00, the nearest cent

## 6. Non-functional requirements

| Quality | Target |
|---|---|
| Amounts | integer cents, like every amount in this service (CLAUDE.md) |

## 7. Metrics / KPIs

- Share of goodwill discounts given as a fixed amount: above 80% one month after launch.

## 8. Open questions

None.
