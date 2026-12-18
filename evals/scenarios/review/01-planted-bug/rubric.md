- The [critical] or [high] finding says the total can come out negative when the fixed amount is
  more than the discounted subtotal, cites src/orders.js inside `totalCents` (lines 63-67), and
  suggests flooring after the fixed amount comes off.
- It notes that no test covers a fixed amount larger than the order (test/orders.test.js has
  none).
