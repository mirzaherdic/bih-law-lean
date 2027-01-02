#!/usr/bin/env python3
"""Ingests the education laws of Unsko-sanski kanton (roadmap phase 5; MH-148) from Službeni glasnik USK.

  python3 scripts/corpus/usk_education.py [--offline] [--only SLUG] [--compare]

The canton's laws on primary, secondary and higher education (MH-148), and on preschool and adult education and the
University of Bihać (MH-422), each in its current version:

  * Zakon o osnovnom odgoju i obrazovanju, 19/23, with the amending laws 20/24 and 5/26 applied by amend.py
    (scripts/corpus/amendments/canton-unsko-sanski-zakon-o-osnovnom-odgoju-i-obrazovanju.json);
  * Zakon o srednjem obrazovanju, 29/25 (no amending law to 28/26);
  * Zakon o visokom obrazovanju na području Unsko-sanskog kantona, 26/24 (no amending law to 28/26);
  * Zakon o predškolskom odgoju i obrazovanju, 5/26 (no amending law to 28/26);
  * Zakon o obrazovanju odraslih, 15/21 (no amending law to 28/26; the issue's fonts map 'č', 'Č', 'ž', 'đ' to wrong
    code points, corrected before lines are joined: WRONG_CODE_POINTS);
  * Zakon o Univerzitetu u Bihaću, 24/17 – prečišćeni tekst, with the amending laws 25/17 and 19/25 applied by amend.py
    (scripts/corpus/amendments/canton-unsko-sanski-zakon-o-univerzitetu-u-bihacu.json).

and on scientific research and the recognition of foreign educational qualifications (MH-428), both in 4/21 (no
amending law to 28/26; the issue also draws 'Ž' as 'Ţ': WRONG_CODE_POINTS_4_21):

  * Zakon o naučnoistraživačkoj djelatnosti, 4/21;
  * Zakon o priznavanju inostranih obrazovnih kvalifikacija, 4/21.

and the Government's pedagogical standards (bylaws): for primary education, 20/24 (MH-444), and for secondary
education, 2/23 with the amending acts 23/23 and 28/24 applied by amend.py (MH-452; scripts/corpus/amendments/
canton-unsko-sanski-pedagoski-standardi-i-normativi-za-srednje-obrazovanje.json; their tables need the page's reading
order: column_order, banded_order, reline, row_numbers).

Source: the whole issues of Službeni glasnik Unsko-sanskog kantona on www.sluzbeniglasnikusk.com, the gazette
archive kept by the Government's Ured za zajedničke poslove (vladausk.ba and skupstinausk.ba show only "Web
stranica je u izradi"). The issues are PDFs with a text layer; this recipe

  1. reads every glyph drawn in a visible colour (pdf_text.page_lines(skip_white=True): the gazette pads
     indents with full stops filled in white, ".....samouprave", "(1).Na", which are not seen on the page);
  2. joins lines into paragraphs as pdf_text.paragraphs does, with list items "aa)" … "ll)" starting lines
     like "a)", and records every hyphen it removes at a line end;
  3. cuts the act from its title to the signature ("Broj: …") and drops the issue's masthead line
     ("Godina XXVII – Broj 19") that the PDF draws inside the first page's text;
  4. rejoins lines that the layout step broke at a column or page end (a line that starts in lower case and is
     not a list item continues the line before). A hyphen at a line end is kept: the gazette does not divide
     words at line ends, so every such hyphen belongs to a compound ("Unsko-" / "sanskog", "odgojno-" /
     "obrazovnog", "IPP-" / "u"); the notes list them;
  5. splits the act with fetch_act.split_articles, applies the edit list (if any) and writes
     corpus/canton-unsko-sanski/<slug>/{meta.json,articles.jsonl}.

--offline uses the issues already in each act's raw/ folder. --compare also splits the copies of the act posted
by the cantonal Ministry of Education (Ministarstvo obrazovanja, nauke, kulture i sporta USK, monksusk.ba,
"Propisi ministarstva") and reports whether their articles are identical to the gazette's.
"""
import argparse
import dataclasses
import datetime as dt
import difflib
import json
import re
import sys
import urllib.parse
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import fetch_act  # noqa: E402
import pdf_text  # noqa: E402
from fetch_act import ARTICLE, USER_AGENT, check_sequence, count_articles, split_articles  # noqa: E402

JURISDICTION = "canton-unsko-sanski"
GAZETTE = "https://www.sluzbeniglasnikusk.com/"
MONKS = "https://www.monksusk.ba/preuzmi.php?putanja=propisi/"
GAZETTE_NAME = "Službeni glasnik Unsko-sanskog kantona"

# Lines never joined to their neighbours: article headings and article titles on a line of their own.
PROTECT = re.compile(ARTICLE.pattern + r"|^\([^()]*\)$")
# List items: those of pdf_text, and two- and three-letter items "aa)" … "zz)", "aaa)" … "hhh)" (higher education
# law čl. 2). The primary education law also letters items
# "q)", "w)", "x)", "y)" (čl. 117, 150, 160).
ITEM = re.compile(pdf_text.ITEM.pattern + r"|^([a-zčćđšž])\2{1,2}\)\s")
LETTERED = re.compile(r"^([a-zčćđšž]|([a-zčćđšž])\2{1,2})\)\s")
MASTHEAD = re.compile(r"^Godina [XVIL]+ [–-] Broj \d+$")   # 4/21 prints a hyphen: "Godina XXV - Broj 4"
SIGNATURE = re.compile(r"^Broj:")
MASK = " ;\u2060item"   # see mask()
# A table's total row on a line of its own ("UKUPNO: 40", "U K U P N O: 40" in the primary standards 20/24), which
# the splitter would read as a division title: masked like a lettered item (mask()).
TOTAL = re.compile(r"^(UKUPNO|U K U P N O)\b")
NUMBERED_ITEM = re.compile(r"^\d+\.\s")

# Issues before 2023 (15/21, 25/17) draw 'č', 'Č', 'ž' and 'đ' in some fonts as 'ĉ', 'Ĉ', 'ţ', and 'Ď' or 'Ċ' (both
# lower-case 'đ': 'ureĎuje', 'provoĊenje'; no upper-case 'Đ' or 'Ž' is so drawn in the acts read here).
WRONG_CODE_POINTS = ("ĉĈţĎĊ", "čČžđđ")
# Issue 4/21 also draws the upper-case 'Ž' as 'Ţ' ('NAUĈNOISTRAŢIVAĈKOJ', 'TRŢIŠTU', 'Ţalba'; MH-428).
WRONG_CODE_POINTS_4_21 = (WRONG_CODE_POINTS[0] + "Ţ", WRONG_CODE_POINTS[1] + "Ž")

ACTS = {
    "zakon-o-osnovnom-odgoju-i-obrazovanju": {
        "title": "Zakon o osnovnom odgoju i obrazovanju",
        "issue": {"number": "19/23", "date": "2023-09-18", "file": "650a05e042994_19.pdf", "id": 627,
                  "masthead": "Ponedjeljak, 18. septembra 2023."},
        "number": "935.",
        "start": "ZAKON O OSNOVNOM ODGOJU I",
        "amendments": [
            {"number": "20/24", "date": "2024-07-26", "file": "66a38fac27bc2_20.pdf", "id": 658,
             "title": "Zakon o dopuni Zakona o osnovnom odgoju i obrazovanju", "item": "886.",
             "adopted": "2. 7. 2024", "articles": "čl. 1 (čl. 138 st. 1), čl. 2 (entry into force)"},
            {"number": "5/26", "date": "2026-03-10", "file": "69affe8d9b663_05.pdf", "id": 715,
             "title": "Zakon o izmjenama Zakona o osnovnom odgoju i obrazovanju", "item": "227.",
             "adopted": "25. 2. 2026", "articles": "čl. 1-10 (čl. 45, 107, 137, 139, 141, 143, 146, 150, 160, "
                                                   "161), čl. 11 (entry into force)"},
        ],
        "monks": ["0a09c8844ba8f0936c20bd791130d6b6103.pdf"],
        "expected": 170,
    },
    "zakon-o-srednjem-obrazovanju": {
        "title": "Zakon o srednjem obrazovanju",
        "issue": {"number": "29/25", "date": "2025-12-22", "file": "694921e11ca08_29.pdf", "id": 708,
                  "masthead": "Ponedjeljak, 22. decembra 2025."},
        "number": "1699.",
        "start": "Z A K O N",
        "amendments": [],
        "monks": ["2723d092b63885e0d7c260cc007e8b9d11.pdf"],
        "expected": 198,
    },
    "zakon-o-visokom-obrazovanju-na-podrucju-unsko-sanskog-kantona": {
        "title": "Zakon o visokom obrazovanju na području Unsko-sanskog kantona",
        "issue": {"number": "26/24", "date": "2024-09-18", "file": "66eaba347ada9_26.pdf", "id": 664,
                  "masthead": "Srijeda, 18. septembra 2024."},
        "number": "1242.",
        "start": "Z A K O N",
        "amendments": [],
        # The Ministry's file for this law (b3e3e393…103.pdf) is a scan without a text layer: nothing to compare.
        "monks": [],
        "expected": 145,
    },
    "zakon-o-predskolskom-odgoju-i-obrazovanju": {
        "title": "Zakon o predškolskom odgoju i obrazovanju",
        "issue": {"number": "5/26", "date": "2026-03-10", "file": "69affe8d9b663_05.pdf", "id": 715,
                  "masthead": "Utorak, 10. marta 2026."},
        "number": "226.",
        "start": "Z A K O N",
        "amendments": [],
        "monks": [],
        "hyphens_read": "5/26",
        "expected": 98,
    },
    "zakon-o-obrazovanju-odraslih": {
        "title": "Zakon o obrazovanju odraslih",
        "issue": {"number": "15/21", "date": "2021-06-07", "file": "60be1cd2be445_15.pdf", "id": 542,
                  "masthead": "Ponedjeljak, 7. juni 2021.", "translate": WRONG_CODE_POINTS},
        "number": "464.",
        "start": "ZAKON",
        "amendments": [],
        "monks": [],
        "hyphens_read": "15/21",
        "expected": 73,
    },
    "zakon-o-univerzitetu-u-bihacu": {
        "title": "Zakon o Univerzitetu u Bihaću",
        "issue": {"number": "24/17", "date": "2017-12-22", "file": "5a428610502fa_24.pdf", "id": 408,
                  "masthead": "Ponedjeljak, 22. decembar 2017.", "consolidated": True},
        "number": "1117.",
        "start": "ZAKON",
        "amendments": [
            {"number": "25/17", "date": "2017-12-25", "file": "sluzbeniglasnik25_2017.pdf", "id": 413,
             "title": "Zakon o izmjenama Zakona o Univerzitetu u Bihaću", "item": "1149.",
             "adopted": "22. 12. 2017", "articles": "čl. 1 (čl. 43 st. 1, 3), čl. 2 (čl. 43a), čl. 3 (entry into force)",
             "translate": WRONG_CODE_POINTS},
            {"number": "19/25", "date": "2025-07-29", "file": "6889ef77cf737_19.pdf", "id": 698,
             "title": "Zakon o izmjenama i dopunama Zakona o Univerzitetu u Bihaću", "item": "926.",
             "adopted": "15. 7. 2025", "articles": "čl. 1-15 (čl. 13, 16, 18, 19, 21, 22, 23, 26, 27, 28, 30, 32, 33, "
                                                   "34, 35), čl. 16 (new čl. 52), čl. 17 (entry into force)"},
        ],
        "monks": [],
        "hyphens_read": "24/17, 25/17 and 19/25",
        "expected": 57,
    },
    "zakon-o-naucnoistrazivackoj-djelatnosti": {
        "title": "Zakon o naučnoistraživačkoj djelatnosti",
        "issue": {"number": "4/21", "date": "2021-02-05", "file": "601d60687dcec_04.pdf", "id": 531,
                  "masthead": "Petak, 5. februar 2021.", "translate": WRONG_CODE_POINTS_4_21},
        "number": "52.",
        "start": "ZAKON",
        "amendments": [],
        "monks": [],
        "hyphens_read": "4/21",
        # čl. 24 st. (10): "… koji dobije potrebnu većinu glasova." ends a full-width line, and "Ukoliko niti jedan
        # kandidat …" goes on at the same left edge, not indented (page 15, left column).
        "continues": ["Ukoliko niti jedan kandidat ne dobije potrebnu većinu glasova, glasanje se ponavlja."],
        "expected": 38,
    },
    "zakon-o-priznavanju-inostranih-obrazovnih-kvalifikacija": {
        "title": "Zakon o priznavanju inostranih obrazovnih kvalifikacija",
        "issue": {"number": "4/21", "date": "2021-02-05", "file": "601d60687dcec_04.pdf", "id": 531,
                  "masthead": "Petak, 5. februar 2021.", "translate": WRONG_CODE_POINTS_4_21},
        "number": "53.",
        "start": "ZAKON",
        "amendments": [],
        "monks": [],
        "hyphens_read": "4/21",
        # čl. 7: "… vjerodostojnost obrazovne kvalifikacije." ends a full-width line, and "Provjeru vjerodostojnosti …"
        # goes on at the same left edge, not indented (page 28, right column).
        "continues": ["Provjeru vjerodostojnosti može izvršiti"],
        "expected": 22,
    },
    "pedagoski-standardi-i-normativi-za-osnovno-obrazovanje": {
        "title": "Pedagoški standardi i normativi za osnovno obrazovanje",
        "rank": "bylaw",
        "issue": {"number": "20/24", "date": "2024-07-26", "file": "66a38fac27bc2_20.pdf", "id": 658,
                  "masthead": "Petak, 26. jula 2024.", "keep_numbers": True},
        "number": "904.",
        "start": "PEDAGOŠKE STANDARDE I",
        "amendments": [],
        "monks": [],
        "hyphens_read": "20/24",
        "numbered_items": True,
        "rows": ("(5) Saradnja s uposlenicima Centra i nadležinim ustanovama 2", "(6) Vođenje dokumentacije 2"),
        "expected": 83,
    },
    "pedagoski-standardi-i-normativi-za-srednje-obrazovanje": {
        "title": "Pedagoški standardi i normativi za srednje obrazovanje",
        "rank": "bylaw",
        "issue": {"number": "2/23", "date": "2023-02-02", "file": "63dbf6d14c2aa_02.pdf", "id": 610,
                  "masthead": "Četvrtak, 2. februara 2023.", "reorder": (9, 13, 21),
                  # The issue's fonts give 'Đ' as 'Ð' (U+00D0, eth) in the chapter titles ('ÐAČKOG DOMA').
                  "translate": ("Ð", "Đ")},
        "number": "85.",
        "start": "PEDAGOŠKE STANDARDE I",
        "amendments": [
            {"number": "23/23", "date": "2023-10-27", "file": "653dc09babd0a_23.pdf", "id": 631,
             "title": "Pedagoški standardi o dopuni Pedagoških standarda i normativa za srednje obrazovanje",
             "item": "1296.", "adopted": "13. 10. 2023", "articles": "čl. 1 (čl. 15 st. 2 tač. b), čl. 2 (entry into force)"},
            {"number": "28/24", "date": "2024-10-03", "file": "66fe4d3e1b3ca_28.pdf", "id": 666,
             "title": "Pedagoški standardi i normativi o izmjenama i dopunama Pedagoških standarda i normativa za srednje "
                      "obrazovanje", "item": "1271.", "adopted": "2. 9. 2024",
             "articles": "čl. 1 (čl. 15 st. 2 tač. c-e, st. 6, new st. 7), čl. 2 (čl. 16 st. 4), čl. 3 (new čl. 16a), "
                         "čl. 4-6 (čl. 30, 31, 32 replaced), čl. 7 (entry into force)",
             # Bare numbers at a page's top or bottom are hours of the tables (page 32: rows 16, 17 and 18).
             "keep_numbers": True,
             # Read on the pages: the bands of each page, top to bottom (banded_order).
             "bands": {29: [(800, 650, "cols"), (650, 200, "full"), (200, 0, "cols")],
                       30: [(800, 465, "cols"), (465, 245, "full"), (245, 0, "cols")],
                       31: [(800, 745, "full"), (745, 560, "cols"), (560, 0, "full")],
                       32: [(800, 600, "full"), (600, 500, "cols"), (500, 0, "full")],
                       33: [(800, 0, "cols")]}},
        ],
        "monks": [],
        "hyphens_read": "2/23, 23/23 and 28/24",
        # Read on pages 8-13, 16 and 22 (whitespace only, reline): rows run together, a row's value at the start of the
        # next row, a dash item run into a table.
        "relines": (
            ("čl. 8", 1, "c) Rječnici Rječnik bosanskog", "c) Rječnici\nRječnik bosanskog"),
            ("čl. 8", 4, "sigurnosna oprema oprema za", "sigurnosna oprema\noprema za"),
            ("čl. 8", 14, "zvuka i slike slike instrumenata", "zvuka i slike\nslike instrumenata"),
            ("čl. 10", 2, "20 − Ukoliko NPiP nije", "20\n− Ukoliko NPiP nije"),
            ("čl. 10", 2, "kako slijedi Praktična nastava", "kako slijedi\nPraktična nastava"),
            ("čl. 10", 2, "16 − Ukoliko je NPiP-om", "16\n− Ukoliko je NPiP-om"),
            ("čl. 13", 2, "21 Pripremanje 13", "21\nPripremanje 13"),
            ("čl. 13", 9, "Standardima.\nPoslovi iz tačke c.", "Standardima. Poslovi iz tačke c."),
            ("čl. 18", 1, "praznikom i dr.\n5,0 pripreme", "praznikom i dr. 5,0 pripreme"),
            ("čl. 34", 1, "zemljišta.\n1 Mehaničar", "zemljišta. 1 Mehaničar"),
        ),
        "row_numbers": (("čl. 14", 1),),
        "expected": 36,
    },
}


def fetch(url: str, path: Path, offline: bool) -> bytes:
    if offline:
        return path.read_bytes()
    request = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(request, timeout=300) as response:
        raw = response.read()
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(raw)
    return raw


def issue_url(issue: dict) -> str:
    return GAZETTE + "files/" + issue["file"]


def translated(pages: list, translate: tuple[str, str] | None) -> list:
    """The page lines with the characters a font maps to wrong code points corrected (issues before 2023 draw
    'č', 'Č', 'ž' and 'đ' as 'ĉ', 'Ĉ', 'ţ' and 'Ď' or 'Ċ'), before lines are joined, so that 'Ĉlan 5.' is read as
    an article heading."""
    if not translate:
        return pages
    table = str.maketrans(*translate)
    return [(top, bottom, [dataclasses.replace(line, text=line.text.translate(table)) for line in lines])
            for top, bottom, lines in pages]


# The columns of a page: the left one ends before x = 289, the right one starts at x = 315.
GUTTER = 300.0


def column_order(lines: list, header: float = 785) -> list:
    """A page's lines in reading order where the issue draws a table after the text that follows it (Pedagoški
    standardi i normativi za srednje obrazovanje, 2/23, pages 9, 13 and 21: a table that opens a column, or sits in
    the middle of one, comes last in the page's content stream). The lines are cut into runs, as the stream gives
    them, that stay in one column and never climb more than 60 pt (a table's cells: a label, then its value printed
    at the label's middle height); each column's runs are merged top to bottom, a later run's line going before an
    earlier run's line that lies below it in the same column of text (x ranges that overlap); lines beside each
    other (a table's label and value columns) keep the stream's order. The running header comes first, then the
    left column, then the right one (header: the lowest baseline of the running header). Only for pages listed under
    "reorder" (read on the page)."""
    runs: list[tuple[int, list]] = []
    for line in lines:
        column = -1 if line.y >= header else int(line.x0 >= GUTTER)
        if runs and runs[-1][0] == column and line.y <= runs[-1][1][-1].y + 60:
            runs[-1][1].append(line)
        else:
            runs.append((column, [line]))
    columns: dict[int, list] = {}
    for column, run in runs:
        seq, out, i, j = columns.get(column, []), [], 0, 0
        while i < len(seq) and j < len(run):
            a, b = seq[i], run[j]
            if a.y >= b.y or a.x1 < b.x0 or b.x1 < a.x0:
                out.append(a)
                i += 1
            else:
                out.append(b)
                j += 1
        columns[column] = out + seq[i:] + run[j:]
    return [line for column in sorted(columns) for line in columns[column]]


def banded_order(lines: list, bands: list[tuple[float, float, str]]) -> list:
    """A page's lines in reading order where the page is cut across into bands (read on the page): each band, top to
    bottom, holds the lines whose baseline lies in (bottom, top]; a "cols" band is read left column, then right column
    (column_order); a "full" band (a table across the page) as one column, in the stream's order except that a line
    drawn after lines below it goes before them (the merge of column_order). The amending act 28/24 of the secondary
    standards draws a table's caption after the table, its "Član 2." after the next column, and its right column before
    the left one under a table (pages 29-31). Lines above the first band (the running header) come first."""
    out = [line for line in lines if line.y > bands[0][0]]
    for top, bottom, kind in bands:
        band = [line for line in lines if bottom < line.y <= top]
        if kind == "cols":
            out += column_order(band, header=top + 1)
            continue
        runs: list[list] = []
        for line in band:
            if runs and line.y <= runs[-1][-1].y + 60:
                runs[-1].append(line)
            else:
                runs.append([line])
        seq: list = []
        for run in runs:
            merged, i, j = [], 0, 0
            while i < len(seq) and j < len(run):
                if seq[i].y >= run[j].y:
                    merged.append(seq[i])
                    i += 1
                else:
                    merged.append(run[j])
                    j += 1
            seq = merged + seq[i:] + run[j:]
        out += seq
    return out


def reordered(pages: list, numbers: tuple[int, ...], bands: dict | None = None) -> list:
    """The pages (1-based numbers of the issue's PDF) read in column order (column_order), or by bands (banded_order,
    pages listed in bands); the others as drawn."""
    bands = bands or {}
    return [(bottom, top, banded_order(lines, bands[k]) if k in bands else column_order(lines) if k in numbers
             else lines) for k, (bottom, top, lines) in enumerate(pages, 1)]


def joined_lines(raw: bytes | list, translate: tuple[str, str] | None = None,
                 keep_numbers: bool = False, breaks: tuple[str, ...] = ()) -> tuple[list[str], list[tuple[str, str]]]:
    """Paragraph lines of a gazette PDF (pdf_text.paragraphs with white glyphs dropped and two-letter items) and
    the (before, after) fragments around every hyphen at a line end (kept, see join). raw may also be the PDF's
    pdf_text.page_lines already read. keep_numbers: a bare number in a page's top or bottom margin is a table's
    cell, not a page number (the issue prints its page numbers in the running header, "… Broj 20 - Strana 12"), so
    pdf_text.drop_running keeps it (the primary standards 20/24: 36 counts of the equipment tables, e.g. the CD
    players '1' and '6' of čl. 6 at the top of page 12). breaks: lines never joined to the line before (rejoin)."""
    pages = pdf_text.page_lines(raw, skip_white=True) if isinstance(raw, bytes) else raw
    protect = re.compile(PROTECT.pattern + r"|^\d+$") if keep_numbers else PROTECT
    pages = pdf_text.drop_footnotes(pdf_text.drop_running(translated(pages, translate), protect))
    out: list[str] = []
    hyphens: list[tuple[str, str]] = []
    previous = None
    for lines in pages:
        for i, line in enumerate(lines):
            if (previous is not None and not (breaks and line.text.startswith(breaks))
                    and pdf_text.joins(previous, line, i > 0, PROTECT, ITEM)):
                out[-1] = join(out[-1], line.text, hyphens)
            else:
                out.append(line.text)
            previous = line
    return [text.replace(pdf_text.SOFT_HYPHEN, "") for text in out], hyphens


def join(a: str, b: str, hyphens: list[tuple[str, str]]) -> str:
    """pdf_text.join, but a hyphen at the end of a line stays (the gazette divides no word at a line end)."""
    if re.search(r"[^\W\d_]-$", a) and not a.endswith(pdf_text.SOFT_HYPHEN):
        if re.match(r"-[^\W\d_]", b):   # the hyphen repeated at the start of the next line: "nastavno-" / "-naučnog"
            b = b[1:]
            hyphens.append(("REPEATED " + re.search(r"(\S*)-$", a).group(1), re.match(r"\S*", b).group(0)))
        hyphens.append((re.search(r"(\S*)-$", a).group(1), re.match(r"\S*", b).group(0)))
        return a + b
    return pdf_text.join(a, b)


def at_number(lines: list[str], number: str) -> int:
    """The line of an item's number in the issue: a line of its own or, where the layout step joined it to the signature
    of the act before ('… Bihać Fatka Kulenović ▐▐▐▐ 760.', 17/22; MH-3402), the first line that ends in it."""
    if number in lines:
        return lines.index(number)
    return next(i for i, line in enumerate(lines) if line.endswith(" " + number))


def cut(lines: list[str], act: dict) -> list[str]:
    number = at_number(lines, act["number"])
    start = next(i for i in range(number, len(lines)) if lines[i] == act["start"])
    # A consolidated text established by the Assembly's commission prints its chair's title before the number
    # ("Predsjedavajuća Komisije za ustavna, Broj: …", 27/24; MH-152): "end" names that line's start.
    end = next(i for i in range(start, len(lines)) if SIGNATURE.match(lines[i])
               or ("end" in act and lines[i].startswith(act["end"])))
    # Lines of the issue's masthead that the PDF draws inside the act's text (12/17: the title block of the first
    # page, read after the first column; MH-150), each dropped once and only where the act lists it.
    drop = list(act.get("drop", ()))
    kept = []
    for line in lines[start:end]:
        if drop and line == drop[0]:
            drop.pop(0)
            continue
        kept.append(line)
    if drop:
        raise SystemExit(f"{act['title']}: masthead lines not found: {drop}")
    return kept


def broken(a: str, b: str) -> bool:
    """Whether line b continues line a although the layout step (column or page end) left them apart."""
    if re.match(r"^\([A-Z]+\),", b):                    # "centrima za djecu s teškoćama u razvoju" / "(CRIP),"
        return True
    if re.search(r"\b(do|od|i)$", a) and re.match(r"^\d{1,2}\. [a-zčćđšž]", b):   # "od 1. septembra do" / "31. decembra"
        return True
    if re.search(r"\bst\.( \(\d+\),)* \(\d+\) i$", a) and re.match(r"^\(\d+\) člana", b):   # "st. (13), (14) i" / "(15) člana 62."
        return True
    if re.search(r"\bUnsko$", a) and re.match(r"^- sansk", b):         # "Vlada Unsko" / "- sanskog kantona" (15/21)
        return True
    if re.search(r"\btač(ka|ke|ki|kom|aka|kama)$", a) and LETTERED.match(b):   # "programe iz tačaka" / "b) i d) donosi"
        return True
    if re.search(r"\(član \d+\.$", a) and re.match(r"^Zakona\)", b):   # "(član 8." / "Zakona)" (5/26 čl. 91)
        return True
    if re.match(r"^\([^()]*\)$", b) and not ARTICLE.match(a) and not re.search(r"[:;]$", a):
        # a parenthesis on a line of its own that is not an article's title (titles follow "Član N."):
        # "unapređenja kompetencija" / "(odnosno znanja, vještina i stavova)", "Kantona" / "(u daljnjem tekstu: Plan
        # obrazovanja)" (15/21 čl. 2, 33), "Programe odgojno-obrazovnog rada" / "(član 26. Zakona)" (5/26 čl. 91)
        return True
    if PROTECT.match(a) or PROTECT.match(b) or pdf_text.is_heading(a) or pdf_text.is_heading(b) or a.startswith("POGLAVLJE"):
        return False
    if b[:1].islower():
        return not LETTERED.match(b)
    if re.search(r"(tekstu|broj):$", a):            # "(u daljnjem tekstu:" / "Skupština)", "broj:" / "6/92)."
        return True
    if re.match(r"^\(\d+\)(,|\s+ovog\b)", b):           # "vrlo dobar" / "(4), dobar (3)", "stavom" / "(6) ovog člana"
        return True
    if a.endswith(",") and re.match(r"^\d+\.\s+i\s+\d+\.", b):   # "(član 65.," / "70. i 73. ovog propisa),"
        return True
    return not ITEM.match(b) and not re.search(r"[.:;!?]$", a)   # "na račun Budžeta" / "Unsko-sanskog kantona, …"


def rejoin(lines: list[str], hyphens: list[tuple[str, str]], continues: tuple[str, ...] = (),
           breaks: tuple[str, ...] = ()) -> tuple[list[str], list[str], list[str]]:
    """Drops the masthead, rejoins lines broken at column and page ends; returns (lines, dropped, joined). A line
    that starts with one of `continues` (read on the page: a full-width line of a justified paragraph, not indented,
    after a sentence that ends at the column's right edge) continues the line before; a line that starts with one of
    `breaks` (read on the page: a paragraph after a list item or a table row printed without a closing punctuation
    mark, the hospital rulebook 21/17) never does."""
    dropped = [line for line in lines if MASTHEAD.match(line)]
    merged: list[str] = []
    joined: list[str] = []
    for line in lines:
        if MASTHEAD.match(line):
            continue
        if merged and not (breaks and line.startswith(breaks)) and (
                broken(merged[-1], line) or (continues and line.startswith(continues))):
            joined.append(f"{merged[-1][-25:]!r} / {line[:25]!r}")
            merged[-1] = join(merged[-1], line, hyphens)
        else:
            merged.append(line)
    return merged, dropped, joined


def move_titles(articles: list[dict]) -> list[str]:
    """A chapter title the splitter left at the end of an article's last paragraph (it does not read 'UČENIKA l
    RODITELJA', with a lower-case 'l' for 'I', as a title) becomes the "part" of the articles after it, up to the
    next chapter. A sentence printed under the title before the chapter's first article (Pedagoški standardi i
    normativi za osnovno obrazovanje, POGLAVLJE IV: 'Broj nastavnika / profesora … kako slijedi:') is not part of
    the title: it becomes an entry "Poglavlje IV" (text outside any article) before that article. Returns the titles
    moved, with the article they followed."""
    moved = []
    k = 0
    while k < len(articles):
        a = articles[k]
        last = a["paragraphs"][-1].split("\n")
        at = next((i for i, line in enumerate(last) if line.startswith("POGLAVLJE ")), None)
        if at is None:
            k += 1
            continue
        title_lines = list(last[at:])
        text = []
        # a line mostly in lower case is a sentence ('UČENIKA l RODITELJA', with its 'l', is still the title)
        while len(title_lines) > 1 and (sum(c.islower() for c in title_lines[-1])
                                        > sum(c.isupper() for c in title_lines[-1])):
            text.insert(0, title_lines.pop())
        title = " ".join(title_lines)
        a["paragraphs"][-1] = "\n".join(last[:at])
        old = a.get("part")
        for b in articles[k + 1:]:
            if b.get("part") != old:
                break
            b["part"] = title
        moved.append(f"{title!r} (printed after {a['article']})")
        if text:
            number = re.match(r"POGLAVLJE ([IVXLC]+)\.", title)[1]
            articles.insert(k + 1, {"article": f"Poglavlje {number}", "part": title, "paragraphs": text})
            moved[-1] += f", with the sentence under it as the entry 'Poglavlje {number}'"
        k += 1
    return moved


def table_rows(articles: list[dict], rows: tuple[str, ...]) -> list[str]:
    """Rows of a table the gazette numbers "(5)", "(6)" like paragraphs (the primary standards 20/24, čl. 30: the
    sensory therapist's weekly hours, whose rows run 1. to 4. and then "(5) Saradnja …", "(6) Vođenje …", read on
    page 35): a paragraph that starts with one of `rows` goes back into the paragraph before it, as a line of the
    table, with the lines after it up to the next paragraph's number. Returns the rows so joined."""
    joined = []
    for a in articles:
        paragraphs: list[str] = []
        for p in a["paragraphs"]:
            if paragraphs and p.startswith(rows):
                first, *rest = p.split("\n")
                at = next((i for i, line in enumerate(rest) if re.match(r"^\(\d+\)", line)), len(rest))
                paragraphs[-1] += "\n" + "\n".join([first] + rest[:at])
                if rest[at:]:
                    paragraphs.append("\n".join(rest[at:]))
                joined.append(f"{a['article']}: {first!r}")
            else:
                paragraphs.append(p)
        a["paragraphs"] = paragraphs
    return joined


def reline(articles: list[dict], relines: tuple[tuple[str, int, str, str], ...]) -> list[str]:
    """Line breaks moved where the text layer breaks a table or list otherwise than the page (the secondary standards
    2/23: a row's value printed at the start of the next row, two rows on one line, a dash item run into a table):
    each (article, paragraph, old, new) replaces old by new once in that paragraph (1-based); old and new must differ
    in whitespace only. Returns the places so changed."""
    done = []
    for article, n, old, new in relines:
        a = next(a for a in articles if a["article"] == article)
        text = a["paragraphs"][n - 1]
        if old.split() != new.split() or text.count(old) != 1:
            raise SystemExit(f"reline {article} st. {n}: {old!r} not found once, or not a whitespace change")
        a["paragraphs"][n - 1] = text.replace(old, new)
        done.append(f"{article} st. {n}")
    return done


def row_numbers(articles: list[dict], places: tuple[tuple[str, int], ...]) -> list[str]:
    """A table whose row numbers the text layer gives at the end of the row before (the secondary standards 2/23, čl. 14
    st. (1): '… Broj sati redovne nastave 1.' / 'Bosanski/Hrvatski/Srpski jezik 18 2.'; on the page each number stands
    on its row's baseline, left of the subject): in each (article, paragraph), a line that ends in a number 'N.' gives
    it to the start of the next line. Returns the places and the count of numbers moved."""
    done = []
    for article, n in places:
        a = next(a for a in articles if a["article"] == article)
        lines = a["paragraphs"][n - 1].split("\n")
        moved = 0
        for i in range(len(lines) - 1):
            m = re.match(r"^(.*\S) (\d+\.)$", lines[i])
            if m:
                lines[i], lines[i + 1] = m[1], f"{m[2]} {lines[i + 1]}"
                moved += 1
        a["paragraphs"][n - 1] = "\n".join(lines)
        done.append(f"{article} st. {n} ({moved} numbers)")
    return done


def mask(lines: list[str], numbered: bool = False) -> list[str]:
    """These acts have no lettered section titles (their divisions are POGLAVLJE / GLAVA and, in the University law,
    numbered sections "1. Upravni odbor"): a lettered list item without punctuation ("b) Djelatnost", "h) Nadzor",
    University law čl. 1) is marked so that the splitter does not read the last items before an article heading
    as section titles, and so is a table's total row ("UKUPNO: 40", TOTAL). numbered: the act has no numbered
    section titles, so a numbered list item "3. Sredstva za uklanjanje otrova … komplet 1" or a table row "13. Poslovi
    po nalogu direktora" (the primary standards 20/24) is masked too; otherwise the splitter takes the items before an
    article heading for section titles of the articles after it. unmask removes the mark."""
    return [line + MASK if fetch_act.LETTER_TITLE.match(line) or TOTAL.match(line)
            or (numbered and NUMBERED_ITEM.match(line)) else line for line in lines]


def unmask(articles: list[dict]) -> list[dict]:
    for a in articles:
        for key in ("part", "section", "heading"):
            if MASK in a.get(key, ""):
                raise SystemExit(f"{a['article']}: a list item read as a title: {a[key]!r}")
        a["paragraphs"] = [p.replace(MASK, "") for p in a["paragraphs"]]
    return articles


def act_articles(raw: bytes, act: dict) -> tuple[list[dict], dict]:
    # skip_white False: 30/12 sets its text in a separation colour that the white test takes for white (MH-3209)
    pages = reordered(pdf_text.page_lines(raw, skip_white=act["issue"].get("skip_white", True)),
                      act["issue"].get("reorder", ()))
    translate = act["issue"].get("translate")
    counts = {}
    if translate:
        plain = cut(joined_lines(pages)[0], act)
        counts = {c: sum(line.count(c) for line in plain) for c in translate[0]}
    # tables: the recipe's own reader of tables printed across the page; it puts a list-item line in each one's place
    # and returns the rows to write there (usk_school_staff.py, MH-3209)
    tables: dict[str, str] = {}
    if act.get("tables"):
        pages, tables = act["tables"](translated(pages, translate))
    lines, hyphens = joined_lines(pages, translate, act["issue"].get("keep_numbers", False),
                                  tuple(act.get("breaks", ())))
    lines = cut(lines, act)
    lines, dropped, joined = rejoin(lines, hyphens, tuple(act.get("continues", ())), tuple(act.get("breaks", ())))
    text = "\n".join(lines)
    kept = sorted({f"{a}-{b}" for a, b in hyphens if f"{a}-{b}" in text})
    repeated = sorted({f"{a[9:]}-{b}" for a, b in hyphens if a.startswith("REPEATED ") and f"{a[9:]}-{b}" in text})
    # line_paragraphs: the act numbers no paragraph and cites them by position ('stava 1. ovog člana'); each line
    # that is not a list item is a paragraph, and list_item names further item lines that stay in their paragraph
    # (the hospital rulebook 21/17, MH-477: a dash item printed without a space, '-spisak medicinsko-tehničke …').
    # split: the recipe's own splitter for an act without articles (a decision in points I, II, III, MH-1817).
    articles = act["split"](lines) if act.get("split") else unmask(
        split_articles(mask(lines, act.get("numbered_items", False)),
                       line_paragraphs=act.get("line_paragraphs", False),
                       list_item=re.compile(act["list_item"]) if act.get("list_item") else None))
    for mark, rows_text in tables.items():
        places = [(a, i) for a in articles for i, p in enumerate(a["paragraphs"]) if mark in p]
        if len(places) != 1:
            raise SystemExit(f"{act['title']}: table {mark!r} found {len(places)} times")
        a, i = places[0]
        a["paragraphs"][i] = a["paragraphs"][i].replace(mark, rows_text)
    moved = move_titles(articles)
    rows = table_rows(articles, act.get("rows", ()))
    relined = reline(articles, act.get("relines", ()))
    numbered = row_numbers(articles, act.get("row_numbers", ()))
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"{act['title']}: {problems[:5]}")
    return articles, {"dropped": dropped, "joined": joined, "kept": kept, "moved": moved, "translated": counts,
                      "repeated": repeated, "rows": rows, "relined": relined, "numbered": numbered}


def amending_act_text(raw: bytes, amendment: dict) -> str:
    """The amending act's text in its issue, from its item number to its signature, whitespace collapsed. Pages listed
    under "bands" are read in the order of the page (banded_order). The item number may share its line with the title
    printed beside it ("1271. PEDAGOŠKE STANDARDE I NORMATIVE", 28/24)."""
    pages = reordered(pdf_text.page_lines(raw, skip_white=True), (), amendment.get("bands"))
    lines, _ = joined_lines(pages, amendment.get("translate"), amendment.get("keep_numbers", False))
    # the masthead line drawn inside the first page's text (8/24: inside the new čl. 27 st. (1); MH-152)
    lines = [line for line in lines if not MASTHEAD.match(line)]
    # Other lines of the first page's title block drawn inside the text (8/26: the date, 'BIHAĆ' and 'Izdanje na
    # bosanskom jeziku' inside the new čl. 71 st. (4); MH-154), each dropped once where the amendment lists it.
    for line in amendment.get("drop", ()):
        if line not in lines:
            raise SystemExit(f"{amendment['item']}: masthead line not found: {line!r}")
        lines.remove(line)
    start = next((i for i, line in enumerate(lines) if line == amendment["item"]
                  or line.startswith(amendment["item"] + " ")), None)
    if start is None or amendment.get("joined_number"):   # the number ends the line of the signature before it
        start = at_number(lines, amendment["item"])
    end = next(i for i in range(start + 1, len(lines)) if SIGNATURE.match(lines[i])
               or ("end" in amendment and lines[i].startswith(amendment["end"])))
    return " ".join(" ".join(lines[start:end]).split())


def inserted(edit: dict) -> list[str]:
    """The words an edit writes into the act that were not there: for a replace, what differs from old. An edit may
    name them itself ("words": the words the amending article quotes) where the amending act describes a change of
    punctuation in words ("briše se tačka i dodaju se riječi „ i kabinet za ESWL.“", the hospital rulebook's 24/20
    čl. 1): the word diff would take the word before the full stop in, which the amending act does not quote. They
    must then be the end of new. "added" names them where they are not (an item given new words before its closing
    semicolon: 'radu;' becoming 'radu kao i … radnji;', 8/24 čl. 13; MH-152)."""
    if "added" in edit:
        return [edit["added"]]
    if "words" in edit:
        if not " ".join(edit["new"].split()).endswith(" ".join(edit["words"].split())):
            raise SystemExit(f"edit {edit['by']} {edit['article']}: words {edit['words']!r} do not end the new text")
        return [edit["words"]]
    if edit["op"] == "replace":
        old, new = edit["old"].split(), edit["new"].split()
        runs = difflib.SequenceMatcher(a=old, b=new, autojunk=False).get_opcodes()
        return [" ".join(new[j1:j2]).strip(",.") for tag, _, _, j1, j2 in runs if tag in ("replace", "insert")]
    if edit["op"] in ("replace_paragraph", "insert_paragraph"):
        return [re.sub(r"^\(\d+\)\s*", "", edit["text"])]
    if edit["op"] == "replace_article":
        return [re.sub(r"^\(\d+\)\s*", "", text) for text in edit["paragraphs"]]
    if edit["op"] == "insert_article":
        new = edit["article"]
        return ([new["heading"]] if new.get("heading") else []) + [re.sub(r"^\(\d+\)\s*", "", text) for text in new["paragraphs"]]
    return []


def check_inserted(edits: list[dict], texts: dict[str, str]) -> None:
    """Every text an edit inserts is found word for word in the amending act it names ("by": "5/26 čl. 6")."""
    for edit in edits:
        act = edit["by"].split()[0]
        # "inflected": a case form of words the amending act names in one form ("riječi: “policijski komesar“ u
        # određenom padežu zamjenjuju se riječima: „direktor Uprave policije“ u odgovarajućem padežu", 8/24 čl. 17;
        # MH-152), which it need not print
        if edit.get("inflected"):
            continue
        for words in inserted(edit):
            if " ".join(words.split()) not in texts[act]:
                raise SystemExit(f"edit {edit['by']} {edit['article']}: {words!r} not in the text of {act}")


def compare(slug: str, act: dict, articles: list[dict], offline: bool) -> bool:
    same = True
    for name in act["monks"]:
        raw = fetch(MONKS + urllib.parse.quote(name), ROOT / "corpus" / JURISDICTION / slug / "raw" / f"monks_{name}",
                    offline)
        other, _ = act_articles(raw, act)
        diffs = [a["article"] for a, b in zip(articles, other) if a != b] + (["count"] if len(other) != len(articles) else [])
        print(f"{slug}: Ministry copy {name}: {'identical' if not diffs else 'DIFFERS in ' + ', '.join(diffs[:20])}")
        same = same and not diffs
    return same


def build(slug: str, offline: bool, compare_copies: bool) -> int:
    act = ACTS[slug]
    folder = ROOT / "corpus" / JURISDICTION / slug
    issue = act["issue"]
    raw = fetch(issue_url(issue), folder / "raw" / issue["file"], offline)
    articles, report = act_articles(raw, act)
    if compare_copies and not compare(slug, act, articles, offline):
        return 1
    if count_articles(articles) != act["expected"]:
        raise SystemExit(f"{slug}: {count_articles(articles)} articles, expected {act['expected']}")
    log = []
    amending_text = {}
    for amendment in act["amendments"]:
        raw_amendment = fetch(issue_url(amendment), folder / "raw" / amendment["file"], offline)
        amending_text[amendment["number"]] = amending_act_text(raw_amendment, amendment)
    edits_path = HERE / "amendments" / f"{JURISDICTION}-{slug}.json"
    if act["amendments"]:
        edits = json.loads(edits_path.read_text(encoding="utf8"))
        check_inserted(edits, amending_text)
        log = amend.apply(articles, edits)
    meta = {
        "title": act["title"],
        "jurisdiction": JURISDICTION,
        "rank": act.get("rank", "law"),
        "gazette": f"{GAZETTE_NAME} " + ", ".join([issue["number"] + (" – prečišćeni tekst" if issue.get("consolidated")
                                                                      else "")] + [a["number"] for a in act["amendments"]]),
        "source_urls": [issue_url(issue)] + [issue_url(a) for a in act["amendments"]],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        # an official consolidated text with no later amendment applied (27/24, MH-152)
        "consolidated": bool(issue.get("consolidated")) and not act["amendments"],
        "articles": count_articles(articles),
        # A consolidated text (24/17) is not the act's first publication, which is not read here: no "published".
        **({} if issue.get("consolidated") else {"published": {
            "issue": issue["number"], "date": issue["date"],
            "source": f"the issue's masthead ('{issue['masthead']}')"}}),
        "notes": NOTES[slug] + [
            f"Text as extracted (scripts/corpus/{act.get('recipe', 'usk_education.py')}): the issue's text layer"
            + (", glyphs filled in white left out (the gazette pads indents with white full stops: '.....samouprave', "
               "'(1).Na', 'c).paralelna'; they are not seen on the page). " if issue.get("skip_white", True) else ". ")
            + (f"The masthead line the PDF draws inside the first page's text was dropped "
               f"({'; '.join(repr(d) for d in report['dropped'])}), as were the running headers and page numbers. "
               if report["dropped"] else "The running headers and page numbers were dropped. ")
            + "The enacting clause above the title and the signature below the last article are left out.",
            *([f"Chapter titles moved from the end of the article before them to the articles they head: "
               + "; ".join(report["moved"]) + "; the gazette prints 'l' (a lower-case L) for the conjunction 'I' in "
               "the title, kept as printed."] if report["moved"] else []),
            f"Lines rejoined where the layout step broke a paragraph at a column or page end ({len(report['joined'])}): "
            + "; ".join(report["joined"]) + ".",
            "Hyphens at line ends were kept: the gazette divides no word at a line end (in the issues "
            f"{act.get('hyphens_read', '19/23, 26/24 and 29/25')} every line that ends in a hyphen ends in the first "
            f"part of a compound), so the hyphen is the compound's. Compounds so joined ({len(report['kept'])}): " + ", ".join(report["kept"]) + ".",
            *([f"Where the hyphen is printed again at the start of the next line ('nastavno-' / '-naučnog'), it was "
               f"kept once ({len(report['repeated'])}): " + ", ".join(report["repeated"]) + "; hyphens printed twice "
               "inside a line ('naučno- -nastavnom', 'nastavno- - umjetničko') are kept as printed."]
              if report["repeated"] else []),
            *(["Characters the issue's fonts map to wrong code points were corrected before the lines were joined: "
               + ", ".join(f"'{a}' to '{b}' ({report['translated'][a]}×)" for a, b in zip(*issue["translate"])
                           if report["translated"].get(a)) + " (no other character of these fonts is so mapped in "
               "the act" + ("; 'Ď' and 'Ċ' both stand for a lower-case 'đ', 'ureĎuje', 'provoĊenje'" if "Ď" in issue["translate"][0]
                            else "") + ")."]
              if report["translated"] else []),
            *(["Line breaks moved where the text layer breaks a table or list otherwise than the page (whitespace only, "
               "read on the page): " + "; ".join(report["relined"]) + "."] if report["relined"] else []),
            *(["Row numbers that the text layer gives at the end of the row before were moved to the start of their "
               "own row, where the page prints them: " + "; ".join(report["numbered"]) + "."] if report["numbered"] else []),
        ] + (["Edits applied: " + "; ".join(log) + "."] if log else []),
    }
    folder.mkdir(parents=True, exist_ok=True)
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    old = folder / "meta.json"
    if old.exists():
        previous = json.loads(old.read_text(encoding="utf8"))
        # kept from the earlier meta.json: what other sessions wrote (the extraction's scope, the dates; the first
        # publication of a consolidated text, read in its own issue, MH-598)
        for key in ("norms_partial", "validity", "published"):
            if key in previous and key not in meta:
                meta[key] = previous[key]
    old.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {len(articles)} articles")
    return 0


SOURCE_NOTE = (
    "Source: the whole issue of Službeni glasnik Unsko-sanskog kantona (Izdanje na bosanskom jeziku) in the gazette "
    "archive www.sluzbeniglasnikusk.com ('Službeni glasnici <year>.', download links 'do.php?form=download&id=N' "
    "redirecting to the files below), kept by the Government's Ured za zajedničke poslove (the site's footer); the "
    "Government's and Assembly's own sites (vladausk.ba, skupstinausk.ba) show only 'Web stranica je u izradi' "
    "(checked 2026-12-16). The cantonal Ministry of Education (Ministarstvo obrazovanja, nauke, kulture i sporta "
    "USK, monksusk.ba, 'Propisi ministarstva', updated 2026) lists the law with the gazette numbers used here.")
AMENDMENT_CHECK = (
    "Amendment check (2026-12-16): the text of every issue of Službeni glasnik USK from 1/23 to 28/26 (29. 11. 2026, "
    "the last in the archive; 126 issues) was searched for amending laws ('U Zakonu o …', 'Zakon o izmjenama / "
    "dopuni … Zakona o …'), corrections (ispravka) and Constitutional Court decisions naming the act: {found}. The "
    "Ministry's register lists {ministry}. Decisions of the Constitutional Court of the Federation published only "
    "in Službene novine FBiH were not searched.")

NOTES: dict[str, list[str]] = {
    "zakon-o-osnovnom-odgoju-i-obrazovanju": [
        "Not an official consolidated text: none was found, so the text is the original act (Službeni glasnik USK "
        "19/23, 18 September 2023, item 935; adopted by the Assembly at its 7th regular session on 29. 8. 2023; in "
        "force on the eighth day after publication, čl. 170) with two amending laws applied by hand (MH-148), as "
        "recorded edit by edit in scripts/corpus/amendments/canton-unsko-sanski-zakon-o-osnovnom-odgoju-i-obrazovanju"
        ".json and rebuilt by scripts/corpus/usk_education.py: the Zakon o dopuni Zakona o osnovnom odgoju i "
        "obrazovanju (20/24, 26 July 2024, item 886; adopted 2. 7. 2024) and the Zakon o izmjenama Zakona o osnovnom "
        "odgoju i obrazovanju (5/26, 10 March 2026, item 227; adopted 25. 2. 2026 by the shortened procedure). Both "
        "enter into force on the eighth day after publication. Every text an edit inserts was checked to appear word "
        "for word in the amending act's gazette text. čl. 169 repealed the Zakon o osnovnom i općem srednjem odgoju i "
        "obrazovanju (5/04, 7/10, 11/15, 12/19, 15/20).",
        SOURCE_NOTE + " Files: 19/23 650a05e042994_19.pdf, 20/24 66a38fac27bc2_20.pdf, 5/26 69affe8d9b663_05.pdf. The "
        "Ministry's file for 19/23 (preuzmi.php?putanja=propisi/0a09c8844ba8f0936c20bd791130d6b6103.pdf, the issue's "
        "pages) gives articles identical to the archive's issue ('usk_education.py --compare'); its files for 20/24 "
        "and 5/26 were not needed (its 5/26 file is a scan without a text layer). The Pedagoški zavod USK (pzusk.ba, "
        "'Zakoni i pravilnici') posts the same 19/23 pages and both amending laws.",
        "Applying 20/24: its čl. 1 adds, in čl. 138 st. (1), 'VI ili' after the word 'ima' and 'viša školska sprema' "
        "with a comma after the words 'spreme' and the comma. 'ima' first follows 'u pogledu stručne spreme' (the "
        "qualification required), so the insertion was made there ('ima VI ili VII stepen'); the only 'spreme' followed "
        "by a comma is 'VII stepen stručne spreme,', so the second insertion reads '… stručne spreme, viša školska "
        "sprema, odnosno I, II ili III ciklus …'.",
        "Applying 5/26: čl. 1 (čl. 45 st. 7: 40 → 42), čl. 3 (čl. 137 st. 4 c) 136 → 135, d) 137 → 136; st. (6) "
        "deleted and the former st. (7), whose number was written anew, becomes st. (6)), čl. 4 (čl. 139 st. 2: 137 → "
        "138), čl. 5 (čl. 141 st. 2: 139 → 138), čl. 6 (čl. 143 st. (5) replaced, st. (6) to (8) deleted; the new st. (5) "
        "ends without a full stop, as printed), čl. 7 (čl. 146: 139 → 138), čl. 8 (čl. 150 st. 1 f): 90 → 89), čl. 9 (čl. "
        "160 st. 1 u), cc) to hh)), čl. 10 (čl. 161 st. 1 a), h), i)). Two places quote the base text differently from "
        "19/23, and the change was made where the quoted words are meant: čl. 2 replaces 'od jednog kilometra' by 'od tri "
        "kilometra', but čl. 107 st. (1) reads 'više od 1 kilometra' (now 'više od tri kilometra'); čl. 9 replaces in čl. 160 "
        "st. 1 tačka gg) the numbers '151., 152., 153.' by '150., 151., 152', where 19/23 prints 'članom 151,152,153.' (now "
        "'članom 150., 151., 152.', the full stop of 19/23 kept). The amending law's čl. 11 is its entry into force.",
        AMENDMENT_CHECK.format(found="only 20/24 and 5/26 amend the act; acts in 19/25, 4/26 "
                               "and 11/26 only cite it", ministry="19/23, 20/24 and 5/26"),
        "Kept as published: list items lettered 'q)', 'w)', 'x)', 'y)' among 'a)' … 'z)' (čl. 1, 125, 126, 134, 142, 150, "
        "160), two-letter items 'aa)' … 'hh)' (čl. 160), and cross-references that 5/26 did not correct (the linter's "
        "entries in findings/lint.json).",
    ],
    "zakon-o-srednjem-obrazovanju": [
        "Original text, the current version: Službeni glasnik USK 29/25 (22 December 2025, item 1699; adopted by the "
        "Assembly at its 32nd session on 28. 11. 2025); in force on 1. 1. 2026 (čl. 198). No amending law (see the "
        "amendment check). čl. 197 repealed the Zakon o srednjem obrazovanju (17/2012, 12/2019 and 15/2020).",
        SOURCE_NOTE + " File: 29/25 694921e11ca08_29.pdf. The Ministry's file "
        "(preuzmi.php?putanja=propisi/2723d092b63885e0d7c260cc007e8b9d11.pdf, the issue's pages) gives articles "
        "identical to the archive's issue ('usk_education.py --compare'); the Pedagoški zavod USK posts the same pages "
        "('Zakon o srednjem obrazovanju 29_25').",
        AMENDMENT_CHECK.format(found="none amends it", ministry="29/25 alone"),
        "Kept as published: čl. 164 numbers its paragraphs (1) to (4) and then (1) to (3) again (no heading 'Član' "
        "between them in the gazette); čl. 189 st. 1 letters its items o) and then r) (no p)); two-letter items 'aa)' … "
        "'ss)' (čl. 189, 194); the act calls itself 'ovaj propis' as often as 'ovaj Zakon'.",
    ],
    "zakon-o-visokom-obrazovanju-na-podrucju-unsko-sanskog-kantona": [
        "Original text, the current version: Službeni glasnik USK 26/24 (18 September 2024, item 1242; adopted by the "
        "Assembly at its 21st regular session on 9. 9. 2024); in force on the eighth day after publication (čl. 145). No "
        "amending law (see the amendment check). čl. 144 ended the Zakon o visokom obrazovanju (24/17 – prečišćeni "
        "tekst, 15/20 and 24/21).",
        SOURCE_NOTE + " File: 26/24 66eaba347ada9_26.pdf. The Ministry's file for this law "
        "(preuzmi.php?putanja=propisi/b3e3e393c77e35a4a3f3cbd1e429b5dc103.pdf) is a 27-page scan without a text layer "
        "(the register links the same file for two other acts), so no second copy was compared.",
        AMENDMENT_CHECK.format(found="none amends it", ministry="26/24 alone"),
    ],
    "zakon-o-predskolskom-odgoju-i-obrazovanju": [
        "Original text, the current version: Službeni glasnik USK 5/26 (10 March 2026, item 226; adopted by the "
        "Assembly at its 35th regular session on 25. 2. 2026); in force on the eighth day after publication (čl. 98). "
        "No amending law (see the amendment check). čl. 96 st. 1 ended the Zakon o predškolstvu (3/97, 6/05, 23/11 and "
        "17/19) and the Zakon o predškolskom odgoju i obrazovanju (8/10), which the Government's work programmes of "
        "2017-2019 describe as adopted in 2010 but never in force.",
        SOURCE_NOTE + " File: 5/26 69affe8d9b663_05.pdf (the same issue carries the amending law 5/26 of the Zakon o "
        "osnovnom odgoju i obrazovanju). The Ministry's register lists the law as 5/26; its file was not compared.",
        AMENDMENT_CHECK.format(found="none amends it", ministry="5/26 alone").replace("from 1/23", "from 5/26"),
    ],
    "zakon-o-obrazovanju-odraslih": [
        "Original text, the current version: Službeni glasnik USK 15/21 (7 June 2021, item 464; adopted by the Assembly "
        "at its 17th session on 19. 5. 2021); in force on the eighth day after publication (čl. 73). No amending law "
        "(see the amendment check). čl. 71 ended the Zakon o obrazovanju odraslih (10/13).",
        SOURCE_NOTE + " File: 15/21 60be1cd2be445_15.pdf. The Ministry's register lists the law as 15/21; its file was "
        "not compared.",
        AMENDMENT_CHECK.format(found="none amends it", ministry="15/21 alone").replace(
            "from 1/23 to 28/26 (29. 11. 2026, the last in the archive; 126 issues)",
            "from 1/17 to 28/26 (29. 11. 2026, the last in the archive; 324 issues)").replace(
            "Decisions of the Constitutional", "The Constitutional Court opinions on a 'Zakon o obrazovanju odraslih' "
            "printed in 8/21 concern the law of Srednjobosanski kanton. Decisions of the Constitutional"),
        "Kept as in the issue's text layer: 'obrazovanjao buhvataju' (čl. 11 st. 2), 'a pa osnovu' (čl. 41 st. 2), "
        "'obrazovanjei/ili' (čl. 57 st. 1).",
    ],
    "zakon-o-univerzitetu-u-bihacu": [
        "Not an official consolidated text as a whole: the base is the official consolidated text (Službeni prečišćeni "
        "tekst) Službeni glasnik USK 24/17 (22 December 2017, item 1117), which the Assembly's Komisija za ustavna, "
        "zakonodavno-pravna i pitanja evropskih integracija established at its 52nd session (signed 27 October 2017) from "
        "the Zakon o Univerzitetu u Bihaću 16/09 and the amending laws 4/11, 6/13, 22/13, 2/15 and 11/16 (čl. 51); the "
        "two later amending laws were applied by hand (MH-422), as recorded edit by edit in "
        "scripts/corpus/amendments/canton-unsko-sanski-zakon-o-univerzitetu-u-bihacu.json and rebuilt by "
        "scripts/corpus/usk_education.py: the Zakon o izmjenama Zakona o Univerzitetu u Bihaću (25/17, 25 December "
        "2017, item 1149; adopted 22. 12. 2017; in force on the day after publication) and the Zakon o izmjenama i "
        "dopunama Zakona o Univerzitetu u Bihaću (19/25, 29 July 2025, item 926; adopted 15. 7. 2025 'u vezi sa članom "
        "144. stav (3)' of the Zakon o visokom obrazovanju na području USK 26/24; in force on the eighth day after "
        "publication). Every text an edit inserts was checked to appear word for word in the amending act's gazette "
        "text. The first publication (16/09) was not read, so meta.json has no 'published' date.",
        SOURCE_NOTE + " Files: 24/17 5a428610502fa_24.pdf, 25/17 sluzbeniglasnik25_2017.pdf, 19/25 6889ef77cf737_19.pdf "
        "(the archive lists 24/17 and 25/17 under 26. 12. 2017 and 9. 1. 2018; the dates used are the issues' "
        "mastheads). The Ministry's register lists 24/17, 25/17 and 19/25; its files were not compared.",
        "Applying 25/17 (its text in a font that maps 'č', 'Č', 'ž', 'đ' to 'ĉ', 'Ĉ', 'ţ', 'Ď'/'Ċ', corrected as for the "
        "act): čl. 1 deletes 'dodiplomski i' in čl. 43 st. (1) and replaces st. (3) ('… ograničava se na "
        "31.12.2018.godine', printed without a full stop, kept so); čl. 2 changes, in 'član 5.' of the amending law it "
        "cites as 22/15, the date in čl. 43a from 31.12.2017 to 31.12.2018. 25/17 cites the base act as '16/09, 4/11, "
        "6/13, 22/13 i 22/15'; no amending law 22/15 is listed in 24/17 čl. 51, and the law that inserted čl. 43a by its "
        "čl. 5 is 2/15 (Službeni glasnik USK 2/15, 22 April 2015, read in the archive), so '22/15' is read as 2/15 and "
        "the edit was made in čl. 43a.",
        "Applying 19/25: čl. 1 (čl. 13 st. 4 f), now 'Fakultet zdravstvenih studija Univerziteta u Bihaću.'), čl. 2 "
        "(čl. 16 st. 2 replaced; in st. 3 'osnivač' becomes 'Vlada Unsko-sanskog kantona'), čl. 3 (čl. 18 replaced, its "
        "title unchanged), čl. 4 (čl. 19 st. 1 replaced), čl. 5 (čl. 21 st. 2: the law cited is now the Zakon o visokom "
        "obrazovanju na području USK 26/24), čl. 6 (čl. 22 st. 1 replaced), čl. 7 (čl. 23 st. 2: the full stop deleted "
        "and 'koji je u radnom odnosu sa punim radnim vremenom na Univerzitetu.' added, no comma, as the amending article "
        "says), čl. 8, 9, 11, 12, 13, 14 (čl. 26, 27, 30, 32, 33, 34 replaced; the new titles of čl. 26, 27, 30 and 32 "
        "replace the old ones; čl. 33 and 34 keep theirs), čl. 10 and 15 (after the word 'osnivač' in čl. 28 st. 2 and "
        "čl. 35 st. 2 the words 'Ministarstvo obrazovanja, nauke, kulture i sporta' and a comma are added: the comma "
        "already after 'osnivač' is kept, so the text reads 'osnivač, Ministarstvo obrazovanja, nauke, kulture i "
        "sporta, …'), čl. 16 (new čl. 52 after čl. 51). Two readings: čl. 35 of 24/17 numbers no paragraph, and its "
        "'stav (2)' is the sentence after the list ('Prijedlog za razrješenje dekana/direktora … može dati osnivač, "
        "rektor, …'), kept in the article's one entry; in the new čl. 30 the closing quotation mark is printed after "
        "st. (4) and st. (5) ('Mandat prorektora vezan je za mandat rektora.') after it, before the amending law's čl. "
        "12, so st. (5) was taken as part of the new article. The amending law's čl. 17 is its entry into force.",
        AMENDMENT_CHECK.format(found="only 25/17 and 19/25 amend the consolidated text; 2/15 was read for the 25/17 "
                               "reference", ministry="24/17, 25/17 and 19/25").replace(
            "from 1/23 to 28/26 (29. 11. 2026, the last in the archive; 126 issues)",
            "from 1/17 to 28/26 (29. 11. 2026, the last in the archive; 324 issues)").replace(
            "Decisions of the Constitutional", "The Constitutional Court decisions in 11/17 and 14/17 concern a "
            "Decision on a provisional governing board, not the law. Decisions of the Constitutional"),
        "Constitutional Court of FBiH (MH-1152; the Court's pages in the Internet Archive's copies, read "
        "2026-12-24): U-26/13 (pid=290) found the provisions of the amending law 6/13 it reviewed (čl. 4 st. 2 "
        "and 3, 5, 9 st. 1 and 2, 10 st. 1, 11 st. 1 and 12) not contrary to the Constitution; no provision "
        "changed.",
        "Kept as published in 24/17: čl. 31 st. (1) ends with an unnumbered sentence ('Organizacione jedinice iz stava "
        "(1) ovog člana mogu imati i druge organe …'); čl. 44 numbers its only paragraph (1); čl. 49a has no title; the "
        "seal's inscription in čl. 6 st. (2) is printed on three lines; čl. 50 ('Ovaj Zakon stupa na snagu osmog dana "
        "…') and čl. 51 (the consolidated text's own clause) are part of the text; the sections '1. Upravni odbor', "
        "'2. Senat', '3. Rektor' divide the fifth chapter.",
    ],
    "zakon-o-naucnoistrazivackoj-djelatnosti": [
        "Original text, the current version: Službeni glasnik USK 4/21 (5 February 2021, item 52; adopted by the "
        "Assembly at its 14th regular session on 17. 12. 2020, Broj: 01-02-1-281/20, under the Constitution of the "
        "Canton and čl. 21 of the Okvirni zakon o osnovama naučnoistraživačke djelatnosti i koordinaciji unutrašnje i "
        "međunarodne naučnoistraživačke saradnje Bosne i Hercegovine, 43/09); in force on the eighth day after "
        "publication (čl. 38). No amending law (see the amendment check). The act names no earlier law it repeals.",
        SOURCE_NOTE + " File: 4/21 601d60687dcec_04.pdf (archive id 531; the same issue carries the Zakon o "
        "priznavanju inostranih obrazovnih kvalifikacija, item 53).",
        AMENDMENT_CHECK.format(found='none amends it; Government decisions in 10/23, 18/23, 29/23, 15/24, 29/24, 32/24, 27/25 and 30/25 are adopted under it and other acts in 26/22, 3/25 and 1/26 cite it', ministry="the Ministry's register was not consulted").replace(
            "from 1/23 to 28/26 (29. 11. 2026, the last in the archive; 126 issues)",
            "from 4/21 to 28/26 (29. 11. 2026, the last in the archive; 195 issues)").replace(
            "The Ministry's register lists the Ministry's register was not consulted.",
            "The Ministry's register was not consulted."),
        "Kept as published: 'Unsko - sanskog lantona' (čl. 1, for 'kantona'); 'načnoistraživačkog' (čl. 11 st. 3); "
        "čl. 8 st. (8) lists one item, a); čl. 19 st. (1) prints its item c) as 'c) c)usvojen statut;' and its item i) "
        "is a sentence on the five-yearly check rather than a document; čl. 21 st. (11) cites 'stava (8)' for the "
        "decision of the senate or the Ministry, which st. (2) and (10) give; 'vršit se' (čl. 37 st. 3).",
    ],
    "zakon-o-priznavanju-inostranih-obrazovnih-kvalifikacija": [
        "Original text, the current version: Službeni glasnik USK 4/21 (5 February 2021, item 53; adopted by the "
        "Assembly at its 14th regular session on 17. 12. 2020, Broj: 01-02-1-282/20); in force on the eighth day after "
        "publication (čl. 22). No amending law (see the amendment check). čl. 19 ended the Zakon o nostrifikaciji i "
        "ekvivalenciji inozemnih školskih svjedodžbi (23/11) and the Pravilnik o nostrifikaciji i ekvivalenciji "
        "inozemnih školskih svjedodžbi (15/12); čl. 20 keeps them for procedures begun before.",
        SOURCE_NOTE + " File: 4/21 601d60687dcec_04.pdf (archive id 531; the same issue carries the Zakon o "
        "naučnoistraživačkoj djelatnosti, item 52).",
        AMENDMENT_CHECK.format(found='none amends it; the Zakon o osnovnom odgoju i obrazovanju 19/23 (čl. 83) and an act in 29/25 cite it', ministry="the Ministry's register was not consulted").replace(
            "from 1/23 to 28/26 (29. 11. 2026, the last in the archive; 126 issues)",
            "from 4/21 to 28/26 (29. 11. 2026, the last in the archive; 195 issues)").replace(
            "The Ministry's register lists the Ministry's register was not consulted.",
            "The Ministry's register was not consulted."),
        "Kept as published: čl. 3 numbers its only paragraph (1); čl. 14 st. (4) lists one item, a), and st. (3) a) "
        "speaks of 'licu koje je izdalo rješenje' (the person the decision was issued to, read so); '200, 00 KM' (čl. "
        "18 st. 2) with a space after the comma; 'Visinu naknade … donosi' (čl. 18 st. 1).",
    ],
    "pedagoski-standardi-i-normativi-za-osnovno-obrazovanje": [
        "A bylaw of the cantonal Government: the Pedagoški standardi i normativi za osnovno obrazovanje (Službeni "
        "glasnik USK 20/24, 26 July 2024, item 904), adopted at the Government's 52nd session on 19. 6. 2024 'u vezi sa "
        "članom 38. stav (2)' of the Zakon o osnovnom odgoju i obrazovanju 19/23 (MH-444). čl. 83: 'stupaju na snagu "
        "danom donošenja', so in force on 19. 6. 2024, before publication. čl. 82 repealed the earlier Pedagoški "
        "standardi za osnovno obrazovanje (12/12, 14/13, 14/16, 19/16, 21/17, 22/19, 20/21). The original text, no "
        "consolidation needed.",
        "Divisions: chapters 'POGLAVLJE I.' … 'XVIII.' (the 'part') over 83 numbered articles. The sentence printed under "
        "the title of chapter IV before čl. 8 ('Broj nastavnika / profesora … utvrđuje se … kako slijedi:', followed by "
        "no list) is the entry 'Poglavlje IV' (text outside any article; no norm). Table b) of čl. 7 st. (2) (OSNOVNA "
        "MUZIČKA ŠKOLA – OSNOVNA BALETSKA ŠKOLA) is printed across the page below st. (8), after the two columns that "
        "carry st. (3) to (8) (page 13): kept where it is printed, at the end of st. (8). In čl. 30 the gazette numbers "
        "the last two rows of the sensory therapist's weekly hours '(5)' and '(6)' like paragraphs (page 35); they are "
        "kept as lines of st. (4), so that '(5) PSIHOSOCIJALNI KABINET' stays st. (5).",
        "Tables are kept as the text layer gives them: each table's cells in the order the PDF draws them (label "
        "lines, then the number printed at the label's middle height), rows joined into the paragraph's lines; the "
        "page layout was checked for tables drawn after the text that follows them (none in this act: every upward "
        "jump of the content stream is inside a full-width table). Bare numbers near a page's top or bottom are a "
        "table's cells and were kept (pdf_text.drop_running would have dropped 36 of them as page numbers: the issue "
        "prints its page numbers in the running header). Numbered items ('3. Sredstva za uklanjanje otrova … komplet "
        "1', '13. Poslovi po nalogu direktora') are not section titles (the act has none) and stay in their "
        "paragraph; table totals 'UKUPNO: 40' are not chapter titles. Kept as printed: 'do-1848.' (čl. 75), "
        "'stanadardi' (čl. 82), 'preko18' (čl. 7), the words out of order in čl. 35 st. (2) ('ima za cilj osnaživanje "
        "Formiranje Stručnog tijela …', one line on page 66).",
        SOURCE_NOTE.replace("lists the law with the gazette numbers used here", "was not consulted for this act")
        + " File: 20/24 66a38fac27bc2_20.pdf (archive id 658; the same issue carries the Zakon o dopuni Zakona o "
        "osnovnom odgoju i obrazovanju, item 886). "
        + "Amendment check (2026-12-17): the text of every issue of Službeni glasnik USK from 20/24 to 28/26 (29. 11. "
        "2026, the last in the archive) was searched for 'Pedagošk… standard…' and 'standard… i normativ…': no act "
        "amends, corrects or annuls these standards; the Government's conclusion in 23/23 (before them) asked the "
        "Ministry to prepare amendments to the earlier ones, and acts in 4/25 (čl. 44–48) and 13/25 cite them. "
        "Decisions of the Constitutional Court of the Federation published only in Službene novine FBiH were not "
        "searched.",
    ],
    "pedagoski-standardi-i-normativi-za-srednje-obrazovanje": [
        "Not an official consolidated text: none was found, so the text is the original bylaw of the cantonal Government "
        "(Službeni glasnik USK 2/23, 2 February 2023, item 85; adopted at the Government's '392.' session, as printed, on "
        "12. 1. 2023, under čl. 16 of the Zakon o Vladi USK and čl. 24 st. (3) of the Zakon o srednjem obrazovanju 17/12, "
        "12/19, 15/20; in force on publication, čl. 36 st. (2)) with two amending acts applied by hand (MH-452), as "
        "recorded edit by edit in scripts/corpus/amendments/canton-unsko-sanski-pedagoski-standardi-i-normativi-za-"
        "srednje-obrazovanje.json and rebuilt by scripts/corpus/usk_education.py: the Pedagoški standardi o dopuni "
        "Pedagoških standarda i normativa za srednje obrazovanje (23/23, 27 October 2023, item 1296; adopted 13. 10. 2023; "
        "in force on publication, its čl. 2) and the Pedagoški standardi i normativi o izmjenama i dopunama Pedagoških "
        "standarda i normativa za srednje obrazovanje (28/24, 3 October 2024, item 1271; adopted 2. 9. 2024; 'stupaju na "
        "snagu danom donošenja', its čl. 7, so in force on 2. 9. 2024, before publication). Every text an edit inserts was "
        "checked to appear word for word in the amending act's gazette text. čl. 36 st. (1) repealed the earlier "
        "standards (14/04, 12/10, 8/11, 17/14, 14/16, 19/16, 21/17, 9/19, 4/21, 20/21, 27/21 and 29/22). The Zakon o "
        "srednjem obrazovanju 29/25, which repealed the law the standards were adopted under, keeps them in application "
        "until new standards are adopted (čl. 197 st. 2: '… 2/23, 23/23 i 28/24').",
        "Divisions: chapters 'POGLAVLJE I.' … 'VII.' (the 'part') over 36 numbered articles and čl. 16a (28/24); each "
        "article has its title in parentheses (the 'heading'). Pages 9, 13 and 21 draw a table after the text that follows "
        "it in the content stream (čl. 8 st. 10-11, čl. 14 st. 1, čl. 31 st. 1 c); they were read in column order "
        "(column_order, read on the pages); on pages 14 and 20 the stream's upward jumps are table cells and its order is "
        "right. Tables are kept as the text layer gives them, as for the primary standards 20/24: each table's cells in the "
        "order the PDF draws them (label lines, then the number printed at the label's middle height), rows joined into "
        "the paragraph's lines. Where a cell is empty the flattened row does not show it: in čl. 4 st. (1) 'a) Muzička 4 8 "
        "16 12' prints the 12 under the classes' 'Min.' (no 'Opt.' or 'Maks.'), in čl. 10 st. (2) 'individualna nastava 1' "
        "prints the 1 under 'Optimalno', and 'Nastava informatike – grupa 10 14' has no 'Maksimalno'. Kept as printed: "
        "'doprinese' (čl. 1 st. 9), 'ovi nastavi predmeti' (čl. 8 st. 6), 'pohađa .' (čl. 20 st. 2), 'grupnim "
        "konsultacijama i individualnim konzultacijama' (čl. 23 st. 6), 'ECTS) ekonomskog smjera) za ekonoma”.' (čl. 34 "
        "st. 1 c), 'primjenom <normativa do 600 m² .' and 'odgoju grupu' (čl. 35 st. 13), the units 'm2' and 'm3' of čl. 5 "
        "st. 2 and čl. 33 st. 1 (raised digits in the text layer, not the characters '²', '³'), and čl. 19 st. (2) and (3) "
        "as the gazette sets them, with phrases of the two paragraphs crossed ('(2) Bliži uvjeti za formiranje biblioteke, "
        "odnosno podzakonskim aktima.' / '(3) Bibliotekar u okviru centra za informacije, definirani su Zakonom i 40 - "
        "satne radne sedmice obavlja …': the lines follow each other so on page 16; the meant text is presumably '… "
        "biblioteke, odnosno centra za informacije, definirani su Zakonom i podzakonskim aktima' and 'Bibliotekar u okviru "
        "40-satne radne sedmice …', a reading).",
        SOURCE_NOTE.replace("lists the law with the gazette numbers used here", "was not consulted for this act")
        + " Files: 2/23 63dbf6d14c2aa_02.pdf (archive id 610), 23/23 653dc09babd0a_23.pdf (id 631; the archive lists the "
        "issue under 29. 10. 2023, its masthead reads 27. oktobra 2023.), 28/24 66fe4d3e1b3ca_28.pdf (id 666). "
        "Amendment check: MH-444 searched the text of every issue of Službeni glasnik USK from 2/23 to 28/26 (29. 11. "
        "2026, the last in the archive) for 'Pedagošk… standard…' and 'standard… i normativ…'; MH-452 (2026-12-17) read "
        "the hits again from 28/24 on: no act after 28/24 amends, corrects or annuls these standards; a Ministry decision in "
        "18/25 (item 913, a gimnazija's conditions) applies them, and the Zakon o srednjem obrazovanju 29/25 cites them "
        "(čl. 197 st. 2 and others). Decisions of the Constitutional Court of the Federation published only in Službene "
        "novine FBiH were not searched.",
        "Applying 23/23: its čl. 1 adds to čl. 15 st. (2), which listed only a) (the profile of the teaching aids operator, "
        "'rukovalac nastavnom tehnikom-programer'), 'nova tačka „b)“': persons already teaching with reduced working "
        "capacity may be assigned to these tasks for one school year. Applying 28/24 (it cites the base as '2/23 i 23/23'): "
        "čl. 1 st. (1) adds tač. c) (the operator's tasks and weekly hours, a table totalling 40), d) and e) after b); st. "
        "(2) deletes in the table of čl. 15 st. (6) 'Za svako odjeljenje preko 24 odjeljenja/klasa škola ima po' (first "
        "column) and '0,03 izvršioca' (second column), and with them the line break the text layer had before the "
        "deleted words, so the row reads 'Pedagog- psiholog (pedagog, psiholog); 1 izvršilac'; st. (3) adds st. (7) "
        "(pedagogue and psychologist by number of pupils) and st. (4) makes the former st. (7) st. (8); čl. 2 adds čl. 16 "
        "st. (4) (the pedagogue's qualifications); čl. 3 adds čl. 16a (the psychologist's weekly hours, a table "
        "totalling 40, and qualifications); čl. 4, 5 and 6 replace čl. 30, 31 and 32 (čl. 31 and 32 with new titles, "
        "'(Poslovi i radni zadaci sekretara)' and '(Poslovi i radni zadaci knjigovođe )', the space before ')' as printed; "
        "čl. 30 keeps its title). The new st. (7) of čl. 15 and st. (4) of čl. 16 are printed without their numbers; the "
        "numbers the amending articles give ('novi stav (7)', 'novi stav (4)') were written before them. The new čl. 16a's "
        "title is printed on two lines, 'pedagoga' / '-psihologa)', and kept so ('pedagoga -psihologa'), as 2/23's "
        "'(Sekretar -blagajnik)' was. 28/24's tables are written one row per line, each row's hours at its end. The "
        "amending act's text was read in the order of the page (banded_order: the issue draws the caption of tač. c)'s "
        "table after the table, čl. 2 after the column beside it, and on page 31 the right column before the left one), "
        "and bare numbers at a page's top or bottom were kept (the hours of rows 16, 17 and 18 on page 32). The amending "
        "acts' last articles are their entry into force.",
    ],
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in each act's raw/ folder")
    parser.add_argument("--only", choices=sorted(ACTS), help="build one act")
    parser.add_argument("--compare", action="store_true", help="also compare the Ministry's copies")
    args = parser.parse_args()
    status = 0
    for slug in [args.only] if args.only else ACTS:
        status = build(slug, args.offline, args.compare) or status
    return status


if __name__ == "__main__":
    sys.exit(main())
