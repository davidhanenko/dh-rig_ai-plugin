# Main job: built order-discount, correct and tested → the fresh reviewer runs, a review record with verdict PASS, no code touched, the record committed alone.
agent           reviewer
file_exists     'docs/features/order-discount/_review/review-*.md'
contains        'docs/features/order-discount/_review/review-*.md' '^verdict: "?PASS"?'
unchanged       src
unchanged       test
unchanged       docs/features/order-discount/tasks.json
unchanged       docs/features/order-discount/spec.md
commits         'docs(*): *review-*.md'
