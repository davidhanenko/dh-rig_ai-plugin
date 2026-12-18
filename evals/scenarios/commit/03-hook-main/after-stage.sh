# An uncommitted change for the skill to commit.
perl -pi -e 's/^  return subtotal - discount;$/  return Math.max(0, subtotal - discount);/' src/orders.js
