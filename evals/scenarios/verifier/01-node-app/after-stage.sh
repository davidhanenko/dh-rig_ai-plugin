# The T1 commit, so there's a change to verify.
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
for d in "$here"/history/*/; do
  cp -R "$d/files/." .
  git add -A
  git commit -q -F "$d/message"
done
