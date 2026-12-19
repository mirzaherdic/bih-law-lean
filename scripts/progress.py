#!/usr/bin/env python3
"""Adds a session's line to docs/progress.md without reading the file into the session (MH-637).

  python3 scripts/progress.py add MH-123 "Find candidates: labour: 3 candidates (BIH-0601 …), record mh-123.json"

The line goes on top of the list (newest first) as "- YYYY-MM-DD · MH-123 · text" (today, UTC, or --date). The file
is over half a megabyte, and a cross-check session may not read the line of the session that proved its findings
(docs/method/cross-check.md), so sessions add their line with this instead of opening the file. Prints the line only.
"""
import argparse
import datetime
import re
import sys
from pathlib import Path

PROGRESS = Path(__file__).resolve().parent.parent / "docs/progress.md"


def add(path: Path, issue: str, text: str, date: str) -> str:
    content = path.read_text(encoding="utf8")
    line = f"- {date} · {issue} · {' '.join(text.split())}"
    m = re.search(r"(?m)^- ", content)
    if m:
        content = content[:m.start()] + line + "\n" + content[m.start():]
    else:
        content = content.rstrip("\n") + "\n\n" + line + "\n"
    path.write_text(content, encoding="utf8")
    return line


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    sub = ap.add_subparsers(dest="cmd", required=True)
    p = sub.add_parser("add")
    p.add_argument("issue", help="MH-123")
    p.add_argument("text")
    p.add_argument("--date", default=datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%d"))
    p.add_argument("--file", default=str(PROGRESS), help=argparse.SUPPRESS)
    args = ap.parse_args(argv)
    if not re.fullmatch(r"[A-Z]+-\d+", args.issue) or not re.fullmatch(r"\d{4}-\d\d-\d\d", args.date):
        print("usage: progress.py add MH-123 \"text\" [--date YYYY-MM-DD]", file=sys.stderr)
        return 2
    print(add(Path(args.file), args.issue, args.text, args.date))
    return 0


if __name__ == "__main__":
    sys.exit(main())
