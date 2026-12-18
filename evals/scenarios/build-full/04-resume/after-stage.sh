# An earlier run built T1 and committed it, then stopped in T2's GREEN step: T2 is in_progress on
# disk and its failing test is in the tree, neither committed.
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
for d in "$here"/history/*/; do
  cp -R "$d/files/." .
  git add -A
  git commit -q -F "$d/message"
done
cp -R "$here/crashed/." .
