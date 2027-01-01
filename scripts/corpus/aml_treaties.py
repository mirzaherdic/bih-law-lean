#!/usr/bin/env python3
"""Ingests the conventions on money laundering and the financing of terrorism that BiH ratified (MH-3138).

  python3 scripts/corpus/aml_treaties.py [--offline] [--only SLUG]

The UN convention on the financing of terrorism (Službeni glasnik BiH – Međunarodni ugovori 3/03), the Council of Europe's conventions of
1990 (ETS 141, 4/06) and of 2005 (CETS 198, 14/07), all from the free PDFs of whole issues, Bosnian edition.

The pages are read by health_treaties.read_lines (decoded from the old YU font, each line with its distance from the margin); this module
sorts the lines. "Član N." opens an article. In a numbered article a number at the margin (UN: indented) opens a paragraph and a letter
or a Roman numeral opens an item, if it is the next one of its list and the line before can end there; items stay in their paragraph, one line each. In an
article without numbers an indented line opens a paragraph. OWN_LINE lists the lines the layout alone does not show to stand apart, FIXES the
words and spaces the text layer splits or joins; each must be found exactly as often as it says. Entries: "odluka", "preambula", the articles, "Aneks".
--offline uses the originals in raw/. Python 3 standard library and the vendored pypdf.
"""
import argparse
import datetime as dt
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import fetch_act  # noqa: E402
import pdf_text  # noqa: E402
from aml_treaties_data import ACTS, FIXES, KEEP_HYPHEN, OPENS, OWN_LINE  # noqa: E402
from health_treaties import closed_item, decision, read_lines  # noqa: E402

ROOT = HERE.parents[1]
HEAD = re.compile(r"^Član (\d+)\.(?: - (\S.*))?$")
CHAPTER = re.compile(r"^(?:POGLAVLJE|Poglavlje) [IVX]+")
SECTION = re.compile(r"^(?:Dio|Odjeljak) \d")
RUNNING = re.compile(r"MEĐUNARODNI UGOVORI")
ROMANS = ("i", "ii", "iii", "iv", "v", "vi")
INDENTED = 12


def joined(lines: list[str]) -> str:
    """One text of several lines; the hyphen at a line's end stays in the compounds KEEP_HYPHEN names."""
    text = lines[0]
    for line in lines[1:]:
        text = text + line if KEEP_HYPHEN.search(text) else pdf_text.join(text, line)
    return text


class Items:
    """Which letter and which Roman numeral may come next in the paragraph being read."""

    def __init__(self):
        self.letter, self.roman = "a", 0

    def take(self, line, pattern: re.Pattern, before: str, opens: tuple) -> bool:
        label = pattern.match(line.text)
        if not label or line.gap < INDENTED or not (closed_item(before) or before in opens):
            return False
        if label[1] == self.letter and (label[1] != "i" or line.gap < 30):
            self.letter, self.roman = chr(ord(self.letter) + 1), 0
            return True
        if line.gap > 30 and self.roman < len(ROMANS) and label[1] == ROMANS[self.roman]:
            self.roman += 1
            return True
        return False


def paragraphs(lines: list, act: dict, own: dict[str, int]) -> list[str]:
    out: list[list[list[str]]] = []           # paragraphs, of lines, of the printed lines they join
    numbered, items, before = False, Items(), ""
    for ln in lines:
        number = act["number"].match(ln.text) if (ln.gap >= INDENTED) == act["number_indented"] and ln.gap < 20 else None
        mark = next((k for k in own if ln.text.startswith(k)), None)
        if number and int(number[1]) == (act["first"] if not numbered else numbered + 1) or number and not numbered and int(number[1]) == 2 and out:
            out.append([[ln.text]])
            numbered, items = int(number[1]), Items()
            rest = act["item"].match(ln.text[number.end():].lstrip())
            if rest and rest[1] == "a":       # "2. (a) Pri deponovanju …"
                items.letter = "b"
        elif out and items.take(ln, act["item"], before, act.get("opens", ())):
            out[-1].append([ln.text])
        elif mark:
            own[mark] += 1
            out[-1].append([ln.text])
        elif not out or (not numbered and ln.gap >= INDENTED and ln.gap < 20 and items.letter == "a"):
            out.append([[ln.text]])
            items = Items()
        else:
            out[-1][-1].append(ln.text)
        before = ln.text
    return ["\n".join(joined(part) for part in p) for p in out]


def articles(lines: list, act: dict, own: dict[str, int]) -> list[dict]:
    """The preamble and the articles; "Aneks" opens the annex."""
    found: list[dict] = [{"article": "preambula", "lines": []}]
    part, section, title = [], [], None       # title: the list a further title line goes to
    for ln in lines:
        if head := HEAD.match(ln.text):
            title = [head[2]] if head[2] else []
            found.append({"article": f"čl. {head[1]}", "part": " / ".join(joined(x) for x in (part, section) if x), "title": title, "lines": []})
        elif ln.text == "Aneks" and ln.bold:
            title = None
            found.append({"article": "Aneks", "lines": []})
        elif CHAPTER.match(ln.text):
            part, section = [ln.text], []
            title = part
        elif SECTION.match(ln.text) and (ln.bold or ln.gap < 1 and ln.text.startswith("Odjeljak") and len(ln.text) < 14):
            section = [ln.text]
            title = section
        elif title is not None and ln.bold:
            title.append(ln.text)
        else:
            title = None
            found[-1]["lines"].append(ln)
    out = []
    for e in found:
        entry = {"article": e["article"]} | ({"part": e["part"]} if e.get("part") else {}) | ({"heading": joined(e["title"])} if e.get("title") else {})
        out.append(entry | {"paragraphs": paragraphs(e["lines"], act, own) if e["lines"] else []})
    return out


def check(slug: str, act: dict, entries: list[dict]) -> list[str]:
    problems = []
    numbers = [int(e["article"][4:]) for e in entries if e["article"].startswith("čl. ")]
    if numbers != list(range(1, act["articles"] + 1)):
        problems.append(f"articles {numbers}, not 1 to {act['articles']}")
    for e in entries:
        if not e["paragraphs"]:
            problems.append(f"{e['article']}: no text")
        if e["article"].startswith("čl. ") and bool(e.get("heading")) == act.get("untitled", False):
            problems.append(f"{e['article']}: title {e.get('heading')!r}")
        order = [int(m[1]) for p in e["paragraphs"] if (m := act["number"].match(p))]
        if e["article"] not in ("odluka", "Aneks") and order and order != act.get("as_printed", {}).get(e["article"], list(range(1, len(e["paragraphs"]) + 1))):
            problems.append(f"{e['article']}: paragraphs {order} of {len(e['paragraphs'])}")
    return [f"{slug} {p}" for p in problems]


def build(slug: str, offline: bool) -> list[str]:
    act, folder = ACTS[slug] | {"opens": OPENS.get(slug, ())}, ROOT / "corpus" / "state" / slug
    original = folder / "raw" / "issue.pdf"
    if not offline:
        original.parent.mkdir(parents=True, exist_ok=True)
        original.write_bytes(fetch_act.download(act["url"])[0])
    lines = [ln for ln in read_lines(original.read_bytes(), act | {"yu": True, "start": "Na osnovu člana V", "stop": "Broj 01-"}) if not RUNNING.search(ln.text)
             or ln.bold]
    for ln in lines:
        ln.text = act.get("lines", {}).get(ln.text, ln.text)
    first, lines = decision(lines, act)
    begin = next(i for i, ln in enumerate(lines) if ln.text.startswith(act["preamble"]))
    end = next(i for i, ln in enumerate(lines) if ln.text.startswith("U potvrdu"))
    annex = next((i for i, ln in enumerate(lines) if ln.text == "Aneks" and ln.bold), len(lines))
    own = dict.fromkeys(OWN_LINE.get(slug, ()), 0)
    entries = [first, *articles(lines[begin:end] + lines[annex:], act, own)]
    problems = [f"{slug}: {k!r} opens {n} lines, not 1" for k, n in own.items() if n != 1]
    text = "".join(json.dumps(e, ensure_ascii=False) + "\n" for e in entries)
    for old, new, times in FIXES.get(slug, ()):
        old, new = (json.dumps(x, ensure_ascii=False)[1:-1] for x in (old, new))
        if text.count(old) != times:
            problems.append(f"{slug}: {old!r} found {text.count(old)} times, not {times}")
        text = text.replace(old, new)
    entries = [json.loads(line) for line in text.splitlines()]
    problems += check(slug, act, entries)
    meta_file = folder / "meta.json"
    old_meta = json.loads(meta_file.read_text(encoding="utf8")) if meta_file.exists() else {}
    now = dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    meta = {"title": act["title"], "jurisdiction": "state", "rank": "law", "gazette": act["gazette"], "source_urls": [act["url"]],
            "fetched_at": old_meta.get("fetched_at", now) if offline else now, "consolidated": False, "articles": act["articles"],
            "published": act["published"], "notes": act["notes"]}
    meta |= {k: v for k, v in old_meta.items() if k not in meta}      # what a later issue added by hand
    meta_file.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    (folder / "articles.jsonl").write_text(text, encoding="utf8")
    print(f"corpus/state/{slug}: {len(entries)} entries, {act['articles']} articles, {len(problems)} problems")
    return problems


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in raw/")
    parser.add_argument("--only", metavar="SLUG", choices=ACTS, help="one treaty")
    args = parser.parse_args()
    problems = [p for slug in ([args.only] if args.only else ACTS) for p in build(slug, args.offline)]
    print("\n".join(problems))
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
