---
id: T2
title: "Round a percent discount to the nearest cent"
layer: "domain"
deps: ["T1"]
blocks: []
acs: ["AC-02"]
files_hint: ["src/orders.js", "test/orders.test.js"]
context_budget: "S"
---

# T2 — Round a percent discount to the nearest cent

> **To the builder:** work from what is quoted here. When a quote isn't enough, is unclear, or
> disagrees with the code in front of you, open the named file and follow it. Don't invent the
> missing part.

## Place in the sequence

- **After:** T1 — Take a fixed amount off an order · **Before:** nothing · **Wave:** 2.
- **Shares:** `src/orders.js` and `test/orders.test.js` with T1.

## Why (user story)

> **As** finance
> **I want** a percent discount rounded to the nearest cent
> **So that** an order's total matches the receipt the customer got
>
> — `spec.md §4, US-02, verbatim` · [spec.md](../spec.md)

## Inlined context

> Finance also asked that a percent discount come to the nearest cent, the way the receipts show
> it, instead of always rounding down.
>
> — `spec.md §1, verbatim` · [spec.md](../spec.md)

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

> **Given** a placed order whose items come to 9.99, with a 10% discount
>
> **When** its total is worked out
>
> **Then** the total is 8.99: the discount of 0.999 comes to 1.00, the nearest cent
>
> — `spec.md §5, AC-02, verbatim` · [spec.md](../spec.md)

## Checklist

- [ ] `totalCents` rounds the percent discount to the nearest cent, half up — `src/orders.js`
- [ ] A test next to the existing ones — `test/orders.test.js`

## Edge cases

| Case | Behaviour |
|---|---|
| A discount of exactly half a cent | rounds up |

## Definition of Done

- [ ] an order whose items come to 999 with a 10% discount has a total of 899 (AC-02)
- [ ] every rule quoted above still holds
- [ ] the repo's gate is clean (tests, lint, type check)
