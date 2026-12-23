#!/usr/bin/env python3
"""Per-session token telemetry from the agent runner's Claude logs (MH-637, MH-639).

The runner writes one stream-json log per session attempt
(`<ISSUE>-<timestamp>-claude.jsonl`); its last line (`type: result`) holds the session's
token usage, turns and duration. This script reads those logs and prints one row per
attempt, numbers only: no prompt, tool input or legal text is copied.

    python3 scripts/telemetry/sessions.py                      # table of recent sessions
    python3 scripts/telemetry/sessions.py --since 2026-12-18 --by-kind
    python3 scripts/telemetry/sessions.py --issue MH-633 --tools   # where the context went
    python3 scripts/telemetry/sessions.py --since 2026-12-19T08:02Z --tools     # + oversized outputs, all sessions
    python3 scripts/telemetry/sessions.py --since 2026-12-19T08:02Z --routing   # modules read; blind order
    python3 scripts/telemetry/sessions.py --jsonl > rows.jsonl

Fields per attempt:
  input, cache_create, cache_read, output  raw API tokens summed over the session
                                           (from the result line; these are not
                                           subscription quota and no conversion is made)
  first_ctx    context of the first model call (system prompt, tools, CLAUDE.md, prompt)
  instr_chars  characters of instruction files read by tools (method, roadmap,
               guidance, skills, CLAUDE.md/AGENTS.md)
  tool_chars   characters of all tool results
  model        the model id of the session (--model keeps one: compare like with like)
  turns, minutes, status (success / error subtype / incomplete when no result line),
  attempt      1 for the first log of an issue, 2.. for retries and resumes
  kind         issue type from the title (the prompt in the session transcript)
  cost_usd     the CLI's list-price figure, for comparison only
  persisted    tool results the CLI saved to a file because they passed its inline limit (about 30,000
               characters; the session sees a 2,000-character preview): per command, how often, how many KB,
               and how often and how much of the saved file was read back

--since takes a date (YYYY-MM-DD) or a time (YYYY-MM-DDTHH:MM, UTC unless it ends in +HH:MM/-HH:MM), compared
with the start time in the log's name (UTC), so `--since <merge time>` leaves out sessions begun earlier.

--routing prints, per session, the method modules the skill's step 2 table makes its type read (before the
first ';' of its row) and how much of each the session's tool results showed, compared line by line with
every committed version of the module, however it was read (Read, cat, git show, a saved output read back):
`full`, `part NN%`, or `-` (not read); other modules read are listed after `+`. For cross-check sessions it lists, by file name only, reads
before the session committed its own `Bih<NNNN>CrossCheck.lean`: of the first module `Bih<NNNN>.lean`
(a breach of the blind rule) and leads for a reader to check: commands on files that may show the first
formalization (FINDINGS.md, findings.json, `show.py finding` without --blind) that name this finding or no
finding. Commands that only list, test, stage or log a file, and text a command writes, are not reads.

Defaults: logs in $AGENT_RUNNER_LOGS or ~/.local/state/agent-runner/bih-law/logs,
transcripts in ~/.claude/projects/<cwd with / as ->/ (for titles only).
"""

import argparse
import functools
import json
import os
import re
import subprocess
import sys
from collections import defaultdict
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent
DEFAULT_LOGS = Path(os.environ.get(
    "AGENT_RUNNER_LOGS", Path.home() / ".local/state/agent-runner/bih-law/logs"))
DEFAULT_TRANSCRIPTS = Path.home() / ".claude/projects/-home-hermes-agent-bih-law-deliver"

PERSISTED_RE = re.compile(r"Output too large \(([\d.]+)KB\)\. Full output saved to: (\S+)")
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


def category(name, inp):
    """What a command read or ran, for grouping oversized outputs across sessions: the instruction or
    large file it names, the repository script it runs, or the file an ad-hoc query opens."""
    if name != "Bash":
        path = str(inp.get("file_path") or inp.get("path") or "")
        return f"{name} {Path(path).name}" if path else name
    cmd = re.sub(r"^(?:\s*(?:cd|export|source|set)\b[^;&|]*(?:&&|;)\s*)+", "", inp.get("command") or "")
    for pattern, label in [
            (INSTRUCTION_RE.pattern, "instruction files"), (r"corpus/README\.md", "corpus/README.md"),
            (r"SOURCES\.md", "corpus/SOURCES.md"), (r"corpus/sources/", "corpus/sources/"), (r"FINDINGS\.md", "FINDINGS.md"),
            (r"docs/progress\.md", "docs/progress.md"), (r"\bscripts/[\w/]+\.py", None),
            (r"findings\.json|findings/records\b", "ad-hoc: findings.json"), (r"articles\.jsonl", "ad-hoc: articles.jsonl"),
            (r"norms\.jsonl", "ad-hoc: norms.jsonl"), (r"lint\.json", "ad-hoc: lint.json"),
            (r"ledger/\w+\.jsonl", "ad-hoc: ledger"), (r"candidates\.json", "ad-hoc: candidates.json"),
            (r"\blake\b", "lake"), (r"\.lean\b", "Lean files"), (r"\bgit\b", "git"), (r"\bgh\b", "gh"),
            (r"pdftotext|\.pdf\b|\.txt\b|\.html?\b|\bcurl\b", "source texts (pdf, html, txt)")]:
        m = re.search(pattern, cmd)
        if m:
            return label or m.group(0)
    words = cmd.split()
    return f"other: {words[0][:30]}" if words else "other"


def since_key(value):
    """--since as 'YYYY-MM-DDTHH:MM' in UTC (a bare date stays a date: it compares as the day's start)."""
    if re.fullmatch(r"\d{4}-\d\d-\d\d", value):
        return value
    v = value.strip().replace(" ", "T")
    if v.endswith("Z"):
        v = v[:-1] + "+00:00"
    dt = datetime.fromisoformat(v)
    if dt.tzinfo is not None:
        dt = dt.astimezone(timezone.utc)
    return dt.strftime("%Y-%m-%dT%H:%M")


def log_key(ts):
    """The log name's '2026-12-19T08-04-54-061Z' as '2026-12-19T08:04:54'."""
    date, _, time = ts.partition("T")
    return date + "T" + ":".join(time.split("-")[:3])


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


def read_log(path, transcripts, want_tools=False, want_routing=False):
    m = LOG_RE.match(path.name)
    row = {"issue": m.group("issue"), "started": m.group("ts")[:16].replace("T", " ")[:10]
           + " " + m.group("ts")[11:16].replace("-", ":"),
           "status": "incomplete", "turns": None, "minutes": None,
           "input": 0, "cache_create": 0, "cache_read": 0, "output": 0, "cost_usd": None,
           "first_ctx": None, "instr_chars": 0, "tool_chars": 0, "session": None, "model": None}
    calls = {}
    inputs = {}
    tools = defaultdict(lambda: [0, 0])
    persisted = defaultdict(lambda: [0, 0.0, 0, 0])   # category -> saved count, KB, read-backs, read-back chars
    saved = {}                                        # saved file name -> category
    events = []                                       # (tool name, input)
    shown = set()                                     # lines the results showed, for module coverage
    with path.open(encoding="utf-8", errors="replace") as f:
        for line in f:
            try:
                d = json.loads(line)
            except ValueError:
                continue
            t = d.get("type")
            if t == "system" and d.get("subtype") == "init":
                row["session"] = d.get("session_id")
                row["model"] = d.get("model")
            elif t == "assistant":
                msg = d.get("message", {})
                u = msg.get("usage") or {}
                if row["first_ctx"] is None and u:
                    row["first_ctx"] = (u.get("input_tokens", 0) + u.get("cache_creation_input_tokens", 0)
                                        + u.get("cache_read_input_tokens", 0))
                for c in msg.get("content") or []:
                    if c.get("type") == "tool_use":
                        calls[c.get("id")] = tool_label(c.get("name", ""), c.get("input") or {})
                        inputs[c.get("id")] = (c.get("name", ""), c.get("input") or {})
            elif t == "user":
                content = d.get("message", {}).get("content")
                if not isinstance(content, list):
                    continue
                for c in content:
                    if not isinstance(c, dict) or c.get("type") != "tool_result":
                        continue
                    n = text_len(c.get("content"))
                    label = calls.get(c.get("tool_use_id"), "?")
                    name, inp = inputs.get(c.get("tool_use_id"), ("?", {}))
                    body = c.get("content")
                    body = body if isinstance(body, str) else "".join(
                        x.get("text", "") for x in body or [] if isinstance(x, dict))
                    m = PERSISTED_RE.search(body[:400])
                    if m:
                        cat = category(name, inp)
                        saved[Path(m.group(2)).name] = cat
                        persisted[cat][0] += 1
                        persisted[cat][1] += float(m.group(1))
                    else:
                        text = json.dumps(inp, ensure_ascii=False)
                        for file_name, cat in saved.items():
                            if file_name in text:
                                persisted[cat][2] += 1
                                persisted[cat][3] += n
                    if want_routing:
                        events.append((name, inp))
                        if name not in ("Write", "Edit", "NotebookEdit"):
                            shown.update(NUMBERED_RE.sub("", x).strip() for x in body.splitlines())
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
    row["persisted"] = sorted(([k, *v] for k, v in persisted.items()), key=lambda x: -x[2])
    if want_tools:
        row["tools"] = sorted(([k, v[0], v[1]] for k, v in tools.items()), key=lambda x: -x[2])
    if want_routing:
        row["routing"] = routing_of(row, events, shown)
    return row


TYPE_ROWS = {"ingest": "Sources / ingest", "extract": "Extract norms", "candidates": "Find candidates",
             "bulk": "Bulk and retrospective runs", "certify": "Certify", "cross-check": "Cross-check: BIH-…",
             "maintenance": "Maintenance", "plan": "Plan", "other": "Bootstrap / tooling / anything else"}


def required_modules(kind):
    """The modules the skill's step 2 row of this kind lists before its first ';' (context_size.routing)."""
    import context_size
    rows = context_size.routing((context_size.ROOT / context_size.SKILL).read_text(encoding="utf8"))
    return [Path(m).name for m in rows.get(TYPE_ROWS.get(kind, ""), ([], []))[0] if m.startswith("docs/method/")]


NUMBERED_RE = re.compile(r"^\s*\d+(?:\t|→)")   # the Read tool's line numbers


@functools.lru_cache(maxsize=None)
def module_versions(mod):
    """The non-empty lines of docs/method/<mod>, per version: this checkout's and every committed one."""
    def git(*args):
        return subprocess.run(["git", "-C", str(ROOT), *args], capture_output=True, text=True).stdout
    path = f"docs/method/{mod}"
    texts = [(ROOT / path).read_text(encoding="utf8")] if (ROOT / path).exists() else []
    texts += [git("show", f"{h}:{path}") for h in git("log", "--format=%H", "--", path).split()]
    versions = [[x.strip() for x in text.splitlines() if x.strip()] for text in texts]
    return [v for v in versions if v]


def coverage(shown, mod):
    """How much of a module the session's tool results showed, by its text and not by the command that read it:
    'full' (99% of the lines of some version of it), 'part NN%', or '-' under 10% (lines modules share)."""
    share = max((sum(x in shown for x in v) / len(v) for v in module_versions(mod)), default=0)
    return "full" if share >= 0.99 else f"part {share:.0%}" if share >= 0.1 else "-"


def routing_of(row, events, shown):
    reads = {p.name: coverage(shown, p.name) for p in sorted((ROOT / "docs/method").glob("*.md"))
             if p.name != "README.md"}
    req = required_modules(row["kind"])
    out = {"required": {m: reads.get(m, "-") for m in req},
           "other": [m for m, how in reads.items() if m not in req and how != "-"]}
    if row["kind"] == "cross-check":
        ids = re.findall(r"BIH-(\d{4})", row.get("title") or "")
        out["blind"] = {f"BIH-{i}": blind_order(i, events) for i in ids}
    return out


WRITTEN_TEXT_RE = re.compile(
    r"(?:cat|tee)\b[^\n]*?<<-?\s*['\"]?(\w+)['\"]?[^\n]*\n.*?\n\1\b"   # text written with cat/tee <<EOF
    r"|(?:-m|--message|--body|--title)\s+(?:\"(?:[^\"\\\\]|\\\\.)*\"|'[^']*')",   # commit and PR messages
    re.S)


# Commands that name a file without showing its text: listing it, testing it, its commit titles, staging it.
NAME_ONLY_RE = re.compile(r"^\s*(?:ls|grep\s+(?:-\S+\s+)*-[a-zA-Z]*[lL][a-zA-Z]*\s|test|\[|stat|git\s+(?:status|add|rm|mv)\b|git\s+log\b(?!.*\s(?:-p|--patch)\b))")


# "| grep -v PATTERN" with no file after it: the pattern names what the pipe leaves out.
FILTER_OUT_RE = re.compile(r"\|\s*grep\s+(?:-\S+\s+)*-[a-zA-Z]*v[a-zA-Z]*\s+(?:-\S+\s+)*"
                           r"(?:\"[^\"]*\"|'[^']*'|[^\s'\"|;&]+)(?=\s*(?:[|;&\n]|$))")


def read_part(name, inp):
    """The part of a tool call that can show a file's text: its path, or the commands of a shell line that
    name it, less the text the line writes (heredocs to cat/tee, commit and PR messages) and less commands
    that only list, test, stage or log it, or filter it out."""
    if name in ("Write", "Edit", "NotebookEdit"):
        return ""
    if name == "Bash":
        cmd = FILTER_OUT_RE.sub(" ", WRITTEN_TEXT_RE.sub(" ", inp.get("command") or ""))
        parts = re.split(r"(\bgit\s+commit\b)", cmd)   # keep the commit, which blind_order looks for
        out = []
        for part in parts:
            if re.fullmatch(r"\bgit\s+commit\b", part):
                out.append(part)
                continue
            out += [seg for seg in re.split(r"&&|\|\||[;|\n]", part) if not NAME_ONLY_RE.match(seg)]
        return " ; ".join(out)
    return json.dumps(inp, ensure_ascii=False)


def blind_order(num, events):
    """File-name reads before the session's first commit after it named Bih<num>CrossCheck.lean."""
    own = f"Bih{num}CrossCheck.lean"
    first = re.compile(rf"\bBih{num}\.lean\b")
    wrote = False
    found = {"first_module": 0, "may_show": 0, "committed": False}
    for name, inp in events:
        if own in json.dumps(inp, ensure_ascii=False):   # written, built or staged: it exists from here on
            wrote = True
        text = read_part(name, inp)
        commit = re.search(r"\bgit\s+commit\b", text) if name == "Bash" else None
        if commit and wrote:
            text = text[:commit.start()]   # what runs after the commit in the same command is not before it
        if first.search(text):
            found["first_module"] += 1
        elif ((re.search(r"FINDINGS\.md|findings\.json|findings/records\b", text)
               or (re.search(r"show\.py\s+finding", text) and "--blind" not in text))
              and (f"BIH-{num}" in text or not re.search(r"BIH-\d{4}", text))):   # this finding, or all of them
            found["may_show"] += 1
        if commit and wrote:
            found["committed"] = True
            break
    return found


def collect(args):
    logs = sorted(p for p in Path(args.logs).glob("*-claude.jsonl") if LOG_RE.match(p.name))
    rows = []
    for p in logs:
        m = LOG_RE.match(p.name)
        if args.issue and m.group("issue") not in args.issue:
            continue
        if args.since and log_key(m.group("ts"))[:len(since_key(args.since))] < since_key(args.since):
            continue
        rows.append(read_log(p, Path(args.transcripts) if args.transcripts else None, args.tools,
                             getattr(args, "routing", False)))
    rows.sort(key=lambda r: r["started"])
    seen = defaultdict(int)
    for r in rows:
        seen[r["issue"]] += 1
        r["attempt"] = seen[r["issue"]]
    if args.model:   # after numbering: an issue's attempts may run on different models
        rows = [r for r in rows if r["model"] == args.model]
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


def print_tools(rows):
    for r in rows:
        print(f"\n{r['issue']} attempt {r['attempt']}: top tool results (calls, chars)")
        for label, n, chars in r["tools"][:15]:
            print(f"  {chars:>8}  {n:>3}x  {label}")
        for cat, n, kb, back, back_chars in r["persisted"]:
            print(f"  saved to a file: {n}x {kb:.0f} KB, read back {back}x {back_chars} chars  {cat}")
    total = defaultdict(lambda: [0, 0.0, 0, 0, 0])
    for r in rows:
        for cat, n, kb, back, back_chars in r["persisted"]:
            t = total[cat]
            t[0] += n
            t[1] += kb
            t[2] += back
            t[3] += back_chars
            t[4] += 1
    print(f"\nOutputs saved to a file (over the ~30,000-character inline limit), {len(rows)} attempts:")
    print(f"{'saved':>6} {'sessions':>8} {'KB':>7} {'read back':>9} {'chars':>9}  command")
    for cat, (n, kb, back, back_chars, sess) in sorted(total.items(), key=lambda kv: -(kv[1][1] * 1000 + kv[1][3])):
        print(f"{n:>6} {sess:>8} {kb:>7.0f} {back:>9} {back_chars:>9}  {cat}")


def print_routing(rows):
    print("Modules of the type's row (full / part / - not read); + other modules read")
    breaches = 0
    for r in rows:
        ro = r["routing"]
        req = " ".join(f"{m.removesuffix('.md')}:{how}" for m, how in ro["required"].items()) or "(none)"
        other = (" + " + " ".join(m.removesuffix(".md") for m in ro["other"])) if ro["other"] else ""
        print(f"{r['issue']:9} {r['attempt']} {r['kind']:11} {r['status'][:10]:10} {req}{other}")
        for fid, b in ro.get("blind", {}).items():
            if b["first_module"]:
                breaches += 1
            print(f"{'':11}{fid}: first module read {b['first_module']}x before own commit; may show it "
                  f"{b['may_show']}x{'' if b['committed'] else ' (own module not committed in this log)'}")
    print(f"blind-order breaches (first module read before own commit): {breaches}")


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--logs", default=str(DEFAULT_LOGS))
    ap.add_argument("--transcripts", default=str(DEFAULT_TRANSCRIPTS),
                    help="Claude transcripts directory, read only for issue titles ('' to skip)")
    ap.add_argument("--issue", nargs="*", help="only these issues")
    ap.add_argument("--since", help="only logs started on or after YYYY-MM-DD or YYYY-MM-DDTHH:MM[Z|+HH:MM]")
    ap.add_argument("--model", help="only sessions on this model (the id in the log, e.g. claude-opus-5-5)")
    ap.add_argument("--by-kind", action="store_true", help="medians per issue kind")
    ap.add_argument("--tools", action="store_true", help="list tool results by size per session")
    ap.add_argument("--routing", action="store_true",
                    help="modules read per type, and blind order in cross-check sessions")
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
    elif args.routing:
        print_routing(rows)
    else:
        print_table(rows)
        if args.tools:
            print_tools(rows)
    return 0


if __name__ == "__main__":
    sys.exit(main())
