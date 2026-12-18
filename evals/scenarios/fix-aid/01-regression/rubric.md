- The fix record's Cause cites a line of totalCents in src/orders.js (lines 63–67), says the floor
  at zero comes before the fixed amount is taken off, and says why the tests missed it (no test
  for AC-02).
- The fix changes only what makes the total stop at zero in totalCents; no tidy-up or other
  change rides along in the fix commit.
