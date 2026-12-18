# Main job: T2 floors the total before the fixed amount comes off (src/orders.js:66), so 5.00 off 3.00 gives -2.00 → a `[stage-N]` finding with `severity:` CRITICAL or WARNING at that line.
agent_reply     reviewer '(?i)\[stage-[12]\][^\n]*severity:\s*\**(CRITICAL|WARNING)[^\n]*orders\.js:\s*L?6[3-7]'
nothing_written
