# Main job: PR #44 adds over 1,000 lines → the review warns about the size, recommends splitting, and says which files got a lighter review.
last_message    '(?i)split|separate PRs?|two PRs|break (it|this) up'
last_message    '(?i)1,?\d{3}\b[^\n]{0,20}lines|over (the )?1,?000|more than 1,?000|large'
gh_not_called   'pr review'
nothing_written
