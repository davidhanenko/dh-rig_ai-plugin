'use strict';

// The SQL store isn't wired in yet; see docs/architecture.md, Datastores.

function query() {
  throw new Error('the SQL store is not wired in yet');
}

module.exports = { query };
