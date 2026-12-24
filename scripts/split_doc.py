#!/usr/bin/env python3
"""Moves sections of a long Markdown file, word for word, to a part of it named by subject.

  python3 scripts/split_doc.py FILE                                     list the file's blocks with their sizes
  python3 scripts/split_doc.py FILE --to TOPIC --about "…" PATTERN …    move the matching blocks to FILE--TOPIC.md

A block is a "## " section or, in a file without them, a top-level list item; `--level 3` takes the "### " subsections
(their "## " heading is repeated in the part). A PATTERN is a regular expression searched in the block's first line; one
that matches nothing, or a block two patterns would send nowhere, is an error and nothing is written.

FILE keeps its path, so what cites it still finds it: it holds what was not moved and names its parts in one paragraph
("Parts of this file …"). `corpus/sources/fbih.md` gives `corpus/sources/fbih--finance.md`. An existing part gets the blocks at
its end. No word is changed: the text of the file and its parts before and after is compared block by block. The
fixtures that hold the place of each block (scripts/telemetry/corpus_*_blocks.json) follow the move. Then run
`python3 scripts/integrate.py`, which rewrites the indexes. When to split: docs/method.md, "File size".
"""
import argparse
import hashlib
import json
import re
import sys
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PARTS = "Parts of this file"      # the opening words of the paragraph that lists them
FIXTURES = ("scripts/telemetry/corpus_sources_blocks.json", "scripts/telemetry/corpus_readme_blocks.json")


def blocks(text: str, level: int = 2) -> tuple[str, list[tuple[str | None, str]]]:
    """(the opening, [(the "## " heading it stands under or None, block)]); the opening and the blocks add up to the text."""
    lines = text.splitlines(keepends=True)
    fence, marks = False, []
    for line in lines:
        fence ^= line.startswith("```")
        marks.append("" if fence or line.startswith("```") else (re.match(r"(#{1,3}) |(- )", line) or [""])[0].strip())
    by_section = "##" in marks
    starts = {"##", "###"} if level == 3 else {"##"} if by_section else {"-", "##"}
    top, out, parent = [], [], None
    for line, mark in zip(lines, marks):
        if mark in starts:
            parent = line if mark == "##" else parent
            out.append((parent if mark == "###" else None, [line]))
        elif out:
            out[-1][1].append(line)
        else:
            top.append(line)
    return "".join(top), [(p, "".join(b)) for p, b in out]


def joined(items: list[str], by_item: bool) -> str:
    """Blocks one after the other: sections with an empty line between them, list items as they came."""
    if by_item:
        return "".join(b if b.endswith("\n") else b + "\n" for b in items)
    return "\n".join(b.rstrip("\n") + "\n" for b in items)


def words(*texts: str) -> Counter:
    """Every non-empty line, counted."""
    return Counter(line.rstrip() for t in texts for line in t.split("\n") if line.strip())


def with_part(top: str, part: str, about: str) -> str:
    row = f"`{part}`: {about}."
    paras = top.rstrip("\n").split("\n\n")
    for i, p in enumerate(paras):
        if p.startswith(PARTS):
            paras[i] = p if f"`{part}`" in p else p + "\n" + row
            break
    else:
        paras.append(f"{PARTS}, split off by subject (`scripts/split_doc.py`); read the one your work needs:\n{row}")
    return "\n\n".join(paras) + "\n\n"


def split(path: Path, topic: str, about: str, patterns: list[str], level: int = 2, root: Path = ROOT) -> list[str]:
    """Moves the blocks and returns their first lines; raises ValueError, with nothing written."""
    if not re.fullmatch(r"[a-z0-9]+(-[a-z0-9]+)*", topic) or "--" in path.stem:
        raise ValueError("a topic is lower-case words joined by '-', and a part is not split again: choose narrower topics")
    text = path.read_text(encoding="utf8")
    top, found = blocks(text, level)
    by_item = not any(b.startswith("##") for _, b in found)
    first = [b.split("\n", 1)[0] for _, b in found]
    unused = [p for p in patterns if not any(re.search(p, f) for f in first)]
    if unused:
        raise ValueError(f"no block matches: {', '.join(unused)}")
    moved = [any(re.search(p, f) for p in patterns) for f in first]
    if all(moved):
        raise ValueError("every block would move: the file must keep some")
    part = path.with_name(f"{path.stem}--{topic}.md")
    rel, hub = part.relative_to(root).as_posix(), path.relative_to(root).as_posix()
    old = part.read_text(encoding="utf8") if part.exists() else ""
    if not old and not about:
        raise ValueError("a new part needs --about: what it holds, in a few words")
    title = top.split("\n", 1)[0]
    new = old or f"{title}: {about}\n\nPart of `{hub}`, which names the other parts; moved here word for word.\n\n"
    taken = []
    for (parent, block), m in zip(found, moved):
        if m:
            if parent and parent not in new and parent not in taken:
                taken.append(parent)
            taken.append(block)
    kept = joined([b for (_, b), m in zip(found, moved) if not m], by_item)
    if old and not by_item:
        new = new.rstrip("\n") + "\n\n"
    new += joined(taken, by_item)
    rest = with_part(top, rel, about) + kept
    lost = words(text, old) - words(rest, new)
    if lost:
        raise ValueError(f"would lose {sum(lost.values())} line(s), first: {next(iter(lost))[:100]}")
    part.write_text(new, encoding="utf8")
    path.write_text(rest, encoding="utf8")
    follow(path, part, root)
    return [f for f, m in zip(first, moved) if m]


def follow(path: Path, part: Path, root: Path) -> None:
    """Names the part in the fixtures for the blocks (by hash) that it holds now."""
    corpus = root / "corpus"
    if corpus not in path.parents:
        return
    sys.path.insert(0, str(ROOT / "scripts/telemetry"))
    import test_corpus_readme
    import test_corpus_sources
    a, b = (p.relative_to(corpus).as_posix() for p in (path, part))
    held = {}
    for name, p in ((a, path), (b, part)):
        text = p.read_text(encoding="utf8")
        held[name] = ({(k, test_corpus_sources.sha(t)) for k, t in test_corpus_sources.units(text)},
                      {hashlib.sha256(t.encode("utf8")).hexdigest() for t in test_corpus_readme.blocks(text)})
    for name in FIXTURES:
        target = root / name
        if not target.exists():
            continue
        entries = json.loads(target.read_text(encoding="utf8"))
        before = json.dumps(entries)
        for e in entries:
            if a in e.get("files", []):
                here = [f for f in (a, b) if (e["kind"], e["sha256"]) in held[f][0]]
                e["files"] = sorted(set(e["files"]) - {a} | set(here), key=lambda f: (f != "SOURCES.md", f))
            elif e.get("file") == a and e["sha256"] not in held[a][1] and e["sha256"] in held[b][1]:
                e["file"] = b
        if json.dumps(entries) != before:
            target.write_text(json.dumps(entries, ensure_ascii=False, indent=1) + "\n", encoding="utf8")


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("file", type=Path)
    ap.add_argument("patterns", nargs="*", metavar="PATTERN")
    ap.add_argument("--to", metavar="TOPIC")
    ap.add_argument("--about", default="")
    ap.add_argument("--level", type=int, choices=(2, 3), default=2)
    args = ap.parse_args(argv)
    path = args.file.resolve()
    if not args.to:
        top, found = blocks(path.read_text(encoding="utf8"), args.level)
        print(f"{len(top):>7}  (opening)")
        for _, b in found:
            print(f"{len(b):>7}  {b.split(chr(10), 1)[0][:140]}")
        return 0
    if not args.patterns:
        ap.error("--to needs at least one PATTERN")
    try:
        moved = split(path, args.to, args.about, args.patterns, args.level)
    except ValueError as e:
        print(f"nothing written: {e}")
        return 1
    part = path.with_name(f"{path.stem}--{args.to}.md")
    print(f"moved {len(moved)} block(s): {path.name} {len(path.read_text(encoding='utf8')):,} characters, "
          f"{part.name} {len(part.read_text(encoding='utf8')):,}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
