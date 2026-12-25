#!/usr/bin/env python3
"""Ingests the FBiH laws on bills of exchange and on cheques (Zakon o mjenici 32/00, 28/03; Zakon o čeku 32/00, 77/15; MH-1964).

  python3 scripts/corpus/fbih_bills_cheques.py [--offline]

The only free copies found are the Government of FBiH's old pages (Wayback Machine). They print no letter with a diacritic
("Clan", "placanje", "odredjeno"): WORDS gives the restored spelling of each word, SPELT the few places where one printed word
stands for two. A word the table does not know stops the build. Nothing else is changed: misprints stay. The build is
procurement.py's (build_act); notes on the texts: fbih_bills_cheques_notes.py. Python 3 standard library.
"""
import argparse
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import fbih_register  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402
from fbih_bills_cheques_notes import CHEQUE_NOTES, BILL_NOTES  # noqa: E402

WAYBACK = "http://web.archive.org/web/"
PAGES = "/bosanski/zakoni/"
WORDS = json.loads((HERE / "fbih_bills_cheques_words.json").read_text(encoding="utf8"))
SPELT = [("koja sadrži potpiše spomenute", "koja sadrži potpise spomenute")]   # Zakon o mjenici čl. 108 st. 2
DIVISION = re.compile(r"[IVX]+ ?- ?[A-ZČĆŠŽĐ]")
# what the pages run into one line: a numbered paragraph, a division title, an item "1)", an indent "- "
BREAKS = [re.compile(r"(?<=[.:]) (?=\(\d+\) ?[A-ZČĆŠŽĐ])"), re.compile(r"(?<=\.) (?=[IVX]+ - [A-ZČĆŠŽĐ]{3})"),
          re.compile(r"(?<=[:,;]) (?=\d{1,2}\) [a-zčćšžđ])"), re.compile(r"(?<=[:,;]) (?=- [a-zčćšžđ])")]
TITLES: dict[str, str] = {}   # article: its division title


def restore(line: str) -> str:
    """The line with its diacritics, by WORDS; capitals as printed."""
    def spelt(match: re.Match) -> str:
        word = match[0]
        entry = WORDS["restored"].get(word.lower())
        if entry is None:
            if word.lower() not in WORDS["unchanged"]:
                raise SystemExit(f"{word!r} is not in fbih_bills_cheques_words.json")
            return word
        return entry.upper() if word.isupper() and len(word) > 1 else entry.capitalize() if word[0].isupper() else entry
    line = re.sub(r"[A-Za-z]+", spelt, line)
    for wrong, right in SPELT:
        line = line.replace(wrong, right)
    return line


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    lines = fbih_register.text_lines(labour_bylaws.source(act, offline))
    lines, joins = fbih_register.unwrap(lines, numbers=False)
    first = next(i for i, line in enumerate(lines) if DIVISION.match(line))
    last = next(i for i, line in enumerate(lines) if line.startswith("Predsjedatelj Doma naroda"))
    lines = [restore(line) for line in lines[first:last]]
    out: list[str] = []
    TITLES.clear()
    title = ""
    broken = 0
    for line in lines:
        for pattern in BREAKS:
            line = pattern.sub("\n", line)
        parts = [p.strip() for p in line.split("\n")]
        broken += len(parts) - 1
        for part in parts:
            if DIVISION.match(part):
                title = re.sub(r" ?- ?", " - ", part, count=1)   # "I- OPĆE ODREDBE"
                continue
            if re.fullmatch(r"Član \d+\.", part):
                TITLES["čl. " + part[5:-1]] = title
            out.append(part)
    return [act["start"]] + out, [f"Paragraphs, items and indents the page runs into one line were set on lines of their own "
                                  f"({broken}×)" + (f"; lines broken inside a sentence were joined ({len(joins)}×)" if joins else "") + "."]


def fix(act: dict, articles: list[dict]) -> list[str]:
    for i, article in enumerate(articles):
        articles[i] = {"article": article["article"], "part": TITLES[article["article"]], "paragraphs": article["paragraphs"]}
    return []


def published(note: str) -> dict:
    return {"issue": "32/00", "date": "2000-08-30", "source": f"act list of Službene novine FBiH 32/00 on sluzbenilist.ba ({note})"}


COMMON = {"jurisdiction": "fbih", "read": read, "fix": fix, "reader": "fbih_register", "start": "I - OPĆE ODREDBE", "end": None,
          "published": published("gazette_toc.py, MH-1964")}
ACTS = [
    {**COMMON, "slug": "zakon-o-mjenici", "title": "Zakon o mjenici",
     "gazette": "Službene novine Federacije BiH 32/00, 28/03",
     "url": f"{WAYBACK}20040929224411id_/http://fbihvlada.gov.ba:80{PAGES}2000/zakoni/31%20b%20o%20mjenici.htm",
     "amendments": [{"act": "28/03", "file": "28-03.html",
                     "url": f"{WAYBACK}20041127212431id_/http://fbihvlada.gov.ba:80{PAGES}2003/zakoni/23bos.htm"}],
     "also": [f"{WAYBACK}20021230045000id_/http://www.fbihvlada.gov.ba:80{PAGES}2000/zakoni/31%20h%20o%20mjenici.htm"],
     "notes": BILL_NOTES},
    {**COMMON, "slug": "zakon-o-ceku", "title": "Zakon o čeku",
     "gazette": "Službene novine Federacije BiH 32/00, 77/15",
     "url": f"{WAYBACK}20040929224442id_/http://fbihvlada.gov.ba:80{PAGES}2000/zakoni/32%20b%20zakon%20o%20ceku.htm",
     "amendments": [{"act": "77/15", "file": "77-15.pdf",
                     "url": "https://parlamentfbih.gov.ba/dom_naroda/bos/parlament/propisi/usvojeni_p_14_18/"
                            "Zakon%20o%20ceku%20bos%2023%2004%2015.pdf"}],
     "also": [f"{WAYBACK}20021230050538id_/http://www.fbihvlada.gov.ba:80{PAGES}2000/zakoni/32%20h%20zakon%20o%20ceku.htm"],
     "repealed": {"čl. 29": {"by": "77/15 čl. 2", "footnote": "Član 29. se briše."}},
     "notes": CHEQUE_NOTES},
]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    args = parser.parse_args()
    for act in ACTS:
        procurement.build_act(act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
