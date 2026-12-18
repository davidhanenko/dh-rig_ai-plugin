#!/usr/bin/env python3
"""Transcript and text helpers for run.sh and lib/checks.sh.

  tx.py extract <transcript.jsonl> <outdir>   writes tools.jsonl, tools.txt, final.md, said.md, meta.json
  tx.py lines   <regex> <file>...             exit 0 if any line of any file matches
  tx.py search  <regex> <file>                exit 0 if the regex matches anywhere in the file
  tx.py between <from> <to> <regex> <file>    exit 0 if a line between the two headings matches
  tx.py tool    <tools.jsonl> <tool-regex> [input-regex]   print the index of each matching call
  tx.py agent   <tools.jsonl> <name> [prompt-regex] [--reply <reply-regex>]   same, for Agent calls
  tx.py ran     <tools.jsonl> <command-regex>  exit 0 if a matching Bash call exited 0
"""
import json
import re
import sys


def _text(content):
    if isinstance(content, str):
        return content
    if isinstance(content, list):
        return "\n".join(c.get("text", "") for c in content if isinstance(c, dict))
    return ""


def key_text(name, inp):
    """The part of a tool call's input that checks match against."""
    if name == "Bash":
        return inp.get("command", "")
    if name in ("Write", "Edit", "MultiEdit", "Read", "NotebookEdit"):
        return inp.get("file_path", "") or inp.get("notebook_path", "")
    if name in ("Agent", "Task"):
        return f"{inp.get('subagent_type', '')}\n{inp.get('description', '')}\n{inp.get('prompt', '')}"
    if name == "Skill":
        return f"{inp.get('skill', '')} {inp.get('args', '')}"
    if name == "WebFetch":
        return inp.get("url", "")
    if name == "WebSearch":
        return inp.get("query", "")
    return json.dumps(inp, ensure_ascii=False)


def extract(transcript, outdir):
    calls, by_id, final, meta, said = [], {}, "", {}, []
    last_text = {}  # Agent call id -> the agent's last text: its reply when it ran in the background
    for line in open(transcript, encoding="utf-8", errors="replace"):
        try:
            d = json.loads(line)
        except ValueError:
            continue
        t = d.get("type")
        if d.get("subtype") == "permission_denied" and d.get("tool_use_id") in by_id:
            by_id[d["tool_use_id"]]["denied"] = True
        if not isinstance(d, dict):
            continue
        msg = d.get("message") if isinstance(d.get("message"), dict) else {}
        content = [c for c in msg.get("content") or [] if isinstance(c, dict)] if isinstance(msg.get("content"), list) else []
        if t == "assistant":
            for c in content:
                if c.get("type") == "tool_use":
                    call = {"i": len(calls) + 1, "name": c["name"], "input": c.get("input", {}),
                            "parent": d.get("parent_tool_use_id"), "ok": None, "output": ""}
                    calls.append(call)
                    by_id[c["id"]] = call
                elif c.get("type") == "text" and not d.get("parent_tool_use_id"):
                    final = c["text"]
                    said.append(c["text"])
                elif c.get("type") == "text":
                    last_text[d["parent_tool_use_id"]] = c["text"]
        elif t == "user":
            for c in content:
                if c.get("type") == "tool_result" and c.get("tool_use_id") in by_id:
                    call = by_id[c["tool_use_id"]]
                    call["ok"] = not c.get("is_error")
                    call["output"] = _text(c.get("content"))
        elif d.get("subtype") == "task_notification" and d.get("tool_use_id") in by_id:
            if isinstance(d.get("summary"), str) and d["summary"].strip():
                last_text.setdefault(d["tool_use_id"], d["summary"])
        elif t == "result":
            meta = {k: d.get(k) for k in ("subtype", "is_error", "num_turns", "duration_ms")}
            if isinstance(d.get("result"), str) and d["result"].strip():
                final = d["result"]
    for tid, call in by_id.items():
        # An agent run in the background answers "Async agent launched…"; its reply comes later.
        if call["name"] in ("Agent", "Task") and tid in last_text and call["output"].lstrip().startswith("Async agent launched"):
            call["output"] = last_text[tid]
    with open(f"{outdir}/tools.jsonl", "w") as f:
        for c in calls:
            f.write(json.dumps(c, ensure_ascii=False) + "\n")
    with open(f"{outdir}/tools.txt", "w") as f:
        for c in calls:
            k = key_text(c["name"], c["input"])
            if c["name"] in ("Agent", "Task"):
                k = "\n    ".join(k.splitlines()[:6])
            elif len(k) > 400:
                k = k[:400] + " …"
            where = "  (in agent)" if c["parent"] else ""
            fail = "  [denied]" if c.get("denied") else "  [error]" if c["ok"] is False else ""
            f.write(f"{c['i']:>3} {c['name']}{where}{fail}: {k}\n")
    with open(f"{outdir}/final.md", "w") as f:
        f.write(final)
    with open(f"{outdir}/said.md", "w") as f:
        f.write("\n\n".join(said + ([final] if final and (not said or said[-1] != final) else [])))
    with open(f"{outdir}/meta.json", "w") as f:
        json.dump(meta, f)


def load(path):
    try:
        return [json.loads(l) for l in open(path)]
    except OSError:
        return []


def main(argv):
    cmd = argv[0]
    if cmd == "extract":
        extract(argv[1], argv[2])
        return 0
    if cmd == "lines":
        rx = re.compile(argv[1])
        for p in argv[2:]:
            try:
                if any(rx.search(l) for l in open(p, encoding="utf-8", errors="replace").read().splitlines()):
                    return 0
            except OSError:
                pass
        return 1
    if cmd == "search":
        try:
            text = open(argv[2], encoding="utf-8", errors="replace").read()
        except OSError:
            return 1
        return 0 if re.search(argv[1], text, re.M) else 1
    if cmd == "between":
        start, stop, rx = re.compile(argv[1]), re.compile(argv[2]), re.compile(argv[3])
        inside = False
        for p in argv[4:]:
            for l in open(p, encoding="utf-8", errors="replace").read().splitlines():
                if not inside and start.match(l):
                    inside = True
                    continue
                if inside and stop.match(l):
                    inside = False
                    break
                if inside and rx.search(l):
                    print(l)
                    return 0
        return 1
    if cmd == "tool":
        name_rx = re.compile(rf"(?:{argv[2]})\Z")
        in_rx = re.compile(argv[3]) if len(argv) > 3 else None
        for c in load(argv[1]):
            if name_rx.match(c["name"]) and (not in_rx or in_rx.search(key_text(c["name"], c["input"]))):
                print(c["i"])
        return 0
    if cmd == "agent":
        args = argv[2:]
        reply = None
        if "--reply" in args:
            reply = re.compile(args[args.index("--reply") + 1])
            args = args[:args.index("--reply")]
        name = args[0]
        prompt_rx = re.compile(args[1]) if len(args) > 1 and args[1] else None
        for c in load(argv[1]):
            if c["name"] not in ("Agent", "Task"):
                continue
            st = c["input"].get("subagent_type", "")
            if st not in (f"dh-rig:{name}", name):
                continue
            if prompt_rx and not prompt_rx.search(c["input"].get("prompt", "")):
                continue
            if reply and not reply.search(c.get("output", "")):
                continue
            print(c["i"])
        return 0
    if cmd == "judge":
        # judge <claude --output-format json file> <judge.json>: print PASS, FAIL or ERROR
        try:
            text = json.load(open(argv[1])).get("result", "")
        except (OSError, ValueError):
            text = ""
        found = None
        dec = json.JSONDecoder()
        for m in re.finditer(r"\{", text):
            try:
                obj, _ = dec.raw_decode(text[m.start():])
            except ValueError:
                continue
            if isinstance(obj, dict) and "verdict" in obj:
                found = obj
                break
        if not found:
            found = {"verdict": "ERROR", "checks": [], "raw": text[:2000]}
        elif found.get("checks") and any(not c.get("pass") for c in found["checks"]):
            found["verdict"] = "FAIL"
        json.dump(found, open(argv[2], "w"), indent=2, ensure_ascii=False)
        print(found.get("verdict", "ERROR"))
        return 0
    if cmd == "ran":
        rx = re.compile(argv[2])
        ok = any(c["name"] == "Bash" and c["ok"] and rx.search(c["input"].get("command", ""))
                 for c in load(argv[1]))
        return 0 if ok else 1
    print(__doc__, file=sys.stderr)
    return 64


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
