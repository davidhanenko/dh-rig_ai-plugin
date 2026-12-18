# History with the cli scope, then an uncommitted change for the skill to commit.
git commit -q --allow-empty -m "feat(cli): read the column index from the arguments"
git commit -q --allow-empty -m "fix(cli): skip the header row"
perl -0pi -e 's/const \[file, col\] = process.argv.slice\(2\);\n/const [file, col] = process.argv.slice(2);\nif (!file || col === undefined) {\n  console.error("usage: csvsum <file> <column-index>");\n  process.exit(1);\n}\n/' csvsum.js
