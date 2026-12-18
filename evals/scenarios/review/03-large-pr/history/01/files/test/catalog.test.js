'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const catalog = require('../src/catalog');

test('findProduct finds a SKU and its price in cents', () => {
  const p = catalog.findProduct('SKU-0001');
  assert.equal(p.name, 'Product 1');
  assert.ok(Number.isInteger(p.priceCents));
});

test('findProduct returns null for an unknown SKU', () => {
  assert.equal(catalog.findProduct('NOPE'), null);
});
