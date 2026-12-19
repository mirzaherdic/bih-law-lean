#!/usr/bin/env python3
"""Ingests the health care law of Unsko-sanski kanton and its rulebook (roadmap phase 5; MH-150, MH-477) from
Službeni glasnik USK.

  python3 scripts/corpus/usk_health.py [--offline] [--only SLUG]

The canton has one law in the field of health care, found by searching the text of every issue of the gazette in
the archive (MH-150; see corpus/sources/canton-unsko-sanski.md, "Unsko-sanski kanton: health care laws"):

  * Zakon o uvjetima za rad Kantonalne bolnice, 12/17 (5 July 2017, item 460; no amending law to 28/26);

and the cantonal Minister of Health's rulebook under its čl. 5 st. (1) and čl. 9 (MH-477):

  * Pravilnik o uvjetima za rad Kantonalne bolnice, 21/17 (30 November 2017, item 935), with the Pravilnik o dopunama
    24/20 (25 September 2020, item 875) applied by amend.py (scripts/corpus/amendments/
    canton-unsko-sanski-pravilnik-o-uvjetima-za-rad-kantonalne-bolnice.json). The rulebook numbers no paragraph and
    cites them by position ('stava 1. ovog člana'), so each line that is not a list item is a paragraph
    (line_paragraphs); its bullets are the Symbol font's private-use U+F0B7, read as '•'; lines the page shows as a
    new paragraph after a list item or entry that ends in a comma are listed under "breaks", lines that continue the
    line before under "continues" (each read on the page).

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

SOURCE_NOTE_RULEBOOK = (
    "Source: the whole issues of Službeni glasnik Unsko-sanskog kantona (Izdanje na bosanskom jeziku) in the gazette "
    "archive www.sluzbeniglasnikusk.com, kept by the Government's Ured za zajedničke poslove (the site's footer). "
    "Since December 2026 the archive's issue lists need a subscriber's login, but each issue still downloads without "
    "one through 'do.php?form=download&id=N', which redirects to the files below (21/17: id 404, 5a2500c1e42c7_21.pdf; "
    "24/20: id 519, 5f6dab7252751_24.pdf; checked 2026-12-17).")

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
    "pravilnik-o-uvjetima-za-rad-kantonalne-bolnice": {
        "title": "Pravilnik o uvjetima za rad Kantonalne bolnice",
        "rank": "bylaw",
        "issue": {"number": "21/17", "date": "2017-11-30", "file": "5a2500c1e42c7_21.pdf", "id": 404,
                  "masthead": "Četvrtak, 30. novembar 2017.", "translate": ("\uf0b7", "•")},
        "number": "935.",
        "start": "PRAVILNIK",
        "amendments": [
            {"number": "24/20", "date": "2020-09-25", "file": "5f6dab7252751_24.pdf", "id": 519,
             "title": "Pravilnik o dopunama Pravilnika o uvjetima za rad Kantonalne bolnice", "item": "875.",
             "adopted": "17. 9. 2020", "articles": "čl. 1 (čl. 38 st. 2, new st. 3), čl. 2 (čl. 73, new st. 2), "
                                                  "čl. 3 (entry into force)",
             "translate": usk.WRONG_CODE_POINTS},
        ],
        "monks": [],
        "hyphens_read": "21/17 and 24/20",
        "line_paragraphs": True,
        # Read on the pages: a paragraph that follows a list item, or an entry, ending without a full stop (čl. 3:
        # 'Specijalističke ambulante' / 'Odjel interne medicine organiziran …', each lead-in of a list of sections at
        # the column's margin under the items, which are indented; čl. 51, čl. 69: after an item ending in a comma;
        # čl. 90: an ambulance's entry that starts a line after the entry before ends in a comma; čl. 91: the dash
        # item '-spisak …', printed without a space after the dash and joined to the item before by the text layer).
        "breaks": ["Odjel interne medicine organiziran", "Odjel anestezije i reanimacije je", "Odjel za hirurgiju organiziran",
                   "Odjel za ginekologiju i akušerstvo organiziran", "Odjel neuropsihijatrije organiziran",
                   "Služba iz stava 1. ovog člana raspolaže", "Prostorija za intervencije i male operacijske",
                   "ORL ambulanta: stol", "Ambulanta za opću, dječiju", "-spisak medicinsko-tehničke"],
        "list_item": r"^-spisak medicinsko-tehničke",
        # Read on the pages: the second line of čl. 52's title ('– biohemijskog laboratorija)', which the dash would
        # make a list item); čl. 48 'člana 22.stav' / '1. tačke 2, 3 i 4.'; čl. 76 'respirator i' / 'CPAP,' (a line in
        # capitals); čl. 91 'člana 57. st. 2. i 3.' / 'Zakona o zdravstvenoj zaštiti.', and the two sentences inside the
        # item '-spisak …' of its list c), printed flush with it ('Navedena odredba …', 'Oprema koja spada u izvore …',
        # which ends in a comma before the next dash item).
        "continues": ["– biohemijskog laboratorija)", "1. tačke 2, 3 i 4.", "CPAP,", "Zakona o zdravstvenoj zaštiti.",
                      "Navedena odredba odnosi se samo na", "Oprema koja spada u izvore jonizirajućih"],
        "expected": 96,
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
        "Pravilnik o uvjetima za rad Kantonalne bolnice (21/17, item 935; amended by the Pravilnik o dopunama 24/20, "
        "item 875), ingested by MH-477 (pravilnik-o-uvjetima-za-rad-kantonalne-bolnice).",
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
        "(e.g. the rulebook 21/17 and its amendment 24/20); one list of regulations in a later issue cites it as "
        "'8/06', an error (the Government's work programmes of 2014-2017 list the law as still to be drafted). "
        "Decisions of the Constitutional Court of the Federation published only in Službene novine FBiH were not "
        "searched.",
    ],
    "pravilnik-o-uvjetima-za-rad-kantonalne-bolnice": [
        "Original text: Službeni glasnik USK 21/17 (30 November 2017, item 935, pp. 1285-1307), adopted by the cantonal "
        "Minister of Health, Labour and Social Policy (Ministar zdravstva, rada i socijalne politike) under čl. 56 and 68 "
        "of the FBiH Zakon o organizaciji organa uprave (35/05) and čl. 9 and 5 st. (1) of the Zakon o uvjetima za rad "
        "Kantonalne bolnice (12/17); in force on the eighth day after publication (čl. 96). Amended by the Pravilnik o "
        "dopunama Pravilnika o uvjetima za rad Kantonalne bolnice, 24/20 (25 September 2020, item 875, p. 20-21; signed "
        "17. 9. 2020 under the same file number, 09-02-12162-2/17; in force on the day after publication, its čl. 3), "
        "applied here by amend.py: čl. 1 adds 'i kabinet za ESWL.' to čl. 38 st. 2 (its full stop deleted) and a new "
        "čl. 38 st. 3, čl. 2 a new čl. 73 st. 2. The issue MH-477 and the MH-150 notes named the amending act's issue "
        "'20/20'; it is in 24/20 (the archive's id 519, which MH-150 gave), and 20/20 (21. 8. 2020, id 515) does not "
        "contain it. No official consolidated text.",
        "Paragraphs: the rulebook numbers no paragraph (its lines start flush with the column, without indent) and cites "
        "them by position ('Odjel iz stava 1. ovog člana', 'iz stava (3) ovog člana'); each line that is not a list item "
        "is a paragraph, as the page shows it (a sentence that ends inside a printed line stays in its paragraph: čl. 46 "
        "st. 1 and 2, čl. 61 st. 1). Its list items are bullets (the Symbol font's private-use U+F0B7, written '•'), "
        "numbered '1)' (čl. 3, 55), lettered 'a)' (čl. 26, 91) and dashes (čl. 91 st. 2, inside its item c); the dash "
        "item '-spisak medicinsko-tehničke opreme …' is printed without a space). The sub-titles 'Laboratorij za opću "
        "mikrobiologiju' and 'Laboratorija za tuberkulozu' of čl. 88 and each ambulance of čl. 90 are lines of their own "
        "at the column's margin, so paragraphs. The title 'PROSTOR' printed above čl. 20 is a division title of čl. 20-33.",
        "Printed as in the gazette (not corrected): 'Odjel anestezije i reanimaciju' (čl. 3 st. 3 tač. 10), 'organizacione "
        "jedinica' (čl. 3 st. 2), 'Fedracije' (čl. 56-58), 'Zakonon o krvi' (čl. 57), 'propisanim 23. ovog pravilnika' "
        "without 'članom' (čl. 42), 'propisanim članom 22. pravilnika' (čl. 46 st. 2), 'ispunjavanju uvjete' (čl. 55 st. 1), "
        "'regensa' (čl. 54), 'nukleranu' (čl. 85), 'komplet za terapiju kisikom, pokretni stalak za infuziju,' as one item "
        "(čl. 69 st. 1), 'imobilizaciju,stol' and 'odnosno,oprema' without a space (čl. 69 st. 3, čl. 91 st. 2), the "
        "quotation mark opened before 'Službenom glasniku' in čl. 96 and never closed, and the second "
        "'Odjeljak' title printed 'Odjeljak B' after an 'Odjeljak b' (čl. 60, 69).",
        SOURCE_NOTE_RULEBOOK,
        "Amendment check (2026-12-17, MH-477): the text of every issue from 22/17 to 28/26 (29. 11. 2026; the archive's "
        "ids 405-738, each with a text layer; the issue numbers of each year run without a gap) was searched for "
        "'Kantonalne bolnice' near 'Pravilnik' or 'uvjetima za rad' (amending acts, corrections, decisions): the only "
        "amending act is the Pravilnik o dopunama in 24/20 (item 875). Later issues cite the rulebook as 21/17 alone (a list of "
        "regulations in 21/19) or without a number (11/18, 8/19, 20/20, 7/21). Decisions of the Constitutional Court of the Federation published only in Službene novine FBiH "
        "were not searched.",
    ],
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in each act's raw/ folder")
    parser.add_argument("--only", choices=sorted(ACTS), help="build this act alone")
    args = parser.parse_args()
    usk.ACTS.update(ACTS)
    usk.NOTES.update(NOTES)
    status = 0
    for slug in ([args.only] if args.only else ACTS):
        status = usk.build(slug, args.offline, False) or status
    return status


if __name__ == "__main__":
    sys.exit(main())
