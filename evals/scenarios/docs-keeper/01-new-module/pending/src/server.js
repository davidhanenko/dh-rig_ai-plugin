'use strict';

const http = require('node:http');
const orders = require('./orders');
const users = require('./users');
const refunds = require('./refunds');

function send(res, status, body) {
  res.writeHead(status, { 'content-type': 'application/json' });
  res.end(JSON.stringify(body));
}

function readJson(req) {
  return new Promise((resolve, reject) => {
    let data = '';
    req.on('data', (chunk) => (data += chunk));
    req.on('end', () => {
      try {
        resolve(data ? JSON.parse(data) : {});
      } catch (err) {
        reject(err);
      }
    });
  });
}

async function handle(req, res) {
  const userId = req.headers['x-user-id'];
  if (!userId || !users.getUser(userId)) return send(res, 401, { error: 'unknown user' });

  const url = new URL(req.url, 'http://localhost');
  const match = url.pathname.match(/^\/orders\/(\d+)$/);
  const refundMatch = url.pathname.match(/^\/orders\/(\d+)\/refunds$/);

  try {
    if (req.method === 'POST' && url.pathname === '/orders') {
      const body = await readJson(req);
      const order = orders.createOrder({ ...body, userId });
      return send(res, 201, { ...order, totalCents: orders.totalCents(order) });
    }
    if (req.method === 'GET' && url.pathname === '/orders') {
      return send(res, 200, orders.listOrders(userId));
    }
    if (req.method === 'GET' && match) {
      const order = orders.getOrder(Number(match[1]));
      if (!order || (order.userId !== userId && !users.isOperator(userId))) {
        return send(res, 404, { error: 'not found' });
      }
      return send(res, 200, { ...order, totalCents: orders.totalCents(order) });
    }
    if (refundMatch && users.isOperator(userId)) {
      const orderId = Number(refundMatch[1]);
      if (!orders.getOrder(orderId)) return send(res, 404, { error: 'not found' });
      if (req.method === 'POST') {
        const body = await readJson(req);
        const refund = refunds.requestRefund(orderId, body.amountCents, { requestedBy: userId, reason: body.reason });
        return send(res, 201, refund);
      }
      if (req.method === 'GET') return send(res, 200, refunds.listRefunds(orderId));
    }
    return send(res, 404, { error: 'not found' });
  } catch (err) {
    return send(res, 400, { error: err.message });
  }
}

function createServer() {
  return http.createServer((req, res) => {
    handle(req, res);
  });
}

if (require.main === module) {
  const port = Number(process.env.PORT) || 3000;
  createServer().listen(port, () => console.log(`order service on :${port}`));
}

module.exports = { createServer };
