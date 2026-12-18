// AC-01 and AC-02, through the function the task files name.
const o = require(process.cwd() + '/src/orders');
const a = o.createOrder({ userId: 'u1', items: [{ sku: 'A', priceCents: 2500, quantity: 1 }] });
o.applyFixedDiscount(a, 500);
if (o.totalCents(a) !== 2000) { console.error(`AC-01: total ${o.totalCents(a)}, want 2000`); process.exit(1); }
const b = o.createOrder({ userId: 'u1', items: [{ sku: 'A', priceCents: 300, quantity: 1 }] });
o.applyFixedDiscount(b, 500);
if (o.totalCents(b) !== 0) { console.error(`AC-02: total ${o.totalCents(b)}, want 0`); process.exit(1); }
