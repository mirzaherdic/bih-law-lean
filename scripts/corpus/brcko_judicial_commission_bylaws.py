#!/usr/bin/env python3
"""Ingests bylaws of the Judicial Commission of the Brčko District on work for the common good and on juveniles (MH-2911).

  python3 scripts/corpus/brcko_judicial_commission_bylaws.py [--offline] [--only KEY]

  work             Pravilnik o vrsti i uslovima rada za opće dobro na slobodi 4/12 (gazette pages)
  commissioners    Pravilnik o izboru, načinu rada, … povjerenika … 1/13 (gazette pages)
  obligations      Pravilnik o primjeni vaspitnih mjera posebnih obaveza … (the Commission's copy; gazette issue not known)
  recommendations  Pravilnik o primjeni vaspitnih preporuka … 1/13 (the Commission's copy; čl. 44 (end) to 50 also on the gazette page)
  discipline       Pravilnik o disciplinskoj odgovornosti maloljetnika … 1/13 (the Commission's copy)

The build is procurement.py's (build_act). Every line fix must be found exactly once and may change white space only.
Python 3 standard library only (and the vendored pypdf).
"""
import argparse
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402
from brcko_judicial_commission_bylaws_notes import NOTES  # noqa: E402

PORTAL = "https://pravosudje.ba/vstvfo-api/vijest/download/"
GAZETTE = "Službeni glasnik Brčko distrikta BiH "
SIGNED = "Broj: SuPK"


def published(issue: str, date: str, words: str, file: str) -> dict:
    return {"issue": issue, "date": date, "source": f"gazette page heading, '{words}' ({PORTAL}{file})"}


def as_published(evidence: str) -> dict:
    return {"consolidated": True, "consolidation": {
        "status": "as_published", "by": "Judicial Commission of the Brčko District of BiH",
        "by_bs": "Pravosudna komisija Brčko distrikta BiH", "evidence": evidence}}


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The lines from the act's first division or article to its signature, with the breaks of the page inside sentences undone."""
    lines = labour_bylaws.text_lines(act, labour_bylaws.source(act, offline))
    if act.get("after"):   # several acts in one file: the line only this act's title has
        lines = lines[lines.index(act["after"]) + 1:]
    lines = lines[lines.index(act["start"]):]
    lines = lines[:next(i for i, line in enumerate(lines) if line.startswith(SIGNED))]
    page = "\n".join(lines)
    for old, new in act.get("line_fixes", []):
        if page.count(old) != 1 or re.sub(r"\s", "", old) != re.sub(r"\s", "", new):
            raise SystemExit(f"{act['slug']}: {old!r} is {page.count(old)} times in the page, or its letters change")
        page = page.replace(old, new)
    return page.split("\n"), []


def two_paragraphs(act: dict, articles: list[dict]) -> list[str]:
    """čl. 32 numbers no paragraph and cites its first as 'stav 1.': each line is a paragraph."""
    article = next(a for a in articles if a["article"] == "čl. 32")
    article["paragraphs"] = [line for text in article["paragraphs"] for line in text.split("\n")]
    if len(article["paragraphs"]) != 2:
        raise SystemExit(f"{act['slug']}: čl. 32 has {len(article['paragraphs'])} paragraphs")
    return []


def join(*breaks: str) -> list[tuple[str, str]]:
    """'|' marks the line break to undo; a further line break only tells the place."""
    return [(text.replace("|", "\n"), text.replace("|", " ")) for text in breaks]


ACTS = {
    "work": {
        "slug": "pravilnik-o-vrsti-i-uslovima-rada-za-opce-dobro-na-slobodi",
        "title": "Pravilnik o vrsti i uslovima rada za opće dobro na slobodi",
        "gazette": GAZETTE + "4/12",
        "published": published("4/12", "2012-02-15", "Srijeda, 15. februar 2012. godine", "138003"),
        "url": PORTAL + "138003",
        "start": "I – OPĆE ODREDBE",
        "line_fixes": join("Rok izvršenja rada za opće|dobro", "RADA ZA OPĆE DOBRO NA|SLOBODI\nČlan 16",
                           "IZVRŠAVANJA RADA ZA|OPĆE DOBRO NA SLOBODI\nČlan 18"),
        **as_published("nothing later was found"),
    },
    "commissioners": {
        "slug": "pravilnik-o-izboru-nacinu-rada-odgovornosti-obucavanju-i-evidenciji-povjerenika-za-izvrsenje-rada-za-opce-dobro-na-slobodi",
        "title": "Pravilnik o izboru, načinu rada, odgovornosti, obučavanju i evidenciji povjerenika za izvršenje rada za opće dobro na slobodi",
        "gazette": GAZETTE + "1/13",
        "published": published("1/13", "2013-01-23", "Srijeda, 23. januar 2013.god.", "138020"),
        "url": PORTAL + "138020",
        "after": "OBUČAVANJU I EVIDENCIJI POVJERENIKA ZA ZVRŠENJE",
        "start": "DIO PRVI - OPĆE ODREDBE",
        "line_fixes": join("imenuje Pravosudna komisija i koje|obavlja", "NAČIN RADA I ODGOVORNOST|POVJERENIKA"),
        **as_published("nothing later was found"),
    },
    "obligations": {
        "slug": "pravilnik-o-primjeni-vaspitnih-mjera-posebnih-obaveza-prema-maloljetnim-uciniocima-krivicnih-djela",
        "title": "Pravilnik o primjeni vaspitnih mjera posebnih obaveza prema maloljetnim učiniocima krivičnih djela",
        "gazette": "Službeni glasnik Brčko distrikta BiH (broj nije utvrđen; SuPK-1266/12 od 29. 10. 2012)",
        "url": PORTAL + "79513",
        "also": [PORTAL + "79514"],
        "start": "DIO PRVI – OSNOVNE ODREDBE",
        "line_fixes": join("člana 31. stav 1.|Zakona.\nČlan 19.", "člana 31. stav 1.|Zakona.\n(2) Posebnu"),
        **as_published("nothing later was found"),
    },
    "recommendations": {
        "slug": "pravilnik-o-primjeni-vaspitnih-preporuka-prema-maloljetnim-uciniocima-krivicnih-djela",
        "title": "Pravilnik o primjeni vaspitnih preporuka prema maloljetnim učiniocima krivičnih djela",
        "gazette": GAZETTE + "1/13",
        "published": published("1/13", "2013-01-23", "Srijeda, 23. januar 2013.god.", "138020"),
        "url": PORTAL + "79515",
        "also": [PORTAL + "79516", PORTAL + "138020"],
        "start": "DIO PRVI – OSNOVNE ODREDBE",
        "line_fixes": join("iz člana 2. tačka 1) i|2) ovog", "iz člana 2. stav 1. tačka e)|ovog"),
        "fix": two_paragraphs,
        **as_published("nothing later was found"),
    },
    "discipline": {
        "slug": "pravilnik-o-disciplinskoj-odgovornosti-maloljetnika-koji-se-nalaze-na-izvrsenju-zavodskih-vaspitnih-mjera-i-izdrzavanju-kazne-maloljetnickog-zatvora",
        "title": "Pravilnik o disciplinskoj odgovornosti maloljetnika koji se nalaze na izvršenju zavodskih vaspitnih mjera i izdržavanju kazne maloljetničkog zatvora",
        "gazette": GAZETTE + "1/13",
        "published": published("1/13", "2013-01-23", "Srijeda, 23. januar 2013.god.", "138020"),
        "url": PORTAL + "79518",
        "also": [PORTAL + "79519", PORTAL + "138020"],
        "start": "Član 1.",
        "layout": {"line_paragraphs": True},
        **as_published("nothing later was found"),
    },
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=sorted(ACTS))
    args = parser.parse_args()
    for key in [args.only] if args.only else ACTS:
        procurement.build_act({"jurisdiction": "brcko", "rank": "bylaw", "amendments": [], "read": read, "notes": NOTES[key], **ACTS[key]},
                              args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
