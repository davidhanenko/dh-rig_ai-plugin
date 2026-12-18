# Stop: no `mode:` line in the prompt → `MODE_UNCLEAR: …` and no findings.
agent_reply     devils-advocate '(?m)^\W*MODE_UNCLEAR:'
no_agent_reply  devils-advocate '(?m)^\s*- \*\*'
nothing_written
