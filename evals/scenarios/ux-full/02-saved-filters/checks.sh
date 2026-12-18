# Main job: saved-filters with a canon → screens.md: every AC in the coverage table, every state sourced, components from the canon or NEW, no diagrams, the story with no UI under Not in the UI.
file_exists     docs/features/saved-filters/screens.md
contains        docs/features/saved-filters/screens.md '^### SCR-01: '
shell           'python3 "$EVAL_SCENARIO/check_screens.py" docs/features/saved-filters/screens.md AC-01 AC-02 AC-03 AC-04 AC-05 AC-07 AC-08'
lacks           docs/features/saved-filters/screens.md '```mermaid|┌|╔|\+-{3,}\+'
lacks           docs/features/saved-filters/screens.md '<!-- instruction'
has_commit      'docs*saved-filters*screens.md'
unchanged       src
