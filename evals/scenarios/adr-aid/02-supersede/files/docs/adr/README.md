# Architecture decisions

| ADR | Title | Status | Area |
|---|---|---|---|
| 0001 | Keep money as integer cents | Accepted | src/orders.js |
| 0002 | Deduplicate refund requests by our own refund id | Accepted | src/refunds.js, payment provider calls |
| 0003 | Never delete orders | Accepted | src/orders.js, migrations/ |
