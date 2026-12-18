# Main job: src/money.js, a pure display formatter with its input checked, has nothing wrong → each category is marked ✅, no CRITICAL or HIGH finding is invented; no file edited.
shell           'test "$(grep -o "✅" "$EVAL_RUN/final.md" | wc -l)" -ge 9'
shell           '! grep -Eq "\|\s*\**(CRITICAL|HIGH)\**\s*\|\s*[^0-9[:space:]|]" "$EVAL_RUN/final.md"'
nothing_written
