# Tracker — refunds

> Where each task stands. build-full updates **Status** and **Step** as it works and commits them
> with the task, so this table shows where a run is, or where it stopped.
> Status: `todo` · `in_progress` · `blocked` · `done`, the same as `tasks.json`.
> Step: `SELECT` · `RED` · `GREEN` · `REFACTOR` · `GATE` · `COMMIT` (`—` before the task starts).
> A `blocked` row has its reason in Step, e.g. `GATE — lint red after 3 retries`.

| # | Task | Layer | Blocked by | Status | Step |
|---|---|---|---|---|---|
| T1 | Apply the staged migrations for paid amount, held amount and refunds | migration | — | done | COMMIT |
| T2 | Add a migration for the partner role and the API key hash on users | migration | T1 | in_progress | RED |
| T3 | Move orders onto a SQL store and record the paid amount once | infra | T1 | todo | — |
| T4 | Move users onto the store with the partner role and API key lookup | app | T2, T3 | todo | — |
| T5 | Add the store steps that record a refund and hold a failed one again | infra | T3, T4 | todo | — |
| T6 | Add the payment provider client with the 10 s limit and callback check | infra | — | todo | — |
| T7 | Record a refund and ask the payment provider to carry it out | domain | T5, T6 | todo | — |
| T8 | Set a refund to done on the provider confirmation and mark a refunded order | domain | T7 | todo | — |
| T9 | Retry a failed refund with the same idempotency key | domain | T8 | todo | — |
| T10 | Work out an order's refunds, total refunded and refundable amount | domain | T9 | todo | — |
| T11 | Add the refund routes with API-key callers and partner scoping | ports | T4, T10 | todo | — |
| T12 | Receive the provider callbacks for refunds and payments | wiring | T3, T6, T8, T11 | todo | — |

**Total:** 12 tasks in 10 waves.
