#!/usr/bin/env python3
"""Ingests the bylaws on higher and on adult education of Tuzlanski kanton (MH-3203) from Službene novine Tuzlanskog kantona.

  python3 scripts/corpus/tk_adult_higher_education.py [--offline] [--only SLUG]

  - higher education: accreditation and its costs, licensing of institutions and of programmes, the commissions for the start of work
    and for appointments (matičari), titles, public documents, registers and student books;
  - adult education: register, conditions for work, approval of programmes, records, urgent training, public documents.

The recipe is tk_school_staff.py's (issues, pages, signature, amendments); tk_adult_higher_education_acts.json gives the acts. Issues
11/16 and 2/17 are set in fonts without letters ("read": "glyph"); their Latin glyph numbers are those of
tk_health_insurance_bylaws.py.
"""
import argparse
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import tk_education as tk  # noqa: E402
import tk_health_insurance_bylaws as bylaws  # noqa: E402
import tk_school_staff as staff  # noqa: E402

DATA = json.loads((HERE / "tk_adult_higher_education_acts.json").read_text(encoding="utf8"))
ACTS = DATA["acts"]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the issues in each act's raw/ folder")
    parser.add_argument("--only", choices=sorted(ACTS), help="one act")
    args = parser.parse_args()
    tk.GLYPHS.update(bylaws.LATIN_GLYPHS)
    staff.READ, staff.RECIPE, staff.ISSUE, staff.ISSUES = "2027-01-02", Path(__file__).name, "MH-3203", DATA["issues"]
    for slug in ([args.only] if args.only else ACTS):
        staff.build(slug, ACTS[slug], args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
