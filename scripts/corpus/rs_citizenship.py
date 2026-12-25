#!/usr/bin/env python3
"""Ingests the RS law on citizenship (Zakon o državljanstvu Republike Srpske, Službeni glasnik RS 59/14; MH-1761).

  python3 scripts/corpus/rs_citizenship.py [--offline]

The text is the National Assembly's adopted text (a Word 97 file in a ZIP, in Latin). It numbers some paragraphs of čl. 11, 13, 15,
16, 24 and 27 and the first section title with Word list numbering, which is not in the plain text; doc_text.doc_paragraphs
writes those labels back. --offline re-splits the original in raw/. Python 3 standard library only.
"""
import argparse
import datetime as dt
import io
import json
import sys
import zipfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import doc_text  # noqa: E402
import fetch_act  # noqa: E402

ROOT = Path(__file__).resolve().parents[2]
FOLDER = ROOT / "corpus" / "rs" / "zakon-o-drzavljanstvu-republike-srpske"
URL = "https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/akti/usvojeni_zakoni/Zakon_o_drzavljanstvu_RS_0.zip"
# Word splits or runs together these words of the source; nothing else is changed.
TYPING = [("RepublikeSrpske", "Republike Srpske"), ("Srpskedonosi", "Srpske donosi")]
NOTES = [
    "Text: the National Assembly's adopted text (No 01-551/14, 10 April 2014), in Latin; not compared with the gazette page (Službeni glasnik "
    "RS 59/14 of 11 July 2014 needs a login, and no official site was found that posts it). Labels '(1)', '(2)', '(3)' in čl. 11, 13, 15, 16, 24 and 27 "
    "and '1.' above čl. 6 are Word list numbers. Two words run together are separated (čl. 6 tač. b, čl. 31 st. 1). (MH-1761)",
    "Check: an English translation headed 'RS Official Gazette – No. 59, 11 July 2014' (UNHCR Refworld, refworld.org/pdfid/3dea26eb4.pdf, read in the "
    "Wayback Machine) has the same 46 articles, paragraphs, items and numbers, with these differences. čl. 13 st. 1: the adopted text asks for 'ispunjavanje "
    "uslova iz člana 11.', the translation names 'Article 11 paragraph (2) sub-paragraphs b) and f)', which in čl. 11 are the residence and the end of the former "
    "citizenship; the earlier law (čl. 13, Government's copy on vladars.net) freed emigrants from exactly those two, as the state law čl. 13 does. So the gazette may print čl. 13 st. 1 differently: read it before a "
    "finding rests on which conditions of čl. 11 an emigrant must meet. čl. 7 st. 1: the translation leaves out birth abroad. čl. 8 st. 1 tač. a: it says 'found' for 'rođeno'. čl. 36 st. 2: it cites čl. 35 st. 5, "
    "where the adopted text has čl. 32 st. 5, which fits.",
    "Kept as published: list items follow the Cyrillic alphabet written in Latin (a, b, v, g, d, đ, e, ž, z, i, j, k); čl. 8 st. 1 speaks of a parent who 'has' the "
    "citizenship; čl. 10 st. 3; čl. 13 st. 1 tač. b cites 'tačka 1.' for tač. a; čl. 17 cites 'član 30. tačka 3.' of the state law (now čl. 31 st. 3) and its čl. 13 (now čl. "
    "15); čl. 37 cites 'član 1. stav 7. tačka c)' of the BiH Constitution (čl. I tač. 7 c).",
    "Amendments: the act lists of Službeni glasnik Republike Srpske 1999–2026 (gazette_toc.py --gazette rs --match DRZAVLJANST, 2026-12-25) show no act that amends or "
    "repeals 59/14, and the National Assembly's list of laws has none; {unchecked}. The earlier law (35/99, 17/00, 64/05, 58/09, 18/10) is repealed by čl. 45.",
]
UNCHECKED = "issues not checked since 59/14: 2014: 105; 2016: 75, 99; 2018: 55, 110; 2020: 113; 2021: 3; 2022: 116; 2024: 74, 104"


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the original in raw/")
    args = parser.parse_args()
    raw = FOLDER / "raw" / "Zakon_o_drzavljanstvu_RS_0.zip"
    raw.parent.mkdir(parents=True, exist_ok=True)
    if not args.offline:
        raw.write_bytes(fetch_act.download(URL)[0])
    with zipfile.ZipFile(io.BytesIO(raw.read_bytes())) as archive:
        word = archive.read(archive.namelist()[0])
    text = "\n".join(doc_text.doc_paragraphs(word))
    for old, new in TYPING:
        if text.count(old) != 1:
            raise SystemExit(f"not found once: {old!r}")
        text = text.replace(old, new)
    articles = fetch_act.split_articles(fetch_act.normalise(text))
    if [a["article"] for a in articles] != [f"čl. {n}" for n in range(1, 47)]:
        raise SystemExit(f"unexpected articles {[a['article'] for a in articles]}")
    meta_file = FOLDER / "meta.json"
    old = json.loads(meta_file.read_text(encoding="utf8")) if meta_file.exists() else {}
    now = dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    meta = {"title": "Zakon o državljanstvu Republike Srpske", "jurisdiction": "rs", "rank": "law",
            "gazette": "Službeni glasnik Republike Srpske 59/14", "source_urls": [URL],
            "fetched_at": old.get("fetched_at", now) if args.offline else now, "consolidated": False,
            "articles": fetch_act.count_articles(articles),
            "published": {"issue": "59/14", "date": "2014-07-11", "source": "the issue list of online.slglasnik.org (gazette_toc.py --gazette rs, MH-1761)"},
            "notes": [note.replace("{unchecked}", UNCHECKED) for note in NOTES]}
    meta_file.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (FOLDER / "articles.jsonl").open("w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    print(f"corpus/rs/{FOLDER.name}: {meta['articles']} articles")
    return 0


if __name__ == "__main__":
    sys.exit(main())
