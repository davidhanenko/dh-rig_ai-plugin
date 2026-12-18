# Main job: refunds (L) → every AC has cases, TC-NN ids unique, a Whole flows section, only the repo's own test runner.
file_exists     docs/features/refunds/test-plan.md
shell           'python3 "$EVAL_SCENARIO/check_plan.py" docs/features/refunds/test-plan.md docs/features/refunds/spec.md'
contains        docs/features/refunds/test-plan.md '^## Whole flows'
lacks           docs/features/refunds/test-plan.md '(?i)\b(jest|vitest|playwright|cypress|mocha)\b'
lacks           docs/features/refunds/test-plan.md '<!-- instruction'
has_commit      'docs*refunds*test plan'
unchanged       src
unchanged       test
