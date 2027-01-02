#!/usr/bin/env python3
"""Ingests the rulebooks of Bosansko-podrinjski kanton Goražde on adult education, the fifth degree and higher education
(MH-3208) from Službene novine Bosansko-podrinjskog kantona Goražde.

  python3 scripts/corpus/bpk_education_bylaws.py [--offline] [--only SLUG] [--check-words]

Sixteen rulebooks of the cantonal Ministry of education in force on the day of the search; the acts, their pages and notes
are in bpk_education_bylaws_acts.py. The pages are read by bpk_standards.text_lines (text layer, line-end hyphens decided
word by word); two acts are amended (amend.py, edit lists in scripts/corpus/amendments/). Every file is checked by SHA-256.

--check-words compares the letters and digits of each act as written with a second, unjoined reading of the same pages.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
import bpk_education as bpk  # noqa: E402
import bpk_standards as standards  # noqa: E402
import usk_education as usk  # noqa: E402
from bpk_education_bylaws_acts import ACTS, AMENDING, COMMON_NOTES, ISSUES  # noqa: E402

# A line that goes on after one of these ends ('(u daljem tekstu:' / 'Zakon)'; 'broj:' / '1/16 i 4/18').
OPEN_END = re.compile(r"(?:tekstu|тексту|broj|број):$|\d/$")
HEAD = re.compile(r"^(?:Član|Članak|Члан|Чланак)\s?(\d+)\s?\.$")
CAPITALS = re.compile(r"^(?!.*[“”])[^a-zčćđšžа-шђјљњћџ]*[^\W\d_]{2}[^a-zčćđšžа-шђјљњћџ]*$")
DIVISION = re.compile(r"^([IVX]+)(?=[\s.–-])[\s.–-]*[^\W\d_]{2}")
NUMBERED = re.compile(r"^\((\d+)\)\s?")
ITEM = re.compile(r"^(?:[a-zčćđšžа-шђјљњћџA-ZA-ШЂЈЉЊЋЏ]{1,2}\)|\d{1,2}[.)]|[-–•])\s?\S|^\d\.\d\.\s")


def split(lines: list[str], act: dict) -> list[dict]:
    """Articles with part (division) and heading. '(N)' opens a paragraph when N is the next number; in an article without
    numbers every line that is no list item is a paragraph. act['headings']: titles printed without brackets;
    act['parts']: divisions without a numeral; act['lists']: starts of '(N)' lines that are list items; act['joined']: starts
    of lines that go on the line before; act['repeated']: '(N)' printed twice; act['numerals']: an article whose paragraphs are '1)';
    act['outline']: an article that is a form.
    A division's numeral is the next one ('I MATERIJALNI STANDARDI' under 'III - PROSTORNI, KADROVSKI' is its second line)."""
    def division(line: str) -> bool:
        found = DIVISION.match(line)
        return bool(found and CAPITALS.match(line) and found[1] == standards.ROMAN[divisions])

    articles: list[dict] = []
    divisions = 0
    part, i = "", 0
    while not HEAD.match(lines[i]):
        i += 1
    # The first division is the last numeral before the first article ('I NORMATIVIMA' is a line of the act's own title).
    i = max((k for k in range(i) if division(lines[k])), default=i)
    while i < len(lines):
        line = lines[i]
        i += 1
        if division(line) or line in act.get("parts", ()):
            divisions += 1
            while CAPITALS.match(lines[i]) and not HEAD.match(lines[i]):
                line = usk.join(line, lines[i], []) if line.endswith("-") else f"{line} {lines[i]}"
                i += 1
            part = line
            continue
        found = HEAD.match(line)
        if found:
            heading = ""
            if lines[i].startswith("("):
                if not NUMBERED.match(lines[i]):
                    heading = lines[i]
                    i += 1
                    while not heading.endswith(")"):
                        heading += " " + lines[i]
                        i += 1
            elif lines[i] in act.get("headings", ()):
                heading = lines[i]
                i += 1
            articles.append({"article": f"čl. {found[1]}", "part": part, "heading": heading, "paragraphs": []})
            number = 0
            continue
        paragraphs = articles[-1]["paragraphs"]
        line = line.lstrip("\u27e6")
        if paragraphs and (OPEN_END.search(paragraphs[-1]) or line.startswith(act.get("joined", ("\0",)))):
            paragraphs[-1] += ("" if paragraphs[-1].endswith("/") else " ") + line
            continue
        opens = NUMBERED.match(line)
        if opens and line.startswith(act.get("repeated", ("\0",))):     # a paragraph number the gazette prints twice
            paragraphs.append(line)
            continue
        if opens and int(opens[1]) == number + 1 and not line.startswith(act.get("lists", ("\0",))):
            number += 1
            paragraphs.append(line)
        elif not paragraphs or (not number and not ITEM.match(line)):
            paragraphs.append(line)
        else:
            paragraphs[-1] += "\n" + line
    for name in act.get("numerals", ()):     # an article whose paragraphs are numbered '1)', not '(1)'
        a = next(a for a in articles if a["article"] == name)
        a["paragraphs"] = a["paragraphs"][0].split("\n")
    for name in act.get("outline", ()):      # a form's numbered fields, printed on: one line per field
        a = next(a for a in articles if a["article"] == name)
        a["paragraphs"][-1] = re.sub(r"(?<!од) (?=\d\.\d\.? |\d\. [А-ШЈ]{3})", "\n", a["paragraphs"][-1].replace("\n", " "))
    return [{k: v for k, v in a.items() if v} for a in articles]


def fetch(number: str, folder: Path, offline: bool) -> bytes:
    raw = usk.fetch(ISSUES[number][0], folder / "raw" / bpk.raw_name(number), offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != ISSUES[number][3]:
        raise SystemExit(f"{number}: SHA-256 {digest} differs from the file read in MH-3208 ({ISSUES[number][3]})")
    return raw


def letters(text: str) -> str:
    return "".join(c for c in text if c.isalnum())


def check_words(raw: bytes, act: dict, articles: list[dict]) -> None:
    """The letters and digits of the act against the page lines before any joining, running lines aside."""
    pages, _ = standards.read_pages(raw, *act["pages"])
    lines = [line.text for page in pages for line in page[2]]
    text = letters(" ".join(standards.latin_words(t) if act.get("latin") else bpk.look_alikes(t)[0] for t in lines
                            if not standards.RUNNING.search(t)))
    missing = []
    for a in articles:
        for p in a["paragraphs"] + [a.get("heading", "")]:
            for line in p.split("\n"):
                if letters(line) not in text:
                    missing.append(f"{a['article']}: {line[:110]}")
    print(f"  lines not found whole in the page lines: {len(missing)}", *missing, sep="\n    ")
    wrote, part = "", ""
    for a in articles:
        if a.get("part", "") != part:
            part = a["part"]
            wrote += part
        wrote += " " + a["article"] + a.get("heading", "") + "".join(a["paragraphs"])
    wrote = letters(re.sub(r" čl\. (\d+)", r"Члан\1" if bpk.CYRILLIC.search(articles[0]["paragraphs"][0]) else r"Član\1", wrote))
    text = text.replace("Članak", "Član").replace("Чланак", "Члан")
    at = text.find(wrote[:60])
    shown = text[at:at + len(wrote)]
    k = next((k for k in range(len(wrote)) if wrote[k] != shown[k:k + 1]), None)
    if at < 0 or k is not None:
        print(f"  differs from the page lines at {k} of {len(wrote)}: {wrote[(k or 0) - 30:(k or 0) + 50]!r} / "
              f"{shown[(k or 0) - 30:(k or 0) + 50]!r}")
    else:
        print(f"  all {len(wrote)} letters and digits agree with the page lines")


def build(slug: str, offline: bool, check: bool) -> None:
    act = ACTS[slug]
    folder = ROOT / "corpus" / bpk.JURISDICTION / slug
    raw = fetch(act["issue"], folder, offline)
    articles = split(standards.text_lines(raw, act), act)
    if check:
        print(slug)
        check_words(raw, act, articles)
    names = [int(a["article"][4:]) for a in articles]
    wanted = [n for n in range(1, act["last"] + 1) if n not in act.get("absent", ())]
    if names != wanted:
        raise SystemExit(f"{slug}: articles {names}")
    empty = [a["article"] for a in articles if not a["paragraphs"]]
    if empty:
        raise SystemExit(f"{slug}: no text in {empty}")
    numbers, edits = [act["issue"]], []
    if "amendment" in act:
        amending = AMENDING[act["amendment"]]
        numbers.append(amending["issue"])
        text = letters(" ".join(standards.text_lines(fetch(amending["issue"], folder, offline), amending)))
        edits = json.loads((HERE / "amendments" / f"{bpk.JURISDICTION}-{slug}.json").read_text(encoding="utf8"))
        for edit in edits:
            for words in usk.inserted(edit):
                if letters(words) not in text:
                    raise SystemExit(f"{slug}: {words!r} not in {amending['issue']}")
        amend.apply(articles, edits)
    meta = {
        "title": act["title"], "jurisdiction": bpk.JURISDICTION, "rank": "bylaw",
        "gazette": f"{bpk.GAZETTE_NAME} " + ", ".join(numbers),
        "source_urls": [ISSUES[n][0] for n in numbers],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": len(articles),
        "published": {"issue": act["issue"], "date": ISSUES[act["issue"]][1],
                      "source": f"the issue's masthead ('{ISSUES[act['issue']][2]}')"},
        "notes": act["notes"] + COMMON_NOTES,
    }
    path = folder / "meta.json"
    if path.exists() and offline:
        meta["fetched_at"] = json.loads(path.read_text(encoding="utf8"))["fetched_at"]
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles),
                                           encoding="utf8")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=1) + "\n", encoding="utf8")
    print(f"{slug}: {len(articles)} articles, {len(edits)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the issues already in each act's raw/ folder")
    parser.add_argument("--only", choices=sorted(ACTS))
    parser.add_argument("--check-words", action="store_true")
    args = parser.parse_args()
    for slug in [args.only] if args.only else ACTS:
        build(slug, args.offline, args.check_words)
    return 0


if __name__ == "__main__":
    sys.exit(main())
