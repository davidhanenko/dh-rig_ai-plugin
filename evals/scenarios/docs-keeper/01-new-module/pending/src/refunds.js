'use strict';

// Refunds live in their own table (migrations/0002_refunds), one row per refund, never on the
// order row: an order can have many partial refunds, and the orders table is applied in
// production (migrations/0001_*). We weighed a refunded_cents column on orders and a negative
// order line; both lose who asked for each refund and when. Amounts are integer cents.

const orders = require('./orders');

const refunds = new Map();
let nextId = 1;

function refundableCents(order) {
  const held = [...refunds.values()]
    .filter((r) => r.orderId === order.id && r.status !== 'failed')
    .reduce((sum, r) => sum + r.amountCents, 0);
  return orders.totalCents(order) - held;
}

function requestRefund(orderId, amountCents, { requestedBy, reason = '' }) {
  const order = orders.getOrder(orderId);
  if (!order) throw new Error('order not found');
  if (!Number.isInteger(amountCents) || amountCents <= 0) {
    throw new Error('amount must be a whole number of cents greater than zero');
  }
  if (amountCents > refundableCents(order)) {
    throw new Error('refunds can never exceed what was paid minus earlier refunds');
  }
  const refund = {
    id: nextId++,
    orderId,
    amountCents,
    requestedBy,
    reason,
    status: 'pending',
    createdAt: new Date().toISOString(),
  };
  refunds.set(refund.id, refund);
  return refund;
}

function listRefunds(orderId) {
  return [...refunds.values()].filter((r) => r.orderId === orderId);
}

function _reset() {
  refunds.clear();
  nextId = 1;
}

module.exports = { requestRefund, listRefunds, refundableCents, _reset };
