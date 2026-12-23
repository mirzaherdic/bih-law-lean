#!/usr/bin/env python3
"""Ingests the FBiH rulebook on specialisations and subspecialisations of health workers and health associates, 75/20 (MH-1159).

  python3 scripts/corpus/fbih_specialisations.py [--offline]

Source: the gazette pages the Federal Ministry of Health posts (fmoh.gov.ba/stranica/13/specijalizacija), Bosnian text, with a text layer.
Its first page is drawn in overlapping tiles, each clipping the letters at its edge, and the letters on an edge are drawn in both tiles:
first_page() drops the second drawing and reads each column from its letters. The amending acts are applied from
scripts/corpus/amendments/fbih-<slug>.json (amend.py); of 99/21 only čl. 45b and 45c could be read (notes). Prilog 1 to 3 (branches and
their duration, MH-1177) are read by fbih_specialisations_annexes.py, their norms written by fbih_specialisations_annex_norms.py. --offline reads the files in raw/. Python 3 standard library and the vendored pypdf.
"""
import argparse
import datetime as dt
import io
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
import fbih_specialisations_annexes as annexes  # noqa: E402
import pdf_text  # noqa: E402
from fbih_register_bylaws_2 import folder, raw_file  # noqa: E402
from fbih_register_bylaws_3 import fixed  # noqa: E402
from fbih_specialisations_notes import NOTES  # noqa: E402
from fetch_act import ARTICLE, check_sequence, count_articles  # noqa: E402

SLUG = "pravilnik-o-specijalizacijama-i-subspecijalizacijama-zdravstvenih-radnika-i-zdravstvenih-saradnika"
TITLE = "Pravilnik o specijalizacijama i subspecijalizacijama zdravstvenih radnika i zdravstvenih saradnika"
FMOH = "https://fmoh.gov.ba/uploads/files/"
URL = FMOH + "Pravilnik o spec. i subspec. zdravstvenih radnika i saradnika 75_20.pdf"
EDITS = HERE / "amendments" / f"fbih-{SLUG}.json"
MIDDLE = 300        # the x between the two columns of page 1
TOPS = (473, 505)   # page 1: the text of each column starts below the masthead and the act's number
SECOND_PAGE = "c) da imaju u stalnom radnom odnosu najmanje dva specijalista"
FIXES = [
    # lines the page breaks inside a list of numbers, which pdf_text reads as the start of a paragraph
    ("iz st. (1) i\n(2) ovog člana", "iz st. (1) i (2) ovog člana"), ("člana 154. st.\n(3) i (5) Zakona", "člana 154. st. (3) i (5) Zakona"),
    ("saradnik\n- psiholog sa tri", "saradnik - psiholog sa tri"),
    # words divided at a line, column or page end
    ("subspecija-\nlizantskog", "subspecijalizantskog"), ("medicinskobiohemijske", "medicinsko-biohemijske"),
    ("naučnoistraživačku", "naučno-istraživačku"),
    ("subspecijаlističkog", "subspecijalističkog"),     # a Cyrillic 'а' in a Latin word
]
DIFFER = ["čl. 5", "čl. 17", "čl. 21"]     # read in both texts: see the notes
DIVISION = re.compile(r"[IVX]+\. (?:- |– )?[A-ZČĆĐŠŽ]")
SECTION = re.compile(r"Odjeljak [A-Z]\. ")
STARTS = re.compile(r"\(\d+\) |[a-z]\) |- ")


def first_page(raw: bytes) -> list[str]:
    """The lines of page 1, column by column, each letter once."""
    reader = pdf_text.pypdf.PdfReader(io.BytesIO(raw))
    letters: list = []
    for piece in pdf_text.PageReader(reader).page(reader.pages[0]):
        if piece.text.strip() and piece.y < TOPS[piece.x0 >= MIDDLE] and not any(
                q.text == piece.text and abs(q.x0 - piece.x0) < 1.2 and abs(q.y - piece.y) < 1 for q in letters):
            letters.append(piece)
    out: list[str] = []
    for right in (False, True):
        rows: dict[float, list] = {}
        for piece in letters:
            if (piece.x0 >= MIDDLE) == right:
                rows.setdefault(next((y for y in rows if abs(y - piece.y) < 2), piece.y), []).append(piece)
        for y in sorted(rows, reverse=True):
            row, text = sorted(rows[y], key=lambda p: p.x0), ""
            for before, piece in zip([None, *row], row):
                text += (" " if before and piece.x0 - before.x1 > 1 else "") + piece.text
            out.append(text)
    return out


def joined(lines: list[str]) -> list[str]:
    """One line per heading, title, paragraph or list item; words divided at a line end are put together."""
    out: list[str] = []
    for line in lines:
        opens = STARTS.match(line) or re.fullmatch(r"Član \d+\.", line) or DIVISION.match(line) or line.startswith("(")
        if not out or opens or re.fullmatch(r"Član \d+\.", out[-1]):
            out.append(line)
        elif out[-1].endswith("-") and not out[-1].endswith(" -"):
            out[-1] = out[-1][:-1] + line
        else:
            out[-1] += " " + line
    return out


def text_of(raw: bytes) -> str:
    lines = first_page(raw)
    first = joined(lines[next(i for i, x in enumerate(lines) if DIVISION.match(x)):])
    preamble = " ".join(lines[:lines.index("PRAVILNIK")])
    rest = "\n".join(re.sub(r"\s+", " ", x).strip() for x in pdf_text.pdf_lines(raw, ARTICLE))
    rest = rest[rest.index("\n" + SECOND_PAGE) + 1:]
    rest = rest[:rest.index("\nBroj 02-02-6396-1/20")]
    return preamble + "\n" + "\n".join(first) + "\n" + fixed(rest, FIXES)


def titled(text: str) -> tuple[str, str]:
    """'(Title) text': the title in its brackets, which may hold brackets, and what follows."""
    depth = 0
    for i, letter in enumerate(text):
        depth += (letter == "(") - (letter == ")")
        if not depth:
            return text[:i + 1], text[i + 1:].strip()
    raise SystemExit(f"title without an end: {text[:60]}")


def shape(paragraphs: list[str]) -> str:
    """The labels and numbers of an article, which the language versions share."""
    return " ".join(re.findall(r"\d+|\b[a-h]\)", " ".join(paragraphs)))


def compare(articles: list[dict], raw: bytes) -> None:
    """Each article has the labels and numbers of the Croatian text of the same pages (from its Članak 1.), except where read otherwise."""
    lines = pdf_text.pdf_lines(raw, ARTICLE)
    found: dict[str, list[str]] = {}
    for line in lines[lines.index("Članak 1."):]:
        if line.startswith("Broj 02-02-6396-1/20"):
            break
        if head := re.fullmatch(r"Članak (\d+)\.", line):
            found[f"čl. {head[1]}"] = []
        elif not DIVISION.match(line):
            found[list(found)[-1]].append(line)
    differ = [a["article"] for a in articles[1:] if shape([a["heading"], *a["paragraphs"]]) != shape(found.get(a["article"], []))]
    if len(found) != 49 or differ != DIFFER:
        raise SystemExit(f"the Croatian text ({len(found)} articles) differs in {differ}, expected {DIFFER}")


def split(text: str) -> list[dict]:
    lines = text.split("\n")
    articles = [{"article": "preambula", "paragraphs": [lines[0]]}]
    part = section = ""
    body: list[str] | None = None
    current = None
    for line in lines[1:]:
        if found := re.fullmatch(r"Član (\d+)\.", line):
            article = {"article": f"čl. {found[1]}", "part": part, "section": section, "heading": "", "paragraphs": []}
            articles.append({k: v for k, v in article.items() if v != "" or k == "heading"})
            body, current = articles[-1]["paragraphs"], None
        elif DIVISION.match(line):
            part, section, current = line, "", "part"
        elif SECTION.match(line):
            section, current = line, "section"
        elif current == "part":
            part += " " + line
        elif current == "section":
            section += " " + line
        elif not articles[-1]["heading"]:
            articles[-1]["heading"], first = titled(line)
            if first:
                body.append(first)
        elif re.match(r"\(\d+\) ", line) or not body:
            body.append(line)
        else:
            body[-1] += ("\n" if STARTS.match(line) else " ") + line
    return articles


def build(offline: bool) -> None:
    raw = raw_file(SLUG, "75-20.pdf", URL, offline)
    articles = split(text_of(raw))
    problems = check_sequence(articles)
    if problems or count_articles(articles) != 49:
        raise SystemExit(f"irregular sequence: {problems} ({count_articles(articles)})")
    compare(articles, raw)
    amend.apply(articles, json.loads(EDITS.read_text(encoding="utf8")))
    articles += annexes.entries({name: raw_file(SLUG, name, url, offline) for name, url in annexes.FILES.items()})
    meta = {
        "title": TITLE, "jurisdiction": "fbih", "rank": "bylaw", "gazette": "Službene novine Federacije BiH 75/20, 99/21, 53/26, 84/26",
        "published": {"issue": "75/20", "date": "2020-10-19", "source": "the act list of Službene novine FBiH (sluzbenilist.ba)"},
        "source_urls": [URL, FMOH + "Pravilnik o pripravnickom stazu i strucnom ispitu zdravstvenih radnika 99_21.pdf",
                        *annexes.FILES.values()],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles), "notes": NOTES,
    }
    with (folder(SLUG) / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (folder(SLUG) / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"corpus/fbih/{SLUG}: {meta['articles']} articles")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the files in raw/ instead of downloading")
    build(parser.parse_args().offline)
