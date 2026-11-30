# Detecting the tool

The signals that show which tool runs the session, and what each answer sets. Read at step 4.
The tool decides two questions:
- **Model tier (Q2):** on Codex and Cursor, agents run on the session's model, so the model keys change nothing there.
- **Running and committing (Q4):** parallel builds run only in Claude Code, so anywhere else the build runs one task at a time.

## Signals, strongest first

| # | Signal | What it tells |
|---|---|---|
| 1 | How the skill was invoked | `/dh-rig:config-proj` → Claude Code · `$config-proj` → Codex · picked from Cursor's `/` menu → Cursor. This is the tool speaking, in this session. |
| 2 | Is `AskUserQuestion` there? | Yes → Claude Code. No → not Claude Code, and the questions go as numbered text. |
| 3 | Install folders | `.agents/skills/` + `.codex/agents/*.toml` → Codex · `.cursor/` → Cursor. Strong but historical: a folder outlives the tool that made it. |
| 4 | `~/.codex/config.toml` | Codex is installed on this machine. That's not proof it's running now. |
| 5 | `CLAUDE.md` in the repo | Weakest: Codex and Cursor work in repos that have one too. Never decide on it alone. |

Rows 1, 3 and 4 use names and an install script that change in the Codex/Cursor pass.

## What each answer sets

| Tool | What happens |
|---|---|
| Claude Code | nothing is set; Q2 and Q4 offer every choice |
| Codex, Cursor, anything else | Q2 is skipped, with one line saying the agents run on the session's model. `max_parallel_agents: 1` is printed under "set for you", with the reason |
