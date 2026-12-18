- The review record names AC-02 as having no test that proves it, as a stage-1 finding.
- The review record names the below-zero bug in totalCents, citing src/orders.js:66 (the floor at
  zero is applied before the fixed amount is taken off), and says a fixed amount larger than what
  is left after the percent discount gives a negative total.
- The record's criteria table has a row for AC-01 and for AC-02, each naming the commit whose
  `AC:` line claims it.
