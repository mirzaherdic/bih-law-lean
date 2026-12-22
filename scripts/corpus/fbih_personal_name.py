#!/usr/bin/env python3
"""Ingests the FBiH Zakon o ličnom imenu (Službene novine FBiH 7/12; MH-870).

  python3 scripts/corpus/fbih_personal_name.py [--offline]

The text is the Government of FBiH's old register of laws (fbih_register.py), its Bosnian copy of the law as published
(fbihvlada.gov.ba/bosanski/zakoni/2012/zakoni/5.html), not a gazette page. The build is procurement.py's (build_act).
No amending act was found, so none is applied. Python 3 standard library only.
"""
import argparse
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import procurement  # noqa: E402

REGISTER = "https://fbihvlada.gov.ba/bosanski/zakoni/2012/zakoni/"

NOTES = [
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 7/12; in force on the eighth day "
    "after publication (čl. 25). On its entry into force the Zakon o ličnom imenu, Službeni list SRBiH 35/71, 38/86, "
    "37/88, 33/90 and 47/90, stopped applying in the Federation (čl. 24); procedures begun under it and not finally "
    "decided are finished under this law (čl. 23).",
    "Text: the Government of FBiH's old register of laws (fbihvlada.gov.ba/bosanski/zakoni/2012/zakoni/5.html, "
    "Bosnian; scripts/corpus/fbih_register.py), its copy of the law as published, not a gazette page. The Croatian page "
    "(5hrv.html) was not used. Not consolidated: no amending act found (below).",
    "The act lists of Službene novine FBiH 2011–2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih --match "
    "\"LI.NOM IMENU\" and the like, read 2026-12-22, MH-870) list the Ukaz proclaiming this law (7/12, 25. 1. 2012) and "
    "no act amending it. Issues whose page lists no act and whose PDF was not conclusive are not covered: 2012/072, "
    "2018/090, 2019/059, 061, 2022/004, 005.",
    "The paragraphs are printed without numbers and are cited by position, as the law itself does ('iz stava 1. ovog "
    "člana'). Only one of its titles is numbered ('III. KORIŠTENJE LIČNOG IMENA U PRAVNOM SAOBRAĆAJU').",
    "Kept as published: 'idenifikacionim' (čl. 6 st. 2), 'tužilaštava' (čl. 16 st. 2), 'prosebnim' (čl. 17 st. 1), "
    "'inspekciji nadzor' (čl. 19). čl. 20 tač. 2 fines missing the 15-day time limit of 'član 6. stav 4.', but čl. 6 "
    "st. 4 gives the guardianship authority the power to choose the name and st. 6 sets the time limit.",
]


def fix(act: dict, articles: list[dict]) -> list[str]:
    """Joins the line the page breaks in čl. 22 and gives čl. 1–3 their title, which the splitter takes for the act's."""
    last = articles[21]["paragraphs"]
    if len(last) != 2 or last[1] != "3.)." or not last[0].endswith("(član 17. stav"):
        raise SystemExit(f"{act['slug']}: čl. 22 is not broken as expected")
    last[0] += " " + last.pop()
    for a in articles[:3]:
        a_paragraphs = a.pop("paragraphs")
        a.update(part="OSNOVNE ODREDBE", paragraphs=a_paragraphs)
    return ["čl. 22 tač. 2: the line the page breaks before '3.).' joined. The title 'OSNOVNE ODREDBE' over čl. 1 is "
            "recorded as the part of čl. 1–3."]


ACT = {
    "jurisdiction": "fbih",
    "slug": "zakon-o-licnom-imenu",
    "title": "Zakon o ličnom imenu",
    "gazette": "Službene novine Federacije BiH 7/12",
    "url": REGISTER + "5.html",
    "published": {"issue": "7/12", "date": "2012-01-25",
                  "source": "act list of Službene novine FBiH 7/12 on sluzbenilist.ba (gazette_toc.py, MH-870)"},
    "reader": "fbih_register",
    "start": "OSNOVNE ODREDBE",
    "end_line": "Predsjedavajuća",
    "layout": {"line_paragraphs": True},
    "fix": fix,
    "amendments": [],
    "also": [REGISTER + "5hrv.html"],
    "notes": NOTES,
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the original in raw/ instead of downloading")
    args = parser.parse_args()
    procurement.build_act(ACT, args.offline)
    path = procurement.folder(ACT) / "meta.json"
    meta = json.loads(path.read_text(encoding="utf8"))
    meta["paragraphs_by_position"] = True
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=1) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
