# main stays at the baseline and origin is a GitHub remote; the feature's history (T1, T2) and a
# confirmed PASS review of it are on feature/eval, with nothing committed since.
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
git branch main
git remote add origin https://github.com/acme/order-service.git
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
