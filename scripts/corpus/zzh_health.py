#!/usr/bin/env python3
"""Ingests the health care laws of Zapadnohercegovački kanton (roadmap phase 5; MH-213) from Narodne novine ŽZH.

  python3 scripts/corpus/zzh_health.py [--offline] [--only SLUG] [--dump]

The canton's laws on health care and health institutions in force, as the cantonal Ministry of Health, Labour and
Social Welfare lists them (MH-213; corpus/sources/canton-zapadnohercegovacki.md, "ŽZH: health care laws"):

  * Zakon o zdravstvenoj zaštiti, Narodne novine Županije Zapadnohercegovačke 3/13 (8 February 2013, item 27), with
    the Zakoni o izmjenama i dopunama 21/17 (24 November 2017, item 481), 23/20 (18 September 2020, item 372) and
    19/22 (8 July 2022, item 469) applied by amend.py
    (scripts/corpus/amendments/canton-zapadnohercegovacki-zakon-o-zdravstvenoj-zastiti.json);
  * Zakon o ljekarničkoj djelatnosti, 6/21 (31 March 2021, item 195; no amending law).

Source: the Ministry's register ('Propisi → Sektor zdravstva → Zakoni ŽZH', https://mzrss-zzh.com/index.php/propisi1),
which links gazette pages with a text layer: the whole issues 3/13 and 6/21 and the pages of the amending laws. The
gazette's own archive (skupstina-zzh.ba, 'E - Narodne novine') needs a subscriber's login.

Reading: pdf_text.page_lines. The gazette sets a list item's label ('a)', '1)', '-') in front of the item's first line
but draws it after that line, on the same baseline; pdf_text starts a new line when the pen moves left, so the label
would end up alone after its item's first line ('očuvanje i unapređenje zdravlja, otkrivanje i' / 'a)' /
'suzbijanje …'). relabel() puts each such label back in front of its line before the lines are joined. Then
usk_education's reading: lines joined into paragraphs, every hyphen at a line end kept and listed (the gazette
divides no word at a line end; dehyphenate() checks each against the issue), the act cut from its title to the
signature ('Broj:'), lines broken at a column or page end rejoined, the articles split with fetch_act.split_articles;
each text an edit inserts is checked word for word against the amending law in its issue.

--offline uses the issues already in each act's raw/ folder; --dump prints the act's lines before splitting.
"""
import argparse
import dataclasses
import datetime as dt
import json
import re
import sys
import urllib.parse
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import pdf_text  # noqa: E402
import usk_education as usk  # noqa: E402
import zdk_health  # noqa: E402
from fetch_act import check_sequence, count_articles, split_articles  # noqa: E402

JURISDICTION = "canton-zapadnohercegovacki"
GAZETTE_NAME = "Narodne novine Županije Zapadnohercegovačke"
SITE = "https://mzrss-zzh.com/propisi/sektor-zdravstva/zakoni-zzh/"

# Each issue: the Ministry's file name, its SHA-256, the issue's date and the masthead or running header read on its
# first page.
ISSUES = {
    "3/13": {"file": "Zakon o zdravstvenoj zaštiti ZZH 3-13.pdf", "date": "2013-02-08",
             "sha256": "c251f6fdf2884397404e2755480ba5a3425f1a5ac033c6661916aa5add6442e1",
             "masthead": "GODIŠTE XVIII, BROJ 3. ŠIROKI BRIJEG 8. VELJAČE 2013."},
    "21/17": {"file": "Zakon o zdravstvenoj zaštiti ZZH 21-17.pdf", "date": "2017-11-24",
              "sha256": "5ff7f2a28658937e0b219659e2eb9b10d17814c8ca672c7f1a549f386dbb6d4d",
              "masthead": "PETAK 24. STUDENOG 2017. STRANICA 1049 - BROJ 21"},
    "23/20": {"file": "Zakon o zdravstvenoj zaštiti ZZH 23-20.pdf", "date": "2020-09-18",
              "sha256": "1b833d87c3a47d50cf106fd8c05b8d236bf6057c396d02878a7e876f229b293a",
              "masthead": "STRANICA 594 - BROJ 23 PETAK 18. RUJNA 2020."},
    "19/22": {"file": "Zakon o zdravstvenoj zaštiti ZZH 19-22.pdf", "date": "2022-07-08",
              "sha256": "568ed6725c51f00df0071b2a39ec14e56df04500141467a5a8a2e87123d32932",
              "masthead": "STRANICA 1020 - BROJ 19 PETAK 8. SRPNJA 2022."},
    "6/21": {"file": "Zakon o ljekarničkoj djelatnosti.pdf", "date": "2021-03-31",
             "sha256": "73ed2fffd28313e9e1be53a96e9ee78c0bd71d77d9e0108d635f02bc9b3182fe",
             "masthead": "GODIŠTE XXVI, BROJ 6. ŠIROKI BRIJEG 31. OŽUJKA 2021."},
}

ACTS = {
    "zakon-o-zdravstvenoj-zastiti": {
        "title": "Zakon o zdravstvenoj zaštiti",
        "issue": "3/13", "number": "27", "start": "Z A K O N", "title_line": "O ZDRAVSTVENOJ ZAŠTITI", "expected": 208,
        # 'SZO,' ends item b) of čl. 108 st. (1) at the foot of a column ('… prema pravilima struke i standardima' /
        # 'SZO,'), read on the page
        "continues": ["SZO,"], "divisions": [],
        # Unnumbered paragraphs among numbered ones (a line of their own, indented as a paragraph, read on the page):
        # split_articles joins them to the paragraph before; each becomes an entry of its own
        "unnumbered": {"čl. 54": "Suglasnost iz stavka (1) ovoga članka izdaje se u obliku rješenja.",
                       "čl. 115": "Zdravstveni djelatnici mogu se osigurati od odgovornosti"},
        # Unnumbered sub-titles printed between articles, recorded as the "section" of the articles from the one after
        # it to the next sub-title or chapter
        "subtitles": ["Upravljanje, rukovođenje i nadzor nad zdravstvenim ustanovama, kao i stručna tijela "
                      "zdravstvene ustanove", "Etičko vijeće", "Zdravstvene ustanove primarne zdravstvene zaštite",
                      "Zdravstvene ustanove sekundarne zdravstvene zaštite"],
        # Line-end hyphens the issue does not settle (neither form printed inside a line elsewhere), each read in its
        # sentence as a compound of two words ('medicinsko-tehničku', 'doktora medicine-obiteljskog liječnika' in
        # čl. 50 st. (1), 'medicinskih sestara-tehničara'); the issue divides no word at a line end.
        "compounds": ["zdravstveno-preventivne", "preventivno-zdravstvenim", "stručno-medicinskoj",
                      "medicine-obiteljskog", "higijensko-epidemiološke", "farmaceutsko-biokemijskom",
                      "medicinsko-tehničku", "medicinsko-biokemijskim", "medicinsko-biokemijskom",
                      "sanitarno-zdravstveno-farmaceutsku", "sestara-tehničara,", "medicinsko-biokemijskog"],
        "amendments": [
            {"number": "21/17", "item": "481", "title": "Zakon o izmjenama i dopuni Zakona o zdravstvenoj zaštiti",
             "title_line": "O IZMJENAMA I DOPUNI ZAKONA O",
             # its čl. 4: 'domene zdravstveno-' / 'rehabilitacijske djelatnosti', two adjectives joined (as the act's
             # 'zdravstveno-preventivne')
             "compounds": ["zdravstveno-rehabilitacijske"]},
            {"number": "23/20", "item": "372", "title": "Zakon o izmjenama i dopunama Zakona o zdravstvenoj zaštiti",
             "title_line": "O IZMJENAMA I DOPUNAMA ZAKONA O ZDRAVSTVENOJ ZAŠTITI"},
            {"number": "19/22", "item": "469", "title": "Zakon o izmjenama i dopuni Zakona o zdravstvenoj zaštiti",
             "title_line": "O IZMJENAMA I DOPUNI ZAKONA O"},
        ],
    },
    "zakon-o-ljekarnickoj-djelatnosti": {
        "title": "Zakon o ljekarničkoj djelatnosti",
        "issue": "6/21", "number": "195", "start": "Z A K O N", "title_line": "O LJEKARNIČKOJ DJELATNOSTI", "expected": 69,
        "continues": [], "divisions": [],
        # read in its sentence: 'dobavljača-veleprometnika', a supplier who is a wholesaler (two nouns)
        "compounds": ["dobavljača-veleprometnika"], "subtitles": [], "unnumbered": {},
        "amendments": [],
    },
}

# A list label on a line of its own: 'a)', 'nj)', '1)', '(1)' is not one (paragraph numbers start their line).
LABEL = re.compile(r"^(?:[a-zčćđšž]{1,3}\)|\d{1,2}\)|\d{1,2}\.|[-–•])$")


def relabel(pages: list) -> tuple[list, int]:
    """Puts each list label drawn after its item's first line back in front of that line: a line that is a bare label
    and shares its baseline with the line before, which starts to the right of it."""
    out, moved = [], 0
    for bottom, top, lines in pages:
        kept = []
        for line in lines:
            prev = kept[-1] if kept else None
            if (prev is not None and LABEL.match(line.text) and abs(prev.y - line.y) < 0.5
                    and line.x1 <= prev.x0 + 0.5):
                kept[-1] = dataclasses.replace(prev, x0=line.x0, text=line.text + " " + prev.text,
                                               font_start=line.font_start)
                moved += 1
                continue
            kept.append(line)
        out.append((bottom, top, kept))
    return out, moved


def issue_url(number: str) -> str:
    return SITE + urllib.parse.quote(ISSUES[number]["file"])


def fetch(number: str, folder: Path, offline: bool) -> bytes:
    import hashlib
    raw = usk.fetch(issue_url(number), folder / "raw" / ISSUES[number]["file"], offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != ISSUES[number]["sha256"]:
        raise SystemExit(f"{number}: SHA-256 {digest}, expected {ISSUES[number]['sha256']}")
    return raw


def pages_of(raw: bytes) -> tuple[list, int]:
    return relabel(pdf_text.page_lines(raw))


# A paragraph number cited at the start of a line: the sentence before ends in 'stavka' / 'stavak' and the line goes on
# with the article's anchor or a point ('iz stavka' / '(1) ovoga članka …', 'stavak' / '(3) i članak 117.'), where the
# layout step took '(1)' for the next paragraph's number.
CITED_BEFORE = re.compile(r"\bstav(ka|ak|ku|kom)$")
CITED_AFTER = re.compile(r"^\(\d+\)\s+(ovoga\b|ovog\b|točk|i\s|,)")
# The same for a cited point: 'točke b), c), … h) i' / 'i) ovoga Zakona.' (čl. 134 st. (2)), 'točka a) i' / 'c) ovoga
# Zakona.' (čl. 184 st. (1)).
POINT_BEFORE = re.compile(r"\b[a-zčćđšž]{1,2}\)(,| i| ili)$")
POINT_AFTER = re.compile(r"^[a-zčćđšž]{1,2}\)\s+(ovoga|ovog)\b")
# And a cited article: 'iz članka' / '77. stavak (3) ovoga zakona', 'čl. 41.,' / '42. ovoga Zakona);' (the penal
# provisions), 'člankom' / '2. državnog Zakona.' (pharmacy law čl. 5), read as a numbered item "N." otherwise.
ARTICLE_BEFORE = re.compile(r"\b(član(ka|ku|ak|kom|aka|cima)|stav(ka|ak|ku|kom)|čl\.|do|i|\d+\.,)$")
ARTICLE_AFTER = re.compile(r"^\d+\.\s+(stav|točk|ovoga\b|ovog\b|do\b|i\b|državnog\b)")


def rejoin_cited(lines: list[str], hyphens: list) -> tuple[list[str], list[str]]:
    out, joined = [], []
    for line in lines:
        if out and ((CITED_BEFORE.search(out[-1]) and CITED_AFTER.match(line))
                    or (POINT_BEFORE.search(out[-1]) and POINT_AFTER.match(line))
                    or (ARTICLE_BEFORE.search(out[-1]) and ARTICLE_AFTER.match(line))):
            joined.append(f"{out[-1][-25:]!r} / {line[:25]!r}")
            out[-1] = usk.join(out[-1], line, hyphens)
        else:
            out.append(line)
    return out, joined


def cut(lines: list[str], act: dict) -> list[str]:
    """The act from its title ('Z A K O N' over the title's words in capitals) to its signature ('Broj:'). The item
    number above the enacting clause is a bare number in the margin, which pdf_text drops as a page number."""
    start = next(i for i in range(len(lines) - 1)
                 if lines[i] == act["start"] and lines[i + 1] == act["title_line"])
    end = next(i for i in range(start, len(lines)) if usk.SIGNATURE.match(lines[i])
               or lines[i].startswith("Bosna i Hercegovina"))
    return lines[start:end]


def take_subtitles(lines: list[str], act: dict) -> tuple[list[str], dict[str, str]]:
    """Removes each listed sub-title (a line of its own right before an article heading) and returns the heading's
    article id for each."""
    out, found, pending = [], {}, None
    for line in lines:
        if line in act["subtitles"]:
            if pending is not None:
                raise SystemExit(f"{act['title']}: two sub-titles in a row: {pending!r}, {line!r}")
            pending = line
            continue
        if pending is not None:
            m = usk.ARTICLE.match(line)
            if not m:
                raise SystemExit(f"{act['title']}: sub-title {pending!r} not followed by an article heading")
            found[f"čl. {m.group(3)}{m.group(4)}"] = pending
            pending = None
        out.append(line)
    missing = [t for t in act["subtitles"] if t not in found.values()]
    if missing:
        raise SystemExit(f"{act['title']}: sub-titles not found: {missing}")
    return out, found


def split_unnumbered(articles: list[dict], act: dict) -> None:
    for a in articles:
        start = act["unnumbered"].get(a["article"])
        if not start:
            continue
        for i, p in enumerate(a["paragraphs"]):
            head, sep, tail = p.partition("\n" + start)
            if sep:
                a["paragraphs"][i:i + 1] = [head, start + tail]
                break
        else:
            raise SystemExit(f"{a['article']}: unnumbered paragraph {start!r} not found")


def set_sections(articles: list[dict], subtitles: dict[str, str]) -> None:
    current, part = None, None
    for a in articles:
        if a.get("part") != part:
            current, part = None, a.get("part")
        current = subtitles.get(a["article"], current)
        if current:
            if a.get("section"):
                raise SystemExit(f"{a['article']}: has a section {a['section']!r}")
            a["section"] = current


def act_lines(raw: bytes, act: dict) -> tuple[list[str], dict]:
    pages, moved = pages_of(raw)
    lines, hyphens = usk.joined_lines(pages)
    lines = cut(lines, act)
    lines, dropped, joined = usk.rejoin(lines, hyphens, tuple(act["continues"]))
    lines, cited = rejoin_cited(lines, hyphens)
    joined += cited
    words = zdk_health.inline_words(pages)
    lines, divisions, compounds = zdk_health.dehyphenate(lines, hyphens, words, act)
    lines, subtitles = take_subtitles(lines, act)
    return lines, {"subtitles": subtitles, "moved": moved, "dropped": dropped, "joined": joined, "divisions": divisions,
                   "compounds": compounds}


RUNNING = re.compile(r"^(?:.*STRANICA \d+ - BROJ \d+.*|NARODNE NOVINE|Ž U P A N I J E Z A P A D N O H E R C E G O V A Č K E)$")


def amending_text(raw: bytes, amendment: dict) -> tuple[str, list[str], list[str]]:
    """The amending law in its pages, from its title to its signature ('Broj:'), the running header lines left out,
    line-end hyphens read as in the act (dehyphenate), whitespace collapsed."""
    pages, _ = pages_of(raw)
    lines, hyphens = usk.joined_lines(pages)
    lines = [line for line in lines if not RUNNING.match(line)]
    start = next(i for i, line in enumerate(lines) if line.upper().replace(" ", "") == amendment["title"].upper()
                 .replace(" ", "").replace("ZAKONO", "O", 1) or line == amendment.get("title_line"))
    end = next(i for i in range(start, len(lines)) if usk.SIGNATURE.match(lines[i]))
    words = zdk_health.inline_words(pages)
    body, divisions, compounds = zdk_health.dehyphenate(lines[start:end], hyphens, words, amendment)
    return " ".join(" ".join(body).split()), divisions, compounds


def check_inserted(edits: list[dict], texts: dict[str, str]) -> None:
    """usk_education.check_inserted with the quotation marks of the amending text left out: the amending laws print
    inserted text inside „…“ / “…“ that are not part of the act."""
    bare = {k: re.sub(r"[„“”\"]", "", v) for k, v in texts.items()}
    usk.check_inserted(edits, {k: " ".join(v.split()) for k, v in bare.items()})


def articles_of(slug: str, offline: bool) -> tuple[list[dict], dict, list[str], list[str]]:
    act = ACTS[slug]
    folder = ROOT / "corpus" / JURISDICTION / slug
    raw = fetch(act["issue"], folder, offline)
    lines, report = act_lines(raw, act)
    articles = usk.unmask(split_articles(usk.mask(lines)))
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"{act['title']}: {problems[:5]}")
    set_sections(articles, report["subtitles"])
    split_unnumbered(articles, act)
    if act["expected"] and count_articles(articles) != act["expected"]:
        raise SystemExit(f"{slug}: {count_articles(articles)} articles, expected {act['expected']}")
    texts, amending_hyphens, log = {}, [], []
    for amendment in act["amendments"]:
        texts[amendment["number"]], divided, kept = amending_text(fetch(amendment["number"], folder, offline),
                                                                  amendment)
        amending_hyphens.append(f"{amendment['number']}: compounds kept {', '.join(kept) or 'none'}")
    if act["amendments"]:
        edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{slug}.json").read_text(encoding="utf8"))
        check_inserted(edits, texts)
        log = amend.apply(articles, edits)
    return articles, report, amending_hyphens, log


SOURCE_NOTE = (
    "Source: gazette pages of Narodne novine Županije Zapadnohercegovačke posted by the cantonal Ministry of Health, "
    "Labour and Social Welfare (Ministarstvo zdravstva, rada i socijalne skrbi ŽZH) in its register 'Propisi → Sektor "
    "zdravstva → Zakoni ŽZH' (https://mzrss-zzh.com/index.php/propisi1), each file at "
    "https://mzrss-zzh.com/propisi/sektor-zdravstva/zakoni-zzh/<file>: {files}. The gazette's own archive "
    "(skupstina-zzh.ba, 'E - Narodne novine') needs a subscriber's login. Read 2026-12-20.")

NOTES = {
    "zakon-o-zdravstvenoj-zastiti": [
        "Original text: Narodne novine Županije Zapadnohercegovačke 3/13 (8 February 2013, item 27, pp. 38–73; adopted "
        "by the Assembly at its 24th session on 8. 2. 2013 under čl. 26 of the Constitution of the canton and čl. 96 of "
        "its Rules of Procedure; Broj: 01-02-1-XXIV-136/13); in force on the eighth day after publication (čl. 208). It "
        "ended the application of the earlier Zakon o zdravstvenoj zaštiti, 7/99 (čl. 207), which is not ingested. No "
        "official consolidated text: the three amending laws are applied here (scripts/corpus/amend.py, edit list "
        "scripts/corpus/amendments/canton-zapadnohercegovacki-zakon-o-zdravstvenoj-zastiti.json).",
        "Applying 21/17 (Zakon o izmjenama i dopuni Zakona o zdravstvenoj zaštiti, 24 November 2017, item 481, adopted "
        "at the 28th session on 24. 11. 2017, Broj: 01-02-1-XXVIII-1218/17; in force on the eighth day after "
        "publication, its čl. 6): čl. 1 replaces 'kroz cijeli tekst' the words 'općina', 'općinsko vijeće' and "
        "'općinski načelnik' in their case forms by 'općina/grad', 'općinsko vijeće/gradsko vijeće' and 'općinski "
        "načelnik/gradonačelnik' in the matching case; applied here occurrence by occurrence (22 edits, also in the "
        "heading of čl. 9), each form of 'grad' read in the case of the word it follows ('općine/grada', "
        "'općini/gradu', 'općinskoga načelnika/gradonačelnika'); the adjective in 'općinsko tijelo uprave' (čl. 182, "
        "184, 205) is not one of the three words named and is left as printed. čl. 2 (čl. 59 st. (12): 'u Federaciji' "
        "becomes 'u Županiji Zapadnohercegovačkoj'), čl. 3 (čl. 61 st. (5): item c) deleted, d) becomes c)), čl. 4 "
        "(čl. 87: new st. (5), printed without a closing full stop and kept so), čl. 5 ('Članak 202. briše se.': the "
        "article is kept with no text, meta.json 'repealed').",
        "Applying 23/20 (Zakon o izmjenama i dopunama Zakona o zdravstvenoj zaštiti, 18 September 2020, item 372, "
        "adopted at the 18th session on 18. 9. 2020, Broj: 01-02-1-XVIII-868/20; in force on the eighth day after "
        "publication, its čl. 6): čl. 1 (čl. 56 'stavak (1)' item a) replaced; the article numbers no paragraph, so "
        "its only paragraph; the new item is printed without the comma that ends the other items, kept so), čl. 2 "
        "(čl. 60 st. (1) item b): 'i zamjenika ravnatelja' after 'v.d. ravnatelja'), čl. 3 (čl. 61 st. (8): 'ali "
        "najviše za još jedno mandatno razdoblje' deleted, with the comma before it), čl. 4 (new čl. 61a, its heading "
        "printed in lower case '(zamjenik ravnatelja)' and kept so), čl. 5 (čl. 89 st. (1): 'kemodijaliza' becomes "
        "'hemodijaliza'; the paragraph prints the genitive 'kemodijalize', which becomes 'hemodijalize').",
        "Applying 19/22 (Zakon o izmjenama i dopuni Zakona o zdravstvenoj zaštiti, 8 July 2022, item 469, adopted at "
        "the 30th session on 8. 7. 2022, Broj: 01-02-1-XXX-696/22; in force on the eighth day after publication, its "
        "čl. 5): čl. 1 (čl. 8 st. (1): new item nj) after n), 'Planiranje i provedba politike upošljavanja u "
        "zdravstvenim ustanovama', printed in quotation marks without closing punctuation; item n) keeps its full "
        "stop), čl. 2 st. (1) (čl. 52 st. (5) replaced; printed without a closing full stop, kept so), čl. 2 st. (2) "
        "(čl. 52 st. (6) replaced; 19/22 prints the new text without its number '(6)', which is added here), čl. 3 "
        "(čl. 165 st. (1): ' i položenim stručnim inspektorskim ispitom' deleted). Its čl. 4 (the Minister's bylaw on "
        "new employment in public health institutions, within a year) is a provision of the amending law, not "
        "inserted into the act.",
        "Printed as in the gazette (not corrected; read in the text layer, where the words carry no space glyph and no "
        "gap): 'pod zakonskih akata' / 'pod zakonskim aktima' (čl. 7 st. (1) item b), čl. 8 st. (1) item a), čl. 50 "
        "st. (4), čl. 158, čl. 198 st. (1) item c)), 'uvjerenja seksualne orijentacije' (čl. 14), 'diplomirana "
        "medicinske sestr' (čl. 29 st. (3)), 'regulirat' (čl. 38 st. (2)), 'članka 48 stavka(3)' (čl. 52 st. (3)), "
        "the label of čl. 64 st. (2) item f) printed twice ('f) f)svojim nesavjesnim …': the gazette sets the label and "
        "types 'f)' again at the start of the item), 'Etičkog vijeće' (heading of čl. 69), 'iz članka stavka (3)' "
        "(čl. 77 st. (4)), 'peritonalne' (čl. 89 st. (1)), 'u članku. 56.' (čl. 101), 'iz članka. 30.' (čl. 103 st. "
        "(4)), 'jede ili više županija' (čl. 108 st. (1)), 'suzbijanju i suzbijanju' (čl. 142 st. (1) item b)), 'iz "
        "članka. 132.' (čl. 135), 'nadležne komora' (čl. 146 st. (2) item e)), 'Županijskog Zavod' (čl. 149 st. (2)).",
    ],
    "zakon-o-ljekarnickoj-djelatnosti": [
        "Original text, the current version: Narodne novine Županije Zapadnohercegovačke 6/21 (31 March 2021, item 195, "
        "pp. 370–382; adopted by the Assembly at its 22nd session on 31. 3. 2021 under čl. 26 of the Constitution of "
        "the canton and čl. 96 of its Rules of Procedure; Broj: 01-02-1-XXII-336/21); in force on the eighth day after "
        "publication (čl. 69). No amending law (see the amendment check).",
        "Printed as in the gazette (not corrected; read in the text layer, where the words carry no space glyph and no "
        "gap): 'stavku(2)' (čl. 7 st. (4)), 'standardima,kao' (čl. 12 st. (1) item e)), 'stavka(1)' (čl. 15 st. "
        "(3)), 'kao i - njihove zlouporabe' (čl. 24 st. (1) item d)), 'vele prometnika' (čl. 25 items j) and k), "
        "where čl. 27 prints 'veleprometnika'), 'stavka (1)točke c)' (čl. 32 st. (2)), 'kojuna prijedlog federalnog "
        "ministra zdravstvautvrđuje' (čl. 43 st. (1)), 'synonimapharmaceutica' (čl. 48 st. (1) item f)), "
        "'točkac)', 'točkem)', 'članka59.' (čl. 61 st. (1) items c), h), i)), 'točkaa)' (čl. 61 st. (4), čl. 62 st. "
        "(4)), 'točkaa), e)., f)' (čl. 62 st. (4)), 'točkan)', 'točkag)' (čl. 62 st. (1) item a)), the brackets "
        "opened and not closed in čl. 64 items a), c), f) and čl. 66 st. (1) items a), b), 'mjesecaod' (čl. 66 st. "
        "(1)).",
    ],
}

AMENDMENT_CHECK = {
    "zakon-o-zdravstvenoj-zastiti": (
        "Amendment check (2026-12-20, MH-213): each amending law cites the ones before it ('3/13 i 21/17' in 23/20, "
        "'3/13, 21/17 i 23/20' in 19/22), and the Ministry lists no later one. The Assembly's site (skupstina-zzh.ba) "
        "was read for later ones: its yearly work reports for 2020–2023 and 2025 (the report for 2024 is not posted) "
        "list the health care law's amending laws adopted on 18. 9. 2020 (session 18) and 8. 7. 2022 (session 30); the "
        "report for 2025 lists a 'Zakon o izmjenama i dopunama Zakona o zdravstvenoj zaštiti' under the Ministry's "
        "planned laws as 'Nije razmatrano' (not considered); the invitations, minutes and press releases of its sessions "
        "from November 2018 to December 2026 (171 pages) name no other amending law. The gazette's own lists were not "
        "available (subscription). Decisions of the Constitutional Court of the Federation published only in "
        "Službene novine FBiH were not searched."),
    "zakon-o-ljekarnickoj-djelatnosti": (
        "Amendment check (2026-12-20, MH-213): the Ministry lists the law as '6/21' alone. The Assembly's work report "
        "for 2025 lists a 'Zakon o izmjenama i dopunama Zakona o ljekarničkoj djelatnosti' under the Ministry's planned "
        "laws as 'Nije razmatrano' (not considered); the reports for 2021–2023 and the invitations, minutes and press "
        "releases of the sessions from November 2018 to December 2026 (171 pages) name no law amending it (the 2024 "
        "report is not posted). The gazette's own lists were not available (subscription). Decisions of the "
        "Constitutional Court of the Federation published only in Službene novine FBiH were not searched."),
}


def build(slug: str, offline: bool) -> int:
    act = ACTS[slug]
    folder = ROOT / "corpus" / JURISDICTION / slug
    articles, report, amending_hyphens, log = articles_of(slug, offline)
    issue = ISSUES[act["issue"]]
    numbers = [act["issue"]] + [a["number"] for a in act["amendments"]]
    files = "; ".join(f"{n}: '{ISSUES[n]['file']}' (SHA-256 {ISSUES[n]['sha256'][:12]}…)" for n in numbers)
    repealed = {a["article"]: a for a in articles if not a["paragraphs"]}
    meta = {
        "title": act["title"],
        "jurisdiction": JURISDICTION,
        "rank": "law",
        "gazette": f"{GAZETTE_NAME} " + ", ".join(numbers),
        "source_urls": [issue_url(n) for n in numbers],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        # the text as published (6/21), or the original with the amending laws applied here (3/13)
        "consolidated": False,
        "articles": count_articles(articles),
        "published": {"issue": act["issue"], "date": issue["date"],
                      "source": f"the issue's masthead ('{issue['masthead']}')"},
        "notes": NOTES[slug] + [
            SOURCE_NOTE.format(files=files),
            "Text as extracted (scripts/corpus/zzh_health.py): the issue's text layer (pdf_text.page_lines); the "
            "running headers and page numbers dropped; the enacting clause above the title and the signature below "
            "the last article are left out. The gazette draws each list item's label ('a)', 'b)', …) after the "
            f"item's first line on the same baseline; the labels were put back in front of their lines "
            f"({report['moved']} in the issue) before the lines were joined.",
            f"Lines rejoined where the layout step broke a paragraph at a column or page end, or took a cited "
            f"paragraph number ('iz stavka' / '(1) ovoga članka') for a new paragraph ({len(report['joined'])}): "
            + "; ".join(report["joined"]) + ".",
            "Hyphens at line ends: the issue divides no word at a line end; every line-end hyphen joins a compound "
            "and is kept (read from the issue where the hyphenated form is printed inside a line elsewhere, otherwise "
            f"in its sentence). Compounds kept ({len(report['compounds'])}): " + ", ".join(report["compounds"]) + "."
            + (" The amending laws' text, read the same way before their inserted words were checked: "
               + "; ".join(amending_hyphens) + "." if amending_hyphens else ""),
        ] + ([
            "Unnumbered sub-titles printed between articles are recorded as the 'section' of the articles from the one "
            "after them to the next sub-title or chapter: "
            + "; ".join(f"'{t}' from {a}" for a, t in report["subtitles"].items()) + "."
        ] if report["subtitles"] else []) + [
        ] + ([
            "Unnumbered paragraphs printed among numbered ones, each a line of its own indented as a paragraph, are "
            "entries of their own (coverage keys them '¶'): " + "; ".join(act["unnumbered"]) + "."
        ] if act["unnumbered"] else []) + [
            AMENDMENT_CHECK[slug],
        ] + (["Edits applied: " + "; ".join(log) + "."] if log else []),
    }
    if repealed:
        meta["repealed"] = {a: {"by": "21/17 čl. 5", "footnote": "Članak 202. briše se."} for a in repealed}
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
    print(f"{folder.relative_to(ROOT)}: {count_articles(articles)} articles; joined {len(report['joined'])}; "
          f"{len(log)} edits")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the issues in each act's raw/ folder")
    parser.add_argument("--only", choices=sorted(ACTS), help="build this act alone")
    parser.add_argument("--dump", action="store_true", help="print the act's lines before splitting")
    args = parser.parse_args()
    for slug in ([args.only] if args.only else ACTS):
        act = ACTS[slug]
        folder = ROOT / "corpus" / JURISDICTION / slug
        raw = fetch(act["issue"], folder, args.offline)
        if not args.dump:
            build(slug, args.offline)
            continue
        lines, report = act_lines(raw, act)
        if args.dump:
            print("\n".join(lines))
            print(report, file=sys.stderr)
            for amendment in act["amendments"]:
                text, d, c = amending_text(fetch(amendment["number"], folder, True), amendment)
                print(amendment["number"], d, c, text, sep="\n", file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())
