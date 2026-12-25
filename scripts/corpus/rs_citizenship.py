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
# The gazette pages of 59/14 as the ministry posted them (text layer, Cyrillic); read as a check, not the source of the text (MH-1767).
GAZETTE = "https://web.archive.org/web/20230322120526id_/https://www.vladars.net/sr-SP-Cyrl/Vlada/Ministarstva/muls/Documents/Zakon%20o%20dr%C5%BEavljanstvu%20Republike%20Srpske.pdf"
NOTES = [
    "Text: the National Assembly's adopted text (No 01-551/14, 10 April 2014), in Latin. Labels '(1)', '(2)', '(3)' in čl. 11, 13, 15, 16, 24 and 27 "
    "and '1.' above čl. 6 are Word list numbers. Two words run together are separated (čl. 6 tač. b, čl. 31 st. 1). (MH-1761)",
    "Check: compared word by word with the gazette pages of 59/14 of 11 July 2014 (the second URL, the Ministry of Administration and Local Self-Government's copy, Wayback Machine; "
    "MH-1767). All 46 articles agree, čl. 13 st. 1 included ('уз испуњавање услова из члана 11. овог закона'). The gazette differs only in form, and the text here keeps the "
    "Assembly's: čl. 1 'уређују' for 'uređuje', čl. 11 st. 2 'прирођењем неће се' for 'se neće', čl. 36 st. 3 'посједују' for 'posjeduje', čl. 38 'која су се … настанила' for "
    "'koja su … nastanili', čl. 44 'и члана 34.' for 'i 34.', and no comma in one or more places of čl. 10, 11, 16, 22, 23, 24, 30, 31 and 39. Quote these places from the gazette.",
    "The gazette prints before the law that the Council for the protection of vital interests of the Constitutional Court of Republika Srpska found no violation of the vital national interest of the Bosniak "
    "people in it (UV-2/14, 25 June 2014, Službeni glasnik RS 57/14). The UNHCR's English translation (Refworld, refworld.org/pdfid/3dea26eb4.pdf) names in čl. 13 st. 1 only "
    "'Article 11 paragraph (2) sub-paragraphs b) and f)': the gazette does not, so do not rely on the translation.",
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
            "gazette": "Službeni glasnik Republike Srpske 59/14", "source_urls": [URL, GAZETTE],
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
