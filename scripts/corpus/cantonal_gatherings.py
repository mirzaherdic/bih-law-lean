#!/usr/bin/env python3
"""Ingests the laws on public gatherings and public events of three cantons (MH-1977).

  python3 scripts/corpus/cantonal_gatherings.py [--offline] [--only KEY] [--dump]

  * ug  Unsko-sanski: Zakon o slobodi mirnog okupljanja, 4/24
  * up  Unsko-sanski: Zakon o javnim priredbama Unsko-sanskog kantona, 4/24
  * zg  Zeničko-dobojski: Zakon o mirnom okupljanju, 18/23
  * zp  Zeničko-dobojski: Zakon o javnim priredbama, 18/23
  * tg  Tuzlanski: Zakon o javnom okupljanju, 1/12, with 11/15

The issues are read, cut and written by cantonal_weapons_order.py (same gazettes and layouts); this file only adds its
issues, acts and notes (cantonal_gatherings_notes.py). 11/15 is applied by amend.py from
amendments/canton-tuzlanski-zakon-o-javnom-okupljanju.json.
Sources: corpus/sources/<canton>.md and several.md, "laws on public gatherings (MH-1977)".
"""
import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import cantonal_gatherings_notes as notes  # noqa: E402
import cantonal_weapons_order as cwo  # noqa: E402

USK, ZDK, TK = cwo.USK, cwo.ZDK, cwo.TK
MUP = cwo.tki.MUP + "Zakon-o-javnom-okupljanju-TK/"

cwo.ISSUES |= {
    (USK, "4/24"): cwo.usk.GAZETTE + "do.php?form=download&id=642",
    (ZDK, "18/23"): 7717,
    (TK, "1/12"): MUP + "1 12 Zakon o javnom okupljanju TK.pdf",
    (TK, "11/15"): MUP + "11 15 Zakon o javnom okupljanju TK.pdf",
}
USK_DATE = ("2024-02-12", "Ponedjeljak, 12. februara 2024. … Godina XXVIII – Broj 4")
ZDK_DATE = ("2023-12-12", "Godina XXVIII - Broj 18 ZENICA, utorak, 12.12.2023.god.")
cwo.PUBLISHED |= {
    "ug": USK_DATE, "up": USK_DATE, "zg": ZDK_DATE, "zp": ZDK_DATE,
    "tg": ("2012-02-17", "GODINA 19 • TUZLA, PETAK, 17. VELJAČE 2012. GODINE • IZDANJE NA HRVATSKOM JEZIKU • BROJ 1"),
}
ACTS = {
    "ug": {"expected": 35, "canton": USK, "slug": "zakon-o-slobodi-mirnog-okupljanja",
           "title": "Zakon o slobodi mirnog okupljanja", "issue": "4/24", "item": "123.",
           "start": "ZAKON O SLOBODI MIRNOG", "amendments": []},
    "up": {"expected": 27, "canton": USK, "slug": "zakon-o-javnim-priredbama-unsko-sanskog-kantona",
           "title": "Zakon o javnim priredbama Unsko-sanskog kantona", "issue": "4/24", "item": "122.",
           "start": "ZAKON O JAVNIM PRIREDBAMA", "amendments": [],
           "continues": ["Zakona o osnovama sigurnosti prometa", "Zakona o javnom okupljanju"]},
    "zg": {"expected": 34, "canton": ZDK, "slug": "zakon-o-mirnom-okupljanju", "title": "Zakon o mirnom okupljanju",
           "issue": "18/23", "item": "628.", "start": "ZAKON", "amendments": [],
           "compounds": ("Zeničko-dobojskog", "kontakt-telefon")},
    "zp": {"expected": 22, "canton": ZDK, "slug": "zakon-o-javnim-priredbama", "title": "Zakon o javnim priredbama",
           "issue": "18/23", "item": "629.", "start": "Z A K O N", "amendments": [],
           "compounds": ("Zeničko-dobojskog",)},
    "tg": {"expected": 47, "canton": TK, "slug": "zakon-o-javnom-okupljanju", "title": "Zakon o javnom okupljanju",
           "issue": "1/12", "item": "1", "start": "Z A K O N", "amendments": [("11/15", "593")]},
}
# paragraph numbers misprinted so that the paragraph is read as a line of the one before: (article, as printed, as cited)
MARKERS = {"tg": ("čl. 3", "2) Prostor", "(2) Prostor"), "zp": ("čl. 14", "/2) Naredbu", "(2) Naredbu")}


def base_articles(act: dict, raw: bytes, read=cwo.base_articles) -> tuple[list[dict], dict]:
    """cantonal_weapons_order.base_articles, with the paragraph of MARKERS made an entry of its own."""
    articles, report = read(act, raw)
    for key, (ident, printed, cited) in MARKERS.items():
        if act is ACTS[key]:
            paragraphs = next(a for a in articles if a["article"] == ident)["paragraphs"]
            i = next(i for i, text in enumerate(paragraphs) if "\n" + printed in text)
            before, after = paragraphs[i].split("\n" + printed)
            paragraphs[i:i + 1] = [before, cited + after]
    return articles, report


cwo.base_articles = base_articles
cwo.ACTS |= ACTS
cwo.KEYS["g"] = "OKUPLJ"   # the word of the title that tells the amending law from the issue's other acts
cwo.notes.NOTES |= notes.NOTES


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--only", choices=ACTS)
    parser.add_argument("--dump", action="store_true")
    args = parser.parse_args()
    for key in [args.only] if args.only else ACTS:
        cwo.build(key, args.offline, args.dump)
    return 0


if __name__ == "__main__":
    sys.exit(main())
