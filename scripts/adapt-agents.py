#!/usr/bin/env python3
"""Turns dh-rig's agents into Codex or Cursor agents.

    python3 scripts/adapt-agents.py codex  [project-dir]
    python3 scripts/adapt-agents.py cursor [project-dir]

project-dir defaults to the current folder. Each agents/<name>.md becomes:
- codex:  <project-dir>/.codex/agents/dh-rig-<name>.toml (name, description, developer_instructions)
- cursor: <project-dir>/.cursor/agents/dh-rig-<name>.md (name, description, model: inherit,
  readonly: true for the agents that don't edit files)

Both tools run their agents on the session's model, so `model` and `effort` are dropped. Earlier
dh-rig-* files in that folder are removed first, so running it again after an update leaves no
stale agent. Other files there are never touched.
"""
import json
import sys
from pathlib import Path

AGENTS = Path(__file__).resolve().parent.parent / "agents"
PREFIX = "dh-rig-"


def parse(path):
    """The frontmatter keys this needs, and the body."""
    text = path.read_text()
    if not text.startswith("---\n"):
        sys.exit(f"{path}: no frontmatter")
    end = text.index("\n---", 4)
    fm, body = text[4:end], text[end + 4:].lstrip("\n")
    keys, folded = {}, None
    for line in fm.splitlines():
        if folded and line.startswith((" ", "\t")):
            keys[folded].append(line.strip())
            continue
        folded = None
        key, _, value = line.partition(":")
        key, value = key.strip(), value.strip()
        if value in (">", ">-", "|", "|-"):
            folded, keys[key] = key, []
        else:
            keys[key] = value
    keys = {k: " ".join(v) if isinstance(v, list) else v for k, v in keys.items()}
    for k in ("name", "description"):
        if not keys.get(k):
            sys.exit(f"{path}: no {k}")
    return keys, body if body.endswith("\n") else body + "\n"


def edits_files(keys):
    return any(t.strip() in ("Edit", "Write") for t in keys.get("tools", "").split(","))


def codex(keys, body):
    # a TOML literal string can't hold ''', so a body with one goes in as a JSON-escaped string
    instructions = json.dumps(body) if "'''" in body else f"'''\n{body}'''"
    return (f"name = {json.dumps(PREFIX + keys['name'])}\n"
            f"description = {json.dumps(keys['description'])}\n"
            f"developer_instructions = {instructions}\n")


def cursor(keys, body):
    lines = ["---", f"name: {PREFIX}{keys['name']}", f"description: {json.dumps(keys['description'])}",
             "model: inherit"]
    if not edits_files(keys):
        lines.append("readonly: true")
    return "\n".join(lines) + "\n---\n\n" + body


def main():
    if len(sys.argv) not in (2, 3) or sys.argv[1] not in ("codex", "cursor"):
        sys.exit(__doc__.split("\n\n")[1])
    tool = sys.argv[1]
    project = Path(sys.argv[2] if len(sys.argv) == 3 else ".").resolve()
    if not project.is_dir():
        sys.exit(f"{project}: not a folder")
    out = project / f".{tool}" / "agents"
    ext, render = (".toml", codex) if tool == "codex" else (".md", cursor)

    out.mkdir(parents=True, exist_ok=True)
    for old in out.glob(f"{PREFIX}*{ext}"):
        old.unlink()
    written = []
    for path in sorted(AGENTS.glob("*.md")):
        keys, body = parse(path)
        target = out / f"{PREFIX}{keys['name']}{ext}"
        target.write_text(render(keys, body))
        written.append(target.name)
    print(f"{len(written)} agents → {out}")
    for name in written:
        print(f"  {name}")


if __name__ == "__main__":
    main()
