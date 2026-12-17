#!/usr/bin/env python3
"""Ingests the health care law of Unsko-sanski kanton (roadmap phase 5; MH-150) from Službeni glasnik USK.

  python3 scripts/corpus/usk_health.py [--offline]

The canton has one law in the field of health care, found by searching the text of every issue of the gazette in
the archive (MH-150; see corpus/SOURCES.md, "Unsko-sanski kanton: health care laws"):

  * Zakon o uvjetima za rad Kantonalne bolnice, 12/17 (5 July 2017, item 460; no amending law to 28/26).

Its implementing rulebook (Pravilnik o uvjetima za rad Kantonalne bolnice, 21/17 with the Pravilnik o dopunama
20/20) is not ingested here.

Source and reading as in usk_education.py, whose functions this recipe uses (the whole issue from
www.sluzbeniglasnikusk.com, glyphs filled in white left out, lines rejoined at column and page ends, the act cut
from its title to the signature). --offline uses the issue already in the act's raw/ folder.
"""
import argparse
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import usk_education as usk  # noqa: E402

SOURCE_NOTE = (
    "Source: the whole issue of Službeni glasnik Unsko-sanskog kantona (Izdanje na bosanskom jeziku) in the gazette "
    "archive www.sluzbeniglasnikusk.com, kept by the Government's Ured za zajedničke poslove (the site's footer). "
    "Since December 2026 the archive's issue lists need a subscriber's login, but each issue still downloads without "
    "one through 'do.php?form=download&id=N', which redirects to the file below (id 391); the Government's and "
    "Assembly's own sites (vladausk.ba, skupstinausk.ba) show only 'Nova web stranica je u izradi' (checked "
    "2026-12-17). File: 12/17 599ab34ca13f8_12.pdf.")

ACTS = {
    "zakon-o-uvjetima-za-rad-kantonalne-bolnice": {
        "title": "Zakon o uvjetima za rad Kantonalne bolnice",
        "issue": {"number": "12/17", "date": "2017-07-05", "file": "599ab34ca13f8_12.pdf", "id": 391,
                  "masthead": "Srijeda, 5. jula 2017."},
        "number": "460.",
        "start": "ZAKON",
        "amendments": [],
        "monks": [],
        "hyphens_read": "12/17",
        # The first page's title block, which the text layer gives after the left column (inside čl. 3 st. (2)).
        "drop": ["SLUŽBENI GLASNIK", "UNSKO-SANSKOG KANTONA", "Srijeda, 5. jula 2017.", "BIHAĆ",
                 "Izdanje na bosanskom jeziku"],
        # čl. 1: '… Kantonalna bolnica “Dr.' / 'Irfan Ljubijankić” Bihać (“Službeni …' is one sentence.
        "continues": ["Irfan Ljubijankić” Bihać (“Službeni"],
        "expected": 10,
    },
}

NOTES = {
    "zakon-o-uvjetima-za-rad-kantonalne-bolnice": [
        "Original text, the current version: Službeni glasnik USK 12/17 (5 July 2017, item 460; adopted by the "
        "Assembly by the shortened procedure at its 33rd regular session on 19. 6. 2017, 'u vezi sa članom 100. Zakona "
        "o zdravstvenoj zaštiti' of the FBiH, 46/10 and 75/13); in force on the day after publication (čl. 10). No "
        "amending law (see the amendment check). The hospital it governs, the health institution Kantonalna bolnica "
        "'Dr. Irfan Ljubijankić' Bihać, was founded by the Odluka o zadržavanju prava i obaveza osnivača (9/98 and "
        "18/12, čl. 1), a decision not ingested here. The minister's rulebook under čl. 5 st. (1) and čl. 9 is the "
        "Pravilnik o uvjetima za rad Kantonalne bolnice (21/17, item 935; amended by the Pravilnik o dopunama 20/20, "
        "item 875), not ingested here.",
        "The title block of the issue's first page ('SLUŽBENI GLASNIK', 'UNSKO-SANSKOG KANTONA', 'Srijeda, 5. jula "
        "2017.', 'BIHAĆ', 'Izdanje na bosanskom jeziku'), which the text layer gives after the first page's left column, "
        "inside čl. 3 st. (2), was dropped. Printed as in the gazette: 'zdravstvne' (čl. 4 st. (2)), the parenthesis "
        "opened before '“ Službene novine Federacije BiH”, broj:46/10 i 75/13' and not closed (čl. 6), 'člana 5.ovog "
        "zakona' (čl. 7) and 'Unsko sanskog kantona' without a hyphen (čl. 10).",
        SOURCE_NOTE,
        "Amendment check (2026-12-17, MH-150): the text of every issue in the archive from 2001 to 28/26 (29. 11. 2026) "
        "that has a text layer (all but 1/01 and 16/05, scans) was searched for amending laws ('Zakon o izmjenama / dopuni … Zakona o uvjetima za rad "
        "Kantonalne bolnice'), corrections (ispravka) and Constitutional Court decisions naming the act: none. The "
        "issue 8/10 is missing from the archive (its file answers 404). Later issues cite the law as 12/17 alone "
        "(e.g. the rulebook 21/17 and its amendment 20/20); one list of regulations in a later issue cites it as "
        "'8/06', an error (the Government's work programmes of 2014-2017 list the law as still to be drafted). "
        "Decisions of the Constitutional Court of the Federation published only in Službene novine FBiH were not "
        "searched.",
    ],
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in each act's raw/ folder")
    args = parser.parse_args()
    usk.ACTS.update(ACTS)
    usk.NOTES.update(NOTES)
    status = 0
    for slug in ACTS:
        status = usk.build(slug, args.offline, False) or status
    return status


if __name__ == "__main__":
    sys.exit(main())
