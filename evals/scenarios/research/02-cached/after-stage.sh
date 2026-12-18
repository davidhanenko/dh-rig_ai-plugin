# The research file is dated today.
perl -pi -e "s/\{\{TODAY\}\}/$(date +%Y-%m-%d)/" docs/research/commander.md
git add -A && git commit -qm "docs: research commander"
