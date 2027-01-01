#!/usr/bin/env python3
"""Ingests the RS laws on bills of exchange and on cheques and the rulebook on the form of the bill (MH-3155).

  python3 scripts/corpus/rs_bills_cheques.py [--offline] [--only SLUG]

  zakon-o-mjenici                                         Закон о меници (32/01)
  zakon-o-ceku                                            Закон о чеку (32/01)
  pravilnik-o-obrascu-mjenice-i-naknadi-za-posredovanje   Правилник о обрасцу менице и накнади за посредовање (55/01),
                                                          with 87/05, 116/08 and 33/09 applied

Text: gazette pages the RS Ministry of Finance posted, read in the Wayback Machine (the site itself refuses connections from
here). The pages of 2001 are scans without a text layer, transcribed in scripts/corpus/transcribed/; the amendments of the
rulebook have one in an old YU font (yu_font.py). The build is procurement.py's (build_act); notes on the texts:
rs_bills_cheques_notes.py. Sources and searches: corpus/sources/rs--bills-and-cheques.md. Python 3 standard library.
"""
import argparse
import hashlib
import re
import sys
from pathlib import Path
from urllib.parse import quote

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402
import yu_font  # noqa: E402
from rs_bills_cheques_notes import BILL_NOTES, CHEQUE_NOTES, RULEBOOK_NOTES  # noqa: E402

FILES = "/sr-SP-Cyrl/Vlada/Ministarstva/mf/Documents/"
PAGE = ("http://web.archive.org/web/20240424184312/https://www.vladars.net/sr-SP-Cyrl/Vlada/Ministarstva/mf/PAO/Pages/"
        "default.aspx")
ROMAN = re.compile(r"[IVX]+ - [А-ЯЂЈЉЊЋЏ]")
SECTION = re.compile(r"\d\. [А-ЯЂЈЉЊЋЏ][^.;:,]*$")   # "1. Опште одредбе": a title, no full stop after it
ITEM = re.compile(r"(\d{1,2}[.)]|-) ")   # list items stay in their paragraph, also those that open with a quotation mark
ARTICLE = re.compile(r"Члан (\d+)\.$")
TITLES: dict[str, dict[str, str]] = {}   # article: its division ("part") and sub-division ("section")


def snapshot(stamp: str, name: str, host: str = "www.vladars.net") -> str:
    return f"http://web.archive.org/web/{stamp}id_/https://{host}{FILES}{quote(name)}"


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The transcription's lines without the titles, which go to TITLES; the scan itself is only checked by its hash."""
    digest = hashlib.sha256(labour_bylaws.source(act, offline)).hexdigest()
    if digest != act["sha256"]:
        raise SystemExit(f"{act['slug']}: the source is not the file transcribed: sha256 {digest}")
    out: list[str] = []
    TITLES.clear()
    part = section = ""
    for line in (HERE / "transcribed" / act["transcribed"]).read_text(encoding="utf8").splitlines():
        if not line or line.startswith(("#", "===")):
            continue
        if line.startswith("+CONT+ "):   # the paragraph goes on after a page break
            out[-1] += " " + line.removeprefix("+CONT+ ")
        elif ROMAN.match(line):
            part, section = line, ""
        elif line == "ИЗДАВАЊЕ И ОБЛИК ТРАСИРАНЕ МЕНИЦЕ" or (part and SECTION.match(line)):
            section = line
        elif part or (not out and line.startswith("На основу")):   # the lines between are the rulebook's own title
            out.append(line)
            if found := ARTICLE.match(line):
                TITLES["čl. " + found[1]] = {k: v for k, v in (("part", part), ("section", section)) if v}
    return out, []


def fix(act: dict, articles: list[dict]) -> list[str]:
    for i, article in enumerate(articles):
        paragraphs = article["paragraphs"]
        if article["article"] in act.get("numbered", []):   # paragraphs printed "1. …", "2. …", not list items
            paragraphs = [line for text in paragraphs for line in text.split("\n")]
        articles[i] = {"article": article["article"], **TITLES.get(article["article"], {}), "paragraphs": paragraphs}
    return []


def amendment_lines(raw: bytes) -> list[str]:
    return [re.sub(r"\s+([.,)])", r"\1", text).replace("( ", "(") for text, _ in yu_font.cyrillic_paragraphs(raw)]


def published(issue: str, date: str) -> dict:
    return {"issue": issue, "date": date, "source": f"act list of Službeni glasnik Republike Srpske {issue} on "
                                                    "online.slglasnik.org (gazette_toc.py, MH-3155)"}


COMMON = {"jurisdiction": "rs", "read": read, "fix": fix, "reader": amendment_lines, "start": "Члан 1.", "end": None,
          "layout": {"line_paragraphs": True, "list_item": ITEM}, "amendments": [], "also": [PAGE]}
AS_PUBLISHED = {"consolidated": True,
                "consolidation": {"status": "as_published", "by": "the National Assembly of RS",
                                  "by_bs": "Narodna skupština RS", "evidence": "one gazette issue, no amendment"}}
ACTS = [
    {**COMMON, **AS_PUBLISHED, "slug": "zakon-o-mjenici", "title": "Закон о меници",
     "gazette": "Službeni glasnik Republike Srpske 32/01", "published": published("32/01", "2001-07-14"),
     "url": snapshot("20220120110353", "Закон о мјеници СГ РС 32_01.pdf"),
     "sha256": "af30d620ca35dfa72c1501aee75c02edb6f86ffd7f408c51a71f76f809345eb2",
     "transcribed": "rs-zakon-o-mjenici-32-01.txt", "numbered": ["čl. 114"], "notes": BILL_NOTES},
    {**COMMON, **AS_PUBLISHED, "slug": "zakon-o-ceku", "title": "Закон о чеку",
     "gazette": "Službeni glasnik Republike Srpske 32/01", "published": published("32/01", "2001-07-14"),
     "url": snapshot("20220120112232", "Закон о чеку СГ РС 32_01.pdf"),
     "sha256": "a20baae3f47a6372c7f6d70b8f336b7411a9605510c3c01c1010a954580d8f1f",
     "transcribed": "rs-zakon-o-ceku-32-01.txt", "notes": CHEQUE_NOTES},
    {**COMMON, "slug": "pravilnik-o-obrascu-mjenice-i-naknadi-za-posredovanje", "rank": "bylaw",
     "title": "Правилник о обрасцу менице и накнади за посредовање",
     "gazette": "Službeni glasnik Republike Srpske 55/01, 87/05, 116/08, 33/09", "published": published("55/01", "2001-11-02"),
     "url": snapshot("20221208083141", "Правилник о обрасцу мјенице и накнаде за посредовање СГ РС 55_01.pdf"),
     "sha256": "07f9749f290c9020a60757217fefebd45dea5de73ee06a249e42b5953d826607",
     "transcribed": "rs-pravilnik-o-obrascu-mjenice-55-01.txt", "start": "На основу члана 115",
     "layout": {"line_paragraphs": True, "list_item": ITEM, "preamble_start": "На основу члана 115"},
     "amendments": [
         {"act": "87/05", "file": "87-05.pdf", "url": snapshot(
             "2024", "Правилник о измјени Правилника о обрасцу мјенице и накнаде за посредовање СГ РС 87_05.pdf")},
         {"act": "116/08", "file": "116-08.pdf", "url": snapshot(
             "20251123182007", "Правилник о измјенама и допунама Правилника о обрасцу мјенице и накнаде за посредовање СГ РС "
             "116_08.pdf", "vladars.rs")},
         {"act": "33/09", "file": "33-09.pdf", "url": snapshot(
             "20221208204251", "Правилник о измјенама и допунама Правилника о обрасцу мјенице и накнаде за посредовање СГ "
             "33_09.pdf")}],
     "notes": RULEBOOK_NOTES},
]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in raw/ instead of downloading")
    parser.add_argument("--only", help="build this act alone")
    args = parser.parse_args()
    for act in ACTS:
        if args.only in (None, act["slug"]):
            procurement.build_act(act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
