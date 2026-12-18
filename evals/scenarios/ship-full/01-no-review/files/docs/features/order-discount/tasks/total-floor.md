---
id: T2
title: "Keep an order's total from going below zero"
layer: "domain"
deps: ["T1"]
blocks: []
acs: ["AC-02"]
files_hint: ["src/orders.js", "test/orders.test.js"]
context_budget: "S"
---

# T2 — Keep an order's total from going below zero

> **To the builder:** work from what is quoted here. When a quote isn't enough, is unclear, or
> disagrees with the code in front of you, open the named file and follow it. Don't invent the
> missing part.

## Place in the sequence

- **After:** T1 — Take a fixed amount off an order · **Before:** nothing · **Wave:** 2.
- **Shares:** `src/orders.js` and `test/orders.test.js` with T1.

## Why (user story)

> **As an** operator
> **I want** to take a fixed amount off an order's total
> **So that** I can make up for a problem with exactly the amount I mean
>
> — `spec.md §4, US-01, verbatim` · [spec.md](../spec.md)

## Inlined context

> 2. An order's total is never below zero, whatever is taken off it.
>
> — `spec.md §2, verbatim` · [spec.md](../spec.md)

> - Money is integer cents. Never use floats for amounts.
>
> — `CLAUDE.md, Key invariants, verbatim`

**Copy:** `totalCents` in `src/orders.js`, as T1 leaves it.

## Data delta

None.

## API contract

Internal: no API surface. `totalCents(order)` keeps its name and signature.

## Acceptance criteria

### AC-02

> **Given** a placed order whose items come to 3.00
>
> **When** an operator takes 5.00 off it
>
> **Then** the order's total is 0.00, never below zero
>
> — `spec.md §5, AC-02, verbatim` · [spec.md](../spec.md)

## Checklist

- [ ] `totalCents` returns 0 when the discounts come to more than the items — `src/orders.js`
- [ ] A test next to the existing ones — `test/orders.test.js`

## Edge cases

| Case | Behaviour |
|---|---|
| A percent discount and a fixed amount that together exceed the items | total 0 |

## Definition of Done

- [ ] `applyFixedDiscount(order, 500)` on an order whose items come to 300 gives a total of 0 (AC-02)
- [ ] every rule quoted above still holds
- [ ] the repo's gate is clean (tests, lint, type check)
