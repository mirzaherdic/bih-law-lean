#!/usr/bin/env python3
"""Builds the FBiH Zakon o zaštiti od požara i vatrogastvu (MH-1716): the gazette text of 64/09 with 77/25 applied.

  python3 scripts/corpus/fbih_fire_protection.py [--offline]

Source: the gazette pages of Službene novine Federacije BiH 64/09 (the law) and 77/25 (Zakon o izmjenama, in Croatian),
posted together in one PDF by the Federal Civil Protection Administration (fucz.gov.ba), which administers the law.
The 64/09 pages have the old Latin YU font and the layout of the sister law on protection and rescue, so the decoding
is that of fbih_disaster.py; the joiner here is its own, since list items and sub-titles ("(1) Opće mjere …") are set
differently: a line at a column's left edge continues a paragraph or is a title, a line indented 14 points opens a
paragraph or an item, one indented 31 points continues an item (or opens an indent "–" or a sub-item "a)" in it).
The letter-spaced words the text layer splits ("or gan", "sta tus") and words divided with " -" at a line end are put
together from the lists SPLIT_WORDS and KEEP_HYPHEN; --words prints what the lists do not settle.
"""
import argparse
import json
import re
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
from fbih_disaster import apply_checked, decoded_pages  # noqa: E402
from fetch_act import ARTICLE, USER_AGENT, check_sequence, count_articles  # noqa: E402

SLUG = "zakon-o-zastiti-od-pozara-i-vatrogastvu"
FOLDER = ROOT / "corpus" / "fbih" / SLUG
EDITS = HERE / "amendments" / f"fbih-{SLUG}.json"
URL = "https://fucz.gov.ba/download/42100/"
RAW = "SNFBIH-2009_64-2025_77.pdf"
FETCHED_AT = "2026-12-25"

COLUMNS = (0.0, 245.0)   # left edges of the two text columns, the same on every page of 64/09
CHAPTER = re.compile(r"^[IVX]+ - [A-ZČĆŽŠĐ ,-]+$")
SECTION = re.compile(r"^\d{1,2}\. [A-ZČĆŽŠĐ][^.;:]*$")
SUBTITLE = re.compile(r"^\(\d{1,2}\) [A-ZČĆŽŠĐ][^.;:]*$")
ITEM = re.compile(r"^\d{1,2}\) ")
SUBITEM = re.compile(r"^([a-zčćžšđ]\)|[-–]) ")
FIRST, LAST = "I - OSNOVNE ODREDBE", "Predsjedavajući"

# Compounds whose hyphen is part of the word, also at a line end.
KEEP_HYPHEN = ["kantonu", "gradu", "kulturno", "tehničko"]
# Words the text layer splits by letter-spacing: as extracted -> as printed.
SPLIT_WORDS = {
    "or gan": "organ", "Or gan": "Organ", "pe riod": "period", "sta tus": "status", "STA TUS": "STATUS",
    "pro gram": "program", "Pro gram": "Program", "elementi ma": "elementima", "da tum": "datum",
    "trans port": "transport", "preven tive": "preventive", "stu pa": "stupa", "ho teli": "hoteli",
    "željezni čke": "željezničke",
}


NOTES = [
    "Not an official consolidated text: none was found on an official site, so the text is the original law (Službene novine "
    "Federacije BiH 64/09, 12. 10. 2009, in Bosnian) with the Zakon o izmjenama 77/25 (8. 10. 2025, in Croatian) applied "
    "(MH-1716; scripts/corpus/fbih_fire_protection.py, edit list scripts/corpus/amendments/fbih-zakon-o-zastiti-od-pozara-i-"
    "vatrogastvu.json). 77/25 čl. 1 and 2 replace čl. 112 and 114 whole; čl. 3 is its entry into force. The two articles keep "
    "the Croatian wording of 77/25 ('zapovjednik vatrogasne postrojbe', 'stavak', 'članak', 'proračun') and are the only ones that "
    "number their paragraphs '(1)'. Before 77/25, čl. 112 fixed the pay for passive duty at 15% for each hour and čl. 114 "
    "raised the pay 'za 30%', now 'do 30%', and also covered the Federal Administration's unit.",
    "Source: the gazette pages of both issues in one PDF of the Federal Civil Protection Administration (Federalna uprava "
    "civilne zaštite, fucz.gov.ba), which administers the law. The 64/09 text layer in the copy on the site of the "
    "Srednjobosanski kanton administration (kucz.sbk-ksb.gov.ba, Zakon_pozar_vatrogastvo.pdf) is the same line for line; it lacks 77/25.",
    "The 64/09 pages are set in 'CC-TimesRoman', a Latin YU font (scripts/corpus/yu_fonts.py), decoded by yu_font.py; words are "
    "separated at gaps of 0.12 em. The unit in čl. 151 st. 1 tač. 4 and st. 2 tač. 2 has the letter 'W' in the text layer ('35 MW'), a code "
    "point this font draws as 'NJ', so the decoded text reads '35 MNJ'; megawatts are meant. Letter-spaced words that the text "
    "layer splits ('or gan', 'pe riod', 'sta tus', 'pro gram') are joined. The promulgation decree, the law's title and "
    "the signatures are left out.",
    "Paragraphs are not numbered in 64/09 and are cited by position; list items ('1)', '–') stand on their own lines inside "
    "their paragraph. 'part' is the chapter, 'section' the numbered title with its sub-title after ' / '. Articles have no titles.",
    "Slips of 64/09 kept as printed: 'podjeljen' (čl. 2), 'preuzetom obavezom … zaštite od požara je;' (čl. 2 tač. 25), 'podzima' (čl. 13), "
    "'propisinih' (čl. 35), 'isparavnosti', 'najmnje' (čl. 39), 'procuduri' (čl. 40), 'doborovoljnom' (čl. 78), 'stožera' (čl. 96), "
    "'ministrastvo' in several articles, 'vatriogasna' (čl. 137), 'naftni glas' (čl. 161 tač. 4), 'kaznt iće se' (čl. 169), "
    "'iz člana 148. stava 1. tačka 2) ovog člana' (čl. 149 st. 1). Čl. 127 ends without a full stop.",
    "The act lists of Službene novine FBiH 2009 to 2026 (gazette_toc.py --gazette fbih --match VATROGAS --match POŽAR, 2026-12-25) "
    "show no other act amending the law than 77/25; the issues 2012/072, 2018/090, 2019/059, 2019/061, 2022/004 and 2022/005 have no "
    "conclusive list.",
    "Constitutional Court of the FBiH: a series of judgments found that čl. 114 (and čl. 112) of 64/09 breached the right to "
    "local self-government of the municipalities that asked, as they put obligations on them without funds (U-9/16, U-2/17, U-14/17, U-17/17, "
    "U-20/17, U-21/17, U-27/17, U-6/18, U-24/18, U-35/18, U-5/19: 'u dijelovima koji glase: za 30%'); later requests "
    "were rejected as already decided (U-18/21, U-54/23). They concern the wording before 77/25, which replaced both articles. A "
    "request on čl. 113 (U-25/25, Ključ) was withdrawn, 17. 3. 2026. Read as listed in documentation/maintenance/mh-1152-judgments.tsv "
    "(operative parts, from the Internet Archive's copies of the Court's pages); the gazette texts were not read.",
    "Constitutional Court of FBiH (MH-1480, read 2026-12-25): two more judgments of the same series on čl. 114 "
    "of 64/09, U-34/16 of 14. 6. 2017 (Službene novine Zeničko-dobojskog kantona 9/17) and U-66/17 of 27. 11. "
    "2018 (Lukavac; Službene novine Tuzlanskog kantona 17/18); 77/25 has since replaced the article.",
]


def fetch(offline: bool) -> bytes:
    path = FOLDER / "raw" / RAW
    if offline:
        return path.read_bytes()
    request = urllib.request.Request(URL, headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(request, timeout=180) as response:
        raw = response.read()
    if raw[:4] != b"%PDF":
        raise SystemExit(f"{URL} did not return a PDF")
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(raw)
    return raw


def left_of(line) -> float:
    return line.x0 - max(c for c in COLUMNS if c - 4 <= line.x0)


def glue(last: str, text: str, hyphens: list[str]) -> str:
    """Joins a line to the text before it, undoing a word division at the line end ('podje -' / 'ljen', 'nor-' / 'me')."""
    m = re.search(r"([^\W\d_]+) ?-$", last)
    if not m or not text[:1].islower():
        return last + " " + text
    if any(m.group(1).endswith(k) for k in KEEP_HYPHEN):
        return last + (" " if last.endswith(" -") else "") + text
    hyphens.append(m.group(1) + "|" + re.split(r"\W", text)[0])
    return last[:m.end(1)] + text


def units_of(pages) -> tuple[list[list[str]], list[str]]:
    units: list[list[str]] = []
    hyphens: list[str] = []
    for lines in pages:
        for line in lines:
            if line.text.startswith(LAST):
                units.append(["X", LAST])   # the signatures after čl. 176
                return units, hyphens
            text, left = line.text, left_of(line)
            last = units[-1][0] if units else None
            title = CHAPTER.match(text) or SECTION.match(text) or SUBTITLE.match(text)
            if ARTICLE.match(text):
                units.append(["H", text])
            elif last == "T" and not title and (left < 4 or text.isupper()):
                units[-1][1] += " " + text       # a title over two lines
            elif left < 4:
                if title and (CHAPTER.match(text) or not last == "P" or re.search(r"[.;:]$", units[-1][1])):
                    units.append(["T", text])
                elif last in ("P", "T"):
                    units[-1][1] = glue(units[-1][1], text, hyphens)
                else:
                    units.append(["X", text])
            elif left < 22 and ITEM.match(text) and last == "P":
                units[-1][1] += "\n" + text
            elif left < 40 and SUBITEM.match(text) and last == "P":
                units[-1][1] += "\n" + text
            elif left < 22:
                units.append(["P", text])
            elif left < 50 and last == "P":
                units[-1][1] = glue(units[-1][1], text, hyphens)
            else:
                units.append(["X", text])
    return units, hyphens


def base_articles(pages) -> tuple[list[dict], list[str]]:
    units, hyphens = units_of(pages)
    start = next(i for i, u in enumerate(units) if u[1] == FIRST)
    end = next(i for i, u in enumerate(units) if u[1] == LAST)
    articles: list[dict] = []
    part = section = sub = ""
    for kind, text in units[start:end]:
        for split, word in SPLIT_WORDS.items():
            text = re.sub(rf"\b{split}\b", word, text)
        if kind == "T":
            if CHAPTER.match(text):
                part, section, sub = text, "", ""
            elif SECTION.match(text):
                section, sub = text, ""
            else:
                sub = text
        elif kind == "H":
            m = ARTICLE.match(text)
            article = {"article": f"čl. {m.group(3)}{m.group(4)}", "part": part}
            if section:
                article["section"] = section + (" / " + sub if sub else "")
            article["paragraphs"] = []
            articles.append(article)
        elif kind == "P" and articles:
            articles[-1]["paragraphs"].append(text)
        else:
            raise SystemExit(f"text outside an article: {kind} {text[:80]!r}")
    problems = check_sequence(articles)
    if problems:
        raise SystemExit("irregular article sequence: " + "; ".join(problems))
    return articles, hyphens


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--words", action="store_true", help="print the line-end hyphens dropped and the titles")
    args = parser.parse_args()
    raw = fetch(args.offline)
    pages = decoded_pages(raw)
    cut = next(i for i, p in enumerate(pages) if p and p[0].text.startswith("Godina XXXII - Broj 77"))
    articles, hyphens = base_articles(pages[:cut])
    if args.words:
        print(hyphens)
    edits = json.loads(EDITS.read_text(encoding="utf8")) if EDITS.exists() else []
    apply_checked(articles, edits, {"77/25": [line.text for p in pages[cut:] for line in p]})
    FOLDER.mkdir(parents=True, exist_ok=True)
    meta = {
        "title": "Zakon o zaštiti od požara i vatrogastvu",
        "jurisdiction": "fbih",
        "rank": "law",
        "gazette": "Službene novine Federacije BiH 64/09, 77/25",
        "source_urls": [URL],
        "fetched_at": FETCHED_AT,
        "published": {"issue": "64/09", "date": "2009-10-12",
                      "source": "running header of the gazette pages of 64/09 ('Ponedjeljak, 12.10.2009.')"},
        "consolidated": False,
        "paragraphs_by_position": True,
        "articles": count_articles(articles),
        "notes": NOTES + ["Words divided with a hyphen at a line end and joined: " + ", ".join(h.replace("|", "-") for h in hyphens) + "."],
    }
    (FOLDER / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with open(FOLDER / "articles.jsonl", "w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    print(count_articles(articles))
    return 0


if __name__ == "__main__":
    sys.exit(main())
