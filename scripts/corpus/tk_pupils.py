#!/usr/bin/env python3
"""Ingests the rulebooks of Tuzlanski kanton on pupils (MH-3202) from Službene novine Tuzlanskog kantona: assessment (primary,
secondary, modular), discipline (primary, secondary), external matura, matura and its modular counterpart, enrolment in secondary
schools, pupils with special needs (primary, secondary), extra and repeat exams, practical teaching.

  python3 scripts/corpus/tk_pupils.py [--offline] [--only SLUG]

The recipe is tk_school_staff.py's (issues, pages, signature, amendments); tk_pupils_acts.json gives the acts, and
scripts/corpus/amendments/canton-tuzlanski-<slug>.json the edits. How the issues are read:
  - 10/96 is set in a Latin YU font ("read": "latin");
  - 16/15 has fonts without letters ("read": "glyph"), with the glyph numbers of tk_health_insurance_bylaws.py;
  - 7/19 (a Serbian text in Latin letters) draws nj, lj and dž on w, q and x ("read": "map");
  - 2/11 prints the notices section between čl. 3 and 4 of the exams rulebook ("cut").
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

DATA = json.loads((HERE / "tk_pupils_acts.json").read_text(encoding="utf8"))
ACTS = DATA["acts"]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the issues in each act's raw/ folder")
    parser.add_argument("--only", choices=sorted(ACTS), help="one act")
    args = parser.parse_args()
    tk.GLYPHS.update(insurance.LATIN_GLYPHS)
    staff.READ, staff.RECIPE, staff.ISSUE, staff.ISSUES = "2027-01-02", Path(__file__).name, "MH-3202", DATA["issues"]
    for slug in ([args.only] if args.only else ACTS):
        staff.build(slug, ACTS[slug], args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
