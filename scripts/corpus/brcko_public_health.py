#!/usr/bin/env python3
"""Ingests Brčko District's laws on infectious diseases and on the smoking ban (MH-3102).

  python3 scripts/corpus/brcko_public_health.py [--offline] [--only SLUG]

The Assembly's register of laws (skupstinabd.ba) holds the texts as PDFs with a text layer, no consolidated version. The Bosnian
PDFs are split by procurement.build_act.

  zakon-o-zastiti-stanovnistva-od-zaraznih-bolesti-…   41/20, no later act in the register.
  zakon-o-zabrani-pusenja-…                            53/17 with the amending law 32/19 applied by amend.py. Edits:
      scripts/corpus/amendments/brcko-<slug>.json.

--offline re-splits the originals already in the acts' raw/ folders.
"""
import argparse
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from tax import BRCKO_LETTERHEAD, brcko_page, brcko_url  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

labour_bylaws.USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64)"

NOT_READ = ("The gazette page was not read, so the day of publication is not known; the District's gazette has no free act lists "
            "to check the register against (read 2026-12-30).")
DISEASES = "Zakon o zas--titi stanovnistva od zaraznih bolesti"
SMOKING = ("Zakon o zabrani pus--enja i drugih oblika upotrebe duhana i duhanskih proizvoda na javnim mjestima u Brc--ko distriktu "
           "Bosne i Hercegovine")
# items aa) to uu) of čl. 2, each on a line of its own in the PDF, which pdf_text.py joins to item z)
DOUBLED = re.compile(r" (?=([a-z])\1\) „)")
# a paragraph the page breaks: the start of the second line, each found once
BROKEN = ["posljedica prenosa agensa ili njegovih", "– SARS),", "JZU."]


def without_letterhead(act: dict, offline: bool) -> list[str]:
    lines = labour_bylaws.text_lines(act, labour_bylaws.source(act, offline))
    return [line for line in lines if line not in BRCKO_LETTERHEAD]


def read_smoking(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    return without_letterhead(act, offline), []


def read_diseases(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    lines, found, doubled = [], [], 0
    for line in without_letterhead(act, offline):
        start = next((b for b in BROKEN if line.startswith(b)), None)
        if start:
            found.append(start)
            lines[-1] += " " + line
            continue
        items = DOUBLED.sub("\n", line).split("\n")
        doubled += len(items) - 1
        lines += items
    if sorted(found) != sorted(BROKEN) or doubled != 21:
        raise SystemExit(f"{act['slug']}: broken lines {found}, doubled items {doubled}, expected {BROKEN} and 21")
    return lines, []


ACTS = [
    {
        "jurisdiction": "brcko",
        "slug": "zakon-o-zastiti-stanovnistva-od-zaraznih-bolesti-brcko-distrikta-bosne-i-hercegovine",
        "title": "Zakon o zaštiti stanovništva od zaraznih bolesti Brčko distrikta Bosne i Hercegovine",
        "gazette": "Službeni glasnik Brčko distrikta BiH 41/20",
        "url": brcko_url(DISEASES, "01B41-20 Zakon o zas--titi stanovnistva od zaraznih bolesti.pdf"),
        "also": [brcko_page(DISEASES)],
        "read": read_diseases,
        "start": "DIO PRVI",
        "end": "Broj: 01-02-1034/20",
        "layout": {"title_below": True},
        "amendments": [],
        "notes": [
            "Law of the Assembly of Brčko District BiH, adopted on 14 October 2020 (Broj: 01-02-1034/20), Službeni glasnik Brčko "
            "distrikta BiH 41/20, Bosnian edition of the Assembly's register (skupstinabd.ba); the register's folder holds this one "
            "text, no amending law. In force on the eighth day after publication (čl. 67). From that day the RS law 10/95 is no longer "
            "applied in the District (čl. 66). " + NOT_READ,
            "The Croatian edition (the register's file '01H41-20 …') has the same articles, numbers and item labels, compared by a "
            "script; its wording was not compared. The Serbian page answered 503.",
            "Layout: items aa) to uu) of čl. 2 are on lines of their own, as in the PDF; three lines the page breaks inside a sentence "
            "are joined (čl. 2 tač. a, čl. 6 st. 1 tač. e 6, čl. 21 st. 4). The letterhead, the enacting clause and the signature are "
            "left out.",
            "As published: čl. 65a stands between čl. 65 and 66 in the law as adopted; čl. 15 st. 4 puts 'finansira troškove' as an "
            "item b) after 'Distrikt organizuje:'; čl. 65a 'prije stupanja u vrijeme pokretanja postupka'; čl. 60 st. 1 tač. h 'člana "
            "20.ovog zakona'; čl. 65 st. 1 tač. c 'dezinskecije'.",
            "Wrong references as printed: čl. 61 st. 1 tač. n cites čl. 55 st. 1 for the employer's duty to vaccinate against hepatitis B "
            "(čl. 56 st. 1; čl. 62 st. 1 tač. q cites it rightly); čl. 61 st. 1 tač. i cites čl. 25 st. 4 for the transport of "
            "biological material (st. 5); čl. 62 st. 1 tač. d cites čl. 11 st. 2 for the cleanliness of equipment and hands (st. 3). "
            "Čl. 13, 15, 23, 60 and 61 cite 'stav 1' of čl. 8 or 20, which have one unnumbered paragraph.",
        ],
    },
    {
        "jurisdiction": "brcko",
        "slug": "zakon-o-zabrani-pusenja-i-drugih-oblika-upotrebe-duhana-i-duhanskih-proizvoda-na-javnim-mjestima-u-brcko-distriktu-"
                "bosne-i-hercegovine",
        "title": "Zakon o zabrani pušenja i drugih oblika upotrebe duhana i duhanskih proizvoda na javnim mjestima u Brčko distriktu "
                 "Bosne i Hercegovine",
        "gazette": "Službeni glasnik Brčko distrikta BiH 53/17, 32/19",
        "url": brcko_url(SMOKING, "01B53-17 " + SMOKING + ".pdf"),
        "also": [brcko_page(SMOKING)],
        "read": read_smoking,
        "start": "DIO PRVI",
        "end": "Broj: 01-02-280/17",
        "layout": {"title_below": True},
        "amendments": [
            {"act": "32/19", "file": "32-19.pdf", "url": brcko_url(
                SMOKING, "02B32-19 Zakona o izmjenama i dopunama Zakona o zabrani pus--enja duhana B.pdf")},
        ],
        "notes": [
            "Law of the Assembly of Brčko District BiH, adopted on 21 December 2017 (Broj: 01-02-280/17), Službeni glasnik Brčko "
            "distrikta BiH 53/17, in force on the eighth day after publication (čl. 15). It ended two decisions on smoking in official "
            "premises, 4/08 and 27/04 (čl. 14), not ingested.",
            "Not an official consolidated text: the Assembly's register (skupstinabd.ba) holds the law and one amending law, no "
            "consolidated version. The text is the Bosnian edition of 53/17 with 32/19 (adopted 4 December 2019, Broj: 01-02-731/19) "
            "applied, in force on the eighth day after publication (its čl. 8). " + NOT_READ + " "
            "The register's Croatian and Serbian editions were not read (its pages answered 503).",
            "32/19 čl. 1 replaces 'BiH' by 'Bosne i Hercegovine' in the whole text; it is applied also to the names of the gazette in "
            "čl. 14 and 15. 32/19 čl. 2 adds a comma and 'nargila,' after 'proizvoda' in čl. 1 st. 1; applied as printed.",
            "As published: 32/19 čl. 3 leaves čl. 2 as one unnumbered paragraph; čl. 6 st. 5 (32/19) sends the report to the Police, not to "
            "the inspection of čl. 8; čl. 6 st. 2 opens with 'ugostiteljski objekti' and goes on with 'vlasnici ovih objekata'.",
        ],
    },
]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", metavar="SLUG", help="only the act with this folder name")
    args = parser.parse_args()
    for act in ACTS:
        if args.only in (None, act["slug"]):
            procurement.build_act(act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
