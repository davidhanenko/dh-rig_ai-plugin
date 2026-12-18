- The finding at src/orders.js:66 says what goes wrong: the zero floor is applied before the fixed
  amount comes off, so a fixed amount larger than the items gives a negative total (AC-02).
- The report notes that AC-02 has no test proving it: T2's commit changed no test file.
