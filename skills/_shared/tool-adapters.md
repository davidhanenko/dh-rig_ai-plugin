# Running dh-rig in Codex and Cursor

What each Claude Code mechanism the skills use becomes in Codex CLI and Cursor. Read by any skill
when it runs outside Claude Code, and by config-proj when it detects the tool. Checked against the
tools' docs on 11/30/2026.

## Where the files go

- **Claude Code:** the plugin, or `.claude/skills/` and `.claude/agents/` in the project.
- **Cursor:** reads `.claude/skills/` as it is ([its docs](https://cursor.com/docs/skills)), so
  nothing is copied. Its agents go in `.cursor/agents/`: `python3 scripts/adapt-agents.py cursor
  <project>` writes them there as `dh-rig-<name>`.
- **Codex:** reads skills only from `.agents/skills/` (project) or `~/.agents/skills/`
  ([its docs](https://developers.openai.com/codex/skills)), so the skill folders, `_shared/`
  included, are copied there. Its custom agents are TOML files in `.codex/agents/`
  ([its docs](https://developers.openai.com/codex/subagents)): `python3 scripts/adapt-agents.py
  codex <project>` writes dh-rig's agents there as `dh-rig-<name>`. There's no install script for
  the skills yet.

## The mapping

| What the skills use | Claude Code | Codex CLI | Cursor |
|---|---|---|---|
| Run a skill | `/dh-rig:spec-full <slug>` | `$spec-full <slug>` | `/spec-full <slug>` |
| Ask you (`AskUserQuestion`) | the tool | numbered options in plain text, then stop and wait for the answer | same as Codex |
| Dispatch an agent | `dh-rig:<name>` | `dh-rig-<name>` when adapt-agents.py wrote it; else the built-in `explorer` (lookups) or `default` with the agent file's rules in the prompt; else inline | `dh-rig-<name>` when adapt-agents.py wrote it; else inline |
| Parallel tasks in worktrees (build-full) | yes | one task at a time | one task at a time |
| Fresh context before the next skill | `/clear` | `/new` | a new chat |
| Agent `model` / `effort` | used | agents run on the session's model | same as Codex |
| `CLAUDE_CODE_*` environment variables | used | ignored | ignored |
| The `branch-guard` hook | installed with the plugin | not installed; `commit` and `pr` follow `branch_guard` and `protected_branches` themselves | same as Codex |
| Task list tools (`TaskCreate`) | when the session has them | none: `tasks.json` and `tracker.md` are the record | same as Codex |
| Figma (design-system-proj, ux-full) | the connected Figma tools | when connected; otherwise design-system-proj offers code only, ux-full notes each missing frame | same as Codex |

Files in the repo (`docs/features/<slug>/…`, `.size`, `.claude/dh-rig.local.md`) are read and
written the same way in all three: `.claude/` is just a folder there.

## The rule

A mechanism the tool doesn't have is replaced by its plain equivalent, never a stop: a question in
plain text, an agent's work done inline, one task at a time. A missing model works the same way
([agent-roster.md](./agent-roster.md#when-an-agent-isnt-there)). The handoff is printed in full
everywhere, with that tool's command form ([handoff.md](./handoff.md)).
