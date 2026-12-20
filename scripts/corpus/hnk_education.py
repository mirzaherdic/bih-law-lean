#!/usr/bin/env python3
"""Ingests the higher education law of Hercegovačko-neretvanski kanton (roadmap phase 5; MH-202).

  python3 scripts/corpus/hnk_education.py [--offline] [--compare]

The canton's laws on primary, secondary and higher education (corpus/sources/canton-hercegovacko-neretvanski.md,
"HNK: education laws (MH-202)"):

  * Zakon o visokom obrazovanju u Hercegovačko-neretvanskom kantonu, Službene novine HNK 4/12 (item 91), no amending
    act in the Assembly's lists of adopted acts 1998–2024: ingested here, as published (the Bosnian edition);
  * Zakon o osnovnom odgoju i obrazovanju (5/00, 4/04, 5/04, 1/14, 7/16, 7/22) and Zakon o srednjoškolskom odgoju i
    obrazovanju (8/00, 4/04, 5/04, 8/06): no gazette text of the original acts or of their amending acts on an
    official site; the two unofficial consolidations of the secondary law disagree in substance, and the primary
    law's amendment 7/22 was not found: not ingested, filed as a follow-up (see the sources record).

Source: the gazette pages of Službene novine HNK 4/12 (pages 1–24 of the issue, the Bosnian edition; one column, a
text layer with ToUnicode) posted by the Ministry of Education, Science, Culture and Sport in its register 'Propisi'
(monkshnk.gov.ba). The reading is usk_education.py's: the running header ('13. april, 2012. Broj 4 Strana N SLUŽBENE
NOVINE Hercegovačko-neretvanskog kantona') dropped, lines joined into paragraphs, a hyphen at a line end kept (the
issue divides no word at a line end: each of its line-end hyphens joins a compound, listed and checked), lines
broken at a page end rejoined, the act cut from its title to the signature, the articles split with
fetch_act.split_articles. The Croatian edition (Narodne novine HNŽ 4/12, also posted by the Ministry) is split the
same way and compared paragraph by paragraph (--compare lists the articles whose shape differs).

--offline uses the files already in the act's raw/ folder.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import usk_education as usk  # noqa: E402
from fetch_act import check_sequence, count_articles, split_articles  # noqa: E402

JURISDICTION = "canton-hercegovacko-neretvanski"
GAZETTE_NAME = "Službene novine Hercegovačko-neretvanskog kantona"
MINISTRY = "https://www.monkshnk.gov.ba"
REGISTER = MINISTRY + "/hr/propisi"

# Each file read (2026-12-20): its URL on the Ministry's site and the SHA-256 of the copy read.
FILES = {
    "sn-hnk-04-2012.pdf": {
        "url": MINISTRY + "/storage/propisi/01K94P1CS5A2KEBAWQG0D9Z0SC.pdf",
        "sha256": "58cfa434b8d79bbefb5494a195ce9fdbecfd5ebd8edc719bfa1f358d6b27c7c0"},
    "nn-hnz-04-2012.pdf": {
        "url": MINISTRY + "/storage/propisi/01K94P2PW9VQCZ9VEA5VFPZWSN.pdf",
        "sha256": "ea2b8902869d4949ee871997a8ddc600291d5dc72545923f42ea584c8fef4e63"},
}

SLUG = "zakon-o-visokom-obrazovanju-u-hercegovacko-neretvanskom-kantonu"
ACT = {
    "title": "Zakon o visokom obrazovanju u Hercegovačko-neretvanskom kantonu",
    "file": "sn-hnk-04-2012.pdf",
    "start": "ZAKON", "end": "Bosna i Hercegovina Federacija Bosne i Hercegovine",
    "expected": 141,
    "compounds": ["Hercegovačko-neretvanskog", "naučno-istraživački", "naučno-nastavna", "naučno-nastavnog",
                  "naučno-nastavno", "penzijsko-invalidskom", "senata/nastavno-naučnog",
                  "umjetničko-nastavna", "umjetničko-nastavno"],
    # misprinted article headings, read on the pages: 'Člana 78.', 'Člana 90.'; a section title printed without a
    # space after its number ('1.Upravni odbor', over čl. 43; the next ones are '2. Rektor i dekan/direktor',
    # '3. Senat'): the space added so that the splitter reads it as a title
    "fixes": [("Člana 78.", "Član 78."), ("Člana 90.", "Član 90."), ("1.Upravni odbor", "1. Upravni odbor")],
    # a paragraph number printed with a space inside its parentheses (čl. 113: '(2 ) Studijski program drugog
    # ciklusa …'), which the splitter would not read as a paragraph: the space taken out
    "spacing": [("(2 ) Studijski program drugog ciklusa", "(2) Studijski program drugog ciklusa")],
    # an article title the reader joins to the sub-title printed after it (čl. 62: 'A) Univerzitet')
    "headings": ["( Naučno-nastavna, umjetničko-nastavna i nastavna zvanja )"],
    # lines that are paragraphs of their own, not lines of the paragraph before: čl. 34 '3) Propis …' (printed '3)'
    # for '(3)'; the Croatian edition prints '(3)'), kept as printed; čl. 62 'B) Visoka škola', the sub-title over
    # st. (2) (as 'A) Univerzitet' is over st. (1))
    "own_paragraph": [("čl. 34", "3) Propis o sadržaju javnih isprava"), ("čl. 62", "B) Visoka škola")],
}
COPY = {
    "title": "Zakon o visokom obrazovanju u Hercegovačko-neretvanskoj županiji (Croatian edition)",
    "file": "nn-hnz-04-2012.pdf",
    "start": "ZAKON", "end": "Bosna i Hercegovina Federacija Bosne i Hercegovine",
    "fixes": [], "spacing": [], "headings": [], "own_paragraph": [],
}

# a number in parentheses that a line break of the source put at a line's start, inside a sentence ('u roku od
# osam' / '(8) dana obavijestiti'): not a paragraph number
CONTINUED = re.compile(r"^\(\d+\) [a-zčćđšž]")


def fetch(name: str, offline: bool) -> bytes:
    path = ROOT / "corpus" / JURISDICTION / SLUG / "raw" / name
    raw = usk.fetch(FILES[name]["url"], path, offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != FILES[name]["sha256"]:
        raise SystemExit(f"{name}: SHA-256 {digest}, expected {FILES[name]['sha256']}")
    return raw


def rejoin(lines: list[str], hyphens: list[tuple[str, str]]) -> tuple[list[str], list[str]]:
    """usk_education.rejoin, and a line opening with a number in parentheses that continues a sentence (CONTINUED)
    is joined to the line before."""
    merged: list[str] = []
    joined: list[str] = []
    for line in lines:
        if usk.MASTHEAD.match(line):
            raise SystemExit(f"masthead line inside the act: {line!r}")
        if merged and ((CONTINUED.match(line) and re.search(r"[a-zčćđšž]$", merged[-1]))
                       or usk.broken(merged[-1], line)):
            joined.append(f"{merged[-1][-25:]!r} / {line[:25]!r}")
            merged[-1] = usk.join(merged[-1], line, hyphens)
        else:
            merged.append(line)
    return merged, joined


def articles_of(raw: bytes, act: dict, allow_irregular: bool = False) -> tuple[list[dict], dict]:
    lines, hyphens = usk.joined_lines(raw)
    for old, new in act["fixes"]:
        found = [i for i, line in enumerate(lines) if line == old]
        if len(found) != 1:
            raise SystemExit(f"{act['title']}: {old!r} found {len(found)} times")
        lines[found[0]] = new
    for old, new in act["spacing"]:
        found = [i for i, line in enumerate(lines) if line.startswith(old)]
        if len(found) != 1:
            raise SystemExit(f"{act['title']}: {old!r} found {len(found)} times")
        lines[found[0]] = new + lines[found[0]][len(old):]
    start = lines.index(act["start"])
    end = next(i for i in range(start, len(lines)) if lines[i].startswith(act["end"]))
    lines, joined = rejoin(lines[start:end], hyphens)
    for heading in act["headings"]:
        found = [i for i, line in enumerate(lines) if line.startswith(heading + " ")]
        if len(found) != 1:
            raise SystemExit(f"{act['title']}: title {heading!r} found {len(found)} times before a paragraph")
        i = found[0]
        lines[i:i + 1] = [heading, lines[i][len(heading) + 1:]]
    text = "\n".join(lines)
    kept = sorted({f"{a}-{b}" for a, b in hyphens if f"{a}-{b}" in text})
    articles = usk.unmask(split_articles(usk.mask(lines), allow_irregular=allow_irregular))
    for article, opening in act["own_paragraph"]:
        a = next(a for a in articles if a["article"] == article)
        found = [(i, k) for i, p in enumerate(a["paragraphs"]) for k, line in enumerate(p.split("\n"))
                 if k and line.startswith(opening)]
        if len(found) != 1:
            raise SystemExit(f"{article}: {opening!r} found {len(found)} times as a line inside a paragraph")
        i, k = found[0]
        parts = a["paragraphs"][i].split("\n")
        a["paragraphs"][i:i + 1] = ["\n".join(parts[:k]), "\n".join(parts[k:])]
    return articles, {"joined": joined, "kept": kept}


def compare(articles: list[dict], offline: bool) -> list[str]:
    """Articles whose paragraphs or list lines differ in number from the Croatian edition's (read by hand)."""
    other = {a["article"]: a for a in articles_of(fetch(COPY["file"], offline), COPY, allow_irregular=True)[0]}
    out = []
    for a in articles:
        b = other.get(a["article"])
        shape = [len(p.split("\n")) for p in a["paragraphs"]]
        if b is None or shape != [len(p.split("\n")) for p in b["paragraphs"]]:
            out.append(a["article"])
    return out


NOTES = [
    "Original text, the current version: Službene novine Hercegovačko-neretvanskog kantona 4/12 of 13. 4. 2012 "
    "(item 91, pages 1–24; adopted by the Assembly of the canton on 19. 3. 2012, Broj: 02-01-XII-091/12). It enters "
    "into force on the eighth day after its publication (čl. 141); on that day the Zakon o univerzitetu (Službeni list "
    "SRBiH 39/90; Službeni list RBiH 3/93, 24/93, 13/94) and the Zakon o Sveučilištu (Narodni list HR HB 32/94, 24/95, "
    "38/95, 16/96, 44/96) cease to apply in the canton (čl. 139 st. (1)). No amending act, authentic interpretation "
    "or correction found (see the amendment check).",
    "Language edition: the gazette appears in two editions, Službene novine Hercegovačko-neretvanskog kantona "
    "(Bosnian) and Narodne novine Hercegovačko-neretvanske županije (Croatian), with the same issue numbers; the "
    "Ministry posts the pages of 4/12 in both. The Bosnian edition is read here; the Croatian one was split the same "
    "way and compared paragraph by paragraph (scripts/corpus/hnk_education.py --compare).",
]

AMENDMENT_CHECK = (
    "Amendment check (2026-12-20, MH-202): the Assembly's yearly lists of the acts it adopted, as published in the "
    "gazette ('Popis usvojenih akata u Skupštini HNK u YYYY. godini', 1998–2024, skupstina-hnz-k.ba, 'Popis usvojenih "
    "akata'; 27 years, 2022 in two files, all with a text layer) list the law in 4/12 (item 13 of the 2012 list, "
    "printed 'Skupština o visokom obrazovanju u Hercegovačko-neretvanskom kantonu') and no act amending or "
    "interpreting it; the Ministry's register 'Propisi' (monkshnk.gov.ba, 43 entries, read 2026-12-20) lists the law "
    "as 'Broj: 4/12' alone, next to its bylaws of 2012–2024 (7/12, 1/13, 4/14, 9/14, 8/24, 15/24). Not checked: the "
    "gazette's issues of 2025 and 2026 (no list for those years on the Assembly's site, and the gazette has no free "
    "archive) beyond the Assembly's news of its sessions (skupstina-hnz-k.ba posts of 2025–2026: no higher education "
    "law adopted); decisions of the Constitutional Court of the Federation published only in Službene novine FBiH.")


def build(offline: bool, show_compare: bool) -> int:
    folder = ROOT / "corpus" / JURISDICTION / SLUG
    raw = fetch(ACT["file"], offline)
    articles, report = articles_of(raw, ACT)
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"{SLUG}: {problems[:5]}")
    if report["kept"] != sorted(ACT["compounds"]):
        raise SystemExit(f"{SLUG}: line-end hyphens {report['kept']}, listed {sorted(ACT['compounds'])}")
    if count_articles(articles) != ACT["expected"]:
        raise SystemExit(f"{SLUG}: {count_articles(articles)} articles, expected {ACT['expected']}")
    if show_compare:
        print("differ from the Croatian edition (read by hand):", ", ".join(compare(articles, offline)))
    meta = {
        "title": ACT["title"],
        "jurisdiction": JURISDICTION,
        "rank": "law",
        "gazette": f"{GAZETTE_NAME} 4/12",
        "published": {"issue": "4/12", "date": "2012-04-13",
                      "source": "the running header of the issue's pages: '13. april, 2012. Broj 4 Strana 1'"},
        "source_urls": [FILES[ACT["file"]]["url"]],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": NOTES + [
            f"Source: the gazette pages of {GAZETTE_NAME} 4/12 (Bosnian edition), posted by the Ministry of "
            f"Education, Science, Culture and Sport of the canton in its register 'Propisi' ({REGISTER}, entry 'Zakon "
            f"o visokom obrazovanju u HNK, Zakon, Službene novine HNK, Visoko obrazovanje i nauka, Broj: 4/12'): "
            f"{FILES[ACT['file']]['url']} (SHA-256 {FILES[ACT['file']]['sha256']}). Read 2026-12-20. The Croatian "
            f"edition, compared: {FILES[COPY['file']]['url']} (SHA-256 {FILES[COPY['file']]['sha256']}).",
            "Text as extracted (scripts/corpus/hnk_education.py, reading as scripts/corpus/usk_education.py): the "
            "running header of each page dropped; the issuing body and the item number above the title and the "
            "signature below čl. 141 are left out.",
            f"Lines rejoined where the layout step broke a paragraph at a page end or put a number in parentheses "
            f"that continues a sentence at a line's start ({len(report['joined'])}): " + "; ".join(report["joined"])
            + ".",
            "Hyphens at line ends: the issue divides no word at a line end; its line-end hyphens join compounds and "
            "are kept: " + ", ".join(report["kept"]) + ".",
            "Printing slips, read on the pages: the headings of čl. 78 and čl. 90 are printed 'Člana 78.', 'Člana "
            "90.' (written 'Član'); the section title over čl. 43 is printed '1.Upravni odbor' (a space added); čl. 113 "
            "numbers its second paragraph '(2 )' (the space taken out, so that it is st. (2)). "
            "Kept as printed: čl. 34 numbers its third paragraph '3)' (the Croatian edition '(3)'), kept as a "
            "paragraph of its own; čl. 62 prints the sub-titles 'A) Univerzitet' over st. (1) and 'B) Visoka škola' "
            "over st. (2), each kept as an unnumbered paragraph; article titles keep the spaces the issue prints "
            "inside their parentheses ('( Predmet Zakona )').",
            "Compared with the Croatian edition (paragraphs and list lines of every article; --compare lists čl. 4, "
            "14, 29, 30, 40, 49, 62, 80, 129 and 139, each read): the editions agree in every paragraph; the "
            "differences are the Croatian edition's line breaks (list items printed on one line in čl. 4, 40 and "
            "129; a heading 'Članak 30) (Zabrana rada)' its reader joins to čl. 29; a line break inside a paragraph "
            "in čl. 14 st. (10), 49 st. (3), 80 st. (4) and 139 st. (2)) and the sub-titles the Bosnian edition prints "
            "inside čl. 62.",
            AMENDMENT_CHECK,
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
            if key in previous and key not in meta:
                meta[key] = previous[key]
    old.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {count_articles(articles)} articles; joined {len(report['joined'])}")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the files in the act's raw/ folder")
    parser.add_argument("--compare", action="store_true", help="list the articles whose paragraphs or list lines "
                        "differ in number from the Croatian edition's")
    args = parser.parse_args()
    return build(args.offline, args.compare)


if __name__ == "__main__":
    sys.exit(main())
