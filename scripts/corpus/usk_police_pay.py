#!/usr/bin/env python3
"""Ingests the pay acts of the Unsko-sanski kanton police of 2024 (MH-1817) from Službeni glasnik USK 13/24.

  python3 scripts/corpus/usk_police_pay.py [--offline] [--only SLUG]

  * the Government's Odluka o utvrđivanju platnih razreda i koeficijenata činova za policijske službenike (item 489),
    a decision in points I to IV, stored as "čl. I" … "čl. IV" (as the other decisions in points, corpus/README.md);
  * the Kolektivni ugovor between the Government and the two police unions (item 502), 73 articles.

Source and reading as in usk_education.py, whose functions this recipe uses (the whole issue from
www.sluzbeniglasnikusk.com, glyphs filled in white left out, lines rejoined at column and page ends, the act cut from
its title to the signature). --offline uses the issue already in each act's raw/ folder.
"""
import argparse
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import usk_education as usk  # noqa: E402

DECISION = "odluka-o-utvrdjivanju-platnih-razreda-i-koeficijenata-cinova-za-policijske-sluzbenike"
AGREEMENT = "kolektivni-ugovor-izmedju-vlade-unsko-sanskog-kantona-i-sindikata-policije"
SOURCE_NOTE = (
    "Source: the whole issue of Službeni glasnik Unsko-sanskog kantona (Izdanje na bosanskom jeziku) in the gazette archive "
    "www.sluzbeniglasnikusk.com (file 662f479882721_13.pdf, id 651), read from the copy downloaded for MH-150 in December "
    "2026 (sha256 f708a77f1772e6ec34f4c8fb146beaf03e584560fd83dd01c53183c45d0ec63a). On 2026-12-25 the site answered every "
    "request with a bot check ('One moment, please…'), which was not circumvented, so the file was not downloaded again.")
AMENDMENT_CHECK = (
    "Amendment check (2026-12-25, MH-1817): the text of every issue in the archive with a text layer to 28/26 (29. 11. 2026; "
    "ids 1 to 738) was searched for amendments, annexes, corrections and the end of the act: none found. Issues after 28/26 "
    "could not be looked for (the bot check).")
ISSUE = {"number": "13/24", "date": "2024-04-26", "file": "662f479882721_13.pdf", "id": 651,
         "masthead": "Petak, 26. aprila 2024."}

# The table of point II, one row per line as the page prints it; the text layer runs the cells of several rows together.
TABLE = [("PLATNI RAZRED", "ČIN", "KOEFICIJENT"),
         ("I", "Generalni inspektor policije", "6,95"), ("II", "Glavni inspektor", "5,90"),
         ("III", "Samostalni inspektor", "4,90"), ("IV", "Viši inspektor", "4,30"), ("V", "Inspektor", "4,00"),
         ("VI", "Mlađi inspektor", "3,60"), ("VII", "Stariji narednik", "3,30"), ("VIII", "Narednik", "3,10"),
         ("IX", "Stariji policajac", "2,90"), ("X", "Policajac", "2,70")]
# The table of čl. 16 st. (2), likewise.
LEAVE = [("Godine staža osiguranja", "Radni dani"),
         ("Od 6 mjeseci do 2 godine", "22"), ("Od 3 do 5 godina", "24"), ("Od 6 do 8 godina", "26"),
         ("Od 9 do 11 godina", "28"), ("Od 12 do 14 godina", "30"), ("Od 15 do 17 godina", "32"),
         ("Od 18 do 20 godina", "33"), ("Od 21 do 23 godina", "34"), ("Od 24 do 26 godina", "35"),
         ("Od 27 godina i više", "36")]


def decision_points(lines: list[str]) -> list[dict]:
    """The decision's points as articles. The table's cells must be the words of TABLE in order: nothing is supplied."""
    m = re.search(r" I (Ovom Odlukom .+?) II (Koeficijent .+? slijedi:) (.+) III (Stupanjem .+?) IV (Ova Odluka .+)$",
                  " ".join(lines))
    if not m:
        raise SystemExit("the decision's points are not where the recipe expects them")
    if m.group(3).split() != " ".join(" ".join(row) for row in TABLE).split():
        raise SystemExit(f"the table of point II reads otherwise: {m.group(3)!r}")
    table = "\n".join(" | ".join(row) for row in TABLE)
    return [{"article": f"čl. {n}", "paragraphs": [p]} for n, p in
            (("I", m.group(1)), ("II", m.group(2) + "\n" + table), ("III", m.group(4)), ("IV", m.group(5)))]


def agreement_articles(lines: list[str]) -> list[dict]:
    """The agreement's articles, with the rows of the table of čl. 16 st. (2) one per line, cells joined by " | "."""
    articles = usk.unmask(usk.split_articles(usk.mask(lines)))
    paragraphs = next(a for a in articles if a["article"] == "čl. 16")["paragraphs"]
    lead, _, table = paragraphs[1].partition("\n")
    if table.split() != " ".join(" ".join(row) for row in LEAVE).split():
        raise SystemExit(f"the table of čl. 16 st. (2) reads otherwise: {table!r}")
    paragraphs[1] = "\n".join([lead] + [" | ".join(row) for row in LEAVE])
    return articles


ACTS = {
    DECISION: {
        "title": "Odluka o utvrđivanju platnih razreda i koeficijenata činova za policijske službenike u Upravi policije "
                 "Ministarstva unutrašnjih poslova",
        "rank": "bylaw", "issue": ISSUE, "number": "489.", "start": "O D L U K U", "amendments": [], "monks": [],
        "hyphens_read": "13/24", "split": decision_points, "expected": 4,
    },
    AGREEMENT: {
        "title": "Kolektivni ugovor između Vlade Unsko-sanskog kantona, Sindikata policije Unsko-sanskog kantona i "
                 "Sindikata policijskih službenika Ministarstva unutrašnjih poslova Unsko-sanskog kantona",
        "rank": "bylaw", "issue": ISSUE, "number": "502.", "start": "KOLEKTIVNI UGOVOR IZMEĐU", "end": "Za Sindikat policije USK-a",
        "amendments": [], "monks": [], "hyphens_read": "13/24",
        "split": agreement_articles,
        "expected": 73,
    },
}

NOTES: dict[str, list[str]] = {
    DECISION: [
        "Original text, the current version: Službeni glasnik USK 13/24 (26 April 2024, item 489), adopted by the Government of the "
        "canton at its 35th session on 22. 3. 2024 (Broj 03-02-51-425/2024) under čl. 16 of the Zakon o Vladi USK (5/08) and "
        "čl. 95 of the Zakon o policijskim službenicima USK. In force on the day it was adopted, applied from 1. 4. 2024 "
        "(point IV); point III ended the decision on pay grades, coefficients and the base of 4/14, 14/14 and 15/15 (not "
        "ingested). The base is no longer in the decision: it is agreed each year with the unions (13/24 and later issues, "
        "corpus/sources/canton-unsko-sanski.md, MH-1817).",
        SOURCE_NOTE,
        AMENDMENT_CHECK,
        "The decision has points, stored as 'čl. I' to 'čl. IV'. The rows of the table of point II are written one per line, cells "
        "joined by ' | '; the text layer runs them together, and the recipe checks that the words are the same. The list of "
        "rejoined lines below therefore names point numbers and table cells, which the recipe separates again.",
    ],
    AGREEMENT: [
        "Collective agreement, not a law or a bylaw: recorded with rank 'bylaw' because the schema has no rank for it. It is "
        "concluded under čl. 137 st. (2) and 138 st. (2) of the FBiH Zakon o radu by the Government of the canton, as employer, and "
        "the two representative police unions, and must accord with 'zakonom i drugim propisima' (Zakon o radu čl. 141 st. 1), so "
        "it stands below a law. Between the agreement, the Zakon o radu and the canton's Zakon o policijskim službenicima, čl. 97 "
        "st. (2) of that law itself applies the right most favourable to the police officer.",
        "Original text: Službeni glasnik USK 13/24 (26 April 2024, item 502), signed on 2. 4. 2024 (Broj S-100/2024, "
        "03-11-4584-1/24 and SPS-31/24) with the Government's consent of 1. 4. 2024 (item 496 of the same issue); in force from the day of "
        "signature for three years (čl. 73), so to 2. 4. 2027, and then applied at most three months longer (čl. 70). The "
        "agreement before it is in 28/20 (not ingested).",
        SOURCE_NOTE,
        AMENDMENT_CHECK + " The Government appointed a team to negotiate an annex to the agreement (30/25, 24. 12. 2025, item "
        "1756); no annex is published to 28/26.",
        "Kept as printed: čl. 14 numbers two paragraphs '(2)'; čl. 53 st. (4) 'iz stava 5.' (the arbitrators are in st. (2)); "
        "'edukacijma' and 'prekovremni' (čl. 15), 'kilometra' (čl. 41), 'jednicama' (čl. 49), 'ugovorene strane' (čl. 53), "
        "'incijativu' (čl. 69, 72); čl. 45 st. (6) ends without a full stop; čl. 9 tač. d) cites the police officials law without 8/24, "
        "in force since 16. 3. 2024. The rows of the table of čl. 16 st. (2) are written one per line, cells joined by ' | '; "
        "the recipe checks that the words are the same.",
        "References that no longer have their object: čl. 52 and 53 send conciliation and arbitration to the Zakon o radu, whose "
        "articles on them ceased with the Zakon o mirnom rješavanju radnih sporova 49/21 (corpus/notes/canton-sarajevo.md).",
    ],
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in each act's raw/ folder")
    parser.add_argument("--only", choices=sorted(ACTS), help="build one act")
    args = parser.parse_args()
    usk.ACTS.update(ACTS)
    usk.NOTES.update(NOTES)
    status = 0
    for slug in ACTS:
        if not args.only or slug == args.only:
            status = usk.build(slug, args.offline, False) or status
    return status


if __name__ == "__main__":
    sys.exit(main())
