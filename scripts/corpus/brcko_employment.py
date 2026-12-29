#!/usr/bin/env python3
"""Ingests Brčko District's law on employment and rights during unemployment (MH-3042).

  python3 scripts/corpus/brcko_employment.py [--offline]

The Assembly's register of laws (skupstinabd.ba) holds the law 1/23 and its three amending laws as PDFs with a text layer, no
consolidated text. The amending laws 19/23, 31/24 and 38/26 are applied by amend.py from
scripts/corpus/amendments/brcko-zakon-o-zaposljavanju-i-pravima-za-vrijeme-nezaposlenosti.json, every inserted text looked up in
the amending law's PDF. The build is procurement.py's (build_act). --offline re-splits the originals in the act's raw/ folder.
Python 3 standard library only.
"""
import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from tax import brcko_page, brcko_url  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

labour_bylaws.USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64)"

FOLDER = "Zakon o zapos--ljavanju i pravima za vrijeme nezapos"
CYRILLIC_J = "\u0458"
# printed letter-spaced or broken by the text layer: (text layer, text), each found once
SPACED = [("s tim da i sto lice", "s tim da isto lice"), ("kojem se i s p l a t i novčana", "kojem se isplati novčana"),
          ("(u daljnjem tekstu:\nAgencija)", "(u daljnjem tekstu: Agencija)")]


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    lines = labour_bylaws.text_lines(act, labour_bylaws.source(act, offline))
    text = "\n".join(lines)
    for old, new in SPACED:
        if text.count(old) != 1:
            raise SystemExit(f"{act['slug']}: {old!r} found {text.count(old)} times")
        text = text.replace(old, new)
    return text.replace(CYRILLIC_J, "j").replace("\u0408", "J").split("\n"), []


NOTES = [
    "Law of the Assembly of Brčko District BiH, adopted on 21 December 2022 (Broj: 01-02-6163/22), Službeni glasnik Brčko distrikta "
    "BiH 1/23, in force on the eighth day after publication (čl. 83). It replaced the law of the same name 33/04, 19/07, 25/08 "
    "(čl. 82). The District's gazette has no free act lists, so the days of publication were not found.",
    "Not an official consolidated text: the Assembly's register (skupstinabd.ba, read 2026-12-29) holds the law and three amending "
    "laws, no consolidated version. The text is the Bosnian edition of 1/23 with 19/23 (adopted 21 June 2023, Broj: 01-02-3140/23), "
    "31/24 (4 September 2024, Broj: 01-02-4869/24) and 38/26 (2 December 2026, Broj: 01-02-1591-K/26) applied, each in force on the "
    "eighth day after publication. The day 38/26 was published was not found, so its entry into force is not dated. The register's "
    "folder holds no later act.",
    "The Croatian edition of all four acts was compared word by word: numbers, deadlines and structure are the same. The Serbian "
    "page answered 503 and was not read.",
    "Letters and spaces: the PDF of 1/23 types some 'j' after 'l' and 'n' with the Cyrillic letter ('zapošl\u0458avanje'), written here in "
    "Latin; 'i sto lice' (čl. 13 st. 1) and 'i s p l a t i' (čl. 72 st. 1 tač. i) are spacing of the text layer; one line broken "
    "inside a sentence (čl. 4 st. 1) is joined.",
    "19/23 čl. 5 replaces 'člana 30 stav 2 Zakona.' in čl. 78 st. 1, where 1/23 prints 'člana 30 stava 2 Zakona.'; the replacement was "
    "applied as printed ('člana 40 stav 2 Zakona.'). 19/23 čl. 6 deletes čl. 79 st. 4.",
    "'Ovog zakona' in čl. 81a means 31/24 and in čl. 18a 38/26, the acts that inserted them: each speaks of mandates running when it "
    "entered into force. čl. 18a has no title.",
    "As published: čl. 2 st. 2 tač. d ends with a colon and čl. 72 st. 1 tač. d with a full stop (19/23), čl. 12 tač. d with a full stop "
    "before tač. e (31/24); čl. 67 st. 6 and 8 name a principle and say nothing of it; 31/24 cites čl. 12 as 'stav 1', though it has one "
    "unnumbered paragraph; čl. 10 st. 3 cites 'stava 3 ovog člana' for the fee that st. 2 sets.",
    "Pensions: the District has no pension law. čl. 63 st. 1 pays pension contributions 'u skladu s entitetskim propisima' and čl. 18 "
    "st. 6 tač. f refers to the pension 'entiteta Bosne i Hercegovine'; neither names one entity.",
]

ACT = {
    "jurisdiction": "brcko",
    "slug": "zakon-o-zaposljavanju-i-pravima-za-vrijeme-nezaposlenosti",
    "title": "Zakon o zapošljavanju i pravima za vrijeme nezaposlenosti",
    "gazette": "Službeni glasnik Brčko distrikta BiH 1/23, 19/23, 31/24, 38/26",
    "url": brcko_url(FOLDER, "01B01-23 Zakon o zapos--ljavanju i pravima za vrijeme nezaposlenosti.pdf"),
    "read": read,
    "start": "Na osnovu člana 22 Statuta",
    "end": "Broj: 01-02-6163/22",
    "layout": {"title_below": True},
    "amendments": [
        {"act": "19/23", "file": "19-23.pdf", "url": brcko_url(
            FOLDER, "02B19-23 Zakon o izmjenam i dopunama Zakona o zapos--ljavanju i pravima za vrijeme nezaposlenosti Bos.pdf")},
        {"act": "31/24", "file": "31-24.pdf", "url": brcko_url(
            FOLDER, "03B31-24  Zakon o izmjenama Zakona o zapos--ljavanju i pravima za vrijeme nezaposlenosti.pdf")},
        {"act": "38/26", "file": "38-26.pdf", "url": brcko_url(
            FOLDER, "04B38-26  Zakon o izmjenama i dopuni Zakona o zapos--ljavanju i pravima za vrijeme nezaposlenosti.pdf")},
    ],
    "also": [brcko_page(FOLDER)],
    "notes": NOTES,
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    procurement.build_act(ACT, parser.parse_args().offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
