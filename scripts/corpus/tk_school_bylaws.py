#!/usr/bin/env python3
"""Ingests the further school bylaws of Tuzlanski kanton that MH-3200 found (MH-3562) from Službene novine Tuzlanskog kantona:
criteria for the assessment of foreign qualifications (14/11), conditions for the work of pupils' and students' cooperatives
(15/02), criteria for redundancy in primary and in secondary schools (5/19), criteria for the assessment of directors of primary
schools (11/16), instructions on hiring for tutoring in primary and in secondary schools (18/21).

  python3 scripts/corpus/tk_school_bylaws.py [--offline] [--only SLUG]

The recipe is tk_school_staff.py's (issues, pages, signature, amendments); tk_school_bylaws_acts.json gives the acts, and
scripts/corpus/amendments/canton-tuzlanski-<slug>.json the edits. How the issues are read:
  - 15/02 is set in a Latin YU font ("read": "latin"); the Bosnian text is taken, the Croatian one follows it in the issue;
  - 5/19 (a Serbian text in Latin letters) draws nj, lj and dž on w, q and x ("read": "map");
  - 11/16 has fonts without letters ("read": "glyph"), with the glyph numbers of tk_health_insurance_bylaws.py.
The criteria of 14/11 are divided into points I to XVIII; their entries are `čl. I` to `čl. XVIII` (corpus/README.md).
"""
import argparse
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import tk_education as tk  # noqa: E402
import tk_health_insurance_bylaws as insurance  # noqa: E402
import tk_school_staff as staff  # noqa: E402

DATA = json.loads((HERE / "tk_school_bylaws_acts.json").read_text(encoding="utf8"))
ACTS = DATA["acts"]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the issues in each act's raw/ folder")
    parser.add_argument("--only", choices=sorted(ACTS), help="one act")
    args = parser.parse_args()
    tk.GLYPHS.update(insurance.LATIN_GLYPHS)
    staff.READ, staff.RECIPE, staff.ISSUE, staff.ISSUES = "2027-01-02", Path(__file__).name, "MH-3562", DATA["issues"]
    for slug in ([args.only] if args.only else ACTS):
        staff.build(slug, ACTS[slug], args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
