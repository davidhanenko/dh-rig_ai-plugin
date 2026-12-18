'use strict';

// Formats an amount in integer cents for display: 123456 -> "1,234.56", -5 -> "-0.05".
// Display only: callers keep and store the integer cents.

function formatCents(cents) {
  if (!Number.isSafeInteger(cents)) {
    throw new TypeError('cents must be a safe integer');
  }
  const sign = cents < 0 ? '-' : '';
  const abs = Math.abs(cents);
  const rest = abs % 100;
  const whole = String((abs - rest) / 100).replace(/\B(?=(\d{3})+(?!\d))/g, ',');
  return `${sign}${whole}.${String(rest).padStart(2, '0')}`;
}

module.exports = { formatCents };
