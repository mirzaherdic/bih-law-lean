#!/usr/bin/env python3
"""Ingests the Kanton Sarajevo law on the ministries and other administrative bodies (MH-2042).

  python3 scripts/corpus/ks_administration.py [--offline]

Zakon o ministarstvima i drugim organima uprave Kantona Sarajevo, Službene novine Kantona Sarajevo 40/22, as published:
the gazette's pages posted by the Ministry of Justice and Administration, with a text layer whose fonts map č, Č, ž, Ž, đ
to ĉ, Ĉ, ţ, Ţ, Ċ. Read with the functions of ks_internal_affairs.py. --offline uses the file already in raw/.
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

import ks_internal_affairs as ks  # noqa: E402
import usk_education as usk  # noqa: E402
from fetch_act import count_articles  # noqa: E402

SLUG = "zakon-o-ministarstvima-i-drugim-organima-uprave-kantona-sarajevo"
URL = ("https://mpu.ks.gov.ba/sites/mpu.ks.gov.ba/files/2023-10/"
       "zakon_o_ministarstvima_i_drugim_organima_uprave_kantona_sarajevo_0.pdf")
SHA256 = "cd318a8365edee34daa480ade3c1a2c6a8342e6eeda70d9e6f1a63fbe2d91034"
READ = "2026-12-25"
EXPECTED = 31
ACT = {
    "title": "Zakon o ministarstvima i drugim organima uprave Kantona Sarajevo",
    "start": "O MINISTARSTVIMA I DRUGIM ORGANIMA UPRAVE", "signature": "Broj 01-02-40904/22",
    "compounds": ("urbanističko-građevinska",), "divided": ("snabdi-jevanju", "utvrđi-vanje", "održa-vanje", "obje-kata", "sana-ciju", "rekon-strukciju"), "rejoin": (),
}
NOTES = [
    "Text: the gazette's pages (Službene novine Kantona Sarajevo 40/22 of 6. 10. 2022, pp. 1-4), posted by the Ministry of Justice "
    "and Administration of Kanton Sarajevo (mpu.ks.gov.ba/propisi). As published; adopted on 4. 10. 2022 (Broj 01-02-40904/22). In "
    "force on the day after publication, 7. 10. 2022 (čl. 31).",
    "It ended the law of the same title 36/21 (čl. 30), which had followed the Zakon o organizaciji i djelokrugu organa uprave i "
    "upravnih organizacija Kantona Sarajevo (7/08 to 14/21). The Ministry of Interior's list (mup.ks.gov.ba/propisi_svi) still "
    "shows that older law.",
    "The text layer's fonts map č, Č, ž, Ž and đ to ĉ, Ĉ, ţ, Ţ and Ċ; put right by the recipe.",
    "Printed as published: čl. 3 'opše akte' (read: 'opšte'), čl. 24 d) 'hortikultumog' (read: 'hortikulturnog').",
    "The law names no body that decides appeals against a ministry's decisions; čl. 7 gives the Ministry of Justice and "
    "Administration the administrative tasks that fall in no other body's scope (documentation/leads/mh-1674-public-order-ks-bpk.md).",
    "Amendment check (2026-12-25): the act lists of Službene novine KS on sluzbenilist.ba, 2022 to 50/26, every issue read: no "
    "amendment, correction or later law of this title.",
]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the file in the act's raw/ folder")
    args = parser.parse_args()
    folder = ROOT / "corpus" / ks.JURISDICTION / SLUG
    raw = usk.fetch(URL, folder / "raw" / "sn-ks-40-22.pdf", args.offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != SHA256:
        raise SystemExit(f"SHA-256 {digest}, expected {SHA256}")
    articles, report = ks.act_articles(raw, ACT, ks.WRONG_CODE_POINTS)
    if count_articles(articles) != EXPECTED:
        raise SystemExit(f"{count_articles(articles)} articles, expected {EXPECTED}")
    print("joined:", report["joined"], "\nhyphens:", report["hyphens"], file=sys.stderr)
    meta = {
        "title": ACT["title"], "jurisdiction": ks.JURISDICTION, "rank": "law", "gazette": f"{ks.GAZETTE_NAME} 40/22",
        "published": {"issue": "40/22", "date": "2022-10-06",
                      "source": "the issue's masthead ('Godina XXVII - Broj 40, Četvrtak, 6. 10. 2022. godine')"},
        "source_urls": [URL], "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles), "notes": NOTES + [f"Read {READ}. SHA-256: {digest}."],
    }
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (folder / "articles.jsonl").open("w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    print(f"{SLUG}: {meta['articles']} articles")
    return 0


if __name__ == "__main__":
    sys.exit(main())
