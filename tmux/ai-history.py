#!/usr/bin/env python3
"""Rows and previews for ai-history.sh (prefix R): every Claude Code session on this machine.

Sessions are the ~/.claude/projects/<folder>/<session-id>.jsonl files Claude Code writes.
usage: ai-history.py list [text]     one row per session, newest first; with text, only sessions
                                     that contain it anywhere (ripgrep, case-insensitive)
       ai-history.py preview <file>  where it ran, its first prompt and its last turns
Row: <file> TAB <session id> TAB <folder it ran in> TAB <what fzf shows>
"""
import glob
import json
import os
import subprocess
import sys
import time

ROOT = os.path.expanduser("~/.claude/projects")
DIM, CYAN, PINK, RESET = "\033[38;2;112;129;208m", "\033[38;2;4;209;249m", "\033[38;2;249;77;255m", "\033[0m"


def text_of(record):
    """The readable text of a user or assistant record, or '' (tool calls, attachments, harness messages)."""
    if record.get("isMeta") or record.get("isSidechain"):
        return ""
    content = (record.get("message") or {}).get("content")
    if isinstance(content, list):
        content = "\n".join(b.get("text", "") for b in content if isinstance(b, dict) and b.get("type") == "text")
    if not isinstance(content, str):
        return ""
    content = content.strip()
    # Slash commands, task notifications and the like arrive as user messages wrapped in tags.
    return "" if record.get("type") == "user" and content.startswith("<") else content


def read(path):
    """cwd, title, first prompt and the readable turns of one session file."""
    cwd = title = first = ""
    turns = []
    with open(path, errors="replace") as f:
        for line in f:
            try:
                r = json.loads(line)
            except ValueError:
                continue
            kind = r.get("type")
            cwd = cwd or r.get("cwd", "")
            if kind == "custom-title":
                title = r.get("customTitle") or title
            elif kind == "ai-title" and not title:
                title = r.get("aiTitle", "")
            elif kind in ("user", "assistant"):
                text = text_of(r)
                if text:
                    turns.append((kind, text))
                    if kind == "user" and not first:
                        first = text
    return cwd, title, first, turns


def project(cwd):
    """dotfiles, or repo@task for a worktree (the tmux session names)."""
    if "/.claude/worktrees/" in cwd:
        repo, task = cwd.split("/.claude/worktrees/", 1)
        return f"{os.path.basename(repo)}@{task.split('/')[0]}"
    return os.path.basename(cwd) or "?"


def one_line(text, width):
    text = " ".join(text.split())
    return text if len(text) <= width else text[: width - 1] + "…"


def list_sessions(query):
    if query:
        found = subprocess.run(
            ["rg", "--files-with-matches", "--ignore-case", "--fixed-strings", "--max-depth", "2",
             "--glob", "*.jsonl", "--", query, ROOT],
            capture_output=True, text=True,
        ).stdout.split("\n")
        files = [f for f in found if f]
    else:
        files = glob.glob(os.path.join(ROOT, "*", "*.jsonl"))
    files.sort(key=os.path.getmtime, reverse=True)
    for path in files:
        cwd, title, first, turns = read(path)
        if not turns:
            continue  # never got a prompt: nothing to resume
        when = time.strftime("%d %b %H:%M", time.localtime(os.path.getmtime(path)))
        shown = f"{DIM}{when}{RESET}  {CYAN}{project(cwd):<24.24}{RESET}  {one_line(title or first, 90)}"
        print("\t".join([path, os.path.basename(path)[: -len(".jsonl")], cwd, shown]))


def preview(path):
    cwd, title, first, turns = read(path)
    print(f"{PINK}{title or one_line(first, 80)}{RESET}")
    gone = "" if os.path.isdir(cwd) else "  (folder is gone)"
    print(f"{DIM}{cwd}{gone} · {len(turns)} messages · {os.path.basename(path)[:-6]}{RESET}\n")
    print(f"{CYAN}First prompt{RESET}\n{first[:600]}\n")
    print(f"{CYAN}Last turns{RESET}")
    for kind, text in turns[-6:]:
        who = f"{PINK}you{RESET}" if kind == "user" else f"{CYAN}claude{RESET}"
        print(f"{who}  {text[:500]}\n")


if __name__ == "__main__":
    if len(sys.argv) >= 3 and sys.argv[1] == "preview":
        preview(sys.argv[2])
    elif len(sys.argv) >= 2 and sys.argv[1] == "list":
        list_sessions(" ".join(sys.argv[2:]).strip())
    else:
        sys.exit(__doc__)
