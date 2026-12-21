#!/usr/bin/env python3
"""Ingests the health care law of Kanton 10 / Hercegbosanska županija (roadmap phase 5; MH-231).

  python3 scripts/corpus/hbz_health.py [--offline] [--dump]

The canton's one law on health care and health institutions (MH-231; corpus/sources/canton-10.md, "Kanton 10:
health care laws (MH-231)"):

  * Zakon o zdravstvenoj zaštiti, Narodne novine Hercegbosanske županije 11/05 (20 December 2005, item 232), with
    the Zakon o izmjenama i dopuni Zakona o zdravstvenoj zaštiti 10/22 (13 September 2022, item 379) applied by
    amend.py (scripts/corpus/amendments/canton-10-zakon-o-zdravstvenoj-zastiti.json).

Source: the whole issues in the Government's gazette archive (vladahbz.com, 'Narodne novine'; the issues of 1996-2025
are free, 2026 needs a subscription). Both issues are PDFs made from Word (Acrobat PDFMaker) with a real text layer;
the cantonal Ministry of Labour, Health, Social Welfare and Displaced Persons posts the same pages
('Propisi ministarstva → Sektor zdravstva').

Reading 11/05 (pdf_text.page_lines). The issue sets two columns, the left one at x = 56.7, the right one at x = 315.4;
a paragraph's first line is indented by 17 pt, a list item ('- …', '1. …') by 14 pt and the item's further lines by
31 pt; every other line of a paragraph starts at the column's edge, also the first line of a column or page that
continues a paragraph. Lines are joined by that layout (join_by_indent), not by punctuation: an item printed without
a closing mark before a new paragraph ('- patronažna zdravstvena zaštita' / 'Specijalističko - konzultativna …',
čl. 6) or a paragraph that ends at a column end stays apart, and a cited number at a line start ('iz stavka' / '1.
ovog članka') stays in its sentence. Running headers ('Str. 342 - Broj 11 NARODNE NOVINE 20. prosinca 2005.',
'HERCEGBOSANSKE ŽUPANIJE') are dropped by their place at the top of the page. Division titles in capitals ('IV
ORGANIZACIJA I PROVEDBA' / 'ZDRAVSTVENE ZAŠTITE') are joined into one line. The issue divides words at line ends
('or-' / 'ganizacije'); each line-end hyphen is read as a division or as a compound's hyphen by
zdk_health.dehyphenate (the forms printed inside lines elsewhere in the issue), the hyphens it cannot settle listed
in DIVISIONS and COMPOUNDS, each read in its sentence. The law numbers no paragraph and cites them by position
('stavka 1. ovog članka'): each paragraph is one entry (split_articles line_paragraphs), list items joined to it,
and meta.json sets paragraphs_by_position.

The amending law 10/22 is read for the words its edits insert (zzh_health.amending_text's reading: usk_education's
lines, the running headers dropped, its divided words joined by dehyphenate); every inserted text is found word for
word in it.

--offline uses the issues already in the act's raw/ folder; --dump prints the act's lines before splitting.
"""
import argparse
import collections
import datetime as dt
import functools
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
import usk_education as usk  # noqa: E402
import zdk_health  # noqa: E402
import zzh_health  # noqa: E402
from fetch_act import check_sequence, count_articles, split_articles  # noqa: E402

JURISDICTION = "canton-10"
SLUG = "zakon-o-zdravstvenoj-zastiti"
TITLE = "Zakon o zdravstvenoj zaštiti"
GAZETTE_NAME = "Narodne novine Hercegbosanske županije"
ARCHIVE = "https://www.vladahbz.com/narodne-novine/"
MINISTRY = ("https://www.vladahbz.com/ministarstvo-rada-zdravstva-socijalne-skrbi-i-prognanih/propisi-ministarstva/")

# Each issue read (2026-12-21): its URL in the archive, the file's name in raw/, its SHA-256, its date and the line
# that gives the date (the running header of the act's first page, or the masthead).
ISSUES = {
    "11/05": {"url": "https://www.vladahbz.com/sadrzaj/dokumenti/narodne-novine/2005/NN_11_2005.pdf",
              "file": "NN_11_2005.pdf", "date": "2005-12-20",
              "sha256": "9242d50931e35ed681e7cf81fe8582c6c32e680e02ded0b051b5b8153a533bf4",
              "dated_by": "the running header of p. 342, 'Str. 342 - Broj 11 NARODNE NOVINE 20. prosinca 2005.'"},
    "10/22": {"url": "https://www.vladahbz.com/sadrzaj/slike/objave/2022/10/Narodne-novine-broj-10.pdf",
              "file": "Narodne-novine-broj-10.pdf", "date": "2022-09-13",
              "sha256": "ddda9d943a66ac7333925e6d7ddbfd6ee2c55d1de08740589cb595c2ad5aa994",
              "dated_by": "the masthead, 'GODIŠTE XXVII BROJ 10 LIVNO, 13. RUJNA 2022. godine'"},
}

EXPECTED = 141

AMENDMENTS = [
    {"number": "10/22", "item": "379", "title": "Zakon o izmjenama i dopuni Zakona o zdravstvenoj zaštiti",
     # čl. 2 (new čl. 43a): 'djelat-' / 'nosti', the word 'djelatnosti' divided (another act in corpus/ keeps a
     # hyphen in the same word, so the forms elsewhere do not settle it)
     "divisions": ["djelat-nosti"], "compounds": []},
]

# Line-end hyphens that neither the issue nor the other acts in corpus/ settle, each read in its sentence: 'rodi-lište'
# (čl. 57: a maternity ward, one word), 'specijalističkokonzulta-tivna' (čl. 80: printed as one word, without the
# hyphen of 'specijalističko-konzultativna' elsewhere, and kept so); 'javno-zdravstvene' (čl. 62: the issue prints
# 'javno-zdravstvenih' and 'javno-zdravstvenu' inside lines) and 'zdravstveno-inspekcijskog' (čl. 85: the issue prints
# 'zdravstveno-inspekcijski' inside a line), compounds.
DIVISIONS = ["rodi-lište", "specijalističkokonzulta-tivna"]
COMPOUNDS = ["javno-zdravstvene", "zdravstveno-inspekcijskog"]

# The layout of 11/05 (see the module's docstring): column edges and indents in points.
LEFT, RIGHT = 56.7, 315.4
INDENTS = {0: "continued", 14: "item", 17: "paragraph", 31: "item_continued"}
TOLERANCE = 2.5
# A division title in capitals, at the column's edge: 'II NAČELA ZDRAVSTVENE ZAŠTITE', and its further lines
# ('ZDRAVSTVENE ZAŠTITE' under 'IV ORGANIZACIJA I PROVEDBA').
CAPITALS = re.compile(r"^[A-ZČĆŽŠĐ][A-ZČĆŽŠĐ ,.-]*$")
ROMAN_TITLE = re.compile(r"^[IVXL]+\.?\s+[A-ZČĆŽŠĐ][A-ZČĆŽŠĐ ,.-]*$")


def fetch(number: str, folder: Path, offline: bool) -> bytes:
    raw = usk.fetch(ISSUES[number]["url"], folder / "raw" / ISSUES[number]["file"], offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != ISSUES[number]["sha256"]:
        raise SystemExit(f"{number}: SHA-256 {digest}, expected {ISSUES[number]['sha256']}")
    return raw


def kind_of(line, page_top: float) -> str:
    """The line's role by its place: running header, a paragraph's first line, a continued line, an item, an item's
    further line, or other (centred headings, titles, the signature)."""
    if line.y > page_top - 40:
        return "running"
    if line.text.startswith("Bosna i Hercegovina"):   # the signature block under the last article
        return "other"
    edge = LEFT if line.x0 < (LEFT + RIGHT) / 2 else RIGHT
    offset = line.x0 - edge
    for indent, kind in INDENTS.items():
        if abs(offset - indent) <= TOLERANCE:
            return kind
    return "other"


# Sub-titles printed between articles at the column's edge, in capitals or numbered: a numbered group title ('2.
# Ljekarna') holds until the next one or the next division, a title in capitals ('DOM ZDRAVLJA') until the next title
# of either kind or division; each article's "section" is the group title and the title in capitals under it, joined
# by " / " (set_sections). Each may run over two lines.
SUBTITLES = [
    "1. Zdravstvene ustanove primarne zdravstvene zaštite", "DOM ZDRAVLJA", "PODRUČNA AMBULANTA",
    "USTANOVA ZA ZDRAVSTVENU NJEGU U DOMU", "2. Ljekarna",
    "3. Zdravstvene ustanove specijalističko-konzultativne i bolničke zdravstvene zaštite", "POLIKUNIKA", "BOLNICA",
    "LJEČILIŠTE", "ZAVOD", "ŽUPANIJSKI ZDRAVSTVENI ZAVOD", "ŽUPANIJSKI ZAVOD ZA JAVNO ZDRAVSTVO",
    "ŽUPANIJSKI ZAVOD MEDICINE RADA", "UNUTARNJI NADZOR", "ZDRAVSTVENO-INSPEKCIJSKI NADZOR",
]
LABEL = re.compile(r"^(\d{1,2}\.\s|[-–]\s?|[a-zčćđšž]\)\s)")


def join_by_indent(pages: list) -> tuple[list[str], list[tuple[str, str]], list[str], list[tuple[str, str]]]:
    """The issue's lines joined into paragraphs, items, titles and sub-titles by their indent (module docstring).
    Returns the lines, the (before, after) fragments around every hyphen at a line end (usk_education.join keeps it,
    dehyphenate reads it), the running header lines dropped and the joins made against the usual indents, listed for
    the notes: a paragraph's further line set at an item's indent without a label after a line that ends no sentence
    ('Statut zdravstvene ustanove podliježe' / 'obaveznoj suglasnosti osnivača.', čl. 50), and a paragraph set wholly
    at the first line's indent (čl. 94: 'iz članka 90. i 91. ovog' / 'Zakona mogu …')."""
    out: list[str] = []
    hyphens: list[tuple[str, str]] = []
    dropped: list[str] = []
    odd: list[tuple[str, str]] = []
    state = None   # what the last line in out is: "title", "subtitle", "paragraph", "item" or "other"
    previous = None   # the last line read, with its kind
    for _bottom, _top, lines in pages:
        page_top = max((line.y for line in lines), default=0)
        for line in lines:
            kind, text = kind_of(line, page_top), line.text
            if kind == "running":
                dropped.append(text)
                continue
            last = out[-1] if out else ""
            ends = bool(re.search(r"[.:;!?]$", last))
            if ROMAN_TITLE.match(text):
                out.append(text)
                state = "title"
            elif state == "title" and kind == "continued" and CAPITALS.match(text):
                out[-1] += " " + text
            elif state == "subtitle" and any(t.startswith(usk.join(last, text, [])) for t in SUBTITLES):
                out[-1] = usk.join(last, text, hyphens)
            elif kind in ("continued", "other") and any(t.startswith(text) for t in SUBTITLES) and (
                    state != "paragraph" or ends):
                out.append(text)
                state = "subtitle"
            elif (kind == "continued" and state in ("paragraph", "item")) or (
                    kind == "item_continued" and state == "item"):
                out[-1] = usk.join(last, text, hyphens)
            elif kind == "item" and not LABEL.match(text) and state in ("paragraph", "item") and not ends:
                odd.append((last[-25:], text[:25]))
                out[-1] = usk.join(last, text, hyphens)
            elif (kind == "paragraph" and previous is not None and previous[1] == "paragraph"
                  and abs(previous[0].x0 - line.x0) < 0.5 and state == "paragraph" and not ends):
                odd.append((last[-25:], text[:25]))
                out[-1] = usk.join(last, text, hyphens)
            else:
                out.append(text)
                state = {"paragraph": "paragraph", "item": "item", "continued": "paragraph"}.get(kind, "other")
            previous = (line, kind)
    return [text.replace(pdf_text.SOFT_HYPHEN, "") for text in out], hyphens, dropped, odd


def take_subtitles(lines: list[str]) -> tuple[list[str], dict[str, list[str]]]:
    """Removes each sub-title (a line of its own right before an article heading, or a numbered group title right
    before a title in capitals) and returns them by the heading's article id."""
    out, found, pending = [], {}, []
    for line in lines:
        if line in SUBTITLES:
            if pending and not (len(pending) == 1 and re.match(r"^\d+\. ", pending[0])
                                and not re.match(r"^\d+\. ", line)):
                raise SystemExit(f"{TITLE}: sub-titles in a row: {pending!r}, {line!r}")
            pending.append(line)
            continue
        if pending:
            m = usk.ARTICLE.match(line)
            if not m:
                raise SystemExit(f"{TITLE}: sub-title {pending!r} not followed by an article heading: {line!r}")
            found[f"čl. {m.group(3)}{m.group(4)}"] = pending
            pending = []
        out.append(line)
    missing = [t for t in SUBTITLES if not any(t in v for v in found.values())]
    if missing:
        raise SystemExit(f"{TITLE}: sub-titles not found: {missing}")
    return out, found


def set_sections(articles: list[dict], subtitles: dict[str, list[str]]) -> None:
    group, sub, part = None, None, None
    for a in articles:
        if a.get("part") != part:
            group, sub, part = None, None, a.get("part")
        for title in subtitles.get(a["article"], []):
            if re.match(r"^\d+\. ", title):
                group, sub = title, None
            else:
                sub = title
        section = " / ".join(t for t in (group, sub) if t)
        if section:
            if a.get("section"):
                raise SystemExit(f"{a['article']}: has a section {a['section']!r}")
            a["section"] = section


def cut(lines: list[str]) -> list[str]:
    """The act from its title ('ZAKON' / 'o zdravstvenoj zaštiti') to the signature block ('Bosna i Hercegovina …')."""
    start = next(i for i in range(len(lines) - 1) if lines[i] == "ZAKON" and lines[i + 1] == "o zdravstvenoj zaštiti")
    end = next(i for i in range(start, len(lines)) if lines[i].startswith("Bosna i Hercegovina"))
    return lines[start:end]


@functools.lru_cache(maxsize=1)
def corpus_words() -> "collections.Counter":
    """Every word of the other acts in corpus/ (their texts are dehyphenated), counted as inline_words counts the
    issue's: lower case, outer punctuation stripped, and under '#' each part of a hyphenated word. A hyphenated word
    whose joined form those acts print more often is left out as a whole word (a division left in another text:
    'djelat-nosti' in the FBiH Pravilnik o bližim uvjetima prostora, opreme i kadra)."""
    tokens = collections.Counter()
    for path in sorted((ROOT / "corpus").glob("*/*/articles.jsonl")):
        if path.parent.name == SLUG and path.parent.parent.name == JURISDICTION:
            continue
        for line in path.read_text(encoding="utf8").splitlines():
            for paragraph in json.loads(line)["paragraphs"]:
                for token in paragraph.split():
                    tokens[token.strip(zdk_health.PUNCTUATION).lower()] += 1
    words = collections.Counter()
    for token, n in tokens.items():
        if "-" not in token.strip("-") or tokens[token.replace("-", "")] <= n:
            words[token] += n
        for part in token.split("-"):
            words["#" + part] += n
    return words


def act_lines(raw: bytes) -> tuple[list[str], dict]:
    pages = pdf_text.page_lines(raw, skip_white=True)
    lines, hyphens, dropped, odd = join_by_indent(pages)
    lines = cut(lines)
    # the words printed inside a line of the issue, and those of the other acts in corpus/: the issue alone settles
    # few of its divisions ('or-' / 'ganizacije' is printed nowhere else in it)
    words = zdk_health.inline_words(pages) + corpus_words()
    lines, divisions, compounds = zdk_health.dehyphenate(
        lines, hyphens, words, {"title": TITLE, "divisions": DIVISIONS, "compounds": COMPOUNDS})
    lines, subtitles = take_subtitles(lines)
    text = "\n".join(lines)
    odd = [o for o in odd if any(o[0][-15:] in line and o[1][:15] in line for line in lines)]   # inside the act
    return lines, {"divisions": divisions, "compounds": compounds, "dropped": len(dropped), "odd": odd,
                   "subtitles": subtitles}


RUNNING = re.compile(r"^(?:Str\. \d+ - Broj \d+.*|NARODNE NOVINE|HERCEGBOSANSKE ŽUPANIJE|\d+\. rujna 2022\.)$")


def amending_text(raw: bytes, amendment: dict) -> tuple[str, list[str], list[str]]:
    """The amending law in its issue, from its title to its signature ('Broj:'), the running header lines left out,
    divided words joined (dehyphenate), whitespace collapsed."""
    pages = pdf_text.page_lines(raw, skip_white=True)
    lines, hyphens = usk.joined_lines(pages)
    lines = [line for line in lines if not RUNNING.match(line)]
    start = next(i for i in range(len(lines) - 1)
                 if lines[i] == "ZAKON" and lines[i + 1].startswith("o izmjenama i dopuni Zakona o zdravstvenoj"))
    end = next(i for i in range(start, len(lines)) if usk.SIGNATURE.match(lines[i]))
    words = zdk_health.inline_words(pages) + corpus_words()
    body, divisions, compounds = zdk_health.dehyphenate(lines[start:end], hyphens, words, amendment)
    return " ".join(" ".join(body).split()), divisions, compounds


def articles_of(offline: bool) -> tuple[list[dict], dict, list[str], list[str]]:
    folder = ROOT / "corpus" / JURISDICTION / SLUG
    raw = fetch("11/05", folder, offline)
    lines, report = act_lines(raw)
    articles = usk.unmask(split_articles(usk.mask(lines), line_paragraphs=True))
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"{TITLE}: {problems[:5]}")
    set_sections(articles, report["subtitles"])
    if count_articles(articles) != EXPECTED:
        raise SystemExit(f"{TITLE}: {count_articles(articles)} articles, expected {EXPECTED}")
    texts, amending_hyphens = {}, []
    for amendment in AMENDMENTS:
        texts[amendment["number"]], divided, kept = amending_text(fetch(amendment["number"], folder, offline),
                                                                  amendment)
        amending_hyphens.append(f"{amendment['number']}: divided words joined {len(divided)}, compounds kept "
                                f"{', '.join(kept) or 'none'}")
    edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{SLUG}.json").read_text(encoding="utf8"))
    zzh_health.check_inserted(edits, texts)
    log = amend.apply(articles, edits)
    return articles, report, amending_hyphens, log


SOURCE_NOTE = (
    "Source: the whole issues of Narodne novine Hercegbosanske županije in the gazette archive on the Government's "
    "site ('Narodne novine', https://www.vladahbz.com/narodne-novine/; the issues of 1996–2025 are free, those of 2026 "
    "need a subscription): {files}. The cantonal Ministry of Labour, Health, Social Welfare and Displaced Persons "
    "(Ministarstvo rada, zdravstva, socijalne skrbi i prognanih) lists the law as '11/05, 10/22' in its register "
    "('Propisi ministarstva → Sektor zdravstva → Zakoni', " + MINISTRY + ") and links the same pages. Read "
    "2026-12-21.")

NOTES = [
    "Original text: Narodne novine Hercegbosanske županije 11/05 (20 December 2005, item 232, pp. 342–365; adopted by "
    "the Assembly on 26. 10. 2005 under čl. 26 st. e) of the Constitution of the canton, čl. III.2.b and III.3.(3) of "
    "the FBiH Constitution and čl. 98 of the Assembly's Rules of Procedure; Broj: 01-02-67.2/05); in force on the "
    "eighth day after publication (čl. 141). No official consolidated text: the amending law is applied here "
    "(scripts/corpus/amend.py, edit list scripts/corpus/amendments/canton-10-zakon-o-zdravstvenoj-zastiti.json).",
    "Applying 10/22 (Zakon o izmjenama i dopuni Zakona o zdravstvenoj zaštiti, 13 September 2022, item 379, pp. "
    "879–881; adopted on 29. 7. 2022, Broj: 01-02-29.2/22; in force on the eighth day after publication, its čl. 7): "
    "čl. 1 replaces čl. 43 (eleven paragraphs), čl. 2 inserts čl. 43a (printed 'Članak 43 a'), čl. 3 deletes čl. 44 "
    "('Članak 44. briše se.': the article is kept with no text, meta.json 'repealed'), čl. 4 replaces čl. 45 (ten "
    "paragraphs), čl. 5 replaces čl. 46 (four paragraphs). Its čl. 6 (the health institutions align their "
    "organisation, business and acts within six months) is a provision of the amending law, not inserted into the "
    "act. The new paragraphs are read by the issue's indents, as the act's (each paragraph's first line indented; "
    "list items printed '- …').",
    "Printed as in the gazette (not corrected; every space is a space glyph of the text layer, which a check with a "
    "5 em word-gap threshold confirms): 'udaljenjem tekstu' (čl. 4), 'specijalističko konzultativna bolnička' (čl. 6, "
    "without 'i'), 'na. temelju' (čl. 17), ';\" vrši dijagnostika' (čl. 23, two items on one line), "
    "'stomatolog ije' (čl. 24, 129), 'za. vrijeme', 'kao i. zaštitu' (čl. 24, 25), 'pravo-neposredno … putem-od', 'ima "
    "pravu' (čl. 27), 'svoji ne' (čl. 33), 'ugovorim', 'županjskim' (čl. 42), 'imenuju sena temelju' (čl. 43, 10/22), "
    "'obavezno se ,uređuju', 'zbrinjavaj u', 'potpisuje' (čl. 55), 'POLIKUNIKA' (the sub-title before čl. 62), 'ne' "
    "obavlja' (čl. 61), 'specijalističkokonzultativna' (čl. 65, 80), 'uspecijalističko-konzultativnoj' (čl. 73), "
    "'smrtni slučaj, Smrtni slučaj' (čl. 119), 'točka 1, 2, 3, 4, S, 7' (čl. 127), 'od . 250' (čl. 128), 'čanku 99.' "
    "(čl. 129), 'unesrećenoj i I i bolesnoj' (čl. 131), and stray full stops ('. .', ' ..') after several sentences.",
    "References that do not resolve as printed (findings/lint.json, MH-231, and others read in the extraction; the "
    "norms quote and cite them as printed with a condition naming what is presumably meant): čl. 20 cites 'članka 19. "
    "stavak 2. točka 8./9.' where čl. 19 prints one paragraph whose second list ('- Primarna zdravstvena zaštita "
    "naročito provodi:') is set as dash items; čl. 96, 103, 121, 130 and 134 cite numbered points ('točka') of lists "
    "printed with dashes; čl. 72 st. 6 ('stavka 2.', meant st. 5), čl. 110 ('članku 108.', meant čl. 109), čl. 126 st. 2 "
    "('članka 120.', 'člankom 121.', meant čl. 125), čl. 127 st. 1 ('članak 39. stavak 2.', 'članak 72. stavak 1. i 6.', "
    "'(članak 108.)').",
]

AMENDMENT_CHECK = (
    "Amendment check (2026-12-21, MH-231): every free issue of the gazette archive from 12/05 to 10/25 (2005–2025; "
    "the issues of 2026 need a subscription) was read in its text layer for an act amending, correcting or annulling "
    "the Zakon o zdravstvenoj zaštiti 11/05, in its table of contents and its text: the only one is 10/22. Every issue "
    "prints a table of contents in its text layer except 3/10 (a scan; not read); 2/06, also a scan, is read in the "
    "archive's chronological register for 2006, which lists no health law. Many issues of 2013–2025 carry scanned "
    "pages (statutes and decisions of institutions), read only through the tables of contents. Later acts cite the "
    "law as '11/05 i 10/22' (the Assembly's consents to the statutes of the Domovi zdravlja in 7/23, 1/24 and 10/25). "
    "The Ministry's register lists '11/05, 10/22'. Decisions of the Constitutional Court of the Federation published "
    "only in Službene novine FBiH were not searched.")


def build(offline: bool) -> int:
    folder = ROOT / "corpus" / JURISDICTION / SLUG
    articles, report, amending_hyphens, log = articles_of(offline)
    numbers = ["11/05"] + [a["number"] for a in AMENDMENTS]
    files = "; ".join(f"{n}: {ISSUES[n]['url']} (SHA-256 {ISSUES[n]['sha256'][:12]}…)" for n in numbers)
    repealed = [a["article"] for a in articles if not a["paragraphs"]]
    meta = {
        "title": TITLE,
        "jurisdiction": JURISDICTION,
        "rank": "law",
        "gazette": f"{GAZETTE_NAME} " + ", ".join(numbers),
        "source_urls": [ISSUES[n]["url"] for n in numbers],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "paragraphs_by_position": True,
        "published": {"issue": "11/05", "date": ISSUES["11/05"]["date"], "source": ISSUES["11/05"]["dated_by"]},
        "notes": NOTES + [
            SOURCE_NOTE.format(files=files),
            "Text as extracted (scripts/corpus/hbz_health.py): the issue's text layer (pdf_text.page_lines), lines "
            "joined into paragraphs and list items by their indents (a paragraph's first line indented 17 pt, an "
            "item 14 pt, an item's further lines 31 pt); the running headers dropped "
            f"({report['dropped']} lines in the issue); the enacting clause above the title and the signature below "
            "the last article left out. The law numbers no paragraph and cites them by position ('stavka 1. ovog "
            "članka'): each paragraph is one entry, its list items joined to it by line breaks.",
            "Hyphens at line ends: the issue divides words at line ends; each hyphen there was read as a division "
            "(dropped) where the joined form is printed inside a line elsewhere in the issue and the hyphenated one "
            "is not, as a compound's (kept) in the opposite case, and otherwise in its sentence. Compounds kept "
            f"({len(report['compounds'])}): " + ", ".join(report["compounds"]) + f"; words joined: "
            f"{len(report['divisions'])}. The amending law's text, read the same way before its inserted words were "
            "checked: " + "; ".join(amending_hyphens) + ".",
            "Sub-titles printed between articles at the column's edge (a numbered group title and titles in "
            "capitals under it) are the 'section' of the articles from the one after them to the next sub-title or "
            "division, the group title and the title in capitals joined by ' / ': "
            + "; ".join(f"{' / '.join(t)} before {a}" for a, t in report["subtitles"].items()) + ".",
            "Lines joined against the usual indents (read on the page): "
            + "; ".join(f"{a!r} / {b!r}" for a, b in report["odd"])
            + " (a paragraph's second line set at an item's indent without a label, čl. 50; a paragraph set wholly at "
            "the first line's indent, čl. 94).",
            AMENDMENT_CHECK,
            "Edits applied: " + "; ".join(log) + ".",
        ],
    }
    if repealed:
        meta["repealed"] = {a: {"by": "10/22 čl. 3", "footnote": "Članak 44. briše se."} for a in repealed}
    folder.mkdir(parents=True, exist_ok=True)
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    old = folder / "meta.json"
    if old.exists():
        previous = json.loads(old.read_text(encoding="utf8"))
        for key in ("norms_partial", "validity", "consolidation"):
            if key in previous and key not in meta:
                meta[key] = previous[key]
    old.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {count_articles(articles)} articles; {len(log)} edits")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the issues in the act's raw/ folder")
    parser.add_argument("--dump", action="store_true", help="print the act's lines before splitting")
    args = parser.parse_args()
    if not args.dump:
        return build(args.offline)
    folder = ROOT / "corpus" / JURISDICTION / SLUG
    lines, report = act_lines(fetch("11/05", folder, args.offline))
    print("\n".join(lines))
    print(report, file=sys.stderr)
    for amendment in AMENDMENTS:
        text, divided, kept = amending_text(fetch(amendment["number"], folder, args.offline), amendment)
        print(amendment["number"], divided, kept, text, sep="\n", file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())
