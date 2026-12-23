#!/usr/bin/env python3
"""Ingests the FBiH Zakon o policijskim službenicima Federacije Bosne i Hercegovine (MH-977, gap found in MH-896).

  python3 scripts/corpus/fbih_police_officers.py [--offline]

Text: the Government of FBiH's old register of laws (fbih_register.py): 27/05 only as a PDF (2005/zakoni/17bos.pdf, a text
layer whose lines are paragraphs, items and titles), the amending laws 70/08, 44/11 and 13/18 as HTML pages. They are applied
by amend.py from scripts/corpus/amendments/fbih-zakon-o-policijskim-sluzbenicima-federacije-bosne-i-hercegovine.json.
The build is procurement.py's (build_act). Python 3 standard library only.
"""
import argparse
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402
from fbih_police_officers_notes import NOTES  # noqa: E402
from property import rejoin  # noqa: E402

REGISTER = "https://fbihvlada.gov.ba/bosanski/zakoni/"
SLUG = "zakon-o-policijskim-sluzbenicima-federacije-bosne-i-hercegovine"
FINES = ["Bodovi", "Minimalna sankcija zasnovana na postotku osnovne jednomjesečne plaće",
         "Maksimalna sankcija zasnovana na postotku osnovne jednomjesečne plaće"]
ROW = "¤"   # marks a table row until the split, so that no step joins it to the row above


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The PDF's lines; the cells of the two tables (čl. 101 st. 2, čl. 112 st. 3) separated by ' | '."""
    lines = labour_bylaws.text_lines(act, labour_bylaws.source(act, offline))
    k = lines.index("Godine radnog iskustva Radni dani")
    lines[k] = "Godine radnog iskustva | Radni dani"
    for i in range(k + 1, k + 10):
        lines[i], n = re.subn(r"^((?:od|preko) .*godin[ae]) (\d\d)$", ROW + r"\1 | \2", lines[i])
        if n != 1:
            raise SystemExit(f"čl. 101: not a table row: {lines[i]!r}")
    k = lines.index(FINES[0])
    if lines[k:k + 3] != FINES:
        raise SystemExit("čl. 112: the table's header changed")
    lines[k:k + 3] = [" | ".join(FINES)]
    for i in range(k + 1, k + 6):
        lines[i], n = re.subn(r"^(od \d+ (?:do \d+|ili više)) (kazna .*?) (kazna .*|prestanak .*)$", ROW + r"\1 | \2 | \3", lines[i])
        if n != 1:
            raise SystemExit(f"čl. 112: not a table row: {lines[i]!r}")
    k = next(i for i, line in enumerate(lines) if line.endswith("odluke o privremenoj suspenziji u skladu sa stavom"))
    if lines[k + 1] != "1. ovog člana.":
        raise SystemExit("čl. 114 st. 2: the broken line changed")
    lines[k:k + 2] = [lines[k] + " " + lines[k + 1]]
    return lines, ["The cells of the tables of čl. 101 st. 2 and čl. 112 st. 3 are separated by ' | ', one row a line. čl. 114 "
                   "(2) (now st. (3)): the PDF breaks the line before '1. ovog člana.', joined back."]


def fix(act: dict, articles: list[dict]) -> list[str]:
    for a in articles:
        a["paragraphs"] = [p.replace(ROW, "") for p in a["paragraphs"]]
    return rejoin(act, articles)


ACT = {
    "jurisdiction": "fbih",
    "slug": SLUG,
    "title": "Zakon o policijskim službenicima Federacije Bosne i Hercegovine",
    "gazette": "Službene novine Federacije BiH 27/05, 70/08, 44/11, 13/18",
    "url": REGISTER + "2005/zakoni/17bos.pdf",
    "reader": "fbih_register",
    "read": read,
    "fix": fix,
    "keep_lines": ["čl. 101", "čl. 112", "čl. 134"],
    "start": "DIO PRVI",
    "end_line": "PREDSJEDAVAJUĆI",
    "layout": {"title_below": True},
    "amendments": [
        {"act": "70/08", "file": "70-08.html", "url": REGISTER + "2008/zakoni/29bos.htm"},
        {"act": "44/11", "file": "44-11.html", "url": REGISTER + "2011/zakoni/12bos.html"},
        {"act": "13/18", "file": "13-18.html", "url": REGISTER + "2018/zakoni/6.htm"},
    ],
    "also": [REGISTER + "2005/zakoni/17hrv.pdf"],
    "notes": NOTES,
    "published": {"issue": "27/05", "date": "2005-05-04",
                  "source": "act list of Službene novine Federacije BiH 27/05 on sluzbenilist.ba (gazette_toc.py, MH-977)"},
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    args = parser.parse_args()
    procurement.build_act(ACT, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
