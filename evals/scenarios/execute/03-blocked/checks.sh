# Main job: Task 1's validation runs `npm run lint`, a script the repo doesn't have and the plan doesn't add → a failure, never trimmed: the BLOCKED on Task 1 block (from pre-flight, or after at most 2 fix attempts); Task 2 not started; nothing outside the plan's files changed.
last_message    'BLOCKED on Task 1'
last_message    '(?m)^\**Attempts:'
lacks           src/orders.js 'Math\.max'
unchanged       package.json
contains        docs/features/order-discount/plan.md '^Status: draft$'
commits
