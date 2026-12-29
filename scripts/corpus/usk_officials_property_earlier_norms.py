#!/usr/bin/env python3
"""Writes norms.jsonl of the earlier versions of the Una-Sana law and decree on the register of officials' property (MH-2976).

  python3 scripts/corpus/usk_officials_property_earlier_norms.py

The .txt file next to this script holds each version in article order. '@ law-17-22 law' starts a version and names the later one its norms are
taken from. '= 2 6.1' takes over all norms of those provisions, '= 4..h > 4..g' under another number; the run stops unless both versions print
the same words there. '~ 6.4' does the same where only the spelling or a word that changes nothing differs. Other lines are norms written by
hand, in the format of usk_officials_property_norms.py. Python 3 standard library.
"""
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import usk_officials_property_norms as later  # noqa: E402

writer = later.writer
ACTS = {**later.ACTS, "law-17-22": later.ACTS["law"] + "-17-22", "law-7-21": later.ACTS["law"] + "-7-21",
        "decree-20-22": later.ACTS["decree"] + "-20-22"}


def entries_of(name: str) -> dict:
    rows = (writer.CORPUS / ACTS[name] / "articles.jsonl").read_text(encoding="utf-8").splitlines()
    return {e["article"]: e for e in map(json.loads, rows)}


def text_of(entries: dict, key: str) -> str:
    article = writer.cite(key)
    return " ".join(writer.quote(entries[article.split(" st. ")[0].split(" tač. ")[0]], article, "").split()).rstrip(".,;")


def taken(line: str, source: list[str], old: dict, new: dict) -> list[str]:
    """The lines of the later version for '= KEY …' or '= KEY > KEY', renumbered, after comparing the provisions."""
    keys, _, target = line[2:].partition(" > ")
    out = []
    for key in keys.split():
        found = [x for x in source if x.split(" | ")[0] == key or x.split(" | ")[0].startswith(key + ".")]
        if not found:
            sys.exit(f"no norms to take over: {line}")
        for x in found:
            at, rest = x.split(" | ", 1)
            to = target.strip() + at[len(key):] if target else at
            if (text_of(old, to) == text_of(new, at)) != (line[0] == "="):
                sys.exit(f"{line}: {at} and {to} {'differ' if line[0] == '=' else 'are the same'}")
            out.append(f"{to} | {rest}")
    return out


def main() -> int:
    lines: dict[str, list[str]] = {"law": [], "decree": []}
    name = ""
    for x in Path(later.__file__).with_suffix(".txt").read_text(encoding="utf-8").splitlines():
        if x.startswith("@ "):
            name = x[2:].strip()
        elif x and not x.startswith("#"):
            lines[name].append(x)
    texts = {n: entries_of(n) for n in ACTS}
    origin: dict[str, str] = {}
    for x in Path(__file__).with_suffix(".txt").read_text(encoding="utf-8").splitlines():
        if x.startswith("@ "):
            name, source = x.split()[1:]
            origin[name] = source
            lines[name] = []
        elif x[:2] in ("= ", "~ "):
            lines[name] += taken(x, lines[origin[name]], texts[name], texts[origin[name]])
        elif x and not x.startswith("#"):
            lines[name].append(x)
    for name in origin:
        seen: dict[str, int] = {}
        norms = [later.norm(x, ACTS[name], texts[name], seen) for x in lines[name]]
        (writer.CORPUS / ACTS[name] / "norms.jsonl").write_text(
            "".join(json.dumps(n, ensure_ascii=False) + "\n" for n in norms), encoding="utf-8")
        print(ACTS[name], len(norms), "norms")
    return 0


if __name__ == "__main__":
    sys.exit(main())
