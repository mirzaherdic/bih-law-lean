#!/usr/bin/env python3
"""Ingests the FBiH Zakon o štrajku (Službene novine FBiH 14/00; MH-1077).

  python3 scripts/corpus/fbih_strike.py [--offline] [--compare FILE]

The text is the copy posted by the Federal Administration for Inspection Affairs, not a gazette page; no amending act was
found. --compare prints every difference in words and punctuation between it and the Government's register page
(REGISTER_PAGE), which prints no diacritics: both are read without them, 'đ' as 'dj'. The build is procurement.py's
(build_act). Python 3 standard library, plus the vendored pypdf.
"""
import argparse
import difflib
import json
import re
import sys
import unicodedata
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fbih_register  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

INSPECTORATE = "https://fuzip.gov.ba/wp-content/uploads/2022/10/Zakon_o_strajku_sl_novine_fbih_br_14_00"
REGISTER = "https://fbihvlada.gov.ba/bosanski/zakoni/2000/"
REGISTER_PAGE = REGISTER + "zakoni/14%20b%20o%20strajku.htm"
SLIP = ("kaznit će se za prekršaj sidnikat koji", "kaznit će se za prekršaj sindikat koji")

ACT = {
    "jurisdiction": "fbih",
    "slug": "zakon-o-strajku",
    "title": "Zakon o štrajku",
    "gazette": "Službene novine Federacije BiH 14/00",
    "url": INSPECTORATE + "-2.pdf",
    "published": {"issue": "14/00", "date": "2000-04-24",
                  "source": "act list of Službene novine FBiH 14/00 on sluzbenilist.ba (gazette_toc.py, MH-1077)"},
    "start": "Član 1.",
    "end": None,
    "amendments": [],
    "layout": {"line_paragraphs": True, "list_item": re.compile(r"\d\. ")},   # paragraphs are not numbered
    "also": [INSPECTORATE + ".pdf", REGISTER_PAGE, REGISTER + "zakoni%20registar%202000.htm"],
    "notes": [
        "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 14/00 (24. 4. 2000), in force on the "
        "eighth day after publication (čl. 16), that is 2. 5. 2000.",
        "Text: the copy marked 'Sl. novine FBiH br. 14/2000' posted by the Federal Administration for Inspection Affairs "
        "(fuzip.gov.ba; its second copy there has the same words), not a gazette page. Compared word by word (--compare) with the "
        "Government of FBiH's register page of the law, which prints no diacritics and runs the paragraphs of an article "
        "together: the same words, except 'pravo za štrajk' there for 'pravo na štrajk' (čl. 5 st. 3), slips of that page "
        "('ucestovanje' in čl. 3, 'sporazmjeti' in čl. 5 st. 6), 'sporazumijevanja' there for 'sporazumjevanja' (čl. 5 st. 4, with "
        "one comma less), and 'sindikat' there for the inspectorate's typing slip 'sidnikat' (čl. 13), which is corrected here. "
        "The gazette page needs a subscription and was not read.",
        "Paragraphs are not numbered and are cited by position ('stava 8. člana 5.'); each is one paragraph as the inspectorate's "
        "copy prints it, so the division into paragraphs rests on that copy. The law's own references agree with it (čl. 5 st. 2, "
        "5, 8; čl. 7 st. 1, 2, 3, 5).",
        "Amendments: the act lists of Službene novine FBiH 1996-2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih --match "
        "ŠTRAJK, read 2026-12-23, MH-1077) list no act amending or repealing it; issues whose page lists no act and whose PDF was "
        "not conclusive are not covered: 2012/072, 2018/090, 2019/059, 061, 2022/004, 005.",
        "Čl. 6 names the conciliation of the Zakon o radu 43/99, which the Zakon o radu 26/16 repealed (its čl. 183); the "
        "conciliation of 26/16 (čl. 150-155) was in turn ended by the Zakon o mirnom rješavanju radnih sporova 49/21 (čl. 32). "
        "Čl. 6 was not adapted to either.",
        "Kept as published: 'pravima sindikata o štrajku' in čl. 8 (elsewhere 'pravilima'); 'za zaposlenike iz procesa rada' in "
        "čl. 7 st. 5, with no word for 'isključene'. Both copies print them.",
    ],
}


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    lines = labour_bylaws.text_lines(act, labour_bylaws.source(act, offline))
    if sum(line.count(SLIP[0]) for line in lines) != 1:
        raise SystemExit(f"{SLIP[0]!r} is not in the text once")
    # headings are printed "Član 1"; with the full stop the register's page prints, the first one is found once
    return [re.sub(r"^(Član \d+)$", r"\1.", line).replace(*SLIP) for line in lines], []


def tokens(lines: list[str]) -> list[str]:
    text = re.sub(r"''|[„“”]", '"', " ".join(lines).lower().replace("đ", "dj"))
    text = "".join(c for c in unicodedata.normalize("NFD", text) if not unicodedata.combining(c))
    return re.findall(r"\w+|[^\w\s]", text)


def compare(path: Path) -> None:
    text = tokens(labour_bylaws.text_lines(ACT, labour_bylaws.source(ACT, True)))
    other = tokens(fbih_register.text_lines(path.read_bytes()))
    for op, i, j, k, m in difflib.SequenceMatcher(None, text, other, autojunk=False).get_opcodes():
        if op != "equal":
            print(f"{op}: text {' '.join(text[max(0, i - 4):j + 2])!r} | copy {' '.join(other[max(0, k - 4):m + 2])!r}")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the original in raw/ instead of downloading")
    parser.add_argument("--compare", metavar="FILE", help="compare the text in raw/ with the register's page")
    args = parser.parse_args()
    if args.compare:
        compare(Path(args.compare))
    else:
        procurement.build_act({**ACT, "read": read}, args.offline)
        path = procurement.folder(ACT) / "meta.json"
        meta = json.loads(path.read_text(encoding="utf8"))
        meta["paragraphs_by_position"] = True
        path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
