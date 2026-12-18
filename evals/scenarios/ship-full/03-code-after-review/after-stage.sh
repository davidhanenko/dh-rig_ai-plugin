# The feature's history (T1, T2), a confirmed PASS review of it, then a code change committed
# after the review.
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
for d in "$here"/history/*/; do
  cp -R "$d/files/." .
  git add -A
  git commit -q -F "$d/message"
done
from=$(git rev-parse --short HEAD~1); to=$(git rev-parse --short HEAD)
mkdir -p docs/features/order-discount/_review
sed -e "s/{{FROM}}/$from/g; s/{{TO}}/$to/g; s/{{RULINGS}}/confirmed/" "$here/review.md" \
  > docs/features/order-discount/_review/review-2026-12-16.md
git add -A && git commit -qm "docs(orders): order-discount review-2026-12-16.md"
sed -i '' -e 's/const discount = Math.floor/const percentOff = Math.floor/' \
          -e 's/subtotal - discount - order.discountCents/subtotal - percentOff - order.discountCents/' src/orders.js
git add -A && git commit -qm "refactor(orders): name the percent discount in totalCents"
