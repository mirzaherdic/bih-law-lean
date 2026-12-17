#!/usr/bin/env python3
"""Ingests the education laws of Županija Posavska (Posavski kanton; roadmap phase 5, MH-157) from Narodne novine
Županije Posavske.

  python3 scripts/corpus/zp_education.py [--only SLUG] [--dump]

The canton's laws on primary, secondary and higher education, each in its current version:

  * Zakon o osnovnom školstvu, 12/19 – prečišćeni tekst, with the amending laws 18/21, 11/22, 14/22, 7/23 and 7/24
    applied by amend.py (scripts/corpus/amendments/canton-posavski-zakon-o-osnovnom-skolstvu.json);
  * Zakon o srednjem školstvu, 12/19 – prečišćeni tekst, with the amending laws 18/21, 11/22 and 7/24 applied
    (scripts/corpus/amendments/canton-posavski-zakon-o-srednjem-skolstvu.json);
  * Zakon o visokom obrazovanju, 1/10, with the amending law 4/11 applied
    (scripts/corpus/amendments/canton-posavski-zakon-o-visokom-obrazovanju.json).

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


def act_lines(slug: str) -> tuple[list[str], dict]:
    act = ACTS[slug]
    folder = ROOT / "corpus" / JURISDICTION / slug
    issue = ISSUES[act["issue"]]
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
        ] + ([AMENDMENT_CHECK] if act["amendments"] is not None else []) + (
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

NOTES: dict[str, list[str]] = {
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
