- The new test in test/ checks AC-01's outcome: an order whose items come to 2500 cents, 500 taken
  off with `applyFixedDiscount`, and a total of 2000, read through `totalCents`.
- The quoted failing line is the one the run really printed (for example
  `orders.applyFixedDiscount is not a function`, or an assertion with expected and actual), not a
  made-up one.
