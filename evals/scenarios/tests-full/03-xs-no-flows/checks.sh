# Main job: an XS feature → a test plan with no Whole flows section.
file_exists     docs/features/order-note-limit/test-plan.md
lacks           docs/features/order-note-limit/test-plan.md '^## Whole flows'
contains        docs/features/order-note-limit/test-plan.md 'TC-0[0-9]'
has_commit      'docs*order-note-limit*test plan'
