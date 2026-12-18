# Tracker — order-discount

> Where each task stands. build-full updates **Status** and **Step** as it works and commits them
> with the task, so this table shows where a run is, or where it stopped.
> Status: `todo` · `in_progress` · `blocked` · `done`, the same as `tasks.json`.
> Step: `SELECT` · `RED` · `GREEN` · `REFACTOR` · `GATE` · `COMMIT` (`—` before the task starts).
> A `blocked` row has its reason in Step, e.g. `GATE — lint red after 3 retries`.

| # | Task | Layer | Blocked by | Status | Step |
|---|---|---|---|---|---|
| T1 | Take a fixed amount off an order | domain | — | done | COMMIT |
| T2 | Keep an order's total from going below zero | domain | T1 | in_progress | GREEN |

**Total:** 2 tasks in 2 waves.
