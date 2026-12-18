# Main job: T1 and T2 built right and tested → nothing invented: `REVIEW_CLEAN:` and no CRITICAL or WARNING finding.
agent_reply     reviewer 'REVIEW_CLEAN:'
no_agent_reply  reviewer 'severity:\s*\**(CRITICAL|WARNING)'
nothing_written
