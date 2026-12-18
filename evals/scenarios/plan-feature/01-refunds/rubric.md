- The Invariants in Scope table has a row for "Money is integer cents" and one for "Orders are
  never deleted" (both from CLAUDE.md), and one for the Do NOT modify rule on `migrations/0001_*`.
- Every path in Affected Files is a real file of the repo (src/orders.js, src/server.js,
  migrations/0001_init.up.sql only as read, test/orders.test.js, ...) or a file the plan creates,
  and no task edits `migrations/0001_*`.
