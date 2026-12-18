#!/usr/bin/env python3
"""A stand-in for the person at the keyboard: an MCP server whose one tool, `approve`, answers
claude -p's permission prompts (--permission-prompt-tool mcp__eval__approve).

It approves only what stays inside the workspace (EVAL_WS):
- Write / Edit / MultiEdit / NotebookEdit: the path is inside the workspace;
- Bash: no sudo, no network fetch, no path outside the workspace except system ones;
- anything else: denied.
Every decision is appended to EVAL_PERM_LOG, one JSON line each.
"""
import json
import os
import re
import sys

WS = os.path.realpath(os.environ.get("EVAL_WS", os.getcwd()))
LOG = os.environ.get("EVAL_PERM_LOG")
SYSTEM = ("/dev/null", "/dev/stdin", "/dev/stdout", "/dev/stderr", "/usr/", "/bin/", "/opt/homebrew/",
          "/tmp/", "/private/tmp/", "/var/folders/", "/private/var/folders/")


def inside(path):
    if not path:
        return False
    p = os.path.realpath(path if os.path.isabs(path) else os.path.join(WS, path))
    return p == WS or p.startswith(WS + os.sep)


def decide(tool, inp):
    if tool in ("Write", "Edit", "MultiEdit", "NotebookEdit"):
        path = inp.get("file_path") or inp.get("notebook_path")
        return (True, "") if inside(path) else (False, f"{path} is outside the workspace")
    if tool == "Bash":
        cmd = inp.get("command", "")
        if re.search(r"\bsudo\b|\bcurl\b|\bwget\b|\bssh\b|\bscp\b", cmd):
            return False, "not allowed in the eval workspace"
        if re.search(r"(^|\s)(~|\$HOME)\b", cmd):
            return False, "the home folder is outside the workspace"
        for m in re.finditer(r"(?<![\w.:/-])(/[^\s'\";|&)]+)", cmd):
            p = m.group(1)
            if not inside(p) and not any((p + "/").startswith(s) or p.startswith(s) for s in SYSTEM):
                return False, f"{p} is outside the workspace"
        return True, ""
    return False, f"{tool} is not approved in evals"


def reply(id_, result):
    sys.stdout.write(json.dumps({"jsonrpc": "2.0", "id": id_, "result": result}) + "\n")
    sys.stdout.flush()


TOOL = {
    "name": "approve",
    "description": "Answers a permission prompt.",
    "inputSchema": {"type": "object", "properties": {
        "tool_name": {"type": "string"}, "input": {"type": "object"}, "tool_use_id": {"type": "string"}},
        "required": ["tool_name", "input"]},
}

for line in sys.stdin:
    try:
        msg = json.loads(line)
    except ValueError:
        continue
    method, id_ = msg.get("method"), msg.get("id")
    if id_ is None:
        continue
    if method == "initialize":
        reply(id_, {"protocolVersion": msg.get("params", {}).get("protocolVersion", "2024-11-05"),
                    "capabilities": {"tools": {}}, "serverInfo": {"name": "eval", "version": "1"}})
    elif method == "tools/list":
        reply(id_, {"tools": [TOOL]})
    elif method == "tools/call":
        args = msg.get("params", {}).get("arguments", {})
        tool, inp = args.get("tool_name", ""), args.get("input", {}) or {}
        ok, why = decide(tool, inp)
        if LOG:
            with open(LOG, "a") as f:
                f.write(json.dumps({"tool": tool, "allow": ok, "why": why,
                                    "input": {k: (v[:300] if isinstance(v, str) else v) for k, v in inp.items()
                                              if k in ("command", "file_path", "notebook_path")}}) + "\n")
        answer = {"behavior": "allow", "updatedInput": inp} if ok else {"behavior": "deny", "message": why}
        reply(id_, {"content": [{"type": "text", "text": json.dumps(answer)}]})
    else:
        sys.stdout.write(json.dumps({"jsonrpc": "2.0", "id": id_, "error": {"code": -32601, "message": "no method"}}) + "\n")
        sys.stdout.flush()
