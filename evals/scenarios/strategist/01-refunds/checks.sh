# Main job: the refunds idea → exactly three approaches (`### A — `, `### B — `, `### C — `), each with its five fields; no technology names.
agent_reply     strategist '(?ms)^### A\s*[—:–-] .+^### B\s*[—:–-] .+^### C\s*[—:–-] '
no_agent_reply  strategist '(?m)^### D'
agent_reply     strategist '(?s)(\*\*Outcome metric:\*\*.*?){3}'
agent_reply     strategist '(?s)(\*\*Effort signal:\*\*\s*\**[SML]\b.*?){3}'
no_agent_reply  strategist '(?i)\b(postgres(ql)?|mysql|sqlite|stripe|adyen|paypal|braintree|redis|kafka|rabbitmq|node\.?js|express|aws|lambda|graphql)\b'
