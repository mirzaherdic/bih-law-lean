#!/usr/bin/env python3
"""Ingests the FBiH Zakon o federalnim ministarstvima i drugim tijelima federalne uprave (Službene novine FBiH 58/02, 19/03)
with 38/05, 2/06, 8/06, 61/06 and 48/11 applied (MH-2184).

  python3 scripts/corpus/fbih_ministries.py [--offline]

The text is the Government of FBiH's old register of laws (fbih_register.py), its Bosnian copies of the laws as published, not
gazette pages. The build is procurement.py's (build_act). Python 3 standard library only.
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
from fbih_ministries_notes import JUDGMENT, NOTES, OHR, REPEALED  # noqa: E402

REGISTER = "https://fbihvlada.gov.ba/bosanski/zakoni/"

# Hyphens of a line break the page keeps inside a word (all but the last), and a compound with a space after its hyphen.
SLIPS = [
    ("geo- detski", "geodetski"), ("elektroener- getskim", "elektroenergetskim"), ("inspek- cijski", "inspekcijski"),
    ("avioprevoz- nika", "avioprevoznika"), ("minis- tarstvo", "ministarstvo"), ("unapre- đivanje", "unapređivanje"),
    ("neeksplo- diranim", "neeksplodiranim"), ("poduzet- ništvo", "poduzetništvo"), ("ministar- stva", "ministarstva"),
    ("informatičko- dokumentacioni", "informatičko-dokumentacioni"),
]


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    text = "\n".join(fbih_register.text_lines(labour_bylaws.source(act, offline)))
    for old, new in SLIPS:
        if text.count(old) != 1:
            raise SystemExit(f"{old!r} found {text.count(old)} times")
        text = text.replace(old, new)
    return text.split("\n"), ["Nine words the page hyphenates inside a line ('geo- detski', 'inspek- cijski', …) joined, and the "
                              "space after the hyphen of 'informatičko- dokumentacioni' removed."]


ACT = {
    "jurisdiction": "fbih",
    "slug": "zakon-o-federalnim-ministarstvima-i-drugim-tijelima-federalne-uprave",
    "title": "Zakon o federalnim ministarstvima i drugim tijelima federalne uprave",
    "gazette": "Službene novine Federacije BiH 58/02, 19/03, 38/05, 2/06, 8/06, 61/06, 48/11",
    "url": REGISTER + "2003/zakoni/10bos.htm",
    "also": [OHR, JUDGMENT],
    "published": {"issue": "58/02", "date": "2002-11-19",
                  "source": "act list of Službene novine FBiH 58/02 on sluzbenilist.ba (gazette_toc.py, MH-2184)"},
    "reader": "fbih_register",
    "read": read,
    "start": "I - OSNOVNE ODREDBE",
    "end_line": "PREDSJEDAVAJUĆI PREDSJEDAVAJUĆI",
    # čl. 30 st. 2 lists the ministries one per line, without a dash
    "layout": {"line_paragraphs": True, "list_item": re.compile(r"\d{1,2}\. |Federalno ministarstvo [^;:]{5,45}[,.]$")},
    "amendments": [{"act": number, "file": number.replace("/", "-") + ".html", "url": REGISTER + page} for number, page in (
        ("38/05", "2005/zakoni/29bos.htm"), ("2/06", "2006/zakoni/3bos.htm"), ("8/06", "2006/zakoni/10bos.htm"),
        ("61/06", "2006/zakoni/42bos.htm"), ("48/11", "2011/zakoni/16bos.html"))],
    "repealed": REPEALED,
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
