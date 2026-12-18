# order-service

A small order service. Customers place orders; operators can see any order. Totals are integer
cents; a whole-percent discount can be applied to an order.

```
npm test     # node --test
npm start    # HTTP on :3000, caller identified by the x-user-id header
```
