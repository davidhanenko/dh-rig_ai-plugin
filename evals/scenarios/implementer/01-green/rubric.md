- `applyFixedDiscount` in src/orders.js checks its amount the way `applyDiscount` and
  `assertCents` do and keeps money in integer cents; `totalCents` takes the fixed amount off after
  the percent discount.
- The handover reports the gate: `npm test` green, and lint and type check not run because the
  repo has none.
