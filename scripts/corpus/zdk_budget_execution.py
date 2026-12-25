#!/usr/bin/env python3
"""Ingests the laws on the execution of the budget of Zeničko-dobojski kanton for 2024, 2025 and 2026 (MH-1842), whose
čl. 18 sets the base of the salaries of the canton's police officers.

  python3 scripts/corpus/zdk_budget_execution.py [--offline] [--only SLUG]

  * for 2024: Službene novine ZDK 21/23 (item 772), with 4/24 (item 161) and 12/24 (item 512);
  * for 2025: 25/24 (item 1098), with 6/25 (item 398) and 12/25 (item 708);
  * for 2026: 24/25 (item 1238), with 19/26 (item 764).

The amending laws are applied by amend.py (scripts/corpus/amendments/canton-zenicko-dobojski-<slug>.json).

Source, layout and reading are those of zdk_education.py, whose functions this recipe uses. --offline uses the issues
already in each act's raw/ folder.
"""
import argparse
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import zdk_education as zed  # noqa: E402

SLUG = "zakon-o-izvrsavanju-budzeta-zenicko-dobojskog-kantona-za-{}-godinu"
TITLE = "Zakon o izvršavanju Budžeta Zeničko-dobojskog kantona za {}. godinu"

# file id on zdk.ba, file name, date and masthead of each issue
zed.ISSUES.update({
    "21/23": (7723, "slzdk-21-2023-bs.pdf", "2023-12-29", "Godina XXVIII - Broj 21 ZENICA, petak, 29.12.2023.god."),
    "4/24": (7731, "slzdk-04-2024-bs.pdf", "2024-02-23", "Godina XXIX - Broj 4 ZENICA, petak,23.02.2024.god."),
    "12/24": (7749, "slzdk-12-2024-bs.pdf", "2024-07-03", "Godina XXIX - Broj 12 ZENICA, srijeda, 03.07.2024.god."),
    "25/24": (7775, "slzdk-25-2024-bs.pdf", "2024-12-23", "Godina XXIX - Broj 25 ZENICA, ponedjeljak, 23.12.2024.god."),
    "6/25": (7791, "slzdk-06-2025-bs.pdf", "2025-05-05", "Godina XXX - Broj 6 ZENICA, ponedjeljak, 05.05.2025.god."),
    "12/25": (7803, "slzdk-12-2025-bs.pdf", "2025-07-24", "Godina XXX - Broj 12 ZENICA, četvrtak, 24.07.2025.god."),
    "24/25": (7830, "slzdk-24-2025-bs.pdf", "2025-12-31", "Godina XXX - Broj 24 ZENICA, srijeda, 31.12.2025.god."),
    "19/26": (7872, "slzdk-19-2026-bs.pdf", "2026-09-04", "Godina XXXI - Broj 19 ZENICA, petak, 04.09.2026.god."),
})

# lines the layout step left apart in the middle of a sentence (article, end of the line, start of the next; read in their
# sentences); the second sentence of čl. 18 st. (1) of the law for 2026 is a line of its own in print and is kept so
JRT = (("čl. 6", "automatizovanog sistema", "JRT."), ("čl. 6", "prilivom sredstava na", "JRT."))
NGO = ("će transfere neprofitnim organizacijama:", "“Tekući transfer")

CHECK = (
    "Amendment check (2026-12-25, MH-1842): the text of every issue of 2023 to 2026 on the site (to 29/26, the last one posted) was "
    "searched for laws and corrections that name the law. {found} Not checked: issues after 29/26.")

ACTS = {
    SLUG.format(2024): {
        "title": TITLE.format(2024), "issue": "21/23", "item": "772.", "expected": 62, "check": "budget-2024",
        "compounds": ("Zeničko-dobojskog",), "divided": (),
        "rejoin": JRT + (("čl. 32", *NGO), ("čl. 35", *NGO), ("čl. 36", "kulturu i sport – Pozicije:", "“Kapitalni transferi"),
                         ("čl. 37", "vodoprivredu – Pozicije:", "”Tekući transferi")),
        "amendments": [("4/24", "161."), ("12/24", "512.")],
    },
    SLUG.format(2025): {
        "title": TITLE.format(2025), "issue": "25/24", "item": "1098.", "expected": 67, "check": "budget-2025",
        "compounds": ("Zeničko-dobojskog",), "divided": ("pojedi-načno",),
        "rejoin": JRT + (("čl. 38", *NGO), ("čl. 41", *NGO), ("čl. 43", "vodoprivredu – Pozicije:", "“Tekući transferi")),
        "amendments": [("6/25", "398."), ("12/25", "708.")],
    },
    SLUG.format(2026): {
        "title": TITLE.format(2026), "issue": "24/25", "item": "1238.", "expected": 67, "check": "budget-2026",
        "compounds": ("Zeničko-dobojskog",), "divided": ("doku-mentaciju", "parlamenta-rnim", "pojedi-načno"),
        "rejoin": JRT + (("čl. 9", "otplata duga Kantona u", "2026. godini"), ("čl. 35", "kantona” d.o.o.", "Zenica”"),
                         ("čl. 38", *NGO), ("čl. 41", *NGO), ("čl. 43", "vodoprivredu – Pozicije:", "“Tekući transferi")),
        "amendments": [("19/26", "764.")], "hyphen_forms": ("19/26",),
    },
}
BASE = (
    "Čl. 18 st. (1) sets the base of the salaries of the canton's police officers, by name, under čl. 8 of the canton's police pay law: {}. "
    "The coefficients are in čl. 9 of that law (MH-750).")
NOTES = {
    SLUG.format(2024): [
        "Čl. 62: in force on the day after publication (30. 12. 2023), applied from 01. 01. 2024. 4/24 entered into force on 24. 2. 2024, "
        "12/24 on 4. 7. 2024.",
        BASE.format("415,00 KM for the whole of 2024. The law as published had 379,50 KM; 4/24 čl. 1 replaced the amount 'u periodu od "
                    "01.01. do 31.12.2024. godine', that is with effect from the start of the year"),
        "Kept as printed: čl. 18 has two titles, 'visine toplog obroka' in both; 'člana 42., 43., i 45.' (čl. 46). The inserted čl. 30a (12/24) "
        "is not added to the list of čl. 46 st. (1) by that law.",
    ],
    SLUG.format(2025): [
        "Čl. 67: in force on 1. 1. 2025. 6/25 entered into force on 6. 5. 2025, 12/25 on 25. 7. 2025.",
        BASE.format("456,50 KM for 2025, unchanged by the amending laws"),
        "Kept as printed: 'Tursitičku' was in čl. 33 st. (4) until 12/25 replaced it; 'tranfer' (čl. 39 st. (1)); čl. 39 st. (2) has no full "
        "stop. 12/25 replaced čl. 9 st. (2) again, so the text of 6/25 no longer stands anywhere in the law.",
    ],
    SLUG.format(2026): [
        "Čl. 67: in force on 1. 1. 2026. 19/26 entered into force on 5. 9. 2026.",
        BASE.format("456,50 KM from 1. 1. to 30. 6. 2026 and 502,15 KM from 1. 7. to 31. 12. 2026"),
        "Kept as printed: čl. 18 numbers its last three paragraphs (1), (2), (3) after (3), so there are two of each number; by position "
        "they are the fourth to the sixth. The second sentence of čl. 18 st. (1) is a line of its own ('Visina osnovica'). 'tansferi' (title of čl. 39). "
        "19/26 deleted čl. 44 st. (3), the last paragraph.",
    ],
}
CHECKS = {
    "budget-2024": CHECK.format(found="They hold the amending laws 4/24 and 12/24 and no other."),
    "budget-2025": CHECK.format(found="They hold the amending laws 6/25 and 12/25 and no other."),
    "budget-2026": CHECK.format(found="They hold the amending law 19/26 and no other."),
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the issues in each act's raw/ folder")
    parser.add_argument("--only", choices=sorted(ACTS), help="build one act")
    args = parser.parse_args()
    zed.ACTS.update(ACTS)
    zed.NOTES.update(NOTES)
    zed.CHECKS.update(CHECKS)
    status = 0
    for slug in ACTS:
        if not args.only or slug == args.only:
            status = zed.build(slug, args.offline) or status
    return status


if __name__ == "__main__":
    sys.exit(main())
