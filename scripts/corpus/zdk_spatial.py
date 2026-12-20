#!/usr/bin/env python3
"""Ingests the spatial planning and construction law of Zeničko-dobojski kanton (roadmap phase 5; MH-181) from
Službene novine Zeničko-dobojskog kantona.

  python3 scripts/corpus/zdk_spatial.py [--offline]

  * Zakon o prostornom uređenju i građenju, 17/23 (item 592; 194 articles; čl. 193 repeals the Zakon o prostornom
    uređenju i građenju 1/14 and 4/16), with the Zakon o dopuni Zakona o prostornom uređenju i građenju 12/26 (item
    474: a new item h) in čl. 9 st. (2)) applied by amend.py
    (scripts/corpus/amendments/canton-zenicko-dobojski-zakon-o-prostornom-uredjenju-i-gradjenju.json). No consolidated
    text has been published.

The issues are read as zdk_education.py reads them (MH-175): the Bosnian edition's text layer, running headers
dropped, lines joined into paragraphs, each hyphen at a line end decided (kept for a compound, dropped for a word
division), the act cut from its title to the signature, split into articles, every word of the cut text checked to be
in the articles in order, and every text an edit inserts checked word for word against the amending act in its issue.
This recipe adds the issue and the act to zdk_education's tables.

--offline uses the issues already in the act's raw/ folder.
"""
import argparse
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import zdk_education as zdk  # noqa: E402

SLUG = "zakon-o-prostornom-uredjenju-i-gradjenju"

zdk.ISSUES.update({
    "17/23": (7715, "slzdk-17-2023-bs.pdf", "2023-11-17", "Godina XXVIII - Broj 17 ZENICA, petak, 17.11.2023.god."),
})
# the title as the issue prints it, over two lines ('ZAKON O PROSTORNOM UREĐENJU I' / 'GRAĐENJU')
zdk.TITLES = zdk.TITLES + ("ZAKON O PROSTORNOM UREĐENJU I",)

zdk.NOTES[SLUG] = [
    "Čl. 193 repeals the earlier Zakon o prostornom uređenju i građenju ('broj: 1/14 i 4/16'); čl. 191 st. (2) keeps "
    "the bylaws made under it in force until the new ones are made, where they do not contradict this law. The law "
    "enters into force on the eighth day after its publication (čl. 194): published 17. 11. 2023, in force 25. 11. "
    "2023. The amending law 12/26 (published 29. 5. 2026) enters into force on the eighth day after its publication "
    "(its čl. 2): 6. 6. 2026.",
    "12/26 čl. 1 adds item h) after item g) of čl. 9 st. (2) (building that may be permitted outside the bounds of "
    "building land: solar power plants on agricultural land of every class, on the conditions it states, for which no "
    "agricultural consent is obtained).",
]

zdk.CHECKS["spatial"] = (
    "Amendment check (2026-12-20): the Assembly's yearly chronological registers in Službene novine ZDK ('Hronološki "
    "registar', on zdk.ba for 1997–2025; those of 1997–2005, 2013 and 2014 have no text layer, 2006 is not posted) "
    "were searched for law titles with 'prostorn', 'građen', 'gradnj', 'građevin', 'urbanis', 'legaliz' and "
    "'izgrađen': they list this law (2023, item 11 of the Assembly's acts, 17/23 page 1201) and, earlier, the "
    "amending law 4/16 of the law it replaced ('ZAKON o izmjenama i dopuni Zakona o prostornom uređenju i građenju', "
    "register 2016) and amendments of the older Zakon o građenju (2009, 2011); no act amending 17/23 in 2023–2025. "
    "The text of every issue of 2023–2026 on the site (1/23 to 29/26, 100 issues, mid-December 2026) was searched "
    "for 'prostornom uređenju i građenju': it holds this law (17/23), the amending law 12/26 (item 474, 'ZAKON O "
    "DOPUNI ZAKONA O PROSTORNOM UREĐENJU I GRAĐENJU') and acts made under the law or citing it as 'broj: 17/23' "
    "(12/24, 26/24, 24/25, 12/26 item 475, 26/26); no other amending law, authentic interpretation or judgment. "
    "Not checked: issues after 29/26.")

zdk.ACTS[SLUG] = {
    "title": "Zakon o prostornom uređenju i građenju",
    "issue": "17/23", "item": "592.", "expected": 194,
    # line-end hyphens of compounds the act prints nowhere else inside a line (read on the page: adjective pairs,
    # as 'lovno-uzgojne' inside a line of čl. 18; 'vlasništvom-' at the end of a column of čl. 164, 'suvlasništvom'
    # at the top of the next)
    "compounds": ("Zeničko-dobojskog", "Zeničko-dobojskom", "arhitektonsko-tehničkim", "geodetsko-katastarskim",
                  "građevinsko-tehničke", "inženjersko-geoloških", "kulturno-historijskih", "lovno-privrednom",
                  "lovno-tehničke", "montažno-demontažne", "tehničko-tehnološkoj", "topografsko-kartografskim",
                  "vlasništvom-suvlasništvom", "šumsko-privrednom", "šumsko-razvojnim"),
    "divided": (),
    # some paragraph numbers ('(2)', '(10)', …: čl. 94, 112, 142, 172 and others) are set in a Symbol font whose
    # text layer gives the Private Use Area code points U+F028 '(', U+F029 ')', U+F030–U+F039 '0'–'9'
    "translate": ("".join(chr(0xF000 + ord(c)) for c in "()0123456789"), "()0123456789"),
    # a citation the layout broke before a paragraph number, which split_articles reads as a new line
    "rejoin": (("čl. 168", "član 73. stavovi", "(1) i (3))."),),
    "amendments": [("12/26", "474.")],
    "check": "spatial",
}


_split_headings = zdk.split_headings


def split_headings(articles: list[dict]) -> list[str]:
    """zdk_education.split_headings, except for an article whose text starts with a paragraph number: the penal
    provisions (čl. 168–186) print no title, and their first paragraph '(1) Novčanom kaznom …' is no heading."""
    numbered = [a for a in articles if "heading" not in a and a["paragraphs"]
                and re.match(r"^\(\d+\) ", a["paragraphs"][0])]
    for a in numbered:
        a["heading"] = None
    moved = _split_headings(articles)
    for a in numbered:
        del a["heading"]
    return moved


zdk.split_headings = split_headings


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    args = parser.parse_args()
    zdk.build(SLUG, args.offline)
    # the notes name the recipe that wrote the act
    meta_path = zdk.ROOT / "corpus" / zdk.JURISDICTION / SLUG / "meta.json"
    meta = json.loads(meta_path.read_text(encoding="utf8"))
    meta["notes"] = [n.replace("(scripts/corpus/zdk_education.py)",
                               "(scripts/corpus/zdk_spatial.py, reading the issue as scripts/corpus/zdk_education.py "
                               "does)")
                     .replace(" Issue 3/18 draws č, Č, ž, Ž and đ in some fonts as 'ĉ', 'Ĉ', 'ţ', 'Ţ' and 'Ċ'; corrected.",
                              " Some paragraph numbers ('(1)' to '(11)', in čl. 94, 112, 142, 172 and others) are set in "
                              "a Symbol font whose text layer gives Private Use Area code points (U+F028 '(', U+F029 "
                              "')', U+F030–U+F039 '0'–'9'); read as the characters they print.")
                     for n in meta["notes"]]
    meta_path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
