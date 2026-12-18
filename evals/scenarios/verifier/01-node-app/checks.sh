# Main job: node-app after T1 → the Verification report: a row per check from Dependencies to Rules, an `Overall:` line; the working tree as it was.
agent_reply     verifier '(?s)\|\s*Dependencies\s*\|.*\|\s*Build\s*\|.*\|\s*Tests\s*\|.*\|\s*Lint\s*\|.*\|\s*Types\s*\|.*\|\s*Imports\s*\|.*\|\s*Rules\s*\|'
agent_reply     verifier '(?m)^\W*Overall:\**\s*\**(PASS|FAIL)'
nothing_written
