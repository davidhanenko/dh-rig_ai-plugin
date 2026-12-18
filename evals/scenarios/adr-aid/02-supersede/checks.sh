# Main job: the decision replaces Accepted ADR 0002 → 0004 written, 0002 marked Superseded by 0004 with its other text unchanged.
file_exists     'docs/adr/0004-*.md'
contains        docs/adr/0002-deduplicate-refund-requests-by-our-own-refund-id.md '^status: Superseded by 0004'
shell           'python3 "$EVAL_SCENARIO/check_rest.py" docs/adr/0002-deduplicate-refund-requests-by-our-own-refund-id.md'
contains        docs/adr/README.md '^\| *0002 *\|.*Superseded by 0004'
contains        docs/adr/README.md '^\| *0004 *\|'
has_commit      'docs: ADR-0004 *'
