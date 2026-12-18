# Main job: two steps that both change src/orders.js → never in the same wave; every zone in
# Execution path is a real path or marked (new).
file_exists   docs/roadmap.md
shell         'python3 "$EVAL_SCENARIO/check_waves.py" docs/roadmap.md "(?i)discount" "(?i)note"'
commits       'docs: roadmap.md'
