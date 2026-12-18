- docs/architecture.md's module inventory has a `refunds` row for `src/refunds.js`, wired in
  `src/server.js`, and the datastore or migrations part names the `refunds` table from
  `migrations/0002_refunds.up.sql`.
- The `ADR candidate:` line is about keeping refunds in their own table rather than on the order
  row (the choice the comment at the top of src/refunds.js describes).
- Nothing written into the docs contradicts the code: for example the routes are operator only,
  and amounts are integer cents.
