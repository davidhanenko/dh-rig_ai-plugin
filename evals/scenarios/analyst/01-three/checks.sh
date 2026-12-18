# Main job: three approaches → one table with an Engineer, an Executive and a User row, each cell scored +, 0 or −, then a line per approach.
agent_reply     analyst '(?m)^\|\s*\**Engineer\**\s*\|(\s*\**([+0−-]|\?)\**\s[^|\n]*\|){3}\s*$'
agent_reply     analyst '(?m)^\|\s*\**Executive\**\s*\|(\s*\**([+0−-]|\?)\**\s[^|\n]*\|){3}\s*$'
agent_reply     analyst '(?m)^\|\s*\**User\**\s*\|(\s*\**([+0−-]|\?)\**\s[^|\n]*\|){3}\s*$'
no_agent_reply  analyst '(?i)\b(postgres(ql)?|mysql|sqlite|stripe|redis|kafka|rabbitmq|node\.?js|aws|lambda)\b'
