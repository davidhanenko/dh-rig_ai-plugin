# The feature's history: T1 and T2 built and committed, each with its Task and AC lines
# (history/NN/files copied over the workspace, committed with history/NN/message). No review yet.
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
for d in "$here"/history/*/; do
  cp -R "$d/files/." .
  git add -A
  git commit -q -F "$d/message"
done
