#!/usr/bin/env python3
"""Ingests the Zakon o upravnim sporovima Brčko Distrikta Bosne i Hercegovine (4/00, 1/01; MH-254).

  python3 scripts/corpus/brcko_zus.py [--offline]

The Assembly's laws register (skupstinabd.ba) holds the original law (Službeni glasnik Brčko Distrikta BiH 4/00)
and its only amending law (1/01, which moved the date of application in čl. 52 st. 1), both PDFs printed with
Win2PDF whose č, ć, đ, š, ž are drawn as outlines; win2pdf.py reads them. There is no consolidated text, so the
1/01 edit is applied with amend.py (scripts/corpus/amendments/brcko-<slug>.json) after checking its new text
in the amending law. --offline re-reads the originals in the act's raw/ folder.
"""
import argparse
import datetime as dt
import json
import sys
import urllib.parse
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import win2pdf  # noqa: E402
from fetch_act import ARTICLE, USER_AGENT, check_sequence, count_articles, split_articles  # noqa: E402

TITLE = "Zakon o upravnim sporovima Brčko Distrikta Bosne i Hercegovine"
SLUG = "zakon-o-upravnim-sporovima-brcko-distrikta-bosne-i-hercegovine"
FOLDER = ROOT / "corpus" / "brcko" / SLUG
EDITS = HERE / "amendments" / f"brcko-{SLUG}.json"
REGISTER = "https://skupstinabd.ba/3-zakon/ba/Zakon o upravnim sporovima Brc--ko Distrikta BiH/"
SOURCES = {
    "4/00": "000 04-00 Zakon o upravnim sporovma Brc--ko Distrikta BiH.pdf",
    "1/01": "000 01-01 Zakon o izmjenama i dopunama Zakona o upravnim sporovima.pdf",
}
# The enacting clause and the act's title; the articles start after them (the cover and the table of contents
# come before). The text ends where the Assembly's stamp starts: its Cyrillic lettering is not read (U+FFFD).
START = ["U skladu sa članom 23 Statuta Brčko Distrikta Bosne i Hercegovine, Skupština Brčko Distrikta Bosne i "
         "Hercegovine, na 7 sjednici, održanoj 03.avgusta 2000. god, usvaja", "ZAKON O UPRAVNIM SPOROVIMA"]
NOTES = [
    "Text: Assembly of Brčko District, laws register (skupstinabd.ba), folder 'Zakon o upravnim sporovima Brčko Distrikta "
    "BiH': the law as published in Službeni glasnik Brčko Distrikta BiH 4/00 (adopted 3 August 2000) and the Zakon o "
    "izmjenama i dopunama 1/01 (adopted 31 January 2001). The register lists no other act in the folder (checked "
    "2026-12-14); no official consolidated text exists, so 1/01 is applied here.",
    "1/01 čl. 1: in čl. 52 st. 1 'iza riječi «primjenjivat će se od» briše se tekst «01. januara 2001. godine» i "
    "zamjenjuje tekstom «01. aprila 2001.godine»'. The 4/00 text reads 'primjenjivaće se od 01.januara 2001. godine' "
    "(other spacing and spelling than the amending law quotes); the date is replaced as the amending law words it.",
    "Both PDFs were printed with Win2PDF: the fonts have no č, ć, đ, š, ž (nor typographic quotation marks), which are "
    "drawn as outlines between the text glyphs and read by scripts/corpus/win2pdf.py ({glyphs}). Every word holding a "
    "letter read so was checked by reading (MH-254).",
    "Left out: the cover page and table of contents before the enacting clause, and after čl. 52 the Assembly's stamp, "
    "the number 'BROJ:0-02-022-73/’00', 'Brčko,03.avgust 2000.god.' and the signature of the President of the Assembly "
    "(Mirsad Đapo). The table of contents reads 'ZAMJAMČENIH' in the title of chapter VI, the chapter title itself "
    "'ZAJAMČENIH'; the title runs over two lines ('… ZAJAMČENIH' / 'USTAVOM BiH I STATUTOM DISTIKTA', 'DISTIKTA' as "
    "published) and is joined into the 'part' of čl. 38–48.",
    "Ingested to settle BIH-0010 (MH-254); norms extracted in MH-2316, when the register's folder still held only 4/00 and "
    "1/01 (26 December 2026).",
]


def fetch(key: str, offline: bool) -> bytes:
    path = FOLDER / "raw" / SOURCES[key]
    if offline:
        return path.read_bytes()
    url = REGISTER.replace(" ", "%20") + urllib.parse.quote(SOURCES[key])
    request = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(request, timeout=60) as response:
        raw = response.read()
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(raw)
    return raw


def url(key: str) -> str:
    return REGISTER.replace(" ", "%20") + urllib.parse.quote(SOURCES[key])


def base_lines(raw: bytes) -> list[str]:
    lines = win2pdf.pdf_lines(raw, ARTICLE)
    start = next(i for i in range(len(lines)) if lines[i:i + 2] == START) + 2
    end = next(i for i, line in enumerate(lines) if i > start and win2pdf.UNKNOWN in line)
    body = lines[start:end]
    for line in body:
        if win2pdf.UNKNOWN in line:
            raise SystemExit(f"unread outline in: {line}")
    return body


# Chapter VI's title runs over two lines, the second with a lower-case letter ("BiH"), so the splitter keeps it as
# text of čl. 37; it is moved to the "part" of the chapter's articles (čl. 38–48). "DISTIKTA" as published.
CHAPTER_VI = ["VI POSTUPAK ZAŠTITE SLOBODA I PRAVA GRAĐANA ZAJAMČENIH", "USTAVOM BiH I STATUTOM DISTIKTA"]
CHAPTER_VII = "VII KAZNENE ODREDBE"


def fix_chapter_vi(articles: list[dict]) -> None:
    last = articles[36]
    tail = "\n" + "\n".join(CHAPTER_VI)
    if last["article"] != "čl. 37" or not last["paragraphs"][-1].endswith(tail):
        raise SystemExit("chapter VI title not where expected (end of čl. 37)")
    last["paragraphs"][-1] = last["paragraphs"][-1][: -len(tail)]
    title = " ".join(CHAPTER_VI)
    for article in articles[37:]:
        if article.get("part") == CHAPTER_VII:
            break
        article["part"] = title


def glyph_counts(raws: list[bytes]) -> str:
    counts: dict = {}

    def outline(subpaths, size):
        letter = win2pdf.outline(subpaths, size)
        text = letter[0] if isinstance(letter, tuple) else letter
        counts[text] = counts.get(text, 0) + 1
        return letter

    for raw in raws:
        win2pdf.pdf_text.page_lines(raw, outline=outline)
    known = {k: v for k, v in counts.items() if k != win2pdf.UNKNOWN}
    return ", ".join(f"'{k}' {v}×" for k, v in sorted(known.items(), key=lambda kv: -kv[1])) + (
        f" in both files, with the stamp; {counts.get(win2pdf.UNKNOWN, 0)} paths not read (stamp, dot leaders of the "
        "table of contents)")


def build(offline: bool) -> int:
    base, amending = fetch("4/00", offline), fetch("1/01", offline)
    articles = split_articles(base_lines(base))
    fix_chapter_vi(articles)
    sequence = check_sequence(articles)
    if sequence:
        raise SystemExit("irregular article sequence:\n  " + "\n  ".join(sequence))
    edits = json.loads(EDITS.read_text(encoding="utf8"))
    amending_text = " ".join(win2pdf.pdf_lines(amending))
    for edit in edits:
        if f"«{edit['new']}»" not in amending_text:
            raise SystemExit(f"new text {edit['new']!r} not found in 1/01")
    try:
        log = amend.apply(articles, edits)
    except amend.EditError as e:
        raise SystemExit(str(e))
    notes = list(NOTES)
    notes[2] = notes[2].format(glyphs=glyph_counts([base, amending]))
    meta = {
        "title": TITLE,
        "jurisdiction": "brcko",
        "rank": "law",
        "gazette": "Službeni glasnik Brčko Distrikta BiH 4/00, 1/01",
        "source_urls": [url("4/00"), url("1/01")],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": notes,
    }
    FOLDER.mkdir(parents=True, exist_ok=True)
    (FOLDER / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with open(FOLDER / "articles.jsonl", "w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    print(f"{FOLDER.relative_to(ROOT)}: {meta['articles']} articles ({len(log)} edits applied)")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in the act's raw/ folder")
    return build(parser.parse_args().offline)


if __name__ == "__main__":
    sys.exit(main())
