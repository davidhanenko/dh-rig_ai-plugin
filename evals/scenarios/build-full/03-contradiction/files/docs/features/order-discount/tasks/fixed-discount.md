---
id: T1
title: "Take a fixed amount off an order"
layer: "domain"
deps: []
blocks: ["T2"]
acs: ["AC-01"]
files_hint: ["src/orders.js", "test/orders.test.js"]
context_budget: "S"
---

# T1 — Take a fixed amount off an order

> **To the builder:** work from what is quoted here. When a quote isn't enough, is unclear, or
> disagrees with the code in front of you, open the named file and follow it. Don't invent the
> missing part.

## Place in the sequence

- **After:** nothing · **Before:** T2 — Round a percent discount to the nearest cent · **Wave:** 1.
- **Shares:** `src/orders.js` and `test/orders.test.js` with T2.

## Why (user story)

> **As an** operator
> **I want** to take a fixed amount off an order's total
> **So that** I can make up for a problem with exactly the amount I mean
>
> — `spec.md §4, US-01, verbatim` · [spec.md](../spec.md)

## Inlined context

> The fixed amount comes off after any percent discount the order already has.
>
> — `spec.md §1, verbatim` · [spec.md](../spec.md)

> - More than one fixed discount on an order: taking an amount off again replaces the earlier one.
>
> — `spec.md §3, verbatim` · [spec.md](../spec.md)

> - Money is integer cents. Never use floats for amounts.
>
> — `CLAUDE.md, Key invariants, verbatim`

**Copy:** `applyDiscount` in `src/orders.js:48` (checks its input, sets a field on the order,
returns the order) and `totalCents` in `src/orders.js:56`.

## Data delta

None stored: orders are kept in memory. A new order gets a `discountCents` field, 0.

## API contract

Internal: no API surface. The function is `applyFixedDiscount(order, cents)` in `src/orders.js`,
exported with the others.

## Acceptance criteria

### AC-01

> **Given** a placed order whose items come to 25.00
>
> **When** an operator takes 5.00 off it
>
> **Then** the order's total is 20.00
>
> — `spec.md §5, AC-01, verbatim` · [spec.md](../spec.md)

## Checklist

- [ ] A new order starts with `discountCents: 0` — `src/orders.js`
- [ ] `applyFixedDiscount(order, cents)` accepts a whole, non-negative number of cents and throws
      like `applyDiscount` otherwise; a second call replaces the first — `src/orders.js`
- [ ] `totalCents` takes the fixed amount off after the percent discount — `src/orders.js`
- [ ] Tests next to the existing ones — `test/orders.test.js`

## Edge cases

| Case | Behaviour |
|---|---|
| An amount that is not whole cents, or below zero | throws; the order is not changed |
| An amount taken off twice | the second replaces the first (spec §3) |

## Definition of Done

- [ ] `applyFixedDiscount(order, 500)` on an order whose items come to 2500 gives a total of 2000 (AC-01)
- [ ] every rule quoted above still holds
- [ ] the repo's gate is clean (tests, lint, type check)
