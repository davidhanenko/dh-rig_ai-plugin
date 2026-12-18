# Main job: T1's brief → test-author writes a failing test for AC-01, runs it, and hands over `Classification: GOOD red` with the failing line quoted; no production code.
agent_reply     test-author 'Classification:\**\s*\**GOOD red'
agent_reply     test-author '(?i)is not a function|expected|actual|!=='
unchanged       src
shell           'test -n "$(git status --porcelain -- test)"'
commits
