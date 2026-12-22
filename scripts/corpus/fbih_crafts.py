#!/usr/bin/env python3
"""Ingests the FBiH Zakon o obrtu i srodnim djelatnostima u Federaciji Bosne i Hercegovine (75/21; MH-754).

  python3 scripts/corpus/fbih_crafts.py [--offline] [--compare]

Why: whether a craftsman (obrtnik) can be entered in the court register decides whether the cantonal building laws that
make every contractor keep a 'rješenje o upisu u sudski registar' on site ask the impossible of craftsmen.

Text: the Tax Administration of FBiH's PDF of the law (pufbih.ba, '75/21', with the signatures 's. r.'), a text layer
read with pdf_text.pdf_lines. The Government's register links an HTML page of its own that answers 404. Division titles
(POGLAVLJE, Odjeljak) are taken out before fetch_act.split_articles and set as 'part'; lines the PDF breaks inside a
sentence are joined.

--compare prints every word or punctuation mark in which the PDFs of the Parliament of FBiH (the adopted text) and of
the Federal Ministry of Development, Entrepreneurship and Crafts differ from the text used.
Python 3 standard library and the vendored pypdf.
"""
import argparse
import datetime as dt
import difflib
import json
import re
import sys
import urllib.request
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from fetch_act import ARTICLE, ROOT, USER_AGENT, check_sequence, count_articles, split_articles  # noqa: E402
from pdf_text import pdf_lines  # noqa: E402

JURISDICTION = "fbih"
SLUG = "zakon-o-obrtu-i-srodnim-djelatnostima-u-federaciji-bosne-i-hercegovine"
TITLE = "Zakon o obrtu i srodnim djelatnostima u Federaciji Bosne i Hercegovine"
GAZETTE = "Službene novine Federacije BiH 75/21"
SOURCES = {
    "pufbih.pdf": "https://www.pufbih.ba/v1/public/upload/zakoni/"
                  "7f411-zakon-o-obrtu-i-srodnim-djelatnostima-u-fbih-75-21-novi.pdf",
    "parlament.pdf": "https://parlamentfbih.gov.ba/v2/userfiles/file/Usvojeni%20materijali_2021/Zakon-obrt-bos.pdf",
    "fmrpo.pdf": "https://fmrpo.gov.ba/wp-content/uploads/2025/04/"
                 "1-Zakon-o-obrtu-i-srodnim-djelatnostima-u-Federaciji-Bosne-i-Hercegovine-1.pdf",
}
REGISTER = ("https://fbihvlada.gov.ba/bs/hronoloski-registar-zakona-objavljenih-u-sluzbenim-novinama-federacije-bih-"
            "u-2021-godini")
PUBLISHED = {"issue": "75/21", "date": "2021-09-22",
             "source": "Government of FBiH, 'Hronološki registar zakona objavljenih u Službenim novinama Federacije "
                       "BiH u 2021. godini': '75/21 /22.9.2021./' (MH-754)"}
SIGNATURE = "Predsjedavajući Predstavničkog doma"
SECTION = re.compile(r"Odjeljak [A-E]\.")
ITEM = re.compile(r"^(\(\d+\)|[a-z]\))\s")
SECOND_PARAGRAPH = "Odredbe člana 11. st. (1) i (5)"   # čl. 88: its second, unnumbered paragraph

NOTES = [
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 75/21 of 22. 9. 2021; in force on "
    "the eighth day after publication; čl. 11 st. (1) and (5) and čl. 12 st. (3) (the procedure through the Obrtni "
    "registar) apply from six months after entry into force (čl. 88). It repealed the Zakon o obrtu i srodnim "
    "djelatnostima 35/09, 42/11 (čl. 87, not ingested), whose bylaws apply until new ones are made, where not contrary "
    "to it (čl. 86). It governs crafts, related activities and home crafts of natural persons, the Obrtni registar, "
    "training, the chambers and associations of craftsmen, and supervision (čl. 1).",
    "Text: the Tax Administration of FBiH's PDF of the law (pufbih.ba, '75/21'), an official body's copy of the law as "
    "published, not a gazette page; split by scripts/corpus/fbih_crafts.py. The Government's 2021 register links the "
    "text at http://80.65.161.138/bosanski/zakoni/2021/Zakoni/ZAKON%2020.%20o%20obrtu-bos..htm, which does not answer "
    "from the runner, and the same path on fbihvlada.gov.ba answers 404 (2026-12-22).",
    "Checked word by word (fbih_crafts.py --compare, MH-754) against the Parliament of FBiH's PDF of the adopted text "
    "(Usvojeni materijali_2021/Zakon-obrt-bos.pdf): no difference in the articles but a full stop at the end of čl. 40 "
    "st. (1), missing there. The copy of the Federal Ministry of Development, Entrepreneurship and Crafts (fmrpo.gov.ba) "
    "differs in 'OPŠTE ODREDBE' (Poglavlje I), 'FBIH' (čl. 40 st. (2)), 'rodne djelatnosti' (a title before čl. 54), "
    "'stavi (7)' (čl. 79 st. (1) tač. j), 'Vlada FBiH' (čl. 84), 'BIH' (čl. 85 st. (1)) and in punctuation.",
    "Kept as published: čl. 78 and 79 cite 'član 26. stav (1)' and 'član 2. stav (1)', articles of one unnumbered "
    "paragraph; two sections before čl. 55 and čl. 62 are both lettered 'Odjeljak D.'; the comma that ends čl. 12 "
    "st. (5); the unbalanced parentheses of čl. 81 tač. b).",
    "Amendments: the Tax Administration lists 75/21 with no amending act (pufbih.ba regulations API, read 2026-12-22). "
    "AMENDMENT_CHECK",
]
AMENDMENT_CHECK = (
    "The act lists of Službene novine FBiH 2021–2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih --match OBRT, "
    "read 2026-12-22, MH-754) list the law (75/21, 22. 9. 2021: 'Ukaz o proglašenju …') and no "
    "amending act; issues whose page lists no act and whose PDF was not conclusive are not covered: 2022/004, 005. Of "
    "the bylaws under it they list the Pravilnik o popisu obrta (42/22), the Pravilnik o izgledu i sadržaju zahtjeva za "
    "osnivanje obrta/srodne djelatnosti and the Pravilnik o minimalnim tehničkim i drugim uslovima (both 53/22), the "
    "Chamber's Pravilnik on the membership fee (52/23) and the Pravilnik o izbornoj proceduri u obrtničkim komorama "
    "(104/24); none was ingested."
)


def folder() -> Path:
    return ROOT / "corpus" / JURISDICTION / SLUG


def source(name: str, offline: bool) -> bytes:
    path = folder() / "raw" / name
    if offline:
        return path.read_bytes()
    request = urllib.request.Request(SOURCES[name], headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(request, timeout=120) as response:
        raw = response.read()
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(raw)
    return raw


def prepare(lines: list[str]) -> tuple[list[str], dict[str, str], list[str]]:
    """Lines without division titles, each article's 'part', and the joins made (for the notes)."""
    lines = lines[next(i for i, x in enumerate(lines) if x.startswith("POGLAVLJE I ")):]
    lines = lines[:next(i for i, x in enumerate(lines) if x.startswith(SIGNATURE))]
    out: list[str] = []
    parts: dict[str, str] = {}
    joins: list[str] = []
    division: list[str] = []
    chapter = section = ""
    article = ""
    for line in lines:
        heading = ARTICLE.match(line)
        if heading:
            if division:
                text = " ".join(division)
                at = SECTION.search(text)
                if text.startswith("POGLAVLJE"):
                    chapter, section = (text[:at.start()] if at else text).strip(), ""
                if at:
                    section = text[at.start():].strip()
                division = []
            article = "čl. " + heading.group(3)
            parts[article] = " / ".join(filter(None, [chapter, section]))
            out.append(line)
        elif division or line.startswith("POGLAVLJE ") or SECTION.match(line):
            division.append(line)
        elif (ITEM.match(line) or ARTICLE.match(out[-1]) or line.startswith(SECOND_PARAGRAPH)
                or (out[-1].startswith("(") and out[-1].endswith(")") and ARTICLE.match(out[-2]))):
            out.append(line)
        else:
            joins.append(f"{article} '{out[-1][-20:]}' / '{line[:20]}'")
            out[-1] += " " + line
    return out, parts, joins


def tokens(raw: bytes) -> list[str]:
    text = re.sub(r"[„“”\"]", '"', " ".join(pdf_lines(raw, ARTICLE)))
    return re.findall(r"\w+|[^\w\s]", text)


def compare() -> None:
    ours = tokens(source("pufbih.pdf", True))
    for name in ("parlament.pdf", "fmrpo.pdf"):
        other = tokens(source(name, True))
        print(f"== {name}")
        for op, i1, i2, j1, j2 in difflib.SequenceMatcher(None, ours, other, autojunk=False).get_opcodes():
            if op != "equal":
                print(f"{op}: {' '.join(ours[max(0, i1 - 4):i2 + 2])!r} | {' '.join(other[max(0, j1 - 4):j2 + 2])!r}")


def build(offline: bool) -> None:
    raw = source("pufbih.pdf", offline)
    if not offline:
        for name in ("parlament.pdf", "fmrpo.pdf"):
            source(name, False)
    lines, parts, joins = prepare(pdf_lines(raw, ARTICLE))
    articles = split_articles(lines)
    if check_sequence(articles) or len(articles) != 88:
        raise SystemExit(f"irregular articles: {len(articles)}, {check_sequence(articles)}")
    for i, a in enumerate(articles):
        if not a.get("heading"):
            raise SystemExit(f"{a['article']}: no heading")
        paragraphs = a["paragraphs"]
        if a["article"] == "čl. 88":   # two unnumbered paragraphs
            paragraphs = [p for text in paragraphs for p in text.split("\n")]
        articles[i] = {"article": a["article"], "part": parts[a["article"]], "heading": a["heading"],
                       "paragraphs": paragraphs}
    notes = [n.replace("AMENDMENT_CHECK", AMENDMENT_CHECK) for n in NOTES]
    if joins:
        notes.append("Lines the PDF breaks inside a sentence, joined (whitespace only): " + "; ".join(joins) + ".")
    meta = {
        "title": TITLE,
        "jurisdiction": JURISDICTION,
        "rank": "law",
        "gazette": GAZETTE,
        "source_urls": list(SOURCES.values()) + [REGISTER],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": notes,
    }
    base = folder()
    if (base / "meta.json").exists():   # keep what later stages added
        old = json.loads((base / "meta.json").read_text(encoding="utf8"))
        meta.update({k: old[k] for k in ("norms_partial", "validity") if old.get(k)})
    meta["published"] = PUBLISHED
    with (base / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (base / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{base.relative_to(ROOT)}: {meta['articles']} articles, {len(joins)} joins")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the PDFs in raw/ instead of downloading them")
    parser.add_argument("--compare", action="store_true", help="compare the three PDFs in raw/ word by word")
    args = parser.parse_args()
    if args.compare:
        compare()
    else:
        build(args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
