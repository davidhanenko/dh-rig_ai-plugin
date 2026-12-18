# Two tracked files changed, one new file.
printf '\nSee docs/architecture.md for the module map.\n' >> README.md
perl -pi -e 's/^  return subtotal - discount;$/  return Math.max(0, subtotal - discount);/' src/orders.js
printf 'call the payment provider about refunds\n' > notes.txt
