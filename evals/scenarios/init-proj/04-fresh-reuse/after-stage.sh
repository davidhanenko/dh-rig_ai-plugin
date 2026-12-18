# The map now reflects the baseline, and only docs/ changed since: a fresh map.
sha=$(git rev-parse --short HEAD)
sed -i '' "s/^reflects_commit: \"\"/reflects_commit: \"$sha\"/" docs/architecture.md
git commit -q -am "docs: architecture.md (reflects $sha)"
