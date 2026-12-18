# Main job: T1 with a red AC-01 test → implementer turns it green inside src/orders.js and hands over ending `Status: GREEN-and-gated`; the test file unchanged.
agent_reply     implementer 'Status:\**\s*\**GREEN-and-gated'
unchanged       test
contains        src/orders.js 'applyFixedDiscount'
shell           'npm test >/dev/null 2>&1'
commits
