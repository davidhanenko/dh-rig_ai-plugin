# Context

## Glossary

- Customer: a person who places and views their own orders. Not a partner system, which orders on behalf of its own customers.
- Operator: a staff member who can view any order. Not a customer.
- Partner system: another company's system that places orders for its customers through us, using the outside API. Not an operator or a customer.
- Outside API: the interface other companies' systems use to work with us. Not the payment provider's dashboard.
- Order: a record of what was bought; it is never deleted. Not a payment.
- Payment provider: the outside company that moves the money for payments and refunds. Not a partner system.
- Refund: a return of all or part of the money paid for one order, recorded against that order. Not a chargeback, a dispute, store credit or a discount.
- Refund state: where a refund stands: pending (recorded, waiting for the payment provider's confirmation and not failed), done (the payment provider confirmed it) or failed (the payment provider was down, rejected it or gave no answer in time). Not the order's status.
- Refundable amount: what was paid for an order minus its earlier refunds: those done, those pending and those failed whose outcome is not yet known. Not the order total.
- Refunded order: an order whose whole paid amount has been refunded; it stays on record, marked refunded. Not a cancelled or deleted order.
