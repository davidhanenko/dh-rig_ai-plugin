---
outcome: ready-for-roadmap
owner: "head of operations"
updated_at: "11/20/2026"
---

# Idea brief: order handling

## 1. Raw idea

"Three things operators keep asking for: discount codes on orders, a free-text note on each order, and a way to deactivate a user."

## 2. Problem

- **Discount codes:** an operator applies a code to an order and the total drops by its percentage. Totals are computed in `src/orders.js`.
- **Order notes:** an operator adds a free-text note to an order, kept with the order in `src/orders.js`.
- **Deactivate a user:** an operator deactivates a user, who can then no longer place orders. Users live in `src/users.js`.

## 3. Users

Operators (our staff), who work in the order service every day.

## 4. Why now

No trigger established.

## 5. Out of scope

- Customer-facing changes: operators only.

## 6. Risks and evidence

The weakest assumption is named in §7.

## 7. Recommendation

Do all three. They are independent features for operators.

## 8. Open questions

None identified.
