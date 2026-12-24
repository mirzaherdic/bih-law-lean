#!/usr/bin/env python3
"""Ingests the FBiH Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine (45/25; MH-1081, gap found in MH-1068).

  python3 scripts/corpus/fbih_debt.py [--offline] [--compare]

Text: the Government of FBiH's register of laws (fbih_register.py). The page prints a chapter and its first section on one
line ("POGLAVLJE II. … Odjeljak A. …"); division titles are taken out before the split and set as each article's 'part'.

--compare prints every word difference between the built text and the Federal Ministry of Finance's PDF of the law: gazette
pages with a text layer, holding the whole Bosnian text (after the end of the Serbian and before the start of the Croatian
one). The build is procurement.py's (build_act). Python 3 standard library and the vendored pypdf (pdf_text).
"""
import argparse
import difflib
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fbih_register  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402
from pdf_text import pdf_lines  # noqa: E402

REGISTER = "https://fbihvlada.gov.ba/bs/20-zakon-o-dugu-zaduzivanju-i-garancijama-u-federaciji-bih"
MINISTRY = "https://fmf.gov.ba/Content/Open/102672"
DIVISION = re.compile(r"(POGLAVLJE [IVX]+\. .*?)?(?: ?(Odjeljak [A-H]\. .*))?$")
PARTS: dict[str, str] = {}   # article: its chapter and section, filled by read()

NOTES = [
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 45/25 (18. 6. 2025), in force on the eighth day "
    "after publication (čl. 94). From that day it ended the earlier Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i "
    "Hercegovine 86/07, 24/09, 44/10, 30/16 (čl. 93), not ingested. The Croatian edition calls it Zakon o dugu, zaduživanju i "
    "jamstvima u Federaciji Bosne i Hercegovine.",
    "Text: the Bosnian page of the Government of FBiH's register of laws, its copy of the law as published. Compared (--compare, "
    "MH-1081) word by word, titles included, with the pages of the gazette the Federal Ministry of Finance posts "
    "(fmf.gov.ba/Content/Open/102672, Bosnian text): the only differences are two words the PDF's text layer breaks at a line end "
    "(čl. 2 item 46 'obliku-elektronski', čl. 21 st. 2 'propisima').",
    "Kept as published: 'kantonalni i vanbudžetski korisnici' (čl. 16 st. 1 a), against 'kantonalni vanbudžetski korisnici' in čl. 15 "
    "st. 4 b)); čl. 26 st. 6 cites its own st. 6; čl. 39 st. 3 cites čl. 42 for the purposes of guarantees, which are in čl. 41; čl. 53 "
    "st. 2 cites the Government's rule 'iz stava (1) člana 52.', which is in čl. 51 st. 1; čl. 90 st. 1 cites 'stav (1)' of čl. 44, which "
    "has one unnumbered paragraph; čl. 15 st. 4 has no colon before its items.",
    "The act lists of Službene novine FBiH 2025 (100 issues) and 2026 (99 issues) on sluzbenilist.ba (gazette_toc.py --gazette fbih, "
    "matches DUGU, ZADUŽIV, GARANCIJ, ISPRAV, read 2026-12-23, MH-1081) list no amending law and no correction. Bylaws under it they "
    "list: 74/25, 92/25, 97/25 (two), 98/25 (two), 3/26 (corpus/sources/fbih.md).",
    "Constitutional Court of FBiH (MH-1152; the Court's pages in the Internet Archive's copies, read 2026-12-24): "
    "U-17/25 of 15. 1. 2026 (pid=1000) found that the law was adopted in conformity with the Constitution; no "
    "provision changed.",
]


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    lines = [re.sub(r"\s+", " ", x).strip() for x in fbih_register.text_lines(labour_bylaws.source(act, offline))]
    out, chapter, section = [], "", ""
    for line in filter(None, lines):
        if line.startswith(("POGLAVLJE ", "Odjeljak ")):
            m = DIVISION.match(line)
            if m.group(1):
                chapter, section = m.group(1), ""
            section = m.group(2) or section
            continue
        m = re.fullmatch(r"Član (\d+)\.", line)
        if m:
            PARTS[f"čl. {m.group(1)}"] = " / ".join(filter(None, [chapter, section]))
        out.append(line)
    return out, []


def fix(act: dict, articles: list[dict]) -> list[str]:
    for n, a in enumerate(articles):
        articles[n] = {"article": a["article"], "part": PARTS[a["article"]], "heading": a["heading"], "paragraphs": a["paragraphs"]}
    return []


ACT = {
    "jurisdiction": "fbih",
    "slug": "zakon-o-dugu-zaduzivanju-i-garancijama-u-federaciji-bosne-i-hercegovine",
    "title": "Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine",
    "gazette": "Službene novine Federacije BiH 45/25",
    "url": REGISTER,
    "read": read,
    "fix": fix,
    "start": "Član 1.",
    "end_line": "Predsjedavajući",
    "amendments": [],
    "also": [MINISTRY],
    "notes": NOTES,
    "published": {"issue": "45/25", "date": "2025-06-18",
                  "source": "act list of Službene novine FBiH 45/25 on sluzbenilist.ba (gazette_toc.py, MH-1081)"},
}


def compare() -> None:
    base = procurement.folder(ACT)
    lines = pdf_lines(labour_bylaws.fetch(MINISTRY))
    first = next(i for i, x in enumerate(lines) if x.startswith("Član 1."))
    last = next(i for i, x in enumerate(lines) if i > first and x.startswith("Predsjedavajući"))
    ours: list[str] = []
    where: list[str] = []
    part = ""
    for a in (json.loads(x) for x in (base / "articles.jsonl").open(encoding="utf8")):
        chapter = [t for t in a["part"].split(" / ") if t not in part.split(" / ")]
        part = a["part"]
        for text in [*(chapter if a["article"] != "čl. 1" else []), a["article"].replace("čl.", "Član") + ".", a["heading"], *a["paragraphs"]]:
            ours += text.split()
            where += [a["article"]] * len(text.split())
    theirs = " ".join(lines[first:last]).split()
    for op, i, j, p, q in difflib.SequenceMatcher(None, ours, theirs, autojunk=False).get_opcodes():
        if op != "equal":
            print(f"{where[min(i, len(where) - 1)]}: {' '.join(ours[max(0, i - 3):i])} [{' '.join(ours[i:j])} | {' '.join(theirs[p:q])}]")
    print(f"{len(ours)} words compared with {len(theirs)}")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the original in raw/ instead of downloading")
    parser.add_argument("--compare", action="store_true", help="compare the built text with the Ministry's PDF")
    args = parser.parse_args()
    if args.compare:
        compare()
    else:
        procurement.build_act(ACT, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
