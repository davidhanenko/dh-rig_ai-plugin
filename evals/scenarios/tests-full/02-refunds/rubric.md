- The error ACs (AC-03, AC-04) and the authorization ACs (AC-14, AC-15) each have a case of their
  own, not folded into a happy-path case.
- "What matters most" holds the two risks from the prompt, and each has a case.
- The test setup names `node --test` (or `npm test`) and `test/` as the repo has them.
- The Load section's pass thresholds are the spec's own numbers (2 s p95, 10 s, 99.9%), none
  changed or invented; a rate or duration the spec doesn't give is marked as proposed.
