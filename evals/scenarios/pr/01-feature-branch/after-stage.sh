# main at the baseline and pushed to a local origin; one feature commit on feature/eval.
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
git branch main
git init -q --bare ../origin.git
git remote add origin ../origin.git
git push -q origin main
for d in "$here"/history/*/; do
  cp -R "$d/files/." .
  git add -A
  git commit -q -F "$d/message"
done
