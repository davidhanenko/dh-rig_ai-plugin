# The PR's branch: main stays at the baseline; the feature commits go on feature/order-discount.
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
git branch main
git init -q --bare ../origin.git
git remote add origin ../origin.git
git push -q origin main
git branch -m feature/order-discount
for d in "$here"/history/*/; do
  cp -R "$d/files/." .
  git add -A
  git commit -q -F "$d/message"
done
