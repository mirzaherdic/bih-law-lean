#!/usr/bin/env python3
"""Ingests the FBiH Zakon o državljanstvu Federacije Bosne i Hercegovine (Službene novine FBiH 34/16; MH-517).

  python3 scripts/corpus/fbih_citizenship.py [--offline]

The text is the Government of FBiH's old register of laws (fbih_register.py), its Bosnian copy of the law as published
(fbihvlada.gov.ba/bosanski/zakoni/2016/zakoni/10.html), not a gazette page. The build is procurement.py's (build_act):
the page is cut between "start" and "end_line", its broken lines joined (fbih_register.unwrap), split into articles and
repaired by "fix". No amending act was found, so none is applied. Python 3 standard library only.
"""
import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import procurement  # noqa: E402
from property import rejoin  # noqa: E402

FBIH_REGISTER = "https://fbihvlada.gov.ba/bosanski/zakoni/"

NOTES = [
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 34/16; in force on the day after "
    "publication (čl. 51). On its entry into force the Zakon o državljanstvu Federacije Bosne i Hercegovine, Službene "
    "novine Federacije BiH 43/01, 22/09, 61/09 and 65/11, stopped applying (čl. 50); applications filed before then and "
    "not decided are finished under whichever law is more favourable to the party (čl. 49). It governs the conditions "
    "for acquiring and losing the citizenship of the Federation, in line with the Constitutions of BiH and of the "
    "Federation and the Zakon o državljanstvu BiH, and other questions of the Federation's citizenship (čl. 1).",
    "Text: the Government of FBiH's old register of laws (fbihvlada.gov.ba/bosanski/zakoni/2016/zakoni/10.html, "
    "Bosnian; scripts/corpus/fbih_register.py), its copy of the law as published, not a gazette page. The Croatian page "
    "(10h.html) was not used. Not consolidated: no amending act found (below).",
    "The act lists of Službene novine FBiH 2016–2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih --match "
    "DRZAVLJANSTV, read 2026-12-17, MH-517) list the Ukaz proclaiming this law (34/16, 4. 5. 2016) and no act amending "
    "it; the other entries are the Federal Ministry's Pravilnik o postupku, dokaznim sredstvima i načinu upisa "
    "državljanstva Federacije Bosne i Hercegovine u matičnu knjigu rođenih i matičnu knjigu državljana (85/16; "
    "amended 38/22, 26/25; adopted under čl. 48, not ingested), its Rješenje on an expert body for the forms (37/16) and "
    "the Government's yearly decisions on the price of registry books and certificates. Issues whose page lists no act "
    "and whose PDF was not conclusive are not covered: 2018/090, 2019/059, 061, 2022/004, 005. The Government's old "
    "register lists the law only under 2016 (2001: the law 43/01; 2009: 22/09; none in 2017–2018), and its newer yearly "
    "registers 2019–2026 list no law on citizenship.",
    "Kept as published: 'na teritoriju Federacije' (čl. 5 st. 1 tač. b); 'dijeteta' (čl. 5 st. 1 tač. f); čl. 8 st. 1 "
    "tač. f ends with a full stop and a second sentence ('Odricanje ili prestanak …;'), kept in the item; 'Ovog zakona' "
    "and 'Stav (1)' with capitals (čl. 13, 14 st. 1, 29 st. 1); 'umatičnu' (čl. 32 st. 2); čl. 33 has no numbered "
    "paragraphs but its tač. c cites 'tački a) ovog stava'; 'diplomatskokonzularnog' (čl. 34 st. 4).",
]


def fix(act: dict, articles: list[dict]) -> list[str]:
    """čl. 27 st. 1: the page breaks the line before "4. tačka f)", which reads as an item "4."; joined back."""
    a = next(a for a in articles if a["article"] == "čl. 27")
    old = "predviđenog članom\n4. tačka f) ovog zakona"
    if a["paragraphs"][0].count(old) != 1:
        raise SystemExit(f"{act['slug']}: čl. 27 st. 1 has no {old!r}")
    a["paragraphs"][0] = a["paragraphs"][0].replace(old, old.replace("\n", " "))
    notes = rejoin(act, articles)
    for ident in ("čl. 28", "čl. 34"):   # a title over three lines of the page: read as a paragraph, then joined
        b = next(b for b in articles if b["article"] == ident)
        first = b["paragraphs"][0]
        if b.get("heading") or not (first.startswith("(") and first.endswith(")")):
            raise SystemExit(f"{act['slug']}: {ident} does not open with a title in parentheses: {first[:60]!r}")
        b["heading"] = b["paragraphs"].pop(0)
        b_keys = list(b)   # keep the key order of the other articles: article, part, heading, paragraphs
        order = ["article", "part", "section", "heading", "paragraphs"]
        b.update({k: b.pop(k) for k in sorted(b_keys, key=order.index)})
    notes.append("čl. 28 and čl. 34: the page prints the title over three lines, which the splitter read as the first "
                 "paragraph; after the lines were joined it is the article's heading.")
    return notes + [
        "čl. 27 st. 1: the page breaks the line before '4. tačka f) ovog zakona', which the splitter read as a list "
        "item '4.'; joined to the line above with a space."]


ACT = {
    "jurisdiction": "fbih",
    "slug": "zakon-o-drzavljanstvu-federacije-bosne-i-hercegovine",
    "title": "Zakon o državljanstvu Federacije Bosne i Hercegovine",
    "gazette": "Službene novine Federacije BiH 34/16",
    "url": FBIH_REGISTER + "2016/zakoni/10.html",
    "published": {"issue": "34/16", "date": "2016-05-04",
                  "source": "act list of Službene novine FBiH 34/16 on sluzbenilist.ba (gazette_toc.py, MH-517)"},
    "reader": "fbih_register",
    "start": "I. OSNOVNE ODREDBE",
    "end_line": "Predsjedavajuća",
    "fix": fix,
    "amendments": [],
    "also": [FBIH_REGISTER + "2016/zakoni/10h.html"],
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
