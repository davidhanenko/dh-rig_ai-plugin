# Architecture decision records

One record per hard-to-undo decision. Format and gate: the `design-full` skill's ADR template.

| ADR | Title | Status | Area |
|---|---|---|---|
| 0001 | Send the payment provider an idempotency key per refund | Accepted | `src/refunds.js`, `src/payment-provider.js`, refunds |
| 0002 | Authenticate refund callers with an API key per caller | Accepted | `src/server.js`, `src/users.js`, refund actions |
| 0003 | Record refunds in the SQL database, checked and recorded in one step | Accepted | `src/store.js`, `src/orders.js`, `src/users.js`, `src/refunds.js`, `migrations/` |
