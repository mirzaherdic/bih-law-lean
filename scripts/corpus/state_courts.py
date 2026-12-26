#!/usr/bin/env python3
"""Ingests the law on the Court of BiH and the Rules of the Constitutional Court of BiH (MH-2317).

  python3 scripts/corpus/state_courts.py [--offline] [--only law|rules]    build corpus/state/<slug>/
  python3 scripts/corpus/state_courts.py --compare                         the Rules: gazette page against the Court's PDF (reads raw/)

Law: the consolidated text the constitutional-legal committees of both houses established (Službeni glasnik BiH 49/09), as posted by
the Court of BiH, with the correction 74/09 and the High Representative's law 97/09 applied. Rules: the act page of the consolidated
text 94/14 on sluzbenilist.ba, with 47/23 and 41/24 applied. The build is procurement.py's (build_act). Python 3 standard library
and the vendored pypdf.
"""
import argparse
import difflib
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402
from state_courts_notes import LAW_NOTES, RULES_NOTES  # noqa: E402

COURT = "https://www.sudbih.gov.ba/Content/Open/"
GAZETTE = "https://www.sluzbenilist.ba/page/akt/"
RULES_PDF = "https://www.ustavnisud.ba/uploads/documents/pravila-bs_1611132311.pdf"
WRAPPED = "Krivičog i Apelacionog odjeljenja."   # the end of čl. 24 st. 6, broken by the page
CYRILLIC = str.maketrans("ео", "eo")


def read_law(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The Court's copy; 'Član 3' has no full stop, and the page breaks one line of čl. 24 st. 6 (deleted by 97/09)."""
    lines = labour_bylaws.text_lines(act, labour_bylaws.source(act, offline))
    out: list[str] = []
    for line in lines:
        if line == WRAPPED:
            out[-1] += " " + line
        else:
            out.append("Član 3." if line == "Član 3" else line)
    return out, []


def fix_law(act: dict, articles: list[dict]) -> list[str]:
    """Čl. 13 numbers its paragraphs '1.' to '5.': one entry each."""
    a = next(a for a in articles if a["article"] == "čl. 13")
    a["paragraphs"] = [line for p in a["paragraphs"] for line in p.split("\n")]
    if [p[:2] for p in a["paragraphs"]] != ["1.", "2.", "3.", "4.", "5."]:
        raise SystemExit(f"čl. 13: {a['paragraphs']}")
    return []


def fix_rules(act: dict, articles: list[dict]) -> list[str]:
    """The gazette page has a Cyrillic 'е' in the heading of čl. 54 and a Cyrillic 'о' in čl. 114."""
    for a in articles:
        if "heading" in a:
            a["heading"] = a["heading"].translate(CYRILLIC)
        a["paragraphs"] = [p.translate(CYRILLIC) for p in a["paragraphs"]]
        if left := re.findall("[\u0400-\u04ff]", a.get("heading", "") + "".join(a["paragraphs"])):
            raise SystemExit(f"{a['article']}: Cyrillic letters left: {left}")
    return []


LAW = {
    "jurisdiction": "state",
    "slug": "zakon-o-sudu-bosne-i-hercegovine",
    "title": "Zakon o Sudu Bosne i Hercegovine",
    "gazette": "Službeni glasnik BiH 49/09 (prečišćeni tekst), 74/09 (ispravka), 97/09",
    "url": COURT + "102?n=Zakon_o_Sudu_BiH_-_precisceni_tekst.pdf",
    "published": {"issue": "49/09", "date": "2009-06-22",
                  "source": "the correction 74/09 ('br. 49/09, od 22. juna 2009. godine'); the act list on sluzbenilist.ba prints 22. 7. 2009, "
                            "between 48/09 and 51/09 (29. 6. 2009)"},
    "read": read_law,
    "start": "OPĆI DIO",
    "end": "Broj 01, 02-02-5-51/09",
    "layout": {"title_below": True},
    "fix": fix_law,
    "amendments": [
        {"act": "74/09", "file": "74-09.pdf", "url": COURT + "103?n=Ispravka_zakona_o_sudu_BiH_74_09_-_bos.pdf"},
        {"act": "97/09", "file": "97-09.pdf", "url": COURT + "104?n=Izmjene_zakona_o_sudu_97_09_-_bos.pdf"}],
    "notes": LAW_NOTES,
}
RULES = {
    "jurisdiction": "state",
    "slug": "pravila-ustavnog-suda-bosne-i-hercegovine",
    "title": "Pravila Ustavnog suda Bosne i Hercegovine",
    "rank": "bylaw",
    "gazette": "Službeni glasnik BiH 94/14 (prečišćeni tekst), 47/23, 41/24",
    "url": GAZETTE + "Cgztz5k76kjn45hHzUG4GZm4=",
    "published": {"issue": "94/14", "date": "2014-12-08",
                  "source": "act list of Službeni glasnik BiH 94/14 on sluzbenilist.ba (gazette_toc.py, MH-2317)"},
    "start": "Polazeći od činjenice",
    "end": "Broj P-569/14",
    "layout": {"title_below": True, "preamble_start": "Polazeći od činjenice"},
    "fix": fix_rules,
    "amendments": [
        {"act": "47/23", "file": "47-23.html", "url": GAZETTE + "khwDXDLsu5I="},
        {"act": "41/24", "file": "41-24.html", "url": GAZETTE + "GyWWxd0hdaQ="}],
    "also": [RULES_PDF],
    "repealed": {"čl. 39": {"by": "47/23 čl. 1", "footnote": "briše se član 39 (Obavezno odgađanje sjednice)."}},
    "notes": RULES_NOTES,
}


def compare() -> None:
    """Prints where the gazette page 94/14 and the Court's PDF differ, quotation marks and dashes aside."""
    texts = []
    for raw in ((procurement.folder(RULES) / "raw" / "source.html").read_bytes(), labour_bylaws.fetch(RULES_PDF)):
        text = "\n".join(labour_bylaws.text_lines(RULES, raw))
        text = text[text.index("Polazeći od činjenice"):text.index("P-569/14")]
        texts.append(re.sub("[„”“\"]", '"', text).replace("–", "-").split())
    for tag, a, b, c, d in difflib.SequenceMatcher(None, *texts, autojunk=False).get_opcodes():
        if tag != "equal":
            print(" ".join(texts[0][a:b]), "|", " ".join(texts[1][c:d]))


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the files in raw/ instead of downloading")
    parser.add_argument("--only", choices=["law", "rules"])
    parser.add_argument("--compare", action="store_true", help="only list the differences of the Court's PDF of the Rules")
    args = parser.parse_args()
    if args.compare:
        compare()
        return 0
    for key, act in (("law", LAW), ("rules", RULES)):
        if args.only not in (None, key):
            continue
        procurement.build_act(act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
