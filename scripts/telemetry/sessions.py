#!/usr/bin/env python3
"""Per-session token telemetry from the agent runner's Claude logs (MH-637).

The runner writes one stream-json log per session attempt
(`<ISSUE>-<timestamp>-claude.jsonl`); its last line (`type: result`) holds the session's
token usage, turns and duration. This script reads those logs and prints one row per
attempt, numbers only: no prompt, tool input or legal text is copied.

    python3 scripts/telemetry/sessions.py                      # table of recent sessions
    python3 scripts/telemetry/sessions.py --since 2026-12-18 --by-kind
    python3 scripts/telemetry/sessions.py --issue MH-633 --tools   # where the context went
    python3 scripts/telemetry/sessions.py --jsonl > rows.jsonl

Fields per attempt:
  input, cache_create, cache_read, output  raw API tokens summed over the session
                                           (from the result line; these are not
                                           subscription quota and no conversion is made)
  first_ctx    context of the first model call (system prompt, tools, CLAUDE.md, prompt)
  instr_chars  characters of instruction files read by tools (method, roadmap,
               guidance, skills, CLAUDE.md/AGENTS.md)
  tool_chars   characters of all tool results
  turns, minutes, status (success / error subtype / incomplete when no result line),
  attempt      1 for the first log of an issue, 2.. for retries and resumes
  kind         issue type from the title (the prompt in the session transcript)
  cost_usd     the CLI's list-price figure, for comparison only

Defaults: logs in $AGENT_RUNNER_LOGS or ~/.local/state/agent-runner/bih-law/logs,
transcripts in ~/.claude/projects/<cwd with / as ->/ (for titles only).
"""

import argparse
import json
import os
import re
import sys
from collections import defaultdict
from pathlib import Path

DEFAULT_LOGS = Path(os.environ.get(
    "AGENT_RUNNER_LOGS", Path.home() / ".local/state/agent-runner/bih-law/logs"))
DEFAULT_TRANSCRIPTS = Path.home() / ".claude/projects/-home-hermes-agent-bih-law-deliver"

LOG_RE = re.compile(r"^(?P<issue>[A-Z]+-\d+)-(?P<ts>\d{4}-\d\d-\d\dT[\d-]+Z)-claude\.jsonl$")
TITLE_RE = re.compile(r'Deliver Linear issue [A-Z]+-\d+ \("(?P<title>.*?)"\) unattended')
INSTRUCTION_RE = re.compile(
    r"(docs/method(\.md|/)|docs/roadmap\.md|agent-guidance/README\.md|"
    r"\.claude/skills/[^ ]*SKILL\.md|(^|/| )CLAUDE\.md|(^|/| )AGENTS\.md)")

# Order matters: the first pattern that matches the title wins.
KINDS = [
    ("cross-check", r"^cross-check"),
    ("certify", r"certify|prove"),
    ("candidates", r"find candidates|candidate search|candidates"),
    ("bulk", r"retrospective|bulk|outstanding|lexifina rollout"),
    ("extract", r"extract norms|extract"),
    ("ingest", r"^ingest|: ingest|ingest "),
    ("maintenance", r"maintenance|amendments?\b"),
    ("plan", r"^plan"),
]


def kind_of(title):
    t = (title or "").lower()
    for name, pattern in KINDS:
        if re.search(pattern, t):
            return name
    return "other" if title else "unknown"


def text_len(content):
    if isinstance(content, str):
        return len(content)
    if isinstance(content, list):
        return sum(len(c.get("text", "")) for c in content if isinstance(c, dict))
    return 0


def tool_label(name, inp):
    """A short label for a tool call: the tool and the file or first command word."""
    if name == "Bash":
        cmd = (inp.get("command") or "").strip()
        m = INSTRUCTION_RE.search(cmd)
        if m:
            return "Bash " + m.group(0).strip()
        # skip leading "cd DIR &&", "export X=… &&", "source …;" so the label names the command that ran
        cmd = re.sub(r"^(?:\s*(?:cd|export|source|set)\b[^;&|]*(?:&&|;)\s*)+", "", cmd)
        words = cmd.split()
        head = " ".join(w for w in words[:3] if not w.startswith("-"))
        return "Bash " + head[:60]
    path = inp.get("file_path") or inp.get("path") or inp.get("pattern") or ""
    return f"{name} {path}"[:90]


def title_of(transcripts, session_id):
    if not transcripts or not session_id:
        return None
    path = transcripts / f"{session_id}.jsonl"
    if not path.exists():
        return None
    with path.open(encoding="utf-8", errors="replace") as f:
        for line in f:
            if '"Deliver Linear issue' not in line:
                continue
            try:
                d = json.loads(line)
            except ValueError:
                continue
            m = TITLE_RE.search(json.dumps(d.get("message", {}).get("content"), ensure_ascii=False)
                                .replace('\\"', '"'))
            if m:
                return m.group("title")
    return None


def read_log(path, transcripts, want_tools=False):
    m = LOG_RE.match(path.name)
    row = {"issue": m.group("issue"), "started": m.group("ts")[:16].replace("T", " ")[:10]
           + " " + m.group("ts")[11:16].replace("-", ":"),
           "status": "incomplete", "turns": None, "minutes": None,
           "input": 0, "cache_create": 0, "cache_read": 0, "output": 0, "cost_usd": None,
           "first_ctx": None, "instr_chars": 0, "tool_chars": 0, "session": None}
    calls = {}
    tools = defaultdict(lambda: [0, 0])
    with path.open(encoding="utf-8", errors="replace") as f:
        for line in f:
            try:
                d = json.loads(line)
            except ValueError:
                continue
            t = d.get("type")
            if t == "system" and d.get("subtype") == "init":
                row["session"] = d.get("session_id")
            elif t == "assistant":
                msg = d.get("message", {})
                u = msg.get("usage") or {}
                if row["first_ctx"] is None and u:
                    row["first_ctx"] = (u.get("input_tokens", 0) + u.get("cache_creation_input_tokens", 0)
                                        + u.get("cache_read_input_tokens", 0))
                for c in msg.get("content") or []:
                    if c.get("type") == "tool_use":
                        calls[c.get("id")] = tool_label(c.get("name", ""), c.get("input") or {})
            elif t == "user":
                content = d.get("message", {}).get("content")
                if not isinstance(content, list):
                    continue
                for c in content:
                    if not isinstance(c, dict) or c.get("type") != "tool_result":
                        continue
                    n = text_len(c.get("content"))
                    label = calls.get(c.get("tool_use_id"), "?")
                    row["tool_chars"] += n
                    if INSTRUCTION_RE.search(label) or label.startswith("Skill"):
                        row["instr_chars"] += n
                    tools[label][0] += 1
                    tools[label][1] += n
            elif t == "result":
                u = d.get("usage") or {}
                row.update({
                    "status": d.get("subtype") if not d.get("is_error") else f"error:{d.get('subtype')}",
                    "turns": d.get("num_turns"),
                    "minutes": round((d.get("duration_ms") or 0) / 60000, 1),
                    "input": u.get("input_tokens", 0),
                    "cache_create": u.get("cache_creation_input_tokens", 0),
                    "cache_read": u.get("cache_read_input_tokens", 0),
                    "output": u.get("output_tokens", 0),
                    "cost_usd": round(d.get("total_cost_usd") or 0, 2),
                })
    row["title"] = title_of(transcripts, row["session"])
    row["kind"] = kind_of(row["title"])
    if want_tools:
        row["tools"] = sorted(([k, v[0], v[1]] for k, v in tools.items()), key=lambda x: -x[2])
    return row


def collect(args):
    logs = sorted(p for p in Path(args.logs).glob("*-claude.jsonl") if LOG_RE.match(p.name))
    rows = []
    for p in logs:
        m = LOG_RE.match(p.name)
        if args.issue and m.group("issue") not in args.issue:
            continue
        if args.since and m.group("ts")[:10] < args.since:
            continue
        rows.append(read_log(p, Path(args.transcripts) if args.transcripts else None, args.tools))
    rows.sort(key=lambda r: r["started"])
    seen = defaultdict(int)
    for r in rows:
        seen[r["issue"]] += 1
        r["attempt"] = seen[r["issue"]]
    return rows


def fmt_k(n):
    return "-" if n is None else (f"{n / 1e6:.1f}M" if n >= 1e6 else f"{n / 1e3:.0f}k")


def median(xs):
    xs = sorted(x for x in xs if x is not None)
    if not xs:
        return None
    mid = len(xs) // 2
    return xs[mid] if len(xs) % 2 else (xs[mid - 1] + xs[mid]) / 2


def print_table(rows):
    print(f"{'issue':9} {'started':16} {'att':>3} {'kind':11} {'status':10} {'turns':>5} {'min':>5} "
          f"{'1st ctx':>7} {'cc':>6} {'cr':>7} {'out':>5} {'instr':>6} {'tools':>6}")
    for r in rows:
        print(f"{r['issue']:9} {r['started']:16} {r['attempt']:>3} {r['kind']:11} {r['status'][:10]:10} "
              f"{r['turns'] if r['turns'] is not None else '-':>5} "
              f"{r['minutes'] if r['minutes'] is not None else '-':>5} {fmt_k(r['first_ctx']):>7} "
              f"{fmt_k(r['cache_create']):>6} {fmt_k(r['cache_read']):>7} {fmt_k(r['output']):>5} "
              f"{fmt_k(r['instr_chars']):>6} {fmt_k(r['tool_chars']):>6}")


def print_by_kind(rows):
    """Medians per issue kind over complete first attempts; retries and incomplete runs apart."""
    groups = defaultdict(list)
    other = defaultdict(int)
    for r in rows:
        if r["status"] != "success":
            other["incomplete or error"] += 1
            continue
        if r["attempt"] > 1:
            other["retries/resumes (success)"] += 1
            continue
        groups[r["kind"]].append(r)
    print(f"{'kind':11} {'n':>3} {'turns':>5} {'min':>5} {'cc':>6} {'cr':>7} {'out':>5} {'instr ch':>8} "
          f"{'tool ch':>8}   (medians, successful first attempts)")
    for kind in sorted(groups):
        g = groups[kind]
        med = {k: median([r[k] for r in g]) for k in
               ("turns", "minutes", "cache_create", "cache_read", "output", "instr_chars", "tool_chars")}
        print(f"{kind:11} {len(g):>3} {med['turns']:>5.0f} {med['minutes']:>5.1f} {fmt_k(med['cache_create']):>6} "
              f"{fmt_k(med['cache_read']):>7} {fmt_k(med['output']):>5} {fmt_k(med['instr_chars']):>8} "
              f"{fmt_k(med['tool_chars']):>8}")
    for k, v in other.items():
        print(f"excluded: {v} {k}")


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--logs", default=str(DEFAULT_LOGS))
    ap.add_argument("--transcripts", default=str(DEFAULT_TRANSCRIPTS),
                    help="Claude transcripts directory, read only for issue titles ('' to skip)")
    ap.add_argument("--issue", nargs="*", help="only these issues")
    ap.add_argument("--since", help="only logs started on or after YYYY-MM-DD")
    ap.add_argument("--by-kind", action="store_true", help="medians per issue kind")
    ap.add_argument("--tools", action="store_true", help="list tool results by size per session")
    ap.add_argument("--jsonl", action="store_true", help="one JSON object per attempt")
    args = ap.parse_args(argv)
    if not Path(args.logs).is_dir():
        print(f"no runner logs at {args.logs} (set --logs or AGENT_RUNNER_LOGS)", file=sys.stderr)
        return 2
    rows = collect(args)
    if args.jsonl:
        for r in rows:
            print(json.dumps(r, ensure_ascii=False))
    elif args.by_kind:
        print_by_kind(rows)
    else:
        print_table(rows)
        if args.tools:
            for r in rows:
                print(f"\n{r['issue']} attempt {r['attempt']}: top tool results (calls, chars)")
                for label, n, chars in r["tools"][:15]:
                    print(f"  {chars:>8}  {n:>3}x  {label}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
