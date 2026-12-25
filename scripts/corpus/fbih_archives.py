#!/usr/bin/env python3
"""Ingests the FBiH Zakon o arhivskoj građi Federacije Bosne i Hercegovine (Službene novine FBiH 45/02) (MH-2105).

  python3 scripts/corpus/fbih_archives.py [--offline]

The text is the Government of FBiH's old register of laws (fbih_register.py), its Bosnian copy of the law as published, not a
gazette page. The build is procurement.py's (build_act). Python 3 standard library only.
"""
import argparse
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fbih_register  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

PAGE = "https://fbihvlada.gov.ba/bosanski/zakoni/2002/zakoni/50_bos.htm"
REGISTER = "https://fbihvlada.gov.ba/bosanski/zakoni/2002/zakoni%20registar%202002.htm"

NOTES = [
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 45/02 (20. 9. 2002). The page prints no gazette "
    "number; the issue and date are those of the Government's register of 2002 (law no. 50) and of the act list of 45/02 on sluzbenilist.ba.",
    "Text: the Government of FBiH's old register of laws (Bosnian page), its copy of the law as published, not a gazette page.",
    "The Croatian page (50_hrv.htm) was compared line by line. Besides the usual differences between the two languages: čl. 7 st. 2 'stvaralaca ili imalaca' (hrv. "
    "'stvaratelja i imatelja'); čl. 7 st. 3 'podjeli i spajanju' (hrv. 'ili'); čl. 10 st. 2 'iz nadležnosti organa vlasti grada i općina' (hrv. without "
    "'organa vlasti'); čl. 12 st. 1 'ili ga uništi' (not in the hrv.); čl. 32 st. 1 t. 5 'od stvaralaca i imalaca' (hrv. 'od imatelja'); čl. 33 'registraturne i "
    "arhivske građe' (hrv. 'registraturne građe'); čl. 34 st. 3 'iz stava 1. i 2.' (hrv. 'iz stavka 1.'). The gazette page, which would settle them, needs a subscription.",
    "Kept as printed: 'Registratura i arhivska građa' (čl. 8 st. 1; hrv. 'Registraturna'), 'Hercegovine(u daljem tekstu' (čl. 11), "
    "'50. godina' (čl. 21 st. 1), 'ili ga uništi' (čl. 12 st. 1).",
    "Amendment check: the act lists of Službene novine FBiH 2001-2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih --match ARHIV, read 2026-12-25) name this law and "
    "no other law with 'arhiv' in its title, so no amending or repealing law. Issues 2012/072, 2018/090, 2019/059, 061, 2022/004, 005 were not conclusive. A change "
    "made by a law of another title, and judgments of the Constitutional Court of FBiH, were not searched.",
    "Paragraphs are not numbered and are cited by position ('stava 1. ovog člana'); list items are printed '1.'.",
]


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    text = "\n".join(fbih_register.text_lines(labour_bylaws.source(act, offline)))
    old, new = "ArhivFederacije", "Arhiv Federacije"
    if text.count(old) != 1:
        raise SystemExit(f"{old!r} found {text.count(old)} times")
    return text.replace(old, new).split("\n"), ["Two words the page runs together ('ArhivFederacije', čl. 35 st. 1) separated."]


ACT = {
    "jurisdiction": "fbih",
    "slug": "zakon-o-arhivskoj-gradji-federacije-bosne-i-hercegovine",
    "title": "Zakon o arhivskoj građi Federacije Bosne i Hercegovine",
    "gazette": "Službene novine Federacije BiH 45/02",
    "url": PAGE,
    "urls": [PAGE, REGISTER],
    "published": {"issue": "45/02", "date": "2002-09-20",
                  "source": "act list of Službene novine FBiH 45/02 on sluzbenilist.ba (gazette_toc.py, MH-2105)"},
    "reader": "fbih_register",
    "read": read,
    "start": "I - OPĆE ODREDBE",
    "end_line": "Predsjedavajući",
    "layout": {"line_paragraphs": True, "list_item": re.compile(r"\d{1,2}\. ")},
    "amendments": [],
    "notes": NOTES,
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the original in raw/ instead of downloading")
    procurement.build_act(ACT, parser.parse_args().offline)
    path = procurement.folder(ACT) / "meta.json"
    meta = json.loads(path.read_text(encoding="utf8"))
    meta["paragraphs_by_position"] = True
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
