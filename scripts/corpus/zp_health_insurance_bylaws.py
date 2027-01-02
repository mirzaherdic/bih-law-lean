#!/usr/bin/env python3
"""Ingests the bylaws of Županija Posavska on health insurance (MH-3397).

  python3 scripts/corpus/zp_health_insurance_bylaws.py [--only SLUG] [--dump [NUMBER]]

Source, reading and options as in zp_social_bylaws.py, whose code runs here on the acts of
zp_health_insurance_bylaws_acts.py with the notes of zp_health_insurance_bylaws_notes.py. Added here: division titles in
small letters, the institute's signature, and the price list of 47 pages printed after the decision on co-payment (3/19),
read by position with zp_price_list.py and entered as "Cjenik", one paragraph per row. Forms are not read.
"""
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import pdf_text  # noqa: E402
import usk_education as usk  # noqa: E402
import zp_civil_service as zps  # noqa: E402
import zp_education as zp  # noqa: E402
import zp_price_list  # noqa: E402
import zp_social_bylaws as base  # noqa: E402
from zp_health_insurance_bylaws_acts import ACTS, FIXES, ISSUES  # noqa: E402
from zp_health_insurance_bylaws_notes import NOTES  # noqa: E402

PRICED = "odluka-o-sudjelovanju-osiguranih-osoba-u-troskovima-zdravstvene-zastite-na-prostoru-zupanije-posavske"
PRICE_PAGES = (33, 79)
PRICE_HEADER = "Šifra | Naziv zdravstvene usluge | Broj bodova | Cijena | Participacija"
# the lines of each name on page 47, whose names stand as close to the next row as to their own lines
SIZES = {47: [2, 3, 1, 2, 2, 3, 4, 2, 3, 3, 4, 3, 3, 3, 1, 5, 4, 1, 3, 4, 5]}


def price_rows(raw: bytes) -> list[str]:
    first, last = PRICE_PAGES
    table = str.maketrans(*zp.WRONG)
    out = []
    for number, (_, _, page) in enumerate(pdf_text.page_lines(zps.pages_of(raw, first, last), skip_white=True), first):
        lines = [(line.y, line.x0, " ".join(line.text.translate(table).split())) for line in page if "NARODNE NOVINE" not in line.text]
        if number == first:          # the title and the header of the table
            start = next(i for i, line in enumerate(lines) if line[2].startswith("1 PRIMARNA"))
            head = sorted(word for line in lines[:start] for word in line[2].split())
            if head != sorted(("CJENIK ZDRAVSTVENIH USLUGA " + PRICE_HEADER.replace(" | ", " ")).split()):
                raise SystemExit(f"header of the price list: {head}")
            lines = lines[start:]
        rows = zp_price_list.rows(lines, 125.0, 350.0, SIZES.get(number))
        if sorted(w for line in lines for w in line[2].replace("-", " ").split()) != sorted(
                w for row in rows for cell in row for w in cell.replace("-", " ").split()):
            raise SystemExit(f"page {number}: the rows do not hold its words")
        for row in rows:
            if row[0] == "209225":      # printed without points: 'BIOPSIJA CERVIKSA 0,00 0,00'
                row = [row[0], row[1].removesuffix(" 0,00 0,00"), "–", "0,00", "0,00"]
            if len(row) not in (2, 5):
                raise SystemExit(f"page {number}: {row}")
            out.append(" | ".join(row))
    return out


def check_inserted(edits: list[dict], texts: dict[str, str]) -> None:
    """usk_education.check_inserted, blind to the bars between the cells of a table row."""
    plain = [{k: v.replace(" | ", " ") if k in ("old", "new", "text") else v for k, v in edit.items()} for edit in edits]
    usk_check(plain, texts)


usk_check = usk.check_inserted


def main() -> int:
    base.ACTS, base.FIXES, base.ISSUES, base.NOTES = ACTS, FIXES, ISSUES, NOTES
    base.HEADS = ("pravi", "odluk", "izmje", "dopun")
    base.SIGNATURE = re.compile(r"^(?:Bosna i Hercegovina|Zavod zdravstvenog osiguranja)$", re.I)
    base.DIVISION = re.compile(base.DIVISION.pattern + r"|^[IVX]+\. [A-ZČĆŽŠĐ][a-zčćžšđ]+ ")
    base.usk.check_inserted = check_inserted
    if "--dump" not in sys.argv:
        ACTS[PRICED]["annexes"] = [{"article": "Cjenik", "part": "", "heading": "CJENIK ZDRAVSTVENIH USLUGA",
                                    "paragraphs": [PRICE_HEADER, *price_rows(base.read_issue(PRICED, "3/19"))]}]
    return base.main()


if __name__ == "__main__":
    sys.exit(main())
