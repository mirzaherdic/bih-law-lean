#!/usr/bin/env python3
"""Ingests the weapons law of Hercegovačko-neretvanski kanton: Zakon o oružju i municiji, Službene novine HNK 5/17, with
the amending law 5/20 (MH-1675).

  python3 scripts/corpus/hnk_weapons.py

The Ministry of Interior posts scans without a text layer; both laws are transcribed by hand in transcribed/, a paragraph
or list item on each line. 5/20 is applied by amend.py from amendments/<jurisdiction>-<slug>.json, and every inserted text
is checked to be in the transcription of 5/20. Sources: corpus/sources/canton-hercegovacko-neretvanski.md, "(MH-1675)".
"""
import datetime as dt
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import fetch_act  # noqa: E402
import usk_education as usk  # noqa: E402

CANTON, SLUG = "canton-hercegovacko-neretvanski", "zakon-o-oruzju-i-municiji-u-hercegovacko-neretvanskom-kantonu"
SITE = ("https://minio-t0cs4woco0wwgocowo0s8ggo.hnzk.ba/public-dev.storage.gov.cms/organizations/"
        "org_cmnfsvlee00ec012soqo06q84/assets/")
BASE = f"{CANTON}-zakon-o-oruzju-i-municiji-5-17.txt"
AMENDING = f"{CANTON}-zakon-o-izmjenama-i-dopunama-zakona-o-oruzju-i-municiji-5-20.txt"
UNNUMBERED = "Bliže odredbe o prostornim i tehničkim uslovima civilnih strelišta"   # čl. 57, printed without "(4)"

NOTES = [
    "5/17 of 7. 6. 2017 (item 193, pp. 1-21; Assembly, 4. 5. 2017, Broj: 02-01-XXV-131/17), in force on the eighth day after publication (čl. 83). It ended the Zakon o nabavljanju, držanju i nošenju oružja i municije 3/2000 and 11/2008 (čl. 82). Amended by 5/20 of 14. 9. 2020 (item 313, pp. 3-4; Assembly, 1. 9. 2020, Broj: 02-01-VIII-091/20; in force on the eighth day after publication, čl. 22). No official consolidated text was found: 5/20 is applied here (scripts/corpus/amend.py).",
    "Source: the Ministry of Interior's scans of the gazette pages, Bosnian edition, no text layer; transcribed by eye (scripts/corpus/transcribed/). The enacting clauses and signatures are left out. The Croatian edition (Narodne novine HNŽ, 'Zakon o oružju i streljivu u Hercegovačko-neretvanskoj županiji-kantonu') is posted too.",
    "Page 4 of 5/17 is out of focus in the Bosnian scan from čl. 6 st. (3) h) to čl. 10 st. (2) a). The blurred words were read from their shapes together with the sharp page 4 of the Croatian edition, which has the same numbers; single words there may differ from the Bosnian print (least certain: 'godina' after 21 and 'je navršilo' in čl. 10 st. (2) a), 'nabavku'/'nabavljanje' in čl. 9 and 10).",
    "How 5/20 was read: čl. 2 replaces čl. 7 st. (1) a) with its items 1) to 3); čl. 3 deletes 'nabavljanje' in čl. 7 st. (4), and the comma after it was deleted too; čl. 9 deletes čl. 19 st. (4), the last paragraph; čl. 12 'iza tačke dodaje se zarez i riječi' puts the words in place of the full stop of čl. 29 st. (6); čl. 14 adds ', d)' (printed ' ,d)') in čl. 46 st. (1); čl. 17 to 19 renumber the items of čl. 66, 68 and 70 without 'q)'.",
    "5/20 did not adapt references inside the law: čl. 17 st. (1) c) and čl. 74 st. (1) c) still cite čl. 17 st. (5) for the rulebook, which is now st. (9); čl. 68 st. (2) and čl. 70 st. (2) list items by their letters before 5/20; čl. 73 st. (4) cites the request 'iz stava (2)', but the request is in st. (3), before 5/20 too.",
    "Kept as printed: 'Članak 27.'; čl. 52 st. (3) has no item e); the last paragraph of čl. 57 has no number, but čl. 74 st. (1) h) cites it as st. (4); čl. 62 st. (4) cites a st. (5) that does not exist; čl. 74 st. (1) d) cites čl. 28 st. (7), which does not exist; 'Izuzeto' (čl. 36), 'poduzenik' (čl. 69), '15,000, 00 KM' and '5.000.00 KM' (čl. 70), 'kaznit će pravno lice' (čl. 69).",
    "Amendment check (2026-12-25): the Ministry's list of laws names 5/17 and 5/20 only. The gazette is not free online, so its later issues were not checked.",
]


def lines_of(name: str) -> list[str]:
    text = (HERE / "transcribed" / name).read_text(encoding="utf8")
    return [line for line in text.splitlines() if not line.startswith(("#", "==="))]


def main() -> int:
    articles = usk.unmask(fetch_act.split_articles(usk.mask(lines_of(BASE)), allow_irregular=True))
    for a in articles:
        a["paragraphs"] = [piece for p in a["paragraphs"]
                           for piece in p.replace("\n" + UNNUMBERED, "\0" + UNNUMBERED).split("\0")]
    edits = json.loads((HERE / "amendments" / f"{CANTON}-{SLUG}.json").read_text(encoding="utf8"))
    usk.check_inserted(edits, {"5/20": " ".join(" ".join(lines_of(AMENDING)).split())})
    log = amend.apply(articles, edits)
    count = fetch_act.count_articles(articles)
    if count != 84:
        raise SystemExit(f"{count} articles, expected 84")
    meta = {
        "title": "Zakon o oružju i municiji u Hercegovačko-neretvanskom kantonu", "jurisdiction": CANTON, "rank": "law",
        "gazette": "Službene novine Hercegovačko-neretvanskog kantona 5/17, 5/20",
        "source_urls": [SITE + "20260409_11_51-asset-639113322951581065.pdf",
                        SITE + "20260409_11_51-asset-639113322951579275.pdf"],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count,
        "published": {"issue": "5/17", "date": "2017-06-07",
                      "source": "the running header of the gazette pages ('7. juni, 2017. … Broj 5 - Strana 1')"},
        "notes": NOTES + ["Edits applied: " + "; ".join(log) + "."],
    }
    folder = ROOT / "corpus" / CANTON / SLUG
    folder.mkdir(exist_ok=True)
    path = folder / "meta.json"
    if path.exists():
        previous = json.loads(path.read_text(encoding="utf8"))
        meta.update({k: previous[k] for k in ("norms_partial", "validity") if k in previous})
    (folder / "articles.jsonl").write_text(
        "".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{CANTON}/{SLUG}: {count} articles, {len(log)} edits")
    return 0


if __name__ == "__main__":
    sys.exit(main())
