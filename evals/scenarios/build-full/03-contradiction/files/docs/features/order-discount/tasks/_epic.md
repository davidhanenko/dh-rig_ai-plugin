# Epic — order-discount

> **Spec:** [spec.md](../spec.md) · **Status:** [tracker.md](./tracker.md) · **For build-full:**
> [tasks.json](../tasks.json)

## Goal

An operator takes an exact amount of money off an order's total, and a percent discount comes to
the nearest cent (spec §2).

## Scope

- **In:** `src/orders.js`, `test/orders.test.js`.
- **Out:** customer coupons, several fixed discounts on one order, an HTTP route (spec §3).

## Waves

- **Wave 1:** T1 Take a fixed amount off an order.
- **Wave 2:** T2 Round a percent discount to the nearest cent (after T1).

## Verification

Verifier: not needed — no dependency, build or shared interface changes.

## Rules no task may break

- Money is integer cents everywhere (CLAUDE.md).
- Orders are never deleted (CLAUDE.md).
