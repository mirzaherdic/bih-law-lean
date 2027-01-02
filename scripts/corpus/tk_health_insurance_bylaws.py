#!/usr/bin/env python3
"""Ingests the bylaws of the health insurance institute of Tuzlanski kanton, and the Government's decree on medicines, that the
co-payment, devices and sick-pay acts (MH-3400) leave over (MH-3401), from Službene novine Tuzlanskog kantona.

  python3 scripts/corpus/tk_health_insurance_bylaws.py [--offline] [--only SLUG]

The recipe is tk_school_staff.py's (issues, pages, signature, amendments); tk_health_insurance_bylaws_acts.json gives the acts.
What is added here:
  - "read": "glyph": 1/17 and 4/16 are set in fonts without letters; their glyph numbers are read (tk_education.GlyphReader), with the
    Latin letters below, found from their words;
  - "institute": issue 16/26 is not on the Assembly's site; the act is read from the gazette's pages that the institute posts;
  - "cut": words of another act that the layout runs into this one, from the first words to the last; "lists": items '1.) … 2.) …'
    printed in one line, each put on its own;
  - "annex": the ruled table of an act (the list of indications for rehabilitation, 4/24), read from its ruling lines
    (tk_standards_reader.py): one paragraph per row, with the row's conditions for renewal ('O.R.').
"""
import argparse
import json
import re
import sys
import unicodedata
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import tk_education as tk  # noqa: E402
import tk_school_staff as staff  # noqa: E402
import tk_standards_reader as tables  # noqa: E402

DATA = json.loads((HERE / "tk_health_insurance_bylaws_acts.json").read_text(encoding="utf8"))
ACTS = DATA["acts"]
# glyph number -> letter in the Latin fonts of 1/17 and 4/16
LATIN_GLYPHS = {181: "‘", 182: "’", 191: "fi", 226: "Š", 227: "š", 228: "Ž", 229: "ž", 251: "Ć", 252: "ć", 253: "Č", 254: "č",
                255: "đ", 264: "Đ"}


def annex(act: dict, folder: Path, offline: bool) -> list[dict]:
    """The entry of the act's table: a paragraph per group title and per numbered row; a renewal row goes to the row before it."""
    if "annex" not in act:
        return []
    table = act["annex"]
    first, last = table["pages"]
    items = tables.read(staff.fetch(table["issue"], folder, offline), first, last)
    start = next(i for i, item in enumerate(items) if item.text == table["title"])
    paragraphs: list[str] = []
    for item in items[start + 1:]:
        if not item.row:
            raise SystemExit(f"{table['issue']}: a line outside the table: {item.text!r}")
        text = unicodedata.normalize("NFC", item.text)
        if re.match(r"O\.R\.?:", text):
            paragraphs[-1] += "\n" + text
        else:
            paragraphs.append(text)
    return [{"article": "Prilog", "heading": table["title"], "paragraphs": paragraphs}]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the issues in each act's raw/ folder")
    parser.add_argument("--only", choices=sorted(ACTS), help="one act")
    args = parser.parse_args()
    tk.GLYPHS.update(LATIN_GLYPHS)
    staff.READ, staff.RECIPE, staff.ISSUE, staff.ISSUES = "2027-01-02", Path(__file__).name, "MH-3401", DATA["issues"]
    for slug in ([args.only] if args.only else ACTS):
        act = ACTS[slug]
        if "institute" in act:
            staff.ISSUES["16/26"] = DATA["institute"][act["institute"]]
        staff.build(slug, act, args.offline, annex)
    return 0


if __name__ == "__main__":
    sys.exit(main())
