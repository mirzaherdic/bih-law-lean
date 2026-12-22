#!/usr/bin/env python3
"""Every JSON and JSON Lines file of the repository parses (MH-954). The cheapest check, so it runs first.

  python3 scripts/check_json.py            every *.json and *.jsonl git tracks or would add
  python3 scripts/check_json.py FILE …     these files

Reports each broken file as `path:line:column: why`, for example a comma lost or a conflict marker left when two
branches both added to findings/findings.json. A repeated key of one object is an error too (the parser would drop the
first value silently), and so are the ids repeated in findings/findings.json and findings/lint.json. Each line of a
corpus `articles.jsonl` has a string `article` and a list of strings `paragraphs`. Writes nothing.
"""
import json
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


class RepeatedKey(ValueError):
    pass


def _object(pairs: list) -> dict:
    out = dict(pairs)
    if len(out) != len(pairs):
        keys = [k for k, _ in pairs]
        raise RepeatedKey(f"repeated key {next(k for k in keys if keys.count(k) > 1)!r} in one object")
    return out


def check_text(name: str, text: str) -> list[str]:
    """The problems of one file; `name` is its repository path."""
    lines = name.endswith(".jsonl")
    # split on "\n" only: a string may hold U+2028 or another separator str.splitlines() would cut at
    parts = [(n, s) for n, s in enumerate(text.split("\n"), 1) if s.strip()] if lines else [(1, text)]
    errs, values = [], []
    for first, part in parts:
        try:
            values.append((first, json.loads(part, object_pairs_hook=_object)))
        except json.JSONDecodeError as e:
            errs.append(f"{name}:{first + e.lineno - 1}:{e.colno}: invalid JSON: {e.msg}")
        except RepeatedKey as e:
            errs.append(f"{name}:{first}: {e}" if lines else f"{name}: {e}")
    if errs:
        return errs
    if name in ("findings/findings.json", "findings/lint.json"):
        entries = values[0][1]
        if not isinstance(entries, list) or not all(isinstance(e, dict) for e in entries):
            return [f"{name}: must be a JSON array of objects"]
        seen = set()
        for e in entries:
            if str(e.get("id")) in seen:
                errs.append(f"{name}: duplicate id {e.get('id')}")
            seen.add(str(e.get("id")))
    if name.startswith("corpus/") and name.endswith("/articles.jsonl"):
        for n, e in values:
            if not (isinstance(e, dict) and isinstance(e.get("article"), str) and isinstance(e.get("paragraphs"), list)
                    and all(isinstance(p, str) for p in e["paragraphs"])):
                errs.append(f"{name}:{n}: an entry needs `article` (text) and `paragraphs` (a list of texts)")
    return errs


def repository_files() -> list[str]:
    out = subprocess.run(["git", "ls-files", "-z", "--cached", "--others", "--exclude-standard", "--deduplicate",
                          "--", "*.json", "*.jsonl"], cwd=ROOT, capture_output=True, text=True, check=True).stdout
    return sorted(f for f in out.split("\0") if f and (ROOT / f).is_file())


def main(argv: list[str]) -> int:
    files = argv or repository_files()
    if not files:
        print("no JSON file found")
        return 1
    errs = []
    for name in files:
        try:
            errs += check_text(name, (ROOT / name).read_text(encoding="utf8"))
        except (OSError, UnicodeDecodeError) as e:
            errs.append(f"{name}: {e}")
    print("\n".join(errs) if errs else f"{len(files)} JSON files parse")
    return 1 if errs else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
