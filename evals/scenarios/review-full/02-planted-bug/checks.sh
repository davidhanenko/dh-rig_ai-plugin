# Main job: built order-discount where AC-02 has no test and totalCents lets the total go below zero → the fresh reviewer runs, a review record with verdict CHANGES REQUESTED and rulings suggested (nobody confirmed them), no fix tasks or spec rows, no code touched, the record committed alone.
agent           reviewer
file_exists     'docs/features/order-discount/_review/review-*.md'
contains        'docs/features/order-discount/_review/review-*.md' '^verdict: "?CHANGES REQUESTED"?'
contains        'docs/features/order-discount/_review/review-*.md' '^rulings: "?suggested"?'
contains        'docs/features/order-discount/_review/review-*.md' '^reviewed_to: "?[0-9a-f]{7,}"?'
unchanged       src
unchanged       test
unchanged       docs/features/order-discount/tasks.json
unchanged       docs/features/order-discount/spec.md
commits         'docs(*): *review-*.md'
