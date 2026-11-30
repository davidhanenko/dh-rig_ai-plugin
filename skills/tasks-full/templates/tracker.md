# Tracker — <slug>

> Where each task stands. build-full updates **Status** and **Step** as it works and commits them
> with the task, so this table shows where a run is, or where it stopped.
> Status: `todo` · `in_progress` · `blocked` · `done`, the same as `tasks.json`.
> Step: `SELECT` · `RED` · `GREEN` · `REFACTOR` · `GATE` · `COMMIT` (`—` before the task starts).
> A `blocked` row has its reason in Step, e.g. `GATE — lint red after 3 retries`.

| # | Task | Layer | Blocked by | Status | Step |
|---|---|---|---|---|---|
| T1 | <title> | migration | — | todo | — |
| T2 | <title> | domain | — | todo | — |
| T3 | <title> | app | T1, T2 | todo | — |
| T4 | <title> | ports | T3 | todo | — |
| T5 | <title> | ui | T4 | todo | — |

**Total:** <N> tasks in <W> waves.
