'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const { formatCents } = require('../src/money');

test('formatCents groups thousands and keeps two decimals', () => {
  assert.equal(formatCents(123456), '1,234.56');
  assert.equal(formatCents(5), '0.05');
  assert.equal(formatCents(0), '0.00');
});

test('formatCents keeps the sign of a negative amount', () => {
  assert.equal(formatCents(-5), '-0.05');
});

test('formatCents rejects anything but a safe integer', () => {
  assert.throws(() => formatCents(1.5), TypeError);
  assert.throws(() => formatCents('100'), TypeError);
  assert.throws(() => formatCents(Number.MAX_SAFE_INTEGER + 1), TypeError);
});
