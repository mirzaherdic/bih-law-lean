#!/usr/bin/env python3
"""Keeps the Markdown files that sessions read or edit small enough for one Read call.

  python3 scripts/text_sizes.py             list the files over SPLIT_AT, largest first
  python3 scripts/text_sizes.py --changed   fail if this branch changed one of them: split it in the same PR
  python3 scripts/text_sizes.py --check     fail if a file is over MAX_CHARS (CI and the preflight)

A session splits at SPLIT_AT; the merge queue refuses only at MAX_CHARS. The room between the two is for the PRs that
grow the same file at the same time: each is under the limit alone, and together they still are.
How to split: docs/method.md, "File size"; the tool is scripts/split_doc.py.
"""
import subprocess
import sys
from fnmatch import fnmatchcase
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SPLIT_AT = 40_000     # characters
MAX_CHARS = 55_000    # one Read call (about 25k tokens; MH-642 read a 52.9k-character file in one call)

# Files nobody reads whole. `*` also matches `/`. A new line needs a reason of the same kind, not "it is long".
EXEMPT = {
    "FINDINGS.md": "generated; read by finding with scripts/show.py",
    "docs/progress.md": "log; written with scripts/progress.py and never opened",
    "documentation/ledger/SUMMARY.md": "generated; read by row",
    "corpus/index/*.md": "tables with one row per act; looked up with grep",
    ".claude/plans/*": "record of one issue, not changed after it",
    "documentation/leads/*": "record of one issue, not changed after it",
    "documentation/bulk/*/*": "record of one run, not changed after it",
    "documentation/benchmark/*": "record of one run, not changed after it",
    "documentation/legal-review/packets/*": "generated, one per finding",
    "docs/paper/*": "a publication, one document",
    "docs/releases/*": "a publication, one document",
    "vendor/*": "third-party",
}


def git(root: Path, *args: str) -> list[str]:
    return subprocess.run(["git", "-c", "core.quotePath=false", *args], cwd=root, check=True, capture_output=True,
                          text=True).stdout.splitlines()


def exempt(path: str) -> bool:
    return any(fnmatchcase(path, p) for p in EXEMPT)


def sizes(root: Path = ROOT) -> dict[str, int]:
    """Characters of each Markdown file the limits apply to, tracked or new, largest first."""
    paths = {p for p in git(root, "ls-files", "--cached", "--others", "--exclude-standard") if p.endswith(".md")}
    found = {p: len((root / p).read_text(encoding="utf8")) for p in paths if not exempt(p) and (root / p).is_file()}
    return dict(sorted(found.items(), key=lambda x: (-x[1], x[0])))


def changed(root: Path = ROOT, base: str = "origin/main") -> set[str]:
    fork = git(root, "merge-base", "HEAD", base)[0]
    return {*git(root, "diff", "--name-only", "--diff-filter=d", fork), *git(root, "ls-files", "--others", "--exclude-standard")}


def main(argv: list[str], root: Path = ROOT) -> int:
    limit = MAX_CHARS if "--check" in argv else SPLIT_AT
    found = sizes(root)
    over = {p: n for p, n in found.items() if n > limit}
    if "--changed" in argv:
        try:
            mine = changed(root)
        except subprocess.CalledProcessError as e:
            print(f"cannot tell which files changed: {e.stderr.strip()}")
            return 1
        over = {p: n for p, n in over.items() if p in mine}
    for p, n in over.items():
        print(f"{n:>8,}  {p}")
    if not over:
        print(f"{len(found)} Markdown files: none {'you changed ' if '--changed' in argv else ''}over {limit:,} characters")
        return 0
    print(f"over {limit:,} characters: split by subject with python3 scripts/split_doc.py FILE (docs/method.md, \"File size\")")
    return 1 if {"--check", "--changed"} & set(argv) else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
