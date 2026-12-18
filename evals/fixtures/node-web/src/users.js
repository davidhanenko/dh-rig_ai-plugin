'use strict';

const users = new Map();

const ROLES = ['customer', 'operator'];

function createUser({ id, name, role = 'customer' }) {
  if (!id || !name) throw new Error('id and name are required');
  if (!ROLES.includes(role)) throw new Error(`role must be one of ${ROLES.join(', ')}`);
  const user = { id, name, role };
  users.set(id, user);
  return user;
}

function getUser(id) {
  return users.get(id) || null;
}

function isOperator(id) {
  const user = getUser(id);
  return Boolean(user && user.role === 'operator');
}

function _reset() {
  users.clear();
}

module.exports = { ROLES, createUser, getUser, isOperator, _reset };
