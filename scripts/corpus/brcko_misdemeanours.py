#!/usr/bin/env python3
"""Ingests the Brčko District Zakon o prekršajima Brčko distrikta BiH (MH-98).

  python3 scripts/corpus/brcko_misdemeanours.py [--offline]

The Assembly's register of laws (skupstinabd.ba) holds the original text and each amending law as PDFs, no consolidated
text. The Bosnian PDF of 24/07 is read here (its font maps some letters to other code points, and the title of each article
stands on the line "Član N"), split by procurement.build_act, and 29/16 and 6/22 are applied by amend.py from
scripts/corpus/amendments/brcko-zakon-o-prekrsajima-brcko-distrikta-bih.json, every inserted text looked up in the
amending law's PDF. The corrections 6/12 and 11/12 concern only the Croatian and the Serbian edition of 24/07.

  zakon-o-prekrsajima-brcko-distrikta-bih   Zakon o prekršajima Brčko distrikta BiH 24/07, 6/12, 11/12, 29/16, 6/22.

--offline re-splits the originals already in the act's raw/ folder.
"""
import argparse
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from tax import brcko_page, brcko_url  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

FOLDER = "Zakon o prekrs--ajima Brc--ko Distrikta BiH"
LETTERS = str.maketrans("ţŢĉĈĎĊ", "žŽčČđđ")   # the PDF's font; 'Đ' in capitals is mapped rightly ('PREĐAŠNJE')
# a sentence the PDF breaks in the middle (čl. 84 st. 1); the other second lines inside a paragraph start a new sentence
BROKEN = "briše se iz evidencije po sili zakona"

NOTES = [
    "Law of the Assembly of Brčko District BiH, adopted on 26 June 2007 (Broj: 0-02-022-75/07), Službeni glasnik Brčko "
    "distrikta BiH 24/07. In force on the eighth day after publication, applied 90 days later (čl. 97). It governs "
    "misdemeanours in the District, also those set by the law of BiH (čl. 5). The District's gazette has no free act lists, so "
    "the days of publication were not found.",
    "Not an official consolidated text: the Assembly's register (skupstinabd.ba, read 2026-12-26) holds the original and each "
    "later act, no consolidated version. The text is the Bosnian edition of 24/07 with the Zakon o izmjenama i dopunama 29/16 "
    "(adopted 27 July 2016, Broj: 01-02-690/16) and the Zakon o izmjeni 6/22 (adopted 9 February 2022, Broj: 01-02-399/22), each in "
    "force on the eighth day after publication. The register's folder holds no later act.",
    "The corrections 6/12 (čl. 35 st. 2 tač. b, čl. 87 tač. b: 'vozačke dozvole') and 11/12 (čl. 61 tač. a) concern only the "
    "Croatian and the Serbian edition; the Bosnian text already has both as corrected, so nothing was changed.",
    "Letters: the PDF's font writes 'ž', 'č' and 'đ' with other code points ('ţ', 'ĉ', 'Ď', 'Ċ'), mapped back to the letters it "
    "prints. The title of each article, printed after its number on the same line, is its heading. čl. 84 st. 1, broken in the "
    "middle of a sentence, was joined; the second lines of čl. 8 st. 3 and čl. 60 st. 3 are sentences of their own in the paragraph.",
    "As published: two divisions are printed as the second ('DIO DRUGI', čl. 3–32, and 'DRUGI DIO', čl. 33–92); čl. 2 st. 1 has two "
    "items f); the items of čl. 22 st. 2 are e) to h); čl. 35 st. 1 has no item l); čl. 52 st. 3 has no full stop. "
    "29/16 čl. 6 deletes item c) of čl. 36 st. 2 without changing the semicolon that ends item b).",
]


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The PDF's lines with the letters it prints, the title of each article on a line of its own."""
    lines, titles, joined = [], 0, 0
    for line in labour_bylaws.text_lines(act, labour_bylaws.source(act, offline)):
        line = line.translate(LETTERS)
        heading = re.fullmatch(r"(Član \d+) (\S.*)", line)
        if heading:
            titles += 1
            lines += heading.groups()
        elif lines and lines[-1].endswith(BROKEN):
            joined += 1
            lines[-1] += " " + line
        else:
            lines.append(line)
    if (titles, joined) != (97, 1):
        raise SystemExit(f"{act['slug']}: {titles} titled articles and {joined} joined lines, expected 97 and 1")
    return lines, []


ACT = {
    "jurisdiction": "brcko",
    "slug": "zakon-o-prekrsajima-brcko-distrikta-bih",
    "title": "Zakon o prekršajima Brčko distrikta BiH",
    "gazette": "Službeni glasnik Brčko distrikta BiH 24/07, 6/12, 11/12, 29/16, 6/22",
    "url": brcko_url(FOLDER, "000 24-07 Zakon o prekrs--ajima Brc--ko distrikta BiH.pdf"),
    "read": read,
    "start": "Na osnovu člana 22 Statuta",
    "end": "PREDSJEDNIK",
    "layout": {"title_below": True},
    "amendments": [
        {"act": "29/16", "file": "29-16.pdf",
         "url": brcko_url(FOLDER, "000 29-16 Zakon o izmjenama i dopunama Zakona o prekrs--ajima B.pdf")},
        {"act": "6/22", "file": "6-22.pdf",
         "url": brcko_url(FOLDER, "004B6-22  Zakon o izmjeni Zakona o prekrs--ajima Brc--ko distrikta BiH.pdf")},
    ],
    "also": [brcko_url(FOLDER, "000 06-12 Ispravka tehnic--ke pogres--ke.pdf"),
             brcko_url(FOLDER, "000 11-12 Ispravka tehnic--ke pogres--ke.pdf"), brcko_page(FOLDER)],
    "notes": NOTES,
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    args = parser.parse_args()
    procurement.build_act(ACT, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
