#!/usr/bin/env python3
"""Ingests the decision of the Government of Srednjobosanski kanton on its commission for second-instance administrative decisions (MH-2058).

  python3 scripts/corpus/sbk_appeals_commission.py [--offline]

Odluka o osnivanju Komisije za drugostepeno upravno rješavanje, Službene novine Srednjobosanskog kantona 7/26 (item 583, 11 articles): the whole
issue on the Government's site, Bosnian edition, only the decision's pages read. --offline uses the file in the act's raw/ folder.
"""
import argparse
import datetime as dt
import hashlib
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import sbk_spatial as sbk  # noqa: E402
import usk_education as usk  # noqa: E402
from fetch_act import check_sequence, count_articles, split_articles  # noqa: E402

JURISDICTION = "canton-srednjobosanski"
SLUG = "odluka-o-osnivanju-komisije-za-drugostepeno-upravno-rjesavanje"
TITLE = "Odluka o osnivanju Komisije za drugostepeno upravno rješavanje"
URL = "https://www.sbk-ksb.gov.ba/media/documents/NOVINE%207-26.pdf"
SHA256 = "357ae9cd6e09e70dc7ae7b8d10cb3ba79999f8418d2cfa3e5fbe0087a9e15350"
PAGES = (193, 195)   # 0-based; pp. 2338-2339 of the issue

NOTES = [
    "Published in 7/26 (9. 6. 2026, item 583, pp. 2338-2339; adopted by the Government at its 126th session on 21. 5. 2026, Broj: 01-11.7-4546/2026). In force on the day it "
    "was adopted (čl. 11). It replaced the decision of 2003 on the same commission (čl. 10), which acts of the canton cite as 11/03, 7/06, 9/06, 12/08, 4/20 and 11/22.",
    "Legal basis printed above the title: 'člana 30. u vezi s članom 17. stavom 1. tačkom g) Zakona o Vladi Srednjobosanskog kantona' (5/03, consolidated text, and 14/03), and čl. 4 st. (4) and "
    "čl. 10 of the Uredba on working bodies (4/26). The Uredba is in the corpus since MH-2073, the Zakon o Vladi is not: what čl. 17 st. 1 tač. g) says was not read.",
    "A bylaw of the Government, not a law. The FBiH law on administrative procedure (čl. 224 st. 1) sends these appeals to the body 'određen zakonom kantona'.",
    "Printed as published: čl. 2 st. (4) says 'radnim iskustvom … radnog iskustva' twice; čl. 10 dates 01-02-109/20 to '14. februara 2019', the decision itself (4/20) is of 14. 2. 2020.",
    "Bosnian edition; the Croatian one (p. 2188: 'Povjerenstvo za drugostupanjsko upravno rješavanje') has the same čl. 1. Unnumbered paragraphs (čl. 5, 6, 7, 9) are one entry each. Preamble and signature left out.",
    "Amendment check (2026-12-25, MH-2058): the texts of 8/26 to 15/26 do not name the commission.",
]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    args = parser.parse_args()
    folder = ROOT / "corpus" / JURISDICTION / SLUG
    raw = usk.fetch(URL, folder / "raw" / "sn-sbk-7-26.pdf", args.offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != SHA256:
        raise SystemExit(f"7/26: SHA-256 {digest}, expected {SHA256}")
    lines, hyphens = usk.joined_lines(sbk.some_pages(raw, *PAGES), breaks=sbk.BREAKS)
    title = next(i for i, line in enumerate(lines) if "OSNIVANJU KOMISIJE" in line)
    end = next(i for i in range(title, len(lines)) if usk.SIGNATURE.match(lines[i]))
    lines = usk.rejoin(lines[title:end], hyphens, breaks=sbk.BREAKS)[0]
    articles = usk.unmask(split_articles(usk.mask(lines)))
    if count_articles(articles) != 11 or check_sequence(articles):
        raise SystemExit(f"{count_articles(articles)} articles, expected 11; {check_sequence(articles)[:5]}")
    for a in articles:   # unnumbered paragraphs are printed one per line; a date broken over two lines (čl. 10) is one paragraph
        a["paragraphs"] = [line for p in a["paragraphs"] for line in p.replace("5. septembra\n2006", "5. septembra 2006").split("\n")]
    path = folder / "meta.json"
    previous = json.loads(path.read_text(encoding="utf8")) if path.exists() else {}
    meta = {
        "title": TITLE, "jurisdiction": JURISDICTION, "rank": "bylaw",
        "gazette": "Službene novine Srednjobosanskog kantona 7/26", "source_urls": [URL],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles), "notes": NOTES,
        "published": {"issue": "7/26", "date": "2026-06-09", "source": "the issue's running header ('Broj 7 – Stranica 2338 … 9. juna 2026. godine')"},
    }
    meta.update({key: previous[key] for key in ("norms_partial", "validity") if key in previous})
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {len(articles)} articles")
    return 0


if __name__ == "__main__":
    sys.exit(main())
