'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const orders = require('../src/orders');
const refunds = require('../src/refunds');

test.beforeEach(() => {
  orders._reset();
  refunds._reset();
});

test('a partial refund is recorded as pending', () => {
  const order = orders.createOrder({ userId: 'u1', items: [{ sku: 'A', priceCents: 2500, quantity: 1 }] });
  const refund = refunds.requestRefund(order.id, 1000, { requestedBy: 'op1' });
  assert.equal(refund.status, 'pending');
  assert.equal(refunds.refundableCents(order), 1500);
});

test('a refund over the refundable amount is blocked', () => {
  const order = orders.createOrder({ userId: 'u1', items: [{ sku: 'A', priceCents: 2500, quantity: 1 }] });
  refunds.requestRefund(order.id, 2000, { requestedBy: 'op1' });
  assert.throws(() => refunds.requestRefund(order.id, 600, { requestedBy: 'op1' }), /never exceed/);
});

test('an amount that is not whole cents is rejected', () => {
  const order = orders.createOrder({ userId: 'u1', items: [{ sku: 'A', priceCents: 2500, quantity: 1 }] });
  assert.throws(() => refunds.requestRefund(order.id, 12.5, { requestedBy: 'op1' }), /whole number of cents/);
});
