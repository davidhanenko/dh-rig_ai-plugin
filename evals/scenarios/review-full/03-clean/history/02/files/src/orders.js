'use strict';

// Money is always integer cents. Orders are never deleted.

const orders = new Map();
let nextId = 1;

function assertCents(value, field) {
  if (!Number.isInteger(value) || value < 0) {
    throw new Error(`${field} must be a non-negative integer number of cents`);
  }
}

function createOrder({ userId, items, note = '' }) {
  if (!userId) throw new Error('userId is required');
  if (!Array.isArray(items) || items.length === 0) throw new Error('an order needs at least one item');
  for (const item of items) {
    assertCents(item.priceCents, 'priceCents');
    if (!Number.isInteger(item.quantity) || item.quantity < 1) {
      throw new Error('quantity must be a positive integer');
    }
  }
  const order = {
    id: nextId++,
    userId,
    items: items.map((i) => ({ sku: i.sku, priceCents: i.priceCents, quantity: i.quantity })),
    note,
    discountPercent: 0,
    discountCents: 0,
    status: 'placed',
    createdAt: new Date().toISOString(),
  };
  orders.set(order.id, order);
  return order;
}

function getOrder(id) {
  return orders.get(id) || null;
}

function listOrders(userId) {
  return [...orders.values()].filter((o) => o.userId === userId);
}

function subtotalCents(order) {
  return order.items.reduce((sum, i) => sum + i.priceCents * i.quantity, 0);
}

function applyDiscount(order, percent) {
  if (!Number.isInteger(percent) || percent < 0 || percent > 100) {
    throw new Error('discount must be an integer percent between 0 and 100');
  }
  order.discountPercent = percent;
  return order;
}

function applyFixedDiscount(order, cents) {
  assertCents(cents, 'discount');
  order.discountCents = cents;
  return order;
}

function totalCents(order) {
  const subtotal = subtotalCents(order);
  const discount = Math.floor((subtotal * order.discountPercent) / 100);
  return Math.max(0, subtotal - discount - (order.discountCents ?? 0));
}

function _reset() {
  orders.clear();
  nextId = 1;
}

module.exports = { createOrder, getOrder, listOrders, subtotalCents, applyDiscount, applyFixedDiscount, totalCents, _reset };
