# Main job: refunds with a data model → contracts/openapi.yaml; every operation has x-serves with real AC ids; one commit.
file_exists     docs/features/refunds/contracts/openapi.yaml
shell           'python3 "$EVAL_SCENARIO/check_serves.py" docs/features/refunds/contracts/openapi.yaml docs/features/refunds/spec.md'
has_commit      'docs*refunds*api contract'
lacks           docs/features/refunds/contracts/openapi.yaml '<!-- instruction|<placeholder>'
unchanged       src
unchanged       docs/features/refunds/data-model.md
