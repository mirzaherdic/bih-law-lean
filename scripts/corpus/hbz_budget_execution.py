#!/usr/bin/env python3
"""Ingests the law on the execution of the budget of Kanton 10 (Hercegbosanska županija) for 2024 (MH-1842), whose čl. 21 sets the
base of the salaries under the canton's budget users' and police pay laws.

  python3 scripts/corpus/hbz_budget_execution.py [--offline] [--dump]

Narodne novine Hercegbosanske županije 2/24 (item 88), with the amending laws 8/24 and 1/25 applied by amend.py
(scripts/corpus/amendments/canton-10-<slug>.json). Source and reading as in hbz_employment.py, whose
functions this recipe uses. --offline uses the issues in the act's raw/ folder; --dump prints the articles.
"""
import argparse
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import hbz_employment as hbz  # noqa: E402

hbz.DIVISION = re.compile(r"^[IVX]+\. [A-ZČĆŽŠĐ]")   # the law's divisions are not in capitals ('II. Struktura Proračuna')
SLUG = "zakon-o-izvrsavanju-proracuna-hercegbosanske-zupanije-za-2024-godinu"
hbz.ISSUES.update({
    "2/24": {"url": hbz.FILES + "slike/objave/2024/03/Narodne-novine-2-2.pdf", "date": "2024-02-27",
             "sha256": "4be4409a52680c5e32169ca395b5caf9e75fb55d445ea2d70122db534c680256",
             "dated_by": "the running header, 'Broj 2 27. veljače 2024.'"},
    "8/24": {"url": hbz.FILES + "slike/objave/2024/10/narodne-novine-8_compressed.pdf", "date": "2024-09-13",
             "sha256": "79df6a73b887d47fc2efb72f57d148d19fc33d2fda627575e3b1b3a509f99fc8",
             "dated_by": "the running header, 'Broj 8 13. rujna 2024.'"},
    "1/25": {"url": hbz.FILES + "slike/objave/2025/02/narodne-novine-1-2025.pdf", "date": "2025-01-17",
             "sha256": "827aef3343a1d40a8936ad49cc69d4cadc86fd583596a1f92a4effb3abf491e3",
             "dated_by": "the running header, 'Broj 1 17. siječnja 2025.'"},
})
AMENDING = {"start": "ZAKON", "title": "GODINU", "end": "Bosna i Hercegovina"}
hbz.ACTS = {SLUG: {
    "title": "Zakon o izvršavanju Proračuna Hercegbosanske županije za 2024. godinu", "base": "2/24", "expected": 44,
    "pages": range(89, 98), "start": "ZAKON", "end": "Bosna i Hercegovina",
    "amendments": {"8/24": {"pages": range(96, 98), "after": "O IZMJENAMA I DOPUNAMA ZAKONA O", **AMENDING}, "1/25": {"pages": range(95, 97), "after": "O IZMJENAMA I DOPUNAMA ZAKONA", **AMENDING}},
    "breaks": (), "lines": (), "rows": False,
    "divisions": ("prestrukturiran-ju", "izvan-sudskoj", "suklad-nu", "izdatci-ma"), "compounds": ()}}
hbz.NOTES[SLUG] = [
    "Original text: Narodne novine Hercegbosanske županije 2/24 of 27. 2. 2024 (item 88; Assembly session of 14. 2. 2024, 'Broj: "
    "01-02-2.2/24'); in force on the day of its adoption, 14. 2. 2024, applied to the fiscal year 2024 (čl. 44, now 45). Amended by 8/24 of 13. 9. "
    "2024 (session of 7. 8. 2024, 'Broj: 01-02-32.2/24'; in force on adoption) and 1/25 of 17. 1. 2025 (session of 20. 12. 2024, 'Broj: "
    "01-02-49.2/24'; in force on adoption). No official consolidated text: both are applied here (scripts/corpus/amend.py).",
    "Čl. 21 sets the base of salaries at 380,00 KM net and the point at 1,00 for the whole of 2024. It speaks of the salaries under the budget users' "
    "pay law and the police pay law, both named in st. (1); neither amending law changed it.",
    "8/24 čl. 4 inserts a new čl. 33 and renumbers čl. 33 to 44 as 34 to 45; its čl. 5 then changes 'članak 36. stavak 1.' in the new numbering "
    "(the former čl. 35). The new čl. 33 has no title. Čl. 27 st. (5) is deleted.",
    "Printed as in the gazette (not corrected): 'dozna-čavat' (čl. 21), 'raaspodjele', 'rahoda', 'korinika', 'razdjela 19. … Zakonu o o osnovama' until 1/25 "
    "replaced čl. 31 st. (1), 'vrštit će se' (1/25, čl. 17 st. (2)), the closing quotation mark of čl. 31 st. (8), and no full stop after čl. 28 st. (6) and čl. 31 st. (3).",
    "Amendment check (MH-1842, 2026-12-25): the text layers of every free issue of 2024 and 2025 (to 10/25) were searched for acts amending the law and "
    "for the numbers later acts cite it by ('2/24', then '2/24 i 8/24'): 8/24 and 1/25, no other. The site answered with a bot check on 2026-12-25, "
    "which was not circumvented; the issues are the copies downloaded for MH-1190.",
]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--dump", action="store_true")
    args = parser.parse_args()
    hbz.build(SLUG, args.offline, args.dump)
    return 0


if __name__ == "__main__":
    sys.exit(main())
