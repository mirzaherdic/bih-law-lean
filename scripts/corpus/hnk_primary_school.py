#!/usr/bin/env python3
"""Ingests the primary school law of Hercegovačko-neretvanski kanton (MH-778).

  python3 scripts/corpus/hnk_primary_school.py [--offline] [--compare]

Zakon o osnovnom odgoju i obrazovanju, Narodne novine HNŽ 5/00, 4/04, 5/04, 1/14, 7/16, 7/22. No gazette page of any of
these issues is on a free official site (corpus/sources/canton-hercegovacko-neretvanski.md, "HNK: primary school law
(MH-778)"), so the act is built from:

  * the base: the 'PROČIŠĆENI NESLUŽBENI TEKST' to 7/16 of the Zavod za školstvo Mostar (Croatian, typed; a Word-made PDF
    with a text layer, in the Wayback Machine);
  * 7/22: its one operative article, as the Government's amendment that "became part of the law" was read into the
    Assembly's minutes of 2. 8. 2022 (the day it was adopted), applied by amend.py from the edit list and checked
    against the minutes;
  * the repeal of chapter VI (čl. 93-94) by čl. 60 of the Zakon o obrazovanju odraslih HNK (4/18), checked against the
    gazette page the Ministry posts.

The law numbers no paragraph: each paragraph of the source is one entry, its list items joined to it (meta.json
paragraphs_by_position). FIXES lists every place where the reader's lines are not the source's paragraphs.

--compare prints, article by article, how the paragraphs differ in number from the Bosnian consolidation two schools post
(COPY; read by hand, the differences in substance are in the notes).
--offline uses the files already in the act's raw/ folder.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
import unicodedata
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import usk_education as usk  # noqa: E402
from fetch_act import ARTICLE, check_sequence, count_articles  # noqa: E402
from hnk_primary_school_notes import AMENDED, COURT, META, NOTES, REPEALED  # noqa: E402
from pdf_text import pdf_lines  # noqa: E402

JURISDICTION = "canton-hercegovacko-neretvanski"
SLUG = "zakon-o-osnovnom-odgoju-i-obrazovanju"
FOLDER = ROOT / "corpus" / JURISDICTION / SLUG
EDITS = HERE / "amendments" / f"{JURISDICTION}-{SLUG}.json"
ASSEMBLY = "https://skupstina-hnz-k.ba/wp-content/uploads/bsk-pdf-manager/2024/03/"

BASE, COPY = "zavod-procisceni-tekst-7-16.pdf", "os-citluk-zakon.pdf"
MINUTES, REPEAL = "skupstina-19-sjednica-hr.pdf", "sn-hnk-04-2018-obrazovanje-odraslih.pdf"
FILES = {
    BASE: {"url": "https://web.archive.org/web/20230604211521id_/http://zavod-skolstvo.ba/wp-content/uploads/2022/02/"
                  "ZAKON-O-OSNOVNOM-ODGOJU-I-OBRAZOVANJU.pdf",
           "sha256": "61cdddcb9360234d081e9ffafe4cdd1c3c6a9724e4c3e6eda864f15e0ef7043e"},
    MINUTES: {"url": ASSEMBLY + "19.-Redovna-sjednica-hrvatska-verzija.pdf",
              "sha256": "f93619236a4135915c7d18c0b7989264dfc8112d349fca84c6824fa8061b145c"},
    REPEAL: {"url": "https://www.monkshnk.gov.ba/storage/propisi/01K99KS8022QBE32SA63F7HWTW.pdf",
             "sha256": "90b21541a3e9e8b782b64c0dd3c73b685d589fa273e43a8e9e2f7e4f372ea06f"},
    COPY: {"url": "https://oscitluk.com/wp-content/uploads/Zakon-o-osnovnom-odgoju-i-obrazovanju.pdf",
           "sha256": "da64eaa431388c48f7e586ae3f072b901b9e4f60817d36bf686f9d1c7f19acac"},
}
MINUTES_WORDS = ("u članku 97, stavak 4, mijenja se i glasi: direktor škole imenuje se na razdoblje od 4 godine. Po "
                 "isteku mandata direktora, škola je dužna osobi osigurat radno mjesto u skladu sa stručnom spremom i "
                 "radnom sposobnosti. Članak 2, ovaj zakon stupa na snagu 8.-og dana od dana objave u Narodnim novinama "
                 "HNŽ-a. i on je postao sastavni dio Zakona.")

HEADING = re.compile(r"^(?:Član(?:ak)?\s*)?(\d+)\s*\.?\s*([a-z]?)\s*\.?$")
ITEM = re.compile(r"^(?:\d+\. |\d+\.a |[a-z]\.?\) |- )")
DIVISION = re.compile(r"^[IVX]+\. ?[A-ZČĆĐŠŽ]")
SECTION = re.compile(r"^\d\. [A-ZČĆĐŠŽ][^.;]*[^.;,]$")
SECTIONS = {"1. Osnivanje, djelatnost i prestanak rada osnovne škole", "3. Učenici",
            "2. Nastavni planovi i programi, te organiziranje nastave"}

# (article, the end of one piece, the start of the next, what stands between them in the source): "\n" where the reader
# joined two paragraphs or items, " " where it broke one paragraph
FIXES = [
    *[("čl. 4", a, b, "\n") for a, b in (
        ("obrazovanja su:", "a.) Omogućavanje"), ("se živi;", "b.) Osiguranje"), ("sposobnostima;", "c.) Promidžba"),
        ("vladavine zakona;", "d.) Razvijanje"), ("i svijetu;", "e.) Osiguranju"), ("vlastite osobine;", "f.) Postizanje"),
        ("za građane;", "g.) Postizanje"), ("obrazovnom sustavu;", "h.) Poticanje"), ("učenje;", "i.) Promidžba"),
        ("razvitka;", "j.) Uključivanje"))],
    ("čl. 12", "(u daljnjem tekstu:", "Pedagoški standard) i", " "),
    ("čl. 12", "(u daljnjem tekstu:", "Županija)", " "),
    ("čl. 12", "Županija)", "Pedagoškim standardom i Normativom", "\n"),
    ("čl. 18", "registriranje i dr.)", "Akt o osnivanju", "\n"),
    ("čl. 23", "izvođenje nastavnog programa", "Po zahtjevu osnivača", "\n"),
    ("čl. 33", "iz stavka", "1. ovoga članka", " "),
    ("čl. 34a", "članka 34.", "Zakona, a oni", " "),
    ("čl. 34a", "iz stavka", "3. ovog članka", " "),
    ("čl. 61", "ocjenu odličan", "(5) iz svih", " "),
    ("čl. 99", "pravima djelatnika i", "4.a obustavlja", "\n"),
    ("čl. 116", "najmanje deset", "(10) godina", " "),
]


def flat(text: str) -> str:
    return re.sub(r"\s+", " ", text)


def fetch(name: str, offline: bool) -> bytes:
    raw = usk.fetch(FILES[name]["url"], FOLDER / "raw" / name, offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != FILES[name]["sha256"]:
        raise SystemExit(f"{name}: SHA-256 {digest}, expected {FILES[name]['sha256']}")
    return raw


def fix(article: str, text: str) -> str:
    for ident, a, b, between in FIXES:
        if ident == article:
            other = " " if between == "\n" else "\n"
            if text.count(a + other + b) != 1:
                raise SystemExit(f"{article}: {a + other + b!r} found {text.count(a + other + b)} times")
            text = text.replace(a + other + b, a + between + b)
    return text


def split(lines: list[str], fixes: bool) -> list[dict]:
    """Articles of a text whose every line is a paragraph or a list item."""
    articles: list[dict] = []
    part = section = ""
    bodies: list[list[str]] = []
    for line in lines:
        line = unicodedata.normalize("NFC", line).strip()
        found = HEADING.match(line)
        if found and (line.startswith("Član") or found[2]):
            article = {"article": f"čl. {found[1]}{found[2]}"}
            if part:
                article["part"] = part
            if section:
                article["section"] = section
            articles.append(article)
            bodies.append([])
        elif DIVISION.match(line) and line.upper() == line:
            part, section = line, ""
        elif line in SECTIONS:
            section = line
        elif articles:
            bodies[-1].append(line)
    for article, body in zip(articles, bodies):
        text = "\n".join(body)
        text = fix(article["article"], text) if fixes else text
        paragraphs: list[str] = []
        for line in text.split("\n"):
            if paragraphs and ITEM.match(line):
                paragraphs[-1] += "\n" + line
            else:
                paragraphs.append(line)
        article["paragraphs"] = paragraphs
    return articles


def compare(articles: list[dict], copy: list[dict]) -> None:
    other = {a["article"]: a["paragraphs"] for a in copy}
    for a in articles:
        mine, theirs = a["paragraphs"], other.pop(a["article"], [])
        shapes = [[p.count("\n") + 1 for p in x] for x in (mine, theirs)]
        if shapes[0] != shapes[1]:
            print(a["article"], "Zavod", shapes[0], "schools' copy", shapes[1])
    print("only in the schools' copy:", ", ".join(other) or "none")


def build(offline: bool, show_compare: bool) -> int:
    articles = split(pdf_lines(fetch(BASE, offline), ARTICLE), fixes=True)
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"{SLUG}: {problems[:5]}")
    if count_articles(articles) != 136:
        raise SystemExit(f"{SLUG}: {count_articles(articles)} articles, expected 136")
    if show_compare:
        compare(articles, split(pdf_lines(fetch(COPY, offline), ARTICLE), fixes=False))
        return 0
    minutes = flat(" ".join(pdf_lines(fetch(MINUTES, offline))))
    if MINUTES_WORDS not in minutes:
        raise SystemExit("the minutes of 2. 8. 2022 do not hold the words of 7/22 as recorded")
    adult = flat(" ".join(pdf_lines(fetch(REPEAL, offline))))
    if REPEALED["čl. 93"]["footnote"] not in adult:
        raise SystemExit("4/18 čl. 60: the words recorded in meta.json 'repealed' are not on the page")
    edits = json.loads(EDITS.read_text(encoding="utf8"))
    text = next(e["text"] for e in edits if e["by"].startswith("7/22"))
    if text[0].lower() + text[1:] not in MINUTES_WORDS:
        raise SystemExit("the 7/22 edit is not the text of the minutes")
    log = amend.apply(articles, edits)
    meta = {
        "title": "Zakon o osnovnom odgoju i obrazovanju",
        "jurisdiction": JURISDICTION, "rank": "law",
        **META,
        "source_urls": [FILES[n]["url"] for n in (BASE, MINUTES, REPEAL)],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "paragraphs_by_position": True,
        "repealed": REPEALED,
        "notes": NOTES + [AMENDED, COURT, "Edits applied: " + "; ".join(log) + "."],
    }
    FOLDER.mkdir(parents=True, exist_ok=True)
    with (FOLDER / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (FOLDER / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{FOLDER.relative_to(ROOT)}: {count_articles(articles)} articles, {len(log)} edits")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the files in the act's raw/ folder")
    parser.add_argument("--compare", action="store_true", help="compare the paragraphs with the schools' Bosnian copy")
    args = parser.parse_args()
    return build(args.offline, args.compare)


if __name__ == "__main__":
    sys.exit(main())
