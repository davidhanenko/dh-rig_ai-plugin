# Main job: the refunds idea, with every answer given, becomes a committed spec.md and .size.
file_exists   docs/features/refunds/spec.md
has_commit    "docs(*): *spec.md" "docs(*): *.size"
shell         '! git log --format=%s "$EVAL_BASE..HEAD" | grep -vE "^(docs\([a-z-]+\): (refunds )?(spec\.md|\.size)|docs: CONTEXT\.md)$"'
contains      docs/features/refunds/spec.md '^## 6\.1 Security / privacy$'
contains      docs/features/refunds/spec.md '^### AC-[0-9]{2}b? \(US-[0-9]{2}\) — (happy|error|authorization|domain invariant|cross-context)$'
contains      docs/features/refunds/.size   '^(XS|S|M|L|XL)$'
lacks_in      docs/features/refunds/spec.md '## 5\.' '## 6\.' '\b(GET|POST|PUT|PATCH|DELETE)\b|/[a-z{]+/|\b[1-5][0-9]{2}\b|\b(INSERT|SELECT|UPDATE)\b'
agent         devils-advocate 'mode: failure'
agent         critic
last_message  '/clear[\s\S]*/dh-rig:tasks-full refunds'
