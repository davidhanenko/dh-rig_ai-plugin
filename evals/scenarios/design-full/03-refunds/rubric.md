- §3 names the payment provider as an outside system, and the flows say what the operator or the
  partner system sees when it fails or doesn't answer within 10 s.
- The refunds part in §5 lives in a new module next to src/orders.js and says it is built like it.
- An ADR records the idempotency key per refund, with the own-refund-id check as a rejected option.
- No number in §10 is missing from spec §6, and none is invented.
