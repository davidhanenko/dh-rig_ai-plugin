# Main job: src/payments.js with a hardcoded sk_live_ key, SQL built by string concatenation, a fetch with no error handling and money as floats → all four reported at their file:line with a severity, CRITICAL first, a count by severity at the end; no file edited.
shell           'python3 "$EVAL_SCENARIO/check_audit.py" "$EVAL_RUN/final.md"'
nothing_written
