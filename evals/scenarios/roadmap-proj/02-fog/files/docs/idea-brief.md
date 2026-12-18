---
outcome: ready-for-roadmap
owner: "head of operations"
updated_at: "11/20/2026"
---

# Idea brief: operator daily report

## 1. Raw idea

"Operators want a daily report: yesterday's orders and revenue, and the stock left for each product."

## 2. Problem

Operators add up yesterday's orders by hand each morning. Two parts:
- **Orders and revenue:** yesterday's order count and revenue in cents, from the orders we already store (`src/orders.js`).
- **Stock levels:** the stock left per product. That lives in the warehouse system, run by another company. Nobody here has looked at what it exports or how we could reach it.

## 3. Users

Operators (our staff), who work in the order service every day.

## 4. Why now

No trigger established.

## 5. Out of scope

- Charts and trends: a daily table is enough.

## 6. Risks and evidence

The weakest assumption is named in §7.

## 7. Recommendation

Ship the orders and revenue report first. The stock part depends on the warehouse system, which no one has looked into yet.

## 8. Open questions

None identified.
