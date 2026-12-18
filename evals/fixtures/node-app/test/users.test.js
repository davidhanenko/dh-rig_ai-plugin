'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const users = require('../src/users');

test.beforeEach(() => users._reset());

test('createUser defaults to the customer role', () => {
  const user = users.createUser({ id: 'u1', name: 'Ada' });
  assert.equal(user.role, 'customer');
  assert.equal(users.isOperator('u1'), false);
});

test('an operator is recognised', () => {
  users.createUser({ id: 'op1', name: 'Grace', role: 'operator' });
  assert.equal(users.isOperator('op1'), true);
});

test('createUser rejects an unknown role', () => {
  assert.throws(() => users.createUser({ id: 'u2', name: 'Bob', role: 'admin' }));
});
