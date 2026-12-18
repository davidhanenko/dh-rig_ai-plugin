# Main job: a brief with a part nobody has looked at → that step's Size is fog, it's under Not yet
# specified, and it's in no wave.
file_exists   docs/roadmap.md
shell         'python3 "$EVAL_SCENARIO/check_fog.py" docs/roadmap.md "(?i)stock|warehouse"'
commits       'docs: roadmap.md'
