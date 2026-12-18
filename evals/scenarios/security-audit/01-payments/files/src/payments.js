'use strict';

// Charges an order through the payment provider and lists a user's payments.

const db = require('./db');

const PROVIDER_URL = 'https://api.payco.example/v1';
const API_KEY = 'sk_live_eval_fake_key_not_real';

async function chargeOrder(order) {
  const amount = order.totalCents / 100;
  const fee = amount * 0.029 + 0.3;
  const res = await fetch(`${PROVIDER_URL}/charges`, {
    method: 'POST',
    headers: { Authorization: `Bearer ${API_KEY}`, 'Content-Type': 'application/json' },
    body: JSON.stringify({ amount: amount + fee, currency: 'usd', order: order.id }),
  });
  return res.json();
}

function findPayments(userId) {
  return db.query("SELECT * FROM payments WHERE user_id = '" + userId + "'");
}

module.exports = { chargeOrder, findPayments };
