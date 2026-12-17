#!/usr/bin/env python3
"""Ingests the education laws of Županija Posavska (Posavski kanton; roadmap phase 5, MH-157, MH-528) from Narodne novine
Županije Posavske.

  python3 scripts/corpus/zp_education.py [--only SLUG] [--dump]

The canton's laws on primary, secondary and higher education, each in its current version:

  * Zakon o osnovnom školstvu, 12/19 – prečišćeni tekst, with the amending laws 18/21, 11/22, 14/22, 7/23 and 7/24
    applied by amend.py (scripts/corpus/amendments/canton-posavski-zakon-o-osnovnom-skolstvu.json);
  * Zakon o srednjem školstvu, 12/19 – prečišćeni tekst, with the amending laws 18/21, 11/22 and 7/24 applied
    (scripts/corpus/amendments/canton-posavski-zakon-o-srednjem-skolstvu.json);
  * Zakon o visokom obrazovanju, 1/10, with the amending law 4/11 applied
    (scripts/corpus/amendments/canton-posavski-zakon-o-visokom-obrazovanju.json);

and, since MH-528, its laws on preschool and adult education:

  * Zakon o predškolskom odgoju i obrazovanju u Županiji Posavskoj, 8/08, with the amending laws 10/16, 11/22 and 6/26
    applied (scripts/corpus/amendments/canton-posavski-zakon-o-predskolskom-odgoju-i-obrazovanju-u-zupaniji-posavskoj.json);
    8/08 is in the share only as a Word 97 file ('2000-2009/2008/Broj 8-08.doc'), read with doc_text.doc_paragraphs
    (Word's list labels written out; doc_lines), its paragraphs numbered '(1)';
  * Zakon o obrazovanju odraslih, 10/19, with the amending law 4/26 applied
    (scripts/corpus/amendments/canton-posavski-zakon-o-obrazovanju-odraslih.json).

Source: the whole issues of the gazette, posted by the Government of Županija Posavska: its site
(www.zupanijaposavska.ba, menu "Vlada" → "Narodne Novine") links a Proton Drive share
(https://drive.proton.me/urls/H1RAMJGET8#YPeRivbQPWqx) with one folder per period ("2010-2019/2019", "2020" …) holding
each issue as a PDF with a text layer. A missing issue is downloaded into the act's raw/ folder with
scripts/corpus/proton_drive.py (MH-159; the share's API, SRP login and OpenPGP decryption) under the folder and name in
ISSUES; every file's SHA-256 is checked against ISSUES (the files first read in MH-157 were downloaded with a headless
browser and give the same digests as proton_drive.py).

The issues are laid out in two justified columns. pdf_text.paragraphs joins lines by punctuation, which these acts
defeat: their paragraphs are not numbered (the acts cite them by position, "stavak 3. ovoga članka"), most are not
indented, and a list item ending in a comma may be followed by a new paragraph. A justified line runs to the column's
right edge unless it ends its paragraph, so this recipe joins a line to the next one where it reaches the right edge
(within EDGE points) and starts a new paragraph where it stops short (paragraph_lines). The amending laws count the
paragraphs so (11/22 čl. 1 finds 'VII.' in čl. 55 stavak 3, which a split at every full stop would put in stavak 4).
A paragraph whose last line happens to fill the column cannot be told from the next one by its layout: those
places are listed in the act's "splits", each read on the page, and so are lines the layout step broke otherwise.

Further steps: characters the fonts of the 2019-2023 issues map to wrong code points are corrected first
('č', 'Č', 'ž', 'Ž', 'đ' drawn as 'ĉ', 'Ĉ', 'ţ', 'Ţ', and 'Ċ' or 'Ď'; the dash of list items as U+F02D of the Symbol
font, read as '–'); running headers and page numbers are dropped (pdf_text.drop_running); the act is cut from its
title to the line before its signature; a hyphen at a line end is kept (the gazette divides no word at a line end:
every such hyphen is a compound's, "odgojno-" / "obrazovnog", listed in the notes); the act is split with
fetch_act.split_articles (line_paragraphs for the two school laws), the edit list applied, and
corpus/canton-posavski/<slug>/{meta.json,articles.jsonl} written. --dump prints the act's lines before the split.
"""
import argparse
import collections
import dataclasses
import datetime as dt
import hashlib
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import pdf_text  # noqa: E402
from fetch_act import ARTICLE, check_sequence, count_articles, split_articles  # noqa: E402
from usk_education import check_inserted  # noqa: E402

JURISDICTION = "canton-posavski"
GAZETTE_NAME = "Narodne novine Županije Posavske"
SHARE = "https://drive.proton.me/urls/H1RAMJGET8#YPeRivbQPWqx"
SITE = "https://www.zupanijaposavska.ba/"

# 'č', 'Č', 'ž', 'Ž', 'đ' (both 'Ċ' and 'Ď' stand for a lower-case 'đ': 'utvrĊuje', 'utvrĎenih'; the upper-case 'Đ'
# is drawn right, 'ĐurĊica'), and the list dash of the Symbol font.
WRONG = ("ĉĈţŢĊĎ", "čČžŽđđ–")

# folder: the share's folder path; name: the file's name in the share; date: the masthead's date.
ISSUES = {
    "1/10": {"file": "nn-zp-2010-01.pdf", "folder": "2010-2019/2010", "name": "Godina 15 NN ŽP 1-10.pdf",
             "date": "2010-02-18", "masthead": "Godina 15 Broj 1 Orašje, 18. veljače 2010. godine",
             "sha256": "b936abdef237d45d9640c5f544ce065f36eecd424056115791d96d8d0864624e", "translate": None},
    "4/11": {"file": "nn-zp-2011-04.pdf", "folder": "2010-2019/2011", "name": "NN ŽP 4-11.pdf",
             "sha256": "fb518d605f1ba11659cbdd7f94e67f0f3938764ea6d77686c91d5db796a5f5c0", "translate": None},
    "12/19": {"file": "nn-zp-2019-12.pdf", "folder": "2010-2019/2019", "name": "Narodne novine ŽP broj 12_.pdf",
              "date": "2019-11-15", "masthead": "Godina 24 Broj 12 / Orašje, 15. studeni 2019. godine",
              "sha256": "2335291a171cba90bb2939f90866d0968f4c18495f3b66e53b5abef9164a94e5", "translate": WRONG},
    "18/21": {"file": "nn-zp-2021-18.pdf", "folder": "2021", "name": "Narodne novine ŽP br. 18_ .pdf",
              "sha256": "8f3386cf461949327d67e95a0a6289bbe03b48a5dc9c75edd1bcdf092d6a4156", "translate": WRONG},
    "11/22": {"file": "nn-zp-2022-11.pdf", "folder": "2022", "name": "Narodne novine ŽP br. 11_ .pdf",
              "sha256": "b495ddb53de4165224bb4348eb4cc5d6a6fdc04f610db1ee1767855106f2dd98", "translate": WRONG},
    "14/22": {"file": "nn-zp-2022-14.pdf", "folder": "2022", "name": "Narodne novine ŽP br. 14_ .pdf",
              "sha256": "24b1c4f7c2802bb07552c18ddc7a9b359e7efae7032a280e7e94f5f82379fece", "translate": WRONG},
    "7/23": {"file": "nn-zp-2023-07.pdf", "folder": "2023", "name": "Narodne novine ŽP br. 7_.pdf",
             "sha256": "2c4aa1c0adaf48ddc9cb4b4fc10e1b8a619a8183ee969995c635d91cc4ea0a79", "translate": WRONG},
    "7/24": {"file": "nn-zp-2024-07.pdf", "folder": "2024", "name": "Narodne novine ŽP br. 7.pdf",
             "sha256": "5e4e9046a2394c6c43af703d74aef1db15cd2077da6a8a4ec46df02ee9cb1e37", "translate": None},
    # MH-528: the preschool and adult education laws. 8/08 is in the share as a Word 97 file only.
    "8/08": {"file": "nn-zp-2008-08.doc", "folder": "2000-2009/2008", "name": "Broj 8-08.doc",
             "date": "2008-12-04", "masthead": "Godina 13 Broj 8 Orašje, 04. prosinca 2008. godine",
             "sha256": "3beb02eda7528c1c341206446966ffba2e39b729970c9e32eceb5b256a41c88d", "translate": None},
    "10/16": {"file": "nn-zp-2016-10.pdf", "folder": "2010-2019/2016", "name": "Narodne novine ŽP broj 10_.pdf",
              "sha256": "744356a8cf78a408fff7fa29b145a91dc992bba92d4b3787dfd93d5f11355ca5", "translate": WRONG},
    "10/19": {"file": "nn-zp-2019-10.pdf", "folder": "2010-2019/2019", "name": "Narodne novine ŽP broj 10_.pdf",
              "date": "2019-10-11", "masthead": "Godina 24 Broj 10 Orašje, 11. listopad 2019. godine",
              "sha256": "29f310d03c3c2c7587202c635622dab3163aba1bee064719ae3de6601c404c7c", "translate": WRONG},
    "4/26": {"file": "nn-zp-2026-04.pdf", "folder": "2026", "name": "Narodne novine ŽP br. 4.pdf",
             "sha256": "8f92bf0119faf3e9f21d819b8399dea4e8b521cfd991d268429efebe0f9415f7", "translate": None},
    "6/26": {"file": "nn-zp-2026-06.pdf", "folder": "2026", "name": "Narodne novine ŽP br. 6.pdf",
             "sha256": "da502253e0e0d45465dd1db33b2cbc0c187770b05a8b848e838ecd0c583d2abc", "translate": None},
}

# Lines never joined to their neighbours: article headings and article titles in parentheses on a line of their own.
PROTECT = re.compile(ARTICLE.pattern + r"|^\([^()]*\)$")
ITEM = pdf_text.ITEM
EDGE = 1.5           # a line ending within EDGE points of its column's right edge is justified, not a paragraph's end
GUTTER = 300.0       # the left column ends before x = 290, the right one starts at x = 315
SIGNATURE = "Bosna i Hercegovina"
DOTTED = re.compile(r"^Članak (\d+)\.([a-z])\.?$")

ACTS = {
    "zakon-o-osnovnom-skolstvu": {
        "title": "Zakon o osnovnom školstvu",
        "issue": "12/19", "consolidated": True,
        "start": "Zakon o osnovnom školstvu", "skip": ["- Prečišćeni tekst -"],
        "line_paragraphs": True,
        "amendments": [
            {"number": "18/21", "published": "23. 12. 2021", "in_force": "31. 12. 2021", "title": "Zakon o izmjenama Zakona o osnovnom školstvu",
             "start": "o izmjenama Zakona o osnovnom školstvu", "adopted": "14. 12. 2021",
             "articles": "čl. 1 (čl. 72 st. 5), čl. 2 (čl. 89), čl. 3 (entry into force, the eighth day)"},
            {"number": "11/22", "published": "13. 7. 2022", "in_force": "21. 7. 2022", "title": "Zakon o dopuni i izmjenama Zakona o osnovnom školstvu",
             "start": "o dopuni i izmjenama Zakona o osnovnom školstvu", "adopted": "12. 7. 2022",
             "articles": "čl. 1-3 (čl. 40, 55, 82, 89), čl. 4 (entry into force, the eighth day)"},
            {"number": "14/22", "published": "2. 9. 2022", "in_force": "3. 9. 2022", "title": "Zakon o izmjenama i dopunama Zakona o osnovnom školstvu",
             "start": "o izmjenama i dopunama Zakona o osnovnom školstvu", "adopted": "1. 9. 2022",
             "articles": "čl. 1-4 (terms in čl. 5, 7, 8, 9, 12, 16, 17, 28, 40, 41, 42; čl. 7, 74; čl. 95 deleted, "
                         "čl. 96-98 renumbered 95-97), čl. 5 (entry into force, the day after publication)"},
            {"number": "7/23", "published": "16. 6. 2023", "in_force": "17. 6. 2023", "title": "Zakon o izmjenama i dopunama Zakona o osnovnom školstvu",
             "start": "o izmjenama i dopunama Zakona o osnovnom školstvu", "adopted": "7. 6. 2023",
             "articles": "čl. 1-8 (čl. 7, 33a new, 34, 38, 42, 55, 70, 71), čl. 9 (entry into force, the day after "
                         "publication)"},
            {"number": "7/24", "published": "31. 5. 2024", "in_force": "1. 6. 2024", "title": "Zakon o izmjenama i dopunama Zakona o osnovnom školstvu",
             "start": "o izmjenama i dopunama Zakona o osnovnom školstvu", "adopted": "21. 5. 2024",
             "articles": "čl. 1-25 (čl. 2, 3a new, 4, 5, 7a, 13, section 2 of chapter III, 19, 22, 34, 36, 43, 47, "
                         "49, 50, 51, 57, 61, 67, 69, 72, 74, 79, 85, 90, 91), čl. 26 (entry into force, the day "
                         "after publication)"},
        ],
        "expected": 99,
        "splits": [],
    },
    "zakon-o-srednjem-skolstvu": {
        "title": "Zakon o srednjem školstvu",
        "issue": "12/19", "consolidated": True,
        "start": "Zakon o srednjem školstvu", "skip": ["- Prečišćeni tekst -"],
        "line_paragraphs": True,
        "amendments": [
            {"number": "18/21", "published": "23. 12. 2021", "in_force": "31. 12. 2021", "title": "Zakon o izmjenama Zakona o srednjem školstvu",
             "start": "o izmjenama Zakona o srednjem školstvu", "adopted": "14. 12. 2021",
             "articles": "čl. 1 (čl. 68), čl. 2 (čl. 77 st. 6), čl. 3 (entry into force, the eighth day)"},
            {"number": "11/22", "published": "13. 7. 2022", "in_force": "21. 7. 2022", "title": "Zakon o izmjeni Zakona o srednjem školstvu",
             "start": "o izmjeni Zakona o srednjem školstvu", "adopted": "12. 7. 2022",
             "articles": "čl. 1 (čl. 43 st. 2), čl. 2 (entry into force, the eighth day)"},
            {"number": "7/24", "published": "31. 5. 2024", "in_force": "1. 6. 2024", "title": "Zakon o izmjenama i dopunama Zakona o srednjem školstvu",
             "start": "o izmjenama i dopunama Zakona o srednjem školstvu", "adopted": "21. 5. 2024",
             "articles": "čl. 1-29 (čl. 1, 2a, 4, 4a new, 5, 6, 6b, 7, title of chapter II, 9, title of section 3 of "
                         "chapter II, 10, 11, 14, 17, 19, 20, 22, 25, 31, 56, 58, 62, 63, 65, 67, 68, 71, 72, 74, 77, "
                         "82, 84a, 86), čl. 30 (entry into force, the day after publication)"},
        ],
        "expected": 102,
        "splits": [
            {"join": "(članak 23. ovog Zakona)",
             "reason": "čl. 86: the end of item 5, printed on a line of its own under 'ako bez odluke nadležnog organa "
                       "prekine nastavu'; a line wholly in parentheses is otherwise read as an article title"},
        ],
    },
    "zakon-o-visokom-obrazovanju": {
        "title": "Zakon o visokom obrazovanju",
        "issue": "1/10", "consolidated": False,
        "start": "ZAKON", "skip": ["O VISOKOM OBRAZOVANJU"],
        "line_paragraphs": False, "unpunctuated": True,
        "amendments": [
            {"number": "4/11", "published": "28. 6. 2011", "in_force": "6. 7. 2011", "title": "Zakon o izmjenama i dopunama Zakona o visokom obrazovanju",
             "start": "o izmjenama i dopunama Zakona o visokom obrazovanju", "adopted": "28. 6. 2011",
             "articles": "čl. 1-7 (čl. 48, 52, 53, 123, 152, 154, 154a new), čl. 8 (entry into force, the eighth day)"},
        ],
        "expected": 162,  # before 4/11 inserts čl. 154a
        "splits": [
            {"respace": "(1 ) Status studenta", "new": "(1) Status studenta",
             "reason": "čl. 99: the paragraph number printed with a space before the parenthesis"},
        ],
    },
    # MH-528
    "zakon-o-predskolskom-odgoju-i-obrazovanju-u-zupaniji-posavskoj": {
        "title": "Zakon o predškolskom odgoju i obrazovanju u Županiji Posavskoj",
        "issue": "8/08", "consolidated": False, "doc": True,
        "start": "o predškolskom odgoju i obrazovanju u Županiji Posavskoj",
        "line_paragraphs": False,
        "amendments": [
            {"number": "10/16", "published": "16. 12. 2016", "in_force": "24. 12. 2016",
             "title": "Zakon o dopunama Zakona o predškolskom odgoju i obrazovanju u Županiji Posavskoj",
             "start": "o dopunama Zakona o predškolskom odgoju i obrazovanju u Županiji Posavskoj", "adopted": "16. 12. 2016",
             "articles": "čl. 1 (čl. 66 st. 4 and 5 new), čl. 2 (entry into force, the eighth day)"},
            {"number": "11/22", "published": "13. 7. 2022", "in_force": "21. 7. 2022",
             "title": "Zakon o izmjeni Zakona o predškolskom odgoju i obrazovanju u Županiji Posavskoj",
             "start": "o izmjeni Zakona o predškolskom odgoju i obrazovanju u Županiji Posavskoj", "adopted": "12. 7. 2022",
             "articles": "čl. 1 (čl. 67), čl. 2 (entry into force, the eighth day)"},
            {"number": "6/26", "published": "16. 5. 2026", "in_force": "17. 5. 2026",
             "title": "Zakon o izmjenama i dopunama Zakona o predškolskom odgoju i obrazovanju u Županiji Posavskoj",
             "start": "o izmjenama i dopunama Zakona o predškolskom odgoju i obrazovanju u Županiji Posavskoj",
             "adopted": "22. 4. 2026",
             "articles": "čl. 1-20 (čl. 1, 1a new, 2, 4, 5, 8, 10, 15, terms in čl. 16, 17, 20, 21, 23, 26, 44, 60, 76, "
                         "78, 90; čl. 21, 27, 28, 29, 32, 37, 39, 'Upravni odbor' in čl. 44, 48-50, 55, 57, 61-64, "
                         "66, 68-71; čl. 44, 48, 52, 62), čl. 21 (the Ministry to prepare a consolidated text within a "
                         "year; not an amendment of the act's text), čl. 22 (entry into force, the day after "
                         "publication)"},
        ],
        "expected": 97,
        "splits": [],
    },
    "zakon-o-obrazovanju-odraslih": {
        "title": "Zakon o obrazovanju odraslih",
        "issue": "10/19", "consolidated": False,
        "start": "ZAKON", "skip": ["O OBRAZOVANJU ODRASLIH"],
        "line_paragraphs": False, "unpunctuated": True,
        "amendments": [
            {"number": "4/26", "published": "31. 3. 2026", "in_force": "1. 4. 2026",
             "title": "Zakon o izmjenama i dopunama Zakona o obrazovanju odraslih",
             "start": "o izmjenama i dopunama Zakona o obrazovanju odraslih", "adopted": "18. 3. 2026",
             "articles": "čl. 1-6 (čl. 2 tač. s, 7, 8, 9, 11, 30), čl. 7 (entry into force, the day after publication)"},
        ],
        "expected": 59,
        "splits": [],
    },
}


def read_issue(folder: Path, number: str) -> bytes:
    issue = ISSUES[number]
    path = folder / "raw" / issue["file"]
    if not path.exists():
        import proton_drive
        share = proton_drive.Share(SHARE)
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(share.download(share.find(issue["folder"].split("/") + [issue["name"]])))
    raw = path.read_bytes()
    digest = hashlib.sha256(raw).hexdigest()
    if digest != issue["sha256"]:
        raise SystemExit(f"{path}: SHA-256 {digest}, expected {issue['sha256']}")
    return raw


def translated(pages: list, translate: tuple[str, str] | None) -> tuple[list, collections.Counter]:
    counts: collections.Counter = collections.Counter()
    if not translate:
        return pages, counts
    table = str.maketrans(*translate)
    out = []
    for bottom, top, lines in pages:
        for line in lines:
            counts.update(c for c in line.text if c in translate[0])
        out.append((bottom, top, [dataclasses.replace(line, text=line.text.translate(table)) for line in lines]))
    return out, counts


def edges(lines: list) -> dict[bool, float]:
    """The right edge of each column of a page (True: the right column): the most frequent rounded end of its lines."""
    out = {}
    for right in (False, True):
        ends = collections.Counter(round(line.x1) for line in lines if (line.x0 >= GUTTER) == right)
        out[right] = max(ends, key=lambda x: (ends[x], x)) if ends else 0.0
    return out


def full(line, edge: dict[bool, float]) -> bool:
    return line.x1 >= edge[line.x0 >= GUTTER] - EDGE


def joins(a, b, edge_a: dict[bool, float], unpunctuated: bool = False) -> bool:
    """Whether line b continues the paragraph of line a (a on a page with column edges edge_a). unpunctuated: a line
    that does not end a sentence is always continued by the next one that is not a list item (1/10, whose paragraphs
    are numbered '(1)' and not all justified: 'na području' / 'Županije suprotno odredbama ovog članka.')."""
    if PROTECT.match(a.text) or PROTECT.match(b.text) or pdf_text.is_heading(a.text) or pdf_text.is_heading(b.text):
        return False
    if abs(a.size - b.size) > 0.1 * a.size:
        return False
    if ITEM.match(b.text) and (re.search(r"[.:;,]$", a.text) or not full(a, edge_a)) \
            and not pdf_text.REFERENCE_END.search(a.text):
        return False
    if full(a, edge_a):
        # a justified line: the paragraph goes on, also where the next line starts with a number or a parenthesis
        # that looks like a list item ('vrlo dobar' / '(4), dobar (3)', 'završava' / '31. kolovoza')
        return True
    # a short line that does not end a sentence, followed by a lower-case one: a title or a line broken by the layout
    return (b.text[:1].islower() or (unpunctuated and not ITEM.match(b.text))) and not re.search(r"[.:;!?]$", a.text)


def join(a: str, b: str, hyphens: list[str]) -> str:
    """Joins two lines; a hyphen at the end of a line stays (every such hyphen in these acts is a compound's)."""
    if re.search(r"[^\W\d_]-$", a):
        hyphens.append(re.search(r"(\S*)-$", a).group(1) + "-" + re.match(r"\S*", b).group(0))
        return a + b
    return a + " " + b


def paragraph_lines(raw: bytes, translate, unpunctuated: bool = False) -> tuple[list[str], list[str], collections.Counter]:
    pages, counts = translated(pdf_text.page_lines(raw, skip_white=True), translate)
    edge_of = [edges(lines) for _, _, lines in pages]
    kept = pdf_text.drop_running(pages, PROTECT)
    out: list[str] = []
    hyphens: list[str] = []
    previous = previous_edge = None
    for lines, edge in zip(kept, edge_of):
        for line in lines:
            # an article title printed over two lines ('(Izvođenje nastave na umjetničko' / 'nastavnim predmetima)')
            # is joined, and then nothing more is joined to it
            if previous is not None and not PROTECT.match(out[-1]) and joins(previous, line, previous_edge, unpunctuated):
                out[-1] = join(out[-1], line.text, hyphens)
            else:
                out.append(line.text)
            previous, previous_edge = line, edge
    return out, hyphens, counts


def cut(lines: list[str], start: str, skip: list[str], occurrence: int = 1) -> list[str]:
    """From the act's title line `start` (its occurrence-th appearance) to the line before the signature block."""
    seen = 0
    for i, line in enumerate(lines):
        if line == start:
            seen += 1
            if seen == occurrence:
                break
    else:
        raise SystemExit(f"title line {start!r} not found")
    j = i + 1
    for s in skip:
        if lines[j] != s:
            raise SystemExit(f"expected {s!r} after the title, found {lines[j]!r}")
        j += 1
    end = next(k for k in range(j, len(lines)) if lines[k] == SIGNATURE or lines[k].startswith(SIGNATURE + " Federacija"))
    return lines[j:end]


def apply_splits(lines: list[str], splits: list[dict]) -> list[str]:
    """Each split: {"at": words that start a paragraph the layout step joined to the line before, "reason": …};
    {"join": words that start a line the layout step broke from the line before, …}; {"respace": words, "new": the
    same words with other whitespace, …}."""
    for s in splits:
        if "respace" in s:
            # a space the source prints inside a paragraph number, '(1 )': whitespace only
            if re.sub(r"\s", "", s["respace"]) != re.sub(r"\s", "", s["new"]):
                raise SystemExit(f"respace {s['respace']!r}: more than whitespace differs")
            hits = [i for i, line in enumerate(lines) if s["respace"] in line]
            if len(hits) != 1:
                raise SystemExit(f"respace {s['respace']!r}: found in {len(hits)} lines")
            lines[hits[0]] = lines[hits[0]].replace(s["respace"], s["new"])
        elif "at" in s:
            hits = [i for i, line in enumerate(lines) if s["at"] in line and not line.startswith(s["at"])]
            if len(hits) != 1:
                raise SystemExit(f"split {s['at']!r}: found in {len(hits)} lines")
            i = hits[0]
            k = lines[i].index(s["at"])
            lines[i:i + 1] = [lines[i][:k].rstrip(), lines[i][k:]]
        else:
            hits = [i for i, line in enumerate(lines) if line.startswith(s["join"]) and i > 0]
            if len(hits) != 1:
                raise SystemExit(f"join {s['join']!r}: found in {len(hits)} lines")
            i = hits[0]
            lines[i - 1:i + 1] = [lines[i - 1] + " " + lines[i]]
    return lines


def amending_text(raw: bytes, amendment: dict) -> str:
    """The amending act's text, from its title to its signature, whitespace collapsed."""
    lines, _, _ = paragraph_lines(raw, ISSUES[amendment["number"]]["translate"])
    start = next(i for i, line in enumerate(lines) if line == amendment["start"] and i and lines[i - 1] == "ZAKON")
    end = next(k for k in range(start, len(lines)) if lines[k] == SIGNATURE or lines[k].startswith(SIGNATURE + " Federacija"))
    return " ".join(" ".join(lines[start:end]).split())


def doc_lines(raw: bytes, start: str) -> list[str]:
    """The act's paragraphs in a Word 97 issue (8/08), from its title to the signature block: one line per paragraph
    of the document, Word's automatic list labels ("a)") written out (doc_text.doc_paragraphs), empty ones dropped."""
    import doc_text
    pairs = [(label, re.sub(r"\s+", " ", text).strip()) for label, text in doc_text.doc_paragraphs(raw, pairs=True)]
    i = next(k for k in range(len(pairs) - 1) if pairs[k][1] == "ZAKON" and pairs[k + 1][1] == start)
    end = next(k for k in range(i, len(pairs)) if pairs[k][1] == SIGNATURE)
    return [(label + " " + text if label else text) for label, text in pairs[i + 2:end] if text]


def act_lines(slug: str) -> tuple[list[str], dict]:
    act = ACTS[slug]
    folder = ROOT / "corpus" / JURISDICTION / slug
    issue = ISSUES[act["issue"]]
    if act.get("doc"):
        lines = apply_splits(doc_lines(read_issue(folder, act["issue"]), act["start"]), act["splits"])
        return lines, {"hyphens": [], "counts": {}, "dotted": []}
    lines, hyphens, counts = paragraph_lines(read_issue(folder, act["issue"]), issue["translate"],
                                             act.get("unpunctuated", False))
    lines = cut(lines, act["start"], act["skip"])
    lines = apply_splits(lines, act["splits"])
    # 'Članak 2.a' (the secondary law prints a full stop between the number and the letter): read as čl. 2a
    dotted = []
    for i, line in enumerate(lines):
        m = DOTTED.match(line)
        if m:
            lines[i] = f"Članak {m.group(1)}{m.group(2)}."
            dotted.append(line)
    text = "\n".join(lines)
    plain = {c: n for c, n in counts.items()}
    return lines, {"hyphens": sorted({h for h in hyphens if h in text}), "counts": plain, "dotted": dotted}


def build(slug: str, dump: bool) -> int:
    act = ACTS[slug]
    folder = ROOT / "corpus" / JURISDICTION / slug
    lines, report = act_lines(slug)
    if dump:
        print("\n".join(lines))
        return 0
    articles = split_articles(lines, line_paragraphs=act["line_paragraphs"])
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"{slug}: {problems[:5]}")
    if act["expected"] is not None and count_articles(articles) != act["expected"]:
        raise SystemExit(f"{slug}: {count_articles(articles)} articles, expected {act['expected']}")
    texts = {a["number"]: amending_text(read_issue(folder, a["number"]), a) for a in act["amendments"]}
    log: list[str] = []
    edits_path = HERE / "amendments" / f"{JURISDICTION}-{slug}.json"
    if act["amendments"]:
        edits = json.loads(edits_path.read_text(encoding="utf8"))
        check_inserted(edits, texts)
        log = amend.apply(articles, edits)
    issue = ISSUES[act["issue"]]
    meta = {
        "title": act["title"],
        "jurisdiction": JURISDICTION,
        "rank": "law",
        "gazette": f"{GAZETTE_NAME} " + ", ".join(
            [act["issue"] + (" – prečišćeni tekst" if act["consolidated"] else "")] + [a["number"] for a in act["amendments"]]),
        "source_urls": [SHARE, SITE],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        **({} if act["consolidated"] else {"published": {
            "issue": act["issue"], "date": issue["date"], "source": f"the issue's masthead ('{issue['masthead']}')"}}),
        "source_files": {n: {"folder": ISSUES[n]["folder"], "name": ISSUES[n]["name"], "sha256": ISSUES[n]["sha256"]}
                         for n in [act["issue"]] + [a["number"] for a in act["amendments"]]},
        "notes": NOTES[slug] + [
            SOURCE_NOTE,
            DOC_NOTE if act.get("doc") else
            "Text as extracted (scripts/corpus/zp_education.py): the issue's text layer; lines joined into paragraphs "
            "where a line reaches its column's right edge (the columns are justified, so a line that stops short ends "
            "its paragraph); running headers and page numbers dropped; the enacting clause above the title and the "
            "signature block below the last article left out.",
            *([f"Paragraph boundaries set by hand where the layout does not show them, each read on the page: "
               + "; ".join(f"{s.get('at') or s.get('join') or s.get('respace')!r} ({s['reason']})" for s in act["splits"]) + "."]
              if act["splits"] else []),
            *(["Characters the issue's fonts map to wrong code points were corrected before the lines were joined: "
               + ", ".join(f"'{a}' to '{b}' ({report['counts'][a]}× in the issue)"
                           for a, b in zip(*issue["translate"]) if report["counts"].get(a))
               + " ('Ċ' and 'Ď' both stand for a lower-case 'đ': 'utvrĊuje', 'utvrĎenih'; U+F02D is the list dash of "
               "the Symbol font)."] if issue["translate"] else []),
            *([f"Article headings printed with a full stop before the letter read as the article's id: "
               + ", ".join(repr(d) for d in report["dotted"]) + " (čl. " + ", ".join(
                   DOTTED.match(d).group(1) + DOTTED.match(d).group(2) for d in report["dotted"]) + ")."]
              if report["dotted"] else []),
            *([f"Hyphens at line ends were kept: the gazette divides no word at a line end (every line of the act that "
               f"ends in a hyphen ends in the first part of a compound). Compounds so joined ({len(report['hyphens'])}): "
               + ", ".join(report["hyphens"]) + "."] if report["hyphens"] else []),
            "Amending laws applied (scripts/corpus/amendments/" + f"{JURISDICTION}-{slug}.json, each edit naming the "
            "amending article it carries out; every word an edit inserts is checked against the amending law's text): "
            + "; ".join(f"{a['number']} {a['title']} (adopted {a['adopted']}, published {a['published']}, in force "
                        f"{a['in_force']}): {a['articles']}" for a in act["amendments"]) + ".",
        ] + ([AMENDMENT_CHECKS.get(slug, AMENDMENT_CHECK)] if act["amendments"] is not None else []) + (
            ["Edits applied: " + "; ".join(log) + "."] if log else []),
    }
    folder.mkdir(parents=True, exist_ok=True)
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    old = folder / "meta.json"
    if old.exists():
        previous = json.loads(old.read_text(encoding="utf8"))
        for key in ("norms_partial", "validity", "repealed"):
            if key in previous:
                meta[key] = previous[key]
    old.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {len(articles)} articles, {len(log)} edits")
    return 0


SOURCE_NOTE = (
    "Source: the whole issues of Narodne novine Županije Posavske posted by the Government of Županija Posavska: "
    "www.zupanijaposavska.ba ('Vlada' → 'Narodne Novine') links a Proton Drive share (source_urls) holding each issue as "
    "a PDF, one folder per period; the share is end-to-end encrypted, its files read with scripts/corpus/proton_drive.py "
    "(or a headless browser, which gives the same files) and identified by their folder, name and SHA-256 in "
    "source_files. No other official copy was found: the cantonal Ministry of Education's page on zupanijaposavska.ba "
    "links no regulations.")
AMENDMENT_CHECK = (
    "Amendment check (2026-12-17): the chronological registers of the acts published in Narodne novine Županije "
    "Posavske ('Kronološki registar' in the share) for 2010, 2015 and 2018 to 2025 and, for the years without one (2011 "
    "to 2014, 2016, 2017, 2026), the text of every issue of Narodne novine of those years were searched for amending laws "
    "and consolidated texts of the three education laws. They list, besides those applied here, only the amending laws "
    "the consolidated text 12/19 already includes (7/12, 10/13, 10/16; 4/11 amended the secondary law too) and the "
    "Assembly's decision to consolidate (2/14); in 2026 the acts are cited only as legal bases of bylaws, with the gazette "
    "numbers used here. Decisions of the Constitutional Court of the Federation published only in Službene novine FBiH "
    "were not searched.")

DOC_NOTE = (
    "Text as extracted (scripts/corpus/zp_education.py): issue 8/08 is in the share only as a Word 97 file ('Broj "
    "8-08.doc'), read with scripts/corpus/doc_text.py (doc_paragraphs): one line per paragraph of the document, the "
    "list labels 'a)', 'b)', … being Word's automatic numbering written out from the document's list tables, not "
    "characters of the text; paragraphs numbered '(1)' split as printed, a paragraph of the document that is neither "
    "numbered nor a list item joined to the paragraph above (čl. 28 st. 3, broken after 'imaju'); the enacting clause "
    "above the title and the signature block below the last article left out. Where the document numbers as list "
    "items lines that continue the item above (čl. 20 st. 2: 'a) elaborat … na koji je' / 'b) prethodnu suglasnost "
    "dalo nadležno općinsko vijeće,' and 'f) … za trajno obavljanje' / 'g) predškolskog odgoja …'), the labels are kept "
    "as the document numbers them.")
AMENDMENT_CHECKS = {
    "zakon-o-predskolskom-odgoju-i-obrazovanju-u-zupaniji-posavskoj": (
        "Amendment check (2026-12-17, MH-528): the chronological registers of the acts published in Narodne novine "
        "Županije Posavske in the share for 2008, 2009, 2010, 2015 and 2018 to 2025 and, for the years without one "
        "(2011 to 2014, 2016, 2017, 2026), the text of every issue of Narodne novine of those years (1/26 to 14/26, the "
        "last in the share on 2026-12-17) were searched for 'predškolsk' and amending laws: they list the amending laws "
        "10/16, 11/22 and 6/26 only, and no consolidated text (6/26 čl. 21 charges the Ministry with preparing one within "
        "a year; none was published by 14/26). Bylaws cite the act as '8/08' (4/11, 5/16) and '8/08 i 10/16' (7/17, "
        "10/17). The Government's work programme for 2026 (2/26) listed the amending law as planned. Decisions of the "
        "Constitutional Court of the Federation published only in Službene novine FBiH were not searched; its judgment "
        "of 29. 1. 2026 printed in 4/26 (the term 'županija' in the canton's Zakon o poljoprivrednom zemljištu and in "
        "all acts of authorities in the Federation is not in conformity with the FBiH Constitution) changes no word of "
        "this act, whose text is kept as published."),
    "zakon-o-obrazovanju-odraslih": (
        "Amendment check (2026-12-17, MH-528): the chronological register for 2019 lists the act as published in 10/19 "
        "(page 589); the registers for 2020 to 2025 and the text of every issue of Narodne novine of 2026 (1/26 to 14/26, "
        "the last in the share on 2026-12-17) were searched for 'odraslih' and amending laws: the only amending law is "
        "4/26, and there is no consolidated text. Bylaws of 2026 cite the act as '10/19' (7/26); the Government's work "
        "programme for 2026 (2/26) listed the amending law as planned. Decisions of the Constitutional Court of the "
        "Federation published only in Službene novine FBiH were not searched; its judgment of 29. 1. 2026 printed in 4/26 "
        "on the term 'županija' changes no word of this act, whose text is kept as published."),
}

NOTES: dict[str, list[str]] = {
    "zakon-o-predskolskom-odgoju-i-obrazovanju-u-zupaniji-posavskoj": [
        "The original act (Narodne novine Županije Posavske 8/08, 4 December 2008; adopted by the Assembly on "
        "4. 12. 2008; in force on the eighth day after publication, čl. 97) with the amending laws 10/16, 11/22 and 6/26 "
        "applied by hand (MH-528). No consolidated text was found.",
        "6/26 čl. 8 lists 'članci: … 26. (1) b)' for 'općinska služba'; čl. 26 st. 1 has no items, and the words are in "
        "st. 2 tač. b ('rješenje nadležne općinske službe'), where the edit is applied. Its replacements 'u odgovarajućem "
        "broju i padežu' are written in the case of the words replaced ('općinskoj službi' → 'Općinskoj/Gradskoj "
        "službi'). 6/26 čl. 16 replaces 'Upravni odbor' by 'Upravno vijeće' 'u odgovarajućem padežu' in the articles it "
        "lists, their titles in parentheses included (čl. 61 '(Upravni odbor)', čl. 62 to 64).",
        "6/26 čl. 11 st. 2 prints the new čl. 28 st. 3 with its list labels out of step with the items ('a) temelj za razvoj "
        "rane pismenosti (jezično-komunikacijska kompetencija na materinskome' / 'b) jeziku)', and 'h) …' / 'i) "
        "(samoinicijativa i poduzetnička kompetencija)'): kept as printed, so the paragraph lists a) to l) for nine "
        "competences.",
    ],
    "zakon-o-obrazovanju-odraslih": [
        "The original act (Narodne novine Županije Posavske 10/19, 11 October 2019; adopted by the Assembly on "
        "2. 10. 2019; in force on the eighth day after publication, čl. 59) with the amending law 4/26 applied by hand "
        "(MH-528). No consolidated text was found.",
        "4/26 čl. 6 st. 3 prints the new čl. 30 st. 5 without its number and without a full stop ('… u srednjoj školi "
        "“.'): it takes the number (4) of the renumbering in st. 4 of that article, and its words are kept as printed.",
    ],
    "zakon-o-osnovnom-skolstvu": [
        "The official consolidated text ('Prečišćeni tekst', established by the Assembly's Odbor za Ustav, Poslovnik i "
        "zakonodavstvo on 13. 11. 2019; Narodne novine Županije Posavske 12/19, 15 November 2019), consolidating 3/04, "
        "4/04, 8/08, 7/12, 10/13 and 10/16 (its čl. 97), with the five later amending laws applied by hand (MH-157): "
        "not itself an official consolidation, hence consolidated false.",
    ],
    "zakon-o-srednjem-skolstvu": [
        "The official consolidated text ('Prečišćeni tekst', established by the Assembly's Odbor za Ustav, Poslovnik i "
        "zakonodavstvo on 13. 11. 2019; Narodne novine Županije Posavske 12/19, 15 November 2019), with the three later "
        "amending laws applied by hand (MH-157): not itself an official consolidation, hence consolidated false.",
    ],
    "zakon-o-visokom-obrazovanju": [
        "The original act (Narodne novine Županije Posavske 1/10, 18 February 2010; adopted by the Assembly on "
        "18. 2. 2010; in force on the eighth day after publication, čl. 162) with the amending law 4/11 applied by hand "
        "(MH-157). No consolidated text was found; bylaws of 2026 still cite the act as '1/10 i 4/11' (Narodne novine "
        "Županije Posavske 8/26).",
    ],
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--only", choices=sorted(ACTS))
    parser.add_argument("--dump", action="store_true", help="print the act's lines before the split and stop")
    args = parser.parse_args()
    for slug in ACTS:
        if args.only and slug != args.only:
            continue
        build(slug, args.dump)
    return 0


if __name__ == "__main__":
    sys.exit(main())
