#!/usr/bin/env python3
"""Ingests the FBiH Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine (MH-513, gap found in MH-499).

  python3 scripts/corpus/fbih_administration.py [--offline]

The Zakon o unutrašnjim poslovima FBiH 81/14 bases the relations of the federal and cantonal internal affairs bodies on
its čl. 83 to 86 (81/14 čl. 65, 67). Text: the Government of FBiH's old register of laws links the law of Službene
novine FBiH 35/05 only as a PDF (fbih_register.py list 2005: /bosanski/zakoni/2005/zakoni/26bos.pdf, Bosnian; 26hrv.pdf,
Croatian, not used). The PDF has a text layer whose lines are paragraphs, list items and titles, except for eleven
lines broken inside a sentence and one section title printed on two lines ("JOINS"), which are joined back before the
split. Paragraphs are not numbered ("line_paragraphs": each line that is not a list item "1)", "a)" is a paragraph).

The build is procurement.py's (build_act): the lines are cut between "start" and "end_line", split into articles and
written with meta.json. No amending act was found (corpus/sources/fbih.md, MH-513). Python 3 standard library only.
"""
import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

FBIH_REGISTER = "https://fbihvlada.gov.ba/bosanski/zakoni/"

# The first words of each line the PDF breaks inside a sentence (or a section title); the next line continues it.
JOINS = [
    "Ovim Zakonom uređuje se organizacija",                          # čl. 1: "(u daljnjem tekstu:" / "Federacija)"
    "Organi uprave dužni su u svom radu osigurati",                  # čl. 3 st. 1: "u Ustavu" / "Federacije …"
    "Na pravna lica sa javnim ovlaštenjima, u odnosu na vršenje",   # čl. 27 st. 1
    "Federalnim zakonom iz člana 36. ovog Zakona mogu se osnivati",  # čl. 40 st. 2: "… te" / "organizacije."
    "Poslove osnovne djelatnosti vrše rukovodeći",                   # čl. 71 st. 3
    "Vlada Federacije odmah će obavijestiti vladu kantona",          # čl. 85 st. 3: "… ili" / "gradski organ uprave."
    "Raspravu o odgovornosti kantonalnog",                           # čl. 93 st. 3: "tač. od 2. do" / "4. stav 1."
    "Organi uprave obavezni su omogućiti ombudsmenima",              # čl. 100 st. 1
    "Organi uprave i upravne organizacije na svim nivoima vlasti u Federaciji dužni su ostvarivati odgovarajuću saradnju",  # čl. 105 st. 1
    "Inspektor može biti osoba koja ima završenu",                   # čl. 118 st. 2
    "Federalni upravni inspektor dužan je primjerak zapisnika",      # čl. 140 st. 1
    "2. Odnosi federalnih organa uprave i kantonalnih,",             # section title over čl. 83–86, on two lines
]

NOTES = [
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 35/05; in force on the eighth day "
    "after publication (čl. 156). On its entry into force the Zakon o upravi u Federaciji Bosne i Hercegovine, Službene "
    "novine Federacije BiH 28/97 and 26/02, stopped applying (čl. 155). It governs the organisation and working of the "
    "administrative bodies of the Federation, the cantons, cities and municipalities: their tasks, establishment, "
    "management, acts, relations among themselves (federal–cantonal relations in čl. 83 to 86) and with the executive "
    "and legislative authorities, ombudsmen and legal persons, their funds, inspection and administrative inspection "
    "(čl. 1).",
    "Text: the Government of FBiH's old register of laws, which links the law only as a PDF "
    "(fbihvlada.gov.ba/bosanski/zakoni/2005/zakoni/26bos.pdf, Bosnian; scripts/corpus/fbih_administration.py), its copy "
    "of the law as published, not a gazette page; the Croatian PDF (26hrv.pdf) was not used. Not consolidated: no "
    "amending act found (corpus/sources/fbih.md, MH-513).",
    "The act lists of Službene novine FBiH 2005–2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih --match "
    "'ORGANIZACIJI ORGANA UPRAVE' --match 'ORGANIZACIJI UPRAVE' --match 'ORGANA UPRAVE U FEDERACIJI' --match 'ZAKON O "
    "UPRAVI', read 2026-12-17, MH-513) list the law (35/05, 20. 6. 2005) and two rulebooks of the Federal Ministry of "
    "Justice on the inspector's identity card (Pravilnik o obliku i sadržaju iskaznice inspektora organa uprave u FBiH, "
    "73/06 and 15/08), not ingested; no amending act. Issues whose page lists no act and whose PDF was not conclusive are "
    "not covered: 2012/072, 2018/090, 2019/059, 061, 2022/004, 005. The Government's old register (2005–2018, "
    "fbih_register.py list) and its newer yearly registers (2019–2022, 2024; the 2023, 2025 and 2026 pages did not load) "
    "list no amending act.",
    "Constitutional Court of FBiH (MH-1152; the Court's pages in the Internet Archive's copies, read 2026-12-24): "
    "U-12/22 of 12. 10. 2022 (pid=768) found that čl. 49 st. 4 and čl. 52 st. 1 tač. 3 do not breach the right of "
    "nine Sarajevo municipalities to local self-government; no provision changed.",
    "Paragraphs are not numbered; the act cites them by position ('stava 1. ovog člana'), so 'st. P' is the P-th "
    "paragraph.",
    "Kept as published: čl. 34 st. 2 'u općini i gradu - općinama sa najmanje 50.000 stanovnika'; čl. 62 st. 3 ends with "
    "two full stops ('organizacija..'); čl. 76 st. 1 cites 'stava 1. člana 74.' for the evidence civil servants must "
    "obtain ex officio, which čl. 77 st. 1 states (čl. 74 st. 1 does not); čl. 93 st. 3 cites the bodies 'iz tač. od 2. "
    "do 4. stav 1. ovog člana', whose list is in st. 2 (st. 1 has no items); čl. 116 and čl. 133 st. 3 end without a "
    "full stop; čl. 134 st. 1 'iz stava 2. član 133.'.",
]


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The PDF's text lines, with the lines it breaks inside a sentence joined back (JOINS), and a note on them."""
    lines = labour_bylaws.text_lines(act, labour_bylaws.source(act, offline))
    joined = []
    for first in JOINS:
        hits = [i for i, line in enumerate(lines[:-1]) if line.startswith(first)]
        if len(hits) != 1:
            raise SystemExit(f"{act['slug']}: join {first!r} matches {len(hits)} lines")
        i = hits[0]
        joined.append(f"{lines[i][-25:]!r} + {lines[i + 1][:25]!r}")
        lines[i:i + 2] = [lines[i] + " " + lines[i + 1]]
    return lines, [f"Lines the PDF breaks inside a sentence or a title joined with a space ({len(joined)}×): "
                   + "; ".join(joined) + "."]


ACT = {
    "jurisdiction": "fbih",
    "slug": "zakon-o-organizaciji-organa-uprave-u-federaciji-bosne-i-hercegovine",
    "title": "Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine",
    "gazette": "Službene novine Federacije BiH 35/05",
    "url": FBIH_REGISTER + "2005/zakoni/26bos.pdf",
    "also": [FBIH_REGISTER + "2005/zakoni/26hrv.pdf"],
    "published": {"issue": "35/05", "date": "2005-06-20",
                  "source": "act list of Službene novine FBiH 35/05 on sluzbenilist.ba (gazette_toc.py, MH-513)"},
    "read": read,
    "start": "I. OSNOVNE ODREDBE",
    "end_line": "PREDSJEDAVAJUĆI PREDSJEDAVAJUĆI",
    "layout": {"line_paragraphs": True},
    "amendments": [],
    "notes": NOTES,
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the original in raw/ instead of downloading")
    args = parser.parse_args()
    procurement.build_act(ACT, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
