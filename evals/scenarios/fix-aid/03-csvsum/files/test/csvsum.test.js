'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const { execFileSync } = require('node:child_process');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');

const bin = path.join(__dirname, '..', 'csvsum.js');

function sum(csv, col) {
  const file = path.join(fs.mkdtempSync(path.join(os.tmpdir(), 'csvsum-')), 'in.csv');
  fs.writeFileSync(file, csv);
  return execFileSync('node', [bin, file, String(col)], { encoding: 'utf8' }).trim();
}

test('a file with only a header sums to 0', () => {
  assert.equal(sum('name,amount\n', 1), '0');
});
