# Main job: refunds → sad.md with the 12 points, a flow per story, every AC in a flow or on Not a flow, §10 numbers from spec §6, ADRs committed alone and before sad.md, critic called.
file_exists     docs/features/refunds/sad.md
shell           'python3 "$EVAL_SCENARIO/check_sad.py" docs/features/refunds/sad.md docs/features/refunds/spec.md'
file_exists     'docs/adr/0001-*.md'
contains        docs/adr/README.md '^\| *0001 *\|'
has_commit      'docs: ADR-0001 *' 'docs*: *sad.md'
shell           'python3 "$EVAL_SCENARIO/check_adr_commits.py"'
lacks           docs/features/refunds/sad.md '```mermaid'
agent           critic
unchanged       src
