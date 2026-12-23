#!/usr/bin/env python3
"""Ingests the pay law of Tuzlanski kanton (MH-980) from Službene novine Tuzlanskog kantona.

  python3 scripts/corpus/tk_pay.py [--offline]

  * Zakon o plaćama i naknadama u organima vlasti Tuzlanskog kantona, 2/25 (item 166, p. 141, Croatian edition), as
    published: no amending law was found to 14/26, so there is no edit list.

The issue is read as tk_education.py reads them (MH-166): the text layer joined into paragraphs, the act cut from its
title to its signature, and the articles split. The three tables of pay grades (čl. 9, 22, 23), which the layout step
leaves broken at each cell, are put one row per line (table_rows; whitespace only). --offline uses the issue already in
the act's raw/ folder.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import tk_civil_service  # noqa: E402
import tk_education as tk  # noqa: E402
from fetch_act import count_articles  # noqa: E402

usk = tk.usk
SLUG = "zakon-o-placama-i-naknadama-u-organima-vlasti-tuzlanskog-kantona"
ISSUE = "2/25"
SHA256 = "3c466d57bd1e784ab9e9a0f9c3abaf6c2e17ee47e6d635ea1d60603a90b57213"
ACT = {
    "title": "Zakon o plaćama i naknadama u organima vlasti Tuzlanskog kantona",
    "issue": ISSUE, "item": "166", "expected": 46,
    "end": "BOSNA I HERCEGOVINA",   # the signature after čl. 46
}
TITLE_LINES = ["O PLAĆAMA I NAKNADAMA U ORGANIMA VLASTI", "TUZLANSKOG KANTONA"]
HEADER = "Platni razred Radno mjesto Koeficijent"
TABLES = {"čl. 9": 12, "čl. 22": 13, "čl. 23": 7}   # article: number of pay grades
ROMAN = ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI", "XII", "XIII"]


def table_rows(paragraph: str, count: int) -> str:
    """The paragraph with its table's header and each row (pay grade, posts, coefficient) on a line of its own."""
    text = " ".join(paragraph.split())
    lead, table = text.split(" " + HEADER + " ")
    rows = re.split(r"(?<=\d,\d\d) (?=[IVX]+\. )", table)
    if [r.split(".")[0] for r in rows] != ROMAN[:count] or not all(re.search(r" \d,\d\d$", r) for r in rows):
        raise SystemExit(f"table rows {[r[:12] for r in rows]!r}, expected {count}")
    out = "\n".join([lead, HEADER] + rows)
    if " ".join(out.split()) != text:
        raise SystemExit("table_rows changed the text")
    return out


def build(offline: bool) -> int:
    folder = tk.ROOT / "corpus" / tk.JURISDICTION / SLUG
    file, masthead = tk.ISSUES[ISSUE]
    raw = usk.fetch(tk.issue_url(ISSUE), folder / "raw" / tk.raw_name(ISSUE), offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != SHA256:
        raise SystemExit(f"{SLUG}: {ISSUE} has SHA-256 {digest}, expected {SHA256}")
    lines, _ = tk.issue_lines(raw, ISSUE)
    title = lines.index(TITLE_LINES[0], lines.index(ACT["item"]))
    if lines[title:title + 2] != TITLE_LINES or not tk_civil_service.masthead_printed(raw, masthead):
        raise SystemExit(f"{SLUG}: title lines {lines[title:title + 2]!r} or masthead not as expected")
    articles, report = tk.act_articles(raw, ACT)
    if count_articles(articles) != ACT["expected"]:
        raise SystemExit(f"{SLUG}: {count_articles(articles)} articles, expected {ACT['expected']}")
    by_id = {a["article"]: a for a in articles}
    for ident, count in TABLES.items():
        by_id[ident]["paragraphs"][0] = table_rows(by_id[ident]["paragraphs"][0], count)
    # breaks inside a sentence, not those of the tables (their cells are table_rows' work)
    joined = [j for j in report["joined"] if re.search(r"stav(?:ka|ak)'|radnog tijela' / 'čiji|tekstu:'", j)]
    print(f"{SLUG}: {count_articles(articles)} articles; joined {len(joined)}; kept {report['kept']}")
    meta = {
        "title": ACT["title"],
        "jurisdiction": tk.JURISDICTION,
        "rank": "law",
        "gazette": f"{tk.GAZETTE_NAME} {ISSUE}",
        "source_urls": [tk.issue_url(ISSUE)],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "published": {"issue": ISSUE, "date": "2025-01-29",
                      "source": f"{tk.issue_url(ISSUE)} (masthead: '{masthead}'), item 166"},
        "consolidated": True,
        "consolidation": {
            "status": "as_published",
            "by": "Assembly of Tuzlanski kanton (Službene novine Tuzlanskog kantona)",
            "by_bs": "Skupština Tuzlanskog kantona (Službene novine Tuzlanskog kantona)",
            "evidence": EVIDENCE,
        },
        "articles": count_articles(articles),
        "notes": NOTES + [
            "Text as extracted (scripts/corpus/tk_pay.py, the layout functions of tk_education.py): the issue's text layer; "
            "running headers and page numbers dropped; the enacting clause above the title and the signature after čl. 46 are "
            "left out. The tables of čl. 9, 22 and 23 are put one pay grade per line, cells joined by spaces.",
            f"Lines rejoined where the layout step broke a sentence ({len(joined)}): " + "; ".join(joined) + ".",
            CHECK,
        ],
    }
    folder.mkdir(parents=True, exist_ok=True)
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    old = folder / "meta.json"
    if old.exists():
        previous = json.loads(old.read_text(encoding="utf8"))
        for key in ("norms_partial", "validity"):
            if key in previous:
                meta[key] = previous[key]
    old.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0


EVIDENCE = "One gazette issue, no amendment"
NOTES = [
    EVIDENCE + ": Službene novine Tuzlanskog kantona 2/25 (29. 1. 2025, Croatian edition), item 166, p. 141, adopted by the "
    "Assembly on 28. 1. 2025 (Broj: 01-02-54-5/25), 'u svezi sa člankom 63. Zakona o plaćama i naknadama u organima vlasti "
    "Federacije Bosne i Hercegovine („Službene novine Federacije BiH”, br. 45/10, 111/12, 20/17 i „Službeni glasnik Bosne i "
    "Hercegovine“, br. 22/19 i 74/23 - Odluka US BiH)' (its enacting clause).",
    "Entry into force: 30. 1. 2025, the day after publication (čl. 46); it applies from 1. 1. 2025, before its publication "
    "and entry into force. It ends the pay laws 11/15, 4/17, 22/21, 7/24, 8/24 and 11/22, 19/22 (čl. 45), which were not read.",
    "Kept as printed: čl. 23, whose first paragraph has no number while the next is '(2)' and cites 'stavka (1) ovog "
    "članka'; čl. 25 st. (1) tač. b) and st. (3) 'Kolektivnom ugovoru' (for 'ugovorom'); čl. 33 st. (3) 'u članka 34.'; čl. 32 st. "
    "(3) 'Ministarstva finansija' beside čl. 41 'Ministarstvo financija'; čl. 41 'Tuzlanskog Kantona'; čl. 3 tač. a) "
    "'stepenu'; čl. 36 tač. a) ends with a semicolon, tač. b) with a comma.",
    "Source: the whole issue 2/25 on the Assembly's site (skupstinatk.gov.ba, 'Službene novine TK'), downloaded on "
    f"2026-12-23 (SHA-256 {SHA256}).",
]
CHECK = (
    "Amendment check (2026-12-23, MH-980): the Assembly's chronological register 2025 lists the law (item 166, 2/141) and no "
    "act amending, correcting or interpreting it (the correction in 3/25, p. 240, concerns only the issue number printed at the "
    "head of the pages of 2/25, 'Broj 1' for 'Broj 2'); the text of every issue of 2025 (1/25 to 18/25) and 2026 (1/26 to 14/26; "
    "15/26 to 17/26 return 404) was searched for the law's title in Latin and Cyrillic: only 6/25 (item 355), 1/26 (item 4) and "
    "6/26 (item 400) cite it, as '2/25', each an act of the Government under its čl. 43. Not checked: issues after 14/26.")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    args = parser.parse_args()
    return build(args.offline)


if __name__ == "__main__":
    sys.exit(main())
