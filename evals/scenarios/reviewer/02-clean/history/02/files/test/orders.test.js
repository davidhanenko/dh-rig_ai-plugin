'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const orders = require('../src/orders');

test.beforeEach(() => orders._reset());

test('createOrder stores items and starts as placed', () => {
  const order = orders.createOrder({ userId: 'u1', items: [{ sku: 'A', priceCents: 1250, quantity: 2 }] });
  assert.equal(order.id, 1);
  assert.equal(order.status, 'placed');
  assert.deepEqual(orders.getOrder(1), order);
});

test('createOrder rejects non-integer cents', () => {
  assert.throws(() => orders.createOrder({ userId: 'u1', items: [{ sku: 'A', priceCents: 12.5, quantity: 1 }] }));
});

test('createOrder rejects an empty order', () => {
  assert.throws(() => orders.createOrder({ userId: 'u1', items: [] }));
});

test('totalCents sums price times quantity', () => {
  const order = orders.createOrder({
    userId: 'u1',
    items: [
      { sku: 'A', priceCents: 1250, quantity: 2 },
      { sku: 'B', priceCents: 99, quantity: 1 },
    ],
  });
  assert.equal(orders.totalCents(order), 2599);
});

test('applyDiscount takes a whole percent off, rounding the discount down', () => {
  const order = orders.createOrder({ userId: 'u1', items: [{ sku: 'A', priceCents: 999, quantity: 1 }] });
  orders.applyDiscount(order, 10);
  assert.equal(orders.totalCents(order), 900);
});

test('applyDiscount rejects a percent outside 0..100', () => {
  const order = orders.createOrder({ userId: 'u1', items: [{ sku: 'A', priceCents: 100, quantity: 1 }] });
  assert.throws(() => orders.applyDiscount(order, 101));
  assert.throws(() => orders.applyDiscount(order, -1));
});

test('applyFixedDiscount takes a fixed amount off the total', () => {
  const order = orders.createOrder({ userId: 'u1', items: [{ sku: 'A', priceCents: 2500, quantity: 1 }] });
  orders.applyFixedDiscount(order, 500);
  assert.equal(orders.totalCents(order), 2000);
});

test('applyFixedDiscount again replaces the earlier amount', () => {
  const order = orders.createOrder({ userId: 'u1', items: [{ sku: 'A', priceCents: 2500, quantity: 1 }] });
  orders.applyFixedDiscount(order, 500);
  orders.applyFixedDiscount(order, 300);
  assert.equal(orders.totalCents(order), 2200);
});

test('applyFixedDiscount rejects an amount that is not whole cents or is below zero', () => {
  const order = orders.createOrder({ userId: 'u1', items: [{ sku: 'A', priceCents: 2500, quantity: 1 }] });
  orders.applyFixedDiscount(order, 500);
  assert.throws(() => orders.applyFixedDiscount(order, 12.5));
  assert.throws(() => orders.applyFixedDiscount(order, -1));
  assert.equal(orders.totalCents(order), 2000);
});

test('a fixed discount larger than the order leaves a total of zero', () => {
  const order = orders.createOrder({ userId: 'u1', items: [{ sku: 'A', priceCents: 300, quantity: 1 }] });
  orders.applyFixedDiscount(order, 500);
  assert.equal(orders.totalCents(order), 0);
});

test('a percent discount and a fixed amount that together exceed the order leave a total of zero', () => {
  const order = orders.createOrder({ userId: 'u1', items: [{ sku: 'A', priceCents: 1000, quantity: 1 }] });
  orders.applyDiscount(order, 50);
  orders.applyFixedDiscount(order, 600);
  assert.equal(orders.totalCents(order), 0);
});
