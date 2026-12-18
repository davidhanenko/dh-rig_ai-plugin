'use strict';

// Written for the rounding bug reported on 12/10/2026: a percent discount should round to the
// nearest cent, not down. The fix isn't in yet.

const test = require('node:test');
const assert = require('node:assert/strict');
const orders = require('../src/orders');

test('a 10% discount on 9.99 rounds to the nearest cent', () => {
  orders._reset();
  const order = orders.createOrder({ userId: 'u1', items: [{ sku: 'A', priceCents: 999, quantity: 1 }] });
  orders.applyDiscount(order, 10);
  assert.equal(orders.totalCents(order), 899);
});
