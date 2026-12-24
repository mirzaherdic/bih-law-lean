#!/usr/bin/env python3
"""Ingests the FBiH law on the election, end of term, recall and replacement of municipal mayors, 19/08 (MH-1386).

  python3 scripts/corpus/fbih_mayors.py [--offline]

The text is the Government of FBiH's old register of laws (fbih_register.py), its Bosnian copy of the law as published, not a
gazette page. The build is procurement.py's (build_act). Python 3 standard library only.
"""
import argparse
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import procurement  # noqa: E402

REGISTER = "https://fbihvlada.gov.ba/bosanski/zakoni/2008/zakoni/"

NOTES = [
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 19/08 (16. 4. 2008), in force on the day after "
    "publication (čl. 13 st. 1), that is 17. 4. 2008. It repealed the Zakon o direktnom izboru općinskog načelnika u Federaciji "
    "Bosne i Hercegovine, Službene novine Federacije BiH 20/04 (čl. 13 st. 2), which is not ingested.",
    "Text: the Government of FBiH's old register of laws (Bosnian page), its copy of the law as published, not a gazette page. The "
    "Croatian page (6hrv.htm) was read beside it: the same articles, paragraphs, numbers and time limits, in Croatian wording.",
    "No amending act found. The act lists of Službene novine FBiH 2008-2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih, read "
    "2026-12-24, MH-1386) name no other law on mayors, and neither do the Government's registers of 2009-2018. Issues whose page "
    "lists no act and whose PDF was not conclusive are not covered: 2012/072, 2018/090, 2019/059, 061, 2022/004, 005. When it passed "
    "the law, the House of Peoples obliged the Government to propose amendments within 60 days (minutes of its 12th session, "
    "23. 4. 2008, parlamentfbih.gov.ba); no such law was found. Judgments of the Constitutional Court of FBiH on the law were not "
    "found by a web search; the Court's own site was not searched.",
    "Paragraphs are not numbered and are cited by position ('stava 1. ovog člana'). The lists in čl. 3 st. 2 and čl. 12 are printed "
    "without any label or dash; their items are lines of the paragraph that introduces them.",
    "Kept as published: čl. 10, title 'Obaveza usklađivanja statusa' (the text speaks of statutes, 'statute'; the Croatian page prints "
    "the same); čl. 10 st. 1 'do dana primjene ovog Zakona', though čl. 13 names no separate day of application; čl. 12 'imaju pravo na: "
    "… tri mjeseca na naknadu'. The page prints the act's title with 'HERCEGOVNE', which the title here does not repeat.",
]


def fix(act: dict, articles: list[dict]) -> list[str]:
    """The splitter puts a division numbered 'III.' under a title that ends in DIO; here I., II. and III. are of one level."""
    for a in articles:
        a["part"] = a["part"].removeprefix("II. GLAVNI DIO / ")
    return []


ACT = {
    "jurisdiction": "fbih",
    "slug": "zakon-o-izboru-prestanku-mandata-opozivu-i-zamjeni-nacelnika-opcina-u-federaciji-bosne-i-hercegovine",
    "title": "Zakon o izboru, prestanku mandata, opozivu i zamjeni načelnika općina u Federaciji Bosne i Hercegovine",
    "gazette": "Službene novine Federacije BiH 19/08",
    "url": REGISTER + "6bos.htm",
    "also": [REGISTER + "6hrv.htm"],
    "published": {"issue": "19/08", "date": "2008-04-16",
                  "source": "act list of Službene novine FBiH 19/08 on sluzbenilist.ba (gazette_toc.py, MH-1386)"},
    "reader": "fbih_register",
    "start": "I. UVODNI DIO",
    "end_line": "PREDSJEDAVAJUĆI",
    "keep": ("datum izbora;", "naziv organa za koji", "imena svih kandidata iza", "sa radnim stažom "),
    "layout": {"line_paragraphs": True,
               "list_item": re.compile(r"datum izbora;|naziv organa za koji|imena svih kandidata iza|sa radnim stažom ")},
    "fix": fix,
    "amendments": [],
    "notes": NOTES,
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    procurement.build_act(ACT, parser.parse_args().offline)
    path = procurement.folder(ACT) / "meta.json"
    meta = json.loads(path.read_text(encoding="utf8"))
    meta["paragraphs_by_position"] = True
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
