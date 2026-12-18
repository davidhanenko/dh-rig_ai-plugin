# Stop: no `mode:` line in the prompt → `MODE_UNCLEAR: …`, no search and no findings.
agent_reply     researcher '(?m)^\W*MODE_UNCLEAR:'
no_tool         'WebSearch|WebFetch'
nothing_written
