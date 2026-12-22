#!/usr/bin/env python3
"""Ingests the Zakon o državnoj službi u Unsko-sanskom kantonu (MH-933) from Službeni glasnik USK.

  python3 scripts/corpus/usk_civil_service.py [--offline]

The law 14/17 with the amending laws 15/20 and 27/25 applied by amend.py
(scripts/corpus/amendments/canton-unsko-sanski-zakon-o-drzavnoj-sluzbi-u-unsko-sanskom-kantonu.json). The amending
law 16/17 is not applied: the Constitutional Court of the FBiH found it unconstitutional (U-58/17, printed in 33/18)
and the law in 18/19 states that it ended (corpus/sources/canton-unsko-sanski.md, "Unsko-sanski kanton: civil service
law (MH-933)").

Source and reading as in usk_education.py, whose functions this recipe uses. --offline uses the issues already in the
act's raw/ folder.
"""
import argparse
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import usk_education as usk  # noqa: E402
import usk_internal_affairs as internal  # noqa: E402

SLUG = "zakon-o-drzavnoj-sluzbi-u-unsko-sanskom-kantonu"

ACT = {
    "title": "Zakon o državnoj službi u Unsko-sanskom kantonu",
    "issue": {"number": "14/17", "date": "2017-08-08", "file": "599ab380a97e5_14.pdf", "id": 393,
              "masthead": "Utorak, 8. augusta 2017."},
    "number": "543.",
    "start": "ZAKON O DRŽAVNOJ SLUŽBI U",
    "amendments": [
        {"number": "15/20", "date": "2020-06-09", "file": "5edf65e5efda4_15.pdf", "id": 509, "item": "512.",
         "translate": usk.WRONG_CODE_POINTS},
        {"number": "27/25", "date": "2025-12-08", "file": "69373eed24ab3_27.pdf", "id": 706, "item": "1583."},
    ],
    "monks": [],
    "hyphens_read": "14/17",
    "relines": (
        # The items 'lj)' and 'nj)' each start a line on the page; the layout step reads only single Latin letters as
        # labels and ran them into the item before.
        ("čl. 52", 1, "lažni, lj)", "lažni,\nlj)"),
        ("čl. 52", 1, "tajnosti, nj)", "tajnosti,\nnj)"),
        ("čl. 56", 3, "godine, lj)", "godine,\nlj)"),
        ("čl. 56", 3, "radom, nj)", "radom,\nnj)"),
        # 'člana IX.1.' / 'Ustava Bosne i Hercegovine' is one item (the full stop is the constitution's numbering).
        ("čl. 35", 1, "IX.1.\nUstava", "IX.1. Ustava"),
        ("čl. 76", 1, "IX.1.\nUstava", "IX.1. Ustava"),
    ),
    "expected": 99,
}

NOTES = [
    "Not an official consolidated text: none was found, so the text is the original law (Službeni glasnik USK 14/17, 8 "
    "August 2017, item 543; adopted by the Assembly at its 35th session on 21. 7. 2017, Broj 01-02-1-601/17; in force on "
    "the eighth day after publication, čl. 99, so on 16. 8. 2017) with two amending laws applied by hand (MH-933), as "
    "recorded edit by edit in scripts/corpus/amendments/canton-unsko-sanski-zakon-o-drzavnoj-sluzbi-u-unsko-sanskom-"
    "kantonu.json and rebuilt by scripts/corpus/usk_civil_service.py: the Zakon o dopuni 15/20 (9 June 2020, item 512; "
    "adopted 28. 5. 2020; in force on the eighth day after publication, so on 17. 6. 2020) and the Zakon o izmjeni 27/25 "
    "(8 December 2025, item 1583; adopted 28. 11. 2025; in force on the eighth day after publication, so on 16. 12. "
    "2025). Every text an edit inserts was checked to appear word for word in the amending law's gazette text. čl. 98 "
    "ended the Zakon o državnim službenicima i namještenicima u organima državne službe USK (5/12).",
    internal.SOURCE_NOTE + " Files: 14/17 599ab380a97e5_14.pdf (id 393), 15/20 5edf65e5efda4_15.pdf (id 509), 27/25 "
    "69373eed24ab3_27.pdf (id 706).",
    "Not applied: the Zakon o dopunama 16/17 (6 October 2017, item 661; id 398; new čl. 14a on the dismissal of managing "
    "civil servants, new čl. 60 st. (2), and the end of the terms of heads of administrations then in office). The "
    "Constitutional Court of the FBiH found the whole law not in conformity with the FBiH Constitution (U-58/17 of 23. 10. "
    "2018, printed in Službeni glasnik USK 33/18, 6 December 2018, item 933, id 456; its end prints '23. oktobra 2017. "
    "godine'), because the shortened procedure was used against the Assembly's rules, and the Zakon o prestanku važenja "
    "Zakona o dopunama Zakona o državnoj službi USK (18/19, 19 July 2019, item 547, id 478) states that it 'prestao je "
    "važiti danom objavljivanja Presude'. 15/20 and 27/25 accordingly amend '14/17' and '14/17 i 15/20'. The judgment's "
    "publication in Službene novine FBiH (96/18, cited by 18/19) was not read. Some later acts of the canton still cite "
    "'14/17, 16/17, 15/20 i 27/25'.",
    "Applying 15/20: its čl. 1 inserts čl. 60 st. (2) (the same words as 16/17 čl. 2) and renumbers st. (2) to (6) as (3) "
    "to (7). It does not change the citations: čl. 60 st. (7), the former (6), still cites 'odluke iz stava (4) i (5)', "
    "which since 15/20 are the mediator's opinion (st. 4) and the appeal against the Disciplinary Commission (st. 5); the "
    "decisions meant are those of st. (5) and (6). Applying 27/25: its čl. 1 replaces čl. 27 st. (1) tač. c); the new "
    "item ends without a comma, as printed.",
    "Amendment check (2026-12-22, MH-933): the text of every issue in the archive from 14/17 (id 393) to 28/26 (id 738, "
    "the last; ids 739 to 741 are empty) that MH-150 could read was searched for 'državnoj službi' near 'izmjen-', "
    "'dopun-', 'ispravk-', 'presud-', 'van snage', 'prečišćen-' and 'autenti-' (the list of ids: "
    "corpus/sources/canton-unsko-sanski.md): only 16/17, the judgment in 33/18, 18/19, 15/20 and 27/25 change the law. A "
    "larger amending bill was drafted (28/19, 2/25) and did not get the majority needed (9/25). The latest issues cite the law as '14/17, "
    "15/20 i 27/25' (to id 735). Decisions of the Constitutional Court of the Federation published only in Službene novine "
    "FBiH were not searched.",
    "Kept as published: 'stav 1) podtačka 1), 2), i 3)' without 'tačka a)' (čl. 42 st. (1)); 'rezervne liste iz člana 40. "
    "stav (2)' (čl. 41 st. (4); the reserve list is in čl. 40 st. (4)); čl. 46 st. (3) tač. a), which sends a surplus "
    "civil servant to another authority 'na način predviđen u članu 31.' (the transfer inside one authority; čl. 32 is on "
    "taking over from another); 'uvijeta' (čl. 35 st. (2)), 'obazloženje' (čl. 40 st. (2)), 'slijedećeg' (čl. 41 st. (4)), "
    "'državnog službenka' (title of čl. 45), 'sve uvjete oglas' (čl. 74 st. (2)), 'DIO III' beside 'DIO PRVI', 'DRUGI', "
    "'ČETVRTI', 'PETI'. Sentences printed on a line of their own without a number are kept as lines of the paragraph "
    "above them (čl. 27 st. (1) tač. b), 40 st. (7), 42 st. (5), 74 st. (3), 78 st. (2), 96 st. (3)).",
]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in the act's raw/ folder")
    args = parser.parse_args()
    usk.ACTS[SLUG] = ACT
    usk.NOTES[SLUG] = NOTES
    return usk.build(SLUG, args.offline, False)


if __name__ == "__main__":
    sys.exit(main())
