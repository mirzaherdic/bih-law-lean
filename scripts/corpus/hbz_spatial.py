#!/usr/bin/env python3
"""Ingests the spatial planning and construction laws of Kanton 10 / Hercegbosanska županija (roadmap phase 5; MH-235).

  python3 scripts/corpus/hbz_spatial.py [--offline] [--only SLUG] [--dump]

The canton has two laws where some cantons have one (as Srednjobosanski and Zapadnohercegovački kanton), each in its
current version (corpus/sources/canton-10.md, "Kanton 10: spatial planning and construction laws (MH-235)"):

  * Zakon o prostornom uređenju, Narodne novine Hercegbosanske županije 12/14 (25 July 2014, item 284, pp. 850-867),
    as published: no amending act in the free issues to 10/25;
  * Zakon o građenju, 3/16 (9 May 2016, item 79, pp. 183-197), as published.

Both replaced laws of 1998 (Zakon o prostornom uređenju 14/98, Zakon o građenju 14/98), which are not ingested.

Source: the whole issues in the Government's gazette archive (https://www.vladahbz.com/narodne-novine/; the issues of
1996-2025 are free, 2026 needs a subscription). 12/14 is a Word file printed to PDF (Acrobat Distiller; Times New
Roman with a real text layer), A4 pages in two columns, words divided at line ends. 3/16 is an InDesign file (Times New
Roman), its pages laid out as spreads (two A4 pages on one 1190-pt page, four columns), words divided at line ends; its
text was typeset from an OCR-like source and prints its slips ('si.' for 'sl.', 'Federacija bosne'), kept as printed.

Reading: pdf_text.page_lines on the law's pages, the running headers dropped, lines joined as in the other cantonal
recipes (usk_education.joined_lines, rejoin; zdk_health.dehyphenate decides each hyphen at a line end by the words
printed inside lines of the issue and of the other acts in corpus/, the rest listed and read in their sentences), the
act cut from its title to its signature block, split into articles and checked word for word against the cut text
(zdk_education.check_words).

--offline uses the issue already in the act's raw/ folder; --dump prints the cut lines before splitting.
"""
import argparse
import collections
import datetime as dt
import hashlib
import io
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import pdf_text  # noqa: E402  (loads the vendored pypdf)
import usk_education as usk  # noqa: E402
import zdk_health  # noqa: E402
from fetch_act import check_sequence, count_articles, split_articles  # noqa: E402
from pypdf import PdfReader, PdfWriter  # noqa: E402

JURISDICTION = "canton-10"
GAZETTE_NAME = "Narodne novine Hercegbosanske županije"
ARCHIVE = "https://www.vladahbz.com/narodne-novine/"
MINISTRY = ("https://www.vladahbz.com/ministarstvo-graditeljstva-obnove-prostornog-uredenja-i-zastite-okolisa/"
            "propisi-ministarstva/")

ISSUES = {
    "12/14": {"url": "https://www.vladahbz.com/sadrzaj/dokumenti/narodne-novine/2014/BROJ_12_2014.pdf",
              "file": "BROJ_12_2014.pdf", "date": "2014-07-25",
              "sha256": "2cec3b827d89f3dd1fa0d40a678b02783f11e81e36ff678a213d75eb2b00c901",
              "dated_by": "the running header of p. 851, '25. srpnja 2014. NARODNE NOVINE Str. 851 - Broj 12'"},
    "3/16": {"url": "https://www.vladahbz.com/sadrzaj/dokumenti/narodne-novine/2016/NARODNE%20NOVINE%203_2016.pdf",
             "file": "NARODNE_NOVINE_3_2016.pdf", "date": "2016-05-09",
             "sha256": "3119845db45dbd86952b0773fdf8e312143ad21d99b96b34affbb8be41441d78",
             "dated_by": "the running header of p. 183, 'Str. 183 - Broj 3 09. svibanj 2016.'"},
}

ZPU = "zakon-o-prostornom-uredjenju"
ZGR = "zakon-o-gradjenju"
ACTS = {
    ZPU: {"title": "Zakon o prostornom uređenju", "issue": "12/14", "item": "284", "pages": "850-879",
          "evidence": "published in 12/14 of 25. 7. 2014 as item 284",
          "file_pages": range(1, 31), "start": ("ZAKON", "o prostornom uređenju"), "signature": "Broj: 01-02-51.2/14",
          "expected": 116,
          # read in their sentences: 'izvanur-banim' (čl. 8 tač. c: 'u izvanurbanim područjima'), 'produ-ljene'
          # (čl. 113: 'lokacijske dozvole koje su produljene'), divisions; 'plano-dnosi.' (čl. 42 st. (12) tač. d:
          # 'na koje se plano-' / 'dnosi.', the page's slip for 'plan odnosi', divided by the typesetting inside the
          # run 'planodnosi' and kept as that run)
          "compounds": (), "divisions": ("izvanur-banim", "plano-dnosi.", "produ-ljene"),
          # lettered section titles, printed in bold between articles (12/14 pp. 853-861); every other lettered line
          # is a list item (usk_education.mask)
          # citations broken at a line end before a number or letter that would read as a list item (each read on
          # the page: the sentence goes on): čl. 6 st. (3), 32 st. (3), 36 st. (4), 37 st. (5), 62 st. (2), 68 st.
          # (6), 102, 109 st. (1) (twice)
          "continues": ("1. ovoga članka podrazumijeva", "35. ovog Zakona.", "1. točka d) ovoga zakona)",
                        "a) ovog Zakona i programa rada.", "16. stavak 1. točka a) ovog Zakona",
                        "2. stavak 1. točka 26. ovog Zakona", "b) do f) ovoga članka", "39. ovoga Zakona),",
                        "95. ovoga Zakona),"),
          "breaks": (),
          # paragraphs the splitter kept in the paragraph before: a number printed '2)' (čl. 69, 74) or printed again
          # (čl. 60: a second '(2)'), each on a line of its own, and '(3)' and '(2)' printed inside the last line of the
          # paragraph or item before (čl. 31: 'za građenje.(3) Zoning'; čl. 108: 'ovoga Zakona). (2) Za prijestup');
          # entries of their own, the numbers kept as printed
          "paragraphs": (("čl. 60", "(2) Izvođenjem drugih zahvata"), ("čl. 69", "2) Protiv lokacijske dozvole"),
                         ("čl. 74", "2) Privremenom namjenom")),
          "inline": (("čl. 31", "(3) Zoning plan mora sadržavati:"), ("čl. 108", "(2) Za prijestup iz stavka")),
          "sections": ("a) Razvojni planovi prostornog uređenja", "b) Detaljni planovi prostornog uređenja",
                       "c) Pomoćni planovi prostornog uređenja", "a) Priprema izrade dokumenta prostornog uređenja",
                       "b) Izrada i usvajanje dokumenta prostornog uređenja", "c) Mjere zaštita prostora")},
    ZGR: {"title": "Zakon o građenju", "issue": "3/16", "item": "79", "pages": "183-197",
          "evidence": "published in 3/16 of 9. 5. 2016 as item 79",
          "file_pages": range(1, 16), "start": ("ZAKON o građenju",), "signature": "Broj: 01-02-59.2/15",
          "expected": 101, "sections": (),
          # read in their sentences: 'na-dozidu', 'na-dozida' (čl. 2 items 27.5 and 27.7: 'nadozid', the knee wall of
          # an attic) and 'sk-lopila' (čl. 21 st. (2) tač. b: 'pod uvjetom daje sklopila ugovor'), divisions
          "compounds": (), "divisions": ("na-dozidu", "na-dozida", "sk-lopila"),
          # citations broken at a line end before a number or letter that would read as a list item (each read on
          # the page: the sentence goes on): čl. 10 st. (6), 45 st. (5), 52 st. (1), 63 st. (4), (6), 68, 81 st. (1)
          # tač. d, 84, 85 st. (1), 87 st. (1) items 2 and 16, 91 st. (1) item 1, 92 st. (1)
          "continues": ("3. ovoga članka propisuje", "1. i 2. ovog članka smatra", "2. točka 5. ovoga Zakona, izdaje",
                        "62. ovoga Zakona.", "3. ovoga članka moraju", "49. ovoga Zakona",
                        "1. ovoga Zakona nisu otklonjeni", "41. ovog Zakona.", "a) i e) i članka 82.",
                        "20. stavak 3. ovoga Zakona)", "65. stavak 3. ovoga Zakona).", "21. stavak 2. ovoga Zakona)",
                        "81. ovoga Zakona)"),
          # items of čl. 2 tač. 27 printed '27.2. …' to '27.8. …', each on a line of its own (the layout step joins an
          # item to the one before where that ends without a full stop), and items printed with no space after their
          # number, each on a line of its own (čl. 5 '8.zaštita', čl. 92 st. (1) '11.bako'; čl. 87 st. (1) prints
          # '12.ako' inside the last line of item 11, kept so)
          "breaks": tuple(f"27.{n}. " for n in range(2, 9)) + ("8.zaštita od štetnog", "11.bako koristi"),
          # sub-titles printed in bold between articles (3/16 pp. 184-196): numbered titles under each division, the
          # titles '1.1.' to '1.8.' under the first of them (whose own title, 'l.Temeljni zahtjevi za građevinu su:',
          # is the first line of čl. 5), and 'Novi proizvodi' (before čl. 18); each is the "section" of the articles
          # after it, up to the next sub-title or division
          "subtitles": (
              "1.1. Mehanička otpornost i stabilnost", "1.2. Sigurnost u slučaju požara",
              "1.3. Zaštita ljudskih života i zdravlja", "1.4. Zaštita od ozljeđivanja",
              "1.5. Nesmetan pristup i kretanje u građevini", "1.6. Zaštita od buke i vibracija",
              "1.7. Ušteda energije i toplinska zaštita", "1.8. Zaštita od štetnog djelovanja okoliša i na okoliš",
              "2. Odstupanje od tehničkih svojstava građevine", "3. Dopuštena odstupanja u građenju",
              "4. Posebni propisi", "Novi proizvodi",
              "1. Investitor", "2. Projektant", "3. Izvođač radova", "4. Nadzor nad građenjem", "5. Revident",
              "6. Zabrana za određene osobe", "7. Stručni ispit", "8. Inženjerska komora",
              "9. Poslovi koje obavlja Komora", "10. Organizacija Komore", "11. Financiranje Komore",
              "1. Idejni projekt", "2. Glavni projekt", "3. Izvedbeni projekt", "4. Projekt izvedenog stanja",
              "5. Označavanje projekta", "6. Kontrola dokumentacije", "7. Nostrifikacija projekta",
              "8. Čuvanje projekta",
              "1. Građenje bez građevinske dozvole", "2. Posebni slučajevi građenja",
              "3. Organi mjerodavni za izdavanje građevinske dozvole", "4. Zahtjev za izdavanje građevinske dozvole",
              "5. Dokaz pravnog interesa", "6. Sudjelovanje stranaka u postupku",
              "7. Postupak izdavanja građevinske dozvole i žalbeni postupak",
              "8. Izdavanje građevinske dozvole za dijelove građevine", "9. Načelna građevinska dozvola",
              "10. Građevinska dozvola za pripremne radove", "11. Građevinska dozvola za privremene objekte",
              "12. Izmjene i / ili dopune građevinske dozvole", "13. Početak građenja",
              "14. Prestanak važenja građevinske dozvole", "15. Bespravna gradnja",
              "1. Prijava građenja", "2. Iskolčavanje", "3. Uređenje gradilišta", "4. Dokumentacija na gradilištu",
              "1. Zahtjev za izdavanje uporabne dozvole", "2. Tehnički pregled", "3. Dužnost investitora u postupku",
              "4. Postupak izdavanja uporabne dozvole", "5. Uporabna dozvola za dio građevine", "6. Troškovi postupka",
              "1. Otklanjanje nepravilnosti", "2. Obustava građenja", "3. Način uklanjanje građevine",
              "4. Zabrana uporabe građevine", "5. Inspekcijske mjere")},
}

RUNNING = re.compile(r"^(NARODNE NOVINE|HERCEGBOSANSKE ŽUPANIJE|.*Str\. \d+ - Broj \d+.*|\d{1,2}\. svibanj 2016\.)$")


def fetch(number: str, folder: Path, offline: bool) -> bytes:
    issue = ISSUES[number]
    raw = usk.fetch(issue["url"], folder / "raw" / issue["file"], offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != issue["sha256"]:
        raise SystemExit(f"{number}: SHA-256 {digest}, expected {issue['sha256']}")
    return raw


def law_pages(raw: bytes, act: dict) -> bytes:
    reader, writer = PdfReader(io.BytesIO(raw)), PdfWriter()
    for i in act["file_pages"]:
        writer.add_page(reader.pages[i])
    out = io.BytesIO()
    writer.write(out)
    return out.getvalue()


def spread_pages(raw: bytes) -> list:
    """pdf_text.page_lines, but a page laid out as a spread (3/16: two A4 pages on one page 1190.55 pt wide) is read as
    its two pages, each glyph going to the half it is drawn in, and the lines of each A4 page are taken column by
    column, top to bottom (InDesign draws the text frames of a spread in no reading order: the title block of p. 183
    before the end of the table of contents on p. 182)."""
    reader = PdfReader(io.BytesIO(raw))
    interpreter = pdf_text.PageReader(reader, None, True)
    pages = []
    for page in reader.pages:
        box = page.mediabox
        width = float(box.right) - float(box.left)
        pieces = interpreter.page(page)
        halves = [(0.0, width)] if width < 1000 else [(0.0, width / 2), (width / 2, width)]
        for left, right in halves:
            mid = left + (right - left) / 2
            lines = pdf_text.to_lines([p for p in pieces if left <= p.x0 < right], pdf_text.SPACE_GAP)
            if width >= 1000:
                lines.sort(key=lambda line: (line.x0 >= mid - 10, -line.y))
            pages.append((float(box.bottom), float(box.top), lines))
    return pages


def lines_of(raw: bytes, act: dict):
    pages = spread_pages(law_pages(raw, act))
    pages = [(top, bottom, [line for line in lines if not RUNNING.match(line.text.strip())])
             for top, bottom, lines in pages]
    lines, hyphens = usk.joined_lines(pages, breaks=act["breaks"] + act.get("subtitles", ()))
    return lines, hyphens, zdk_health.inline_words(pages)


_CORPUS_WORDS: list = []


def corpus_words() -> collections.Counter:
    """Every word of the other acts in corpus/, counted as zdk_health.inline_words counts the issue's (as the Kanton 10
    health and internal affairs recipes read their issues, MH-231, MH-233)."""
    if _CORPUS_WORDS:
        return _CORPUS_WORDS[0]
    tokens = collections.Counter()
    for path in sorted((ROOT / "corpus").glob("*/*/articles.jsonl")):
        if path.parent.parent.name == JURISDICTION and path.parent.name in ACTS:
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
    _CORPUS_WORDS.append(words)
    return words


def combined_words(words: collections.Counter, hyphens: list[tuple[str, str]]) -> collections.Counter:
    combined = words + corpus_words()
    for a, b in hyphens:
        hyphenated = f"{a}-{b}".strip(zdk_health.PUNCTUATION).lower()
        joined = (a + b).strip(zdk_health.PUNCTUATION).lower()
        if words[joined] and not words[hyphenated]:
            combined[hyphenated] = 0
        elif words[hyphenated] and not words[joined]:
            combined[joined] = 0
    return combined


def cut(lines: list[str], act: dict) -> list[str]:
    head = act["start"]
    starts = [i for i in range(len(lines) - len(head) + 1) if tuple(lines[i:i + len(head)]) == head]
    if len(starts) != 1:
        raise SystemExit(f"{act['title']}: {len(starts)} starts")
    start = starts[0]
    block = next(i for i in range(start, len(lines)) if lines[i].startswith("Bosna i Hercegovina"))
    if not any(act["signature"] in line for line in lines[block:block + 6]):
        raise SystemExit(f"{act['title']}: no signature {act['signature']!r} under the block: {lines[block:block + 6]}")
    return lines[start:block]


def split_paragraphs(articles: list[dict], act: dict) -> list[str]:
    """A line listed in the act's "paragraphs" starts an entry of its own; so does a paragraph number listed in "inline"
    (printed inside a line, after the sentence before)."""
    done = []
    for article, start in act.get("paragraphs", ()):
        a = next(a for a in articles if a["article"] == article)
        found = [k for k, p in enumerate(a["paragraphs"]) if f"\n{start}" in p]
        if len(found) != 1:
            raise SystemExit(f"{act['title']}: no single line {start!r} in {article}")
        k = found[0]
        head, tail = a["paragraphs"][k].split(f"\n{start}", 1)
        a["paragraphs"][k:k + 1] = [head, start + tail]
        done.append(f"{article}: '{start[:14]}…'")
    for article, start in act.get("inline", ()):
        a = next(a for a in articles if a["article"] == article)
        found = [k for k, p in enumerate(a["paragraphs"]) if p.count(start) == 1 and not p.startswith(start)]
        if len(found) != 1:
            raise SystemExit(f"{act['title']}: no single {start!r} inside a paragraph of {article}")
        k = found[0]
        head, tail = a["paragraphs"][k].split(start, 1)
        if head.endswith("\n"):
            raise SystemExit(f"{act['title']}: {start!r} in {article} is not printed inside a line")
        a["paragraphs"][k:k + 1] = [head.rstrip(" "), start + tail]
        done.append(f"{article}: '…{head[-10:]}{start[:14]}…' (printed inside the line)")
    return done


def take_subtitles(lines: list[str], act: dict) -> tuple[list[str], dict[str, str]]:
    """Removes each listed sub-title (a line of its own right before an article heading) and returns them by the
    heading's article id."""
    out, found, pending = [], {}, None
    for line in lines:
        if line in act.get("subtitles", ()):
            if pending:
                raise SystemExit(f"{act['title']}: sub-titles in a row: {pending!r}, {line!r}")
            pending = line
            continue
        if pending:
            m = re.match(r"^Članak (\d+[a-z]?)\.?$", line)
            if not m:
                raise SystemExit(f"{act['title']}: sub-title {pending!r} not followed by an article heading: {line!r}")
            found[f"čl. {m.group(1)}"] = pending
            pending = None
        out.append(line)
    missing = [t for t in act.get("subtitles", ()) if list(found.values()).count(t) != list(act["subtitles"]).count(t)]
    if missing:
        raise SystemExit(f"{act['title']}: sub-titles not found: {missing}")
    return out, found


def set_sections(articles: list[dict], subtitles: dict[str, str]) -> None:
    """Each sub-title is the "section" of the articles from the one after it to the next sub-title or division."""
    section, part = None, None
    for a in articles:
        if a.get("part") != part:
            section, part = None, a.get("part")
        section = subtitles.get(a["article"], section)
        if section:
            if a.get("section"):
                raise SystemExit(f"{a['article']}: has a section {a['section']!r}")
            a["section"] = section


def split_headings(lines: list[str]) -> tuple[list[str], list[str]]:
    """An article heading whose number the page sets on the next line, with the title ('Članak' / '64. (Zahtjev za
    izdavanje lokacijske dozvole)', 12/14 p. 865, both lines in bold): 'Članak 64.' and the title on lines of their own."""
    out, fixed = [], []
    for line in lines:
        m = re.match(r"^(\d+[a-z]?\.) (\(.*\))$", line)
        if m and out and out[-1] == "Članak":
            out[-1] = f"Članak {m.group(1)}"
            out.append(m.group(2))
            fixed.append(out[-2])
        else:
            out.append(line)
    return out, fixed


def check_words(lines: list[str], articles: list[dict], act: dict) -> None:
    """Every word of the cut text from the first division title on is in the articles, in order (division titles,
    section titles where they change, ids, headings and paragraphs); zdk_education.check_words, but a section title
    counted once for the articles it heads."""
    def words(text):
        return [w for w in re.findall(r"[^\W_]+", text) if not w.isdigit()]
    first = next(i for i, line in enumerate(lines) if line.startswith(("I. ", "Članak")))
    expected = words(" ".join(lines[first:]).replace("Članak", " "))
    got, seen_parts, section = [], [], None
    for a in articles:
        for title in a.get("part", "").split(" / "):
            if title and title not in seen_parts:
                seen_parts.append(title)
                got += words(title)
        if a.get("section") and a["section"] != section:
            got += words(a["section"])
        section = a.get("section")
        got += words(a["article"].replace("čl.", ""))
        got += words(a.get("heading", ""))
        for p in a["paragraphs"]:
            got += words(p)
    if expected != got:
        import difflib
        for tag, i1, i2, j1, j2 in difflib.SequenceMatcher(a=expected, b=got, autojunk=False).get_opcodes():
            if tag != "equal":
                print(tag, expected[max(0, i1 - 3):i2 + 3], got[max(0, j1 - 3):j2 + 3], file=sys.stderr)
        raise SystemExit(f"{act['title']}: the articles do not hold the cut text word for word")


def act_articles(raw: bytes, act: dict, dump: bool) -> tuple[list[dict], dict]:
    lines, hyphens, words = lines_of(raw, act)
    lines = cut(lines, act)
    lines, dropped, joined = usk.rejoin(lines, hyphens, act["continues"], act["breaks"] + act.get("subtitles", ()))
    for start in act["continues"]:
        if not any(j.split(" / ", 1)[1][1:].startswith(start[:24]) for j in joined):
            raise SystemExit(f"{act['title']}: no line {start!r} joined to the line before")
    lines, divisions, compounds = zdk_health.dehyphenate(lines, hyphens, combined_words(words, hyphens), act)
    lines, headings = split_headings(lines)
    cut_lines = lines
    lines, subtitles = take_subtitles(lines, act)
    if dump:
        print("\n".join(lines))
    masked = [line if line in act["sections"] else usk.mask([line])[0] for line in lines]
    missing = [t for t in act["sections"] if t not in lines]
    if missing:
        raise SystemExit(f"{act['title']}: section titles not found: {missing}")
    articles = usk.unmask(split_articles(masked))
    for a in articles:   # the splitter reads a lettered title under the one before as its sub-title ('a) … / b) …')
        if " / " in a.get("section", ""):
            titles = a["section"].split(" / ")
            if not all(re.match(r"^[a-z]\) ", t) for t in titles):
                raise SystemExit(f"{act['title']}: {a['article']} section {a['section']!r}")
            a["section"] = titles[-1]
    set_sections(articles, subtitles)
    split = split_paragraphs(articles, act)
    check_words(cut_lines, articles, act)
    problems = check_sequence(articles)
    if problems:
        print(f"{act['title']}: sequence: {problems[:8]}", file=sys.stderr)
    return articles, {"joined": joined, "hyphens": {"divisions": divisions, "compounds": compounds},
                      "dropped": dropped, "headings": headings,
                      "split": split, "subtitles": subtitles}


def build(slug: str, offline: bool, dump: bool) -> int:
    act = ACTS[slug]
    folder = ROOT / "corpus" / JURISDICTION / slug
    articles, report = act_articles(fetch(act["issue"], folder, offline), act, dump)
    print(f"{slug}: {count_articles(articles)} articles; joined {len(report['joined'])}", file=sys.stderr)
    if count_articles(articles) != act["expected"]:
        raise SystemExit(f"{act['title']}: {count_articles(articles)} articles, expected {act['expected']}")
    if dump:
        return 0
    write(slug, act, articles, report)
    return 0


def write(slug: str, act: dict, articles: list[dict], report: dict) -> None:
    folder = ROOT / "corpus" / JURISDICTION / slug
    issue = ISSUES[act["issue"]]
    meta = {
        "title": act["title"],
        "jurisdiction": JURISDICTION,
        "rank": "law",
        "gazette": f"{GAZETTE_NAME} {act['issue']}",
        "published": {"issue": act["issue"], "date": issue["date"], "source": f"{ARCHIVE} ({issue['dated_by']})"},
        "source_urls": [issue["url"]],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": True,
        "consolidation": {"status": "as_published", "by": f"{GAZETTE_NAME} {act['issue']}",
                          "by_bs": f"{GAZETTE_NAME} {act['issue']}",
                          "evidence": act["evidence"]},
        "articles": count_articles(articles),
        "notes": NOTES.get(slug, []) + [
            f"Text as extracted (scripts/corpus/hbz_spatial.py) from the whole issue {act['issue']} in the Government's "
            f"gazette archive, pp. {act['pages']} (item {act['item']}), SHA-256 {issue['sha256'][:12]}…; the running "
            "headers, the enacting clause above the title and the signature block below the last article left out.",
            f"Lines rejoined where the layout step broke a paragraph at a column or page end ({len(report['joined'])}): "
            + "; ".join(report["joined"]) + ".",
            "Hyphens at line ends: the issue divides words at line ends; each hyphen there was read as a division "
            "(dropped) where the joined form is printed inside a line of the issue or of the other acts in corpus/ and "
            "the hyphenated one is not, as a compound's (kept) in the opposite case, and otherwise in its sentence. "
            f"Compounds kept ({len(report['hyphens']['compounds'])}): " + ", ".join(report["hyphens"]["compounds"])
            + f"; words joined: {len(report['hyphens']['divisions'])}.",
        ] + ([f"Paragraphs made entries of their own (numbers kept as printed): " + "; ".join(report["split"]) + "."]
             if report["split"] else [])
          + ([f"Article headings whose number the page sets on the next line: " + ", ".join(report["headings"]) + "."]
             if report["headings"] else []),
    }
    if not any(act["evidence"] in note for note in meta["notes"]):
        raise SystemExit(f"{act['title']}: the consolidation evidence is not in the notes")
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


SOURCE_NOTE = (
    "Source: the whole issue in the Government's gazette archive (https://www.vladahbz.com/narodne-novine/; the issues "
    "of 1996-2025 are free, 2026 needs a subscription). The cantonal Ministry of Construction, Reconstruction, Spatial "
    "Planning and Environmental Protection (Ministarstvo graditeljstva, obnove, prostornog uređenja i zaštite okoliša) "
    "links both laws under 'Propisi ministarstva' (" + MINISTRY + "): 'Zakon o građenju' as a file made from the "
    "Assembly's text ('Zakon o  građenju Hercegbosanske županije 3-16.pdf', with the line 'Zakon je objavljen u "
    "\"Narodnim novinama Hercegbosanske županije\" broj 3/16 od 9. svibnja 2016.godine.') and 'Zakon o prostornom "
    "uređenju' as the whole issue 12/14 under another name (zakon_o_prostornom_uredenju_hbz.pdf, the issue's first pages "
    "cut off). Read 2026-12-21.")
AMENDMENT_NOTE = (
    "Current version: no amending act was found. The tables of contents and texts of every free issue after the law's "
    "(to 10/25, the archive's last free issue; read 2026-12-21 in their text layers) hold no act amending, correcting "
    "or interpreting it, and later acts cite it by its first issue alone ({cites}). The issues of 2026 need a "
    "subscription and were not read; the Ministry's list (2026) links the law alone.")
NOTES: dict[str, list[str]] = {
    ZPU: [
        "As published: Zakon o prostornom uređenju, adopted by the Assembly of Hercegbosanska županija at its session of "
        "3. 7. 2014 (preamble: čl. 26 st. e) of the Constitution of the canton and čl. 98 of the Assembly's Rules of "
        "Procedure), published in 12/14 of 25. 7. 2014 as item 284 (pp. 850-879; 'Broj: 01-02-51.2/14 Tomislavgrad, 07. "
        "07. 2014. godine'). Entry into force: čl. 116, 'osmoga dana od dana objavljivanja'. Čl. 115 repeals the Zakon o "
        "prostornom uređenju 14/98, which is not in corpus/.",
        SOURCE_NOTE,
        "The issue is a Word file printed to PDF (Acrobat Distiller 9; Times New Roman with a real text layer whose spaces "
        "are space glyphs), two columns per A4 page.",
        "Paragraph numbers as printed: čl. 60 prints '(2)' twice (the second paragraph, 'Izvođenjem drugih zahvata …', "
        "an entry of its own, read as an unnumbered paragraph by coverage); čl. 69 and čl. 74 print their second "
        "paragraph '2)' (entries of their own); čl. 31 prints '(3) Zoning plan mora sadržavati:' and čl. 108 '(2) Za "
        "prijestup …' inside the last line of the paragraph or item before (entries of their own); čl. 111 prints no "
        "'(3)' (its paragraphs are numbered (1), (2), (4)). Čl. 64 prints its heading over two lines ('Članak' / '64. "
        "(Zahtjev za izdavanje lokacijske dozvole)'), čl. 30 and 59 print 'Članak 30' and 'Članak 59' without the full "
        "stop. Čl. 17 tač. c ends 'za područja od značaja za Županij' as the text layer has it.",
        "Printed as in the gazette (not corrected; the norms quote them and give the evident sense): 'kulturnog- "
        "povijesnog' (čl. 2 item 5), 'svima i podjednakim uvjetima' (čl. 2 item 21), 'park- šume' (čl. 2 item 22), "
        "'dokumentima prostornog uređenjima' (čl. 5), 'građevine za opskrba' (čl. 8 tač. d), 'utvrđuje se zajedno ili "
        "više naselja' (čl. 9 st. (2)), 'za općinsko sjedišta' (čl. 17 tač. d), 'važna za Županija' (čl. 20 st. (2)), "
        "'Prostorni plan prostora s posebnim obilježjima' (čl. 25 st. (1)), 'tri godina' (čl. 30 st. (3)), 'unutra tih "
        "zona' (čl. 31 st. (3) tač. b), 'drugo pravna ili fizička osoba' (čl. 38 st. (4)), 'na sjednicama Skupštini "
        "Županije' (čl. 42 st. (3)), 'planodnosi' (čl. 42 st. (12) tač. d), 'urbano područja' (čl. 52 st. (5)), 'i si.' "
        "(čl. 54, čl. 58 st. (1) tač. e), 'ipo potrebi' (čl. 71 tač. i), 'privrememe', 'ststuss' (čl. 74 st. (8)), "
        "'lokacij skoj' / 'lokacij skom' (čl. 83, 84, 92), 'sukladno Zakonom' (čl. 94 st. (1)), 'daje' for 'da je' (čl. 42, "
        "96, 104), 'na općinskom razini' (čl. 103 st. (2)), 'odgovorno osoba' and 'Za prijestup' (čl. 108 st. (2)).",
        "References that do not resolve as printed (the norms encode them as printed, with the presumable reading in "
        "their conditions): čl. 27 st. (1) 'člankom 17. stavak 1. točka e)' (čl. 17 numbers no paragraph; tač. d, the "
        "urban plans, seems meant); čl. 36 st. (4) 'članak 8. stavak 1. točka d)' and čl. 62 st. (2) 'članka 16. stavak 1. "
        "točka a)' (čl. 8 and 16 number no paragraph); čl. 37 st. (5) 'članka 19. stavak 2. točka a)' (čl. 19 st. (2) "
        "has no points; findings/lint.json LINT-00132); čl. 68 st. (3) 'iz stavka 3. ovog članka' (its own paragraph); "
        "čl. 68 st. (6) 'članka 2. stavak 1. točka 26.' (čl. 2 numbers no paragraph and its item 26 is the floor area "
        "ratio; the site survey is item 24); čl. 74 st. (8) 'u smislu 1. i 2. ovoga članka'; čl. 102 tač. a 'točaka od b) "
        "do f)' (the list ends at e)); čl. 103 st. (1) tač. a '(članak 24. ovoga zakona)', čl. 108 st. (1) tač. b "
        "'(članak 35. i 44. ovoga Zakona)', čl. 109 st. (1) tač. d '(članak 47. ovoga Zakona)' and tač. f '(članak 95. "
        "ovoga Zakona)', which cite articles that "
        "do not hold the duty named (čl. 23, 46, 96 seem meant); čl. 23 st. (3) 'sukladno članku 40.' (the public debate "
        "is čl. 42).",
        AMENDMENT_NOTE.format(cites="'12/14', the last in 8/24; a conclusion of the Assembly in 8/24 asks the Ministry "
                              "to start amending it"),
    ],
    ZGR: [
        "As published: Zakon o građenju, adopted by the Assembly of Hercegbosanska županija at its session of 29. 2. 2016 "
        "(preamble: čl. 26 st. e) and čl. 15 st. 1 tač. e) and h) of the Constitution of the canton, čl. 98 of the "
        "Assembly's Rules of Procedure), published in 3/16 of 9. 5. 2016 as item 79 (pp. 183-197; 'Broj: 01-02-59.2/15 "
        "Tomislavgrad, 02. ožujak 2016. godine'). Entry into force: čl. 101, 'osmoga dana od dana objavljivanja'. Čl. 100 "
        "repeals the Zakon o građenju 14/98, which is not in corpus/.",
        SOURCE_NOTE,
        "The issue is an InDesign file (Times New Roman) laid out as spreads: each PDF page after the first holds two A4 "
        "pages side by side (1190.55 pt wide), four columns; each half is read as a page of its own and its lines column "
        "by column (InDesign draws the text frames of a spread in no reading order). The text was typeset from an "
        "OCR-like source and the page prints its slips, kept as printed: e.g. 'si.' for 'sl.' (čl. 2 tač. 5), 'daje' "
        "for 'da je' (čl. 25 and others), 'l.Temeljni' for '1. Temeljni' (čl. 5), 'Federacija bosne i hercegovine' (the "
        "signature block, not ingested).",
        "Sub-titles printed in bold between articles (numbered titles under each division: '1. Investitor', '2. "
        "Projektant', …; '1.1.' to '1.8.' under the requirements of čl. 5, whose list opens 'l.Temeljni zahtjevi za "
        "građevinu su:'; 'Novi proizvodi' before čl. 18) are the 'section' of the articles from the one after them to the "
        "next sub-title or division. Lists as printed: čl. 5 prints item 8 with no space after its number "
        "('8.zaštita od štetnog djelovanja …', on a line of its own after item 7, which ends with no punctuation), "
        "čl. 87 st. (1) prints item '12.ako …' inside the last line of item 11 (kept there), čl. 92 st. (1) "
        "prints item 11 as '11.bako …'.",
        "Units of area and volume: the text layer prints 'm' followed by a space where m² or m³ is meant ('maksimalne "
        "bruto površine do 400 m uključujući', čl. 2 item 26; '400 m .', item 25; 'do 30 m ,', 'do 20 m', čl. 41 st. (1); "
        "'750 m', čl. 63 st. (8)) and draws no glyph '2' or '3' there (no superscript or small glyph on these pages); "
        "čl. 37 st. (7) prints 'do 750 m2'. Kept as printed; the norms read m² (m³ in čl. 41 st. (1) tač. h) and say so. "
        "Not checked on a rendering of the page.",
        "Printed as in the gazette (not corrected; the norms quote them and give the evident sense), besides those "
        "above: 'i si.' for 'i sl.' (čl. 2 items 5, 10, 19, 24; čl. 8 tač. a; čl. 41 st. (1) tač. n; čl. 59 st. (9)), "
        "'daje' for 'da je' (čl. 2 item 27.2, čl. 10, 21, 33, 36, 37, 45, 48, 65, 67, 82, 86), 'okoliš^ odnosno' (čl. 13), "
        "'u daljem tekstu' (čl. 19, 27), 's pet godine' (čl. 23 st. (2)), 'za obavljanje poslove' (čl. 24), 'usklađenih "
        "projekta' (čl. 35 st. (1)), 'iz stava 1. ovog člana' (čl. 38 st. (6)), 'građevne dozvole' (čl. 43 st. (3), "
        "elsewhere 'građevinske'), item l) printed '1)' (čl. 41 st. (1); the list therefore has no tač. form and its items "
        "are norms on the paragraph), 'zahtijevati' (čl. 67 st. (1)), 'za izrađenu građevinu' (čl. 74 st. (3)), "
        "'pravomoćnim rješenje', 'pomoću drugog osobe' (čl. 82), 'takovu' (čl. 86 st. (1)), '1000,00 KM' without the "
        "thousands point (čl. 88–90), 'stavka l.ovog' (čl. 90 st. (3)), 'osim l.,2. i 8.' (čl. 92 st. (3)), 'u novčanom "
        "kaznom iznosu' (čl. 93 st. (5)); čl. 58 st. (2) names a 'mjerodavnoj urbanističko-građevinskoj inspekciji', an "
        "office the law does not otherwise know.",
        "References that do not resolve as printed (the norms encode them as printed, with the presumable reading in "
        "their conditions): čl. 2 item 3 'iz točke 2. ovoga stavka' (the article numbers no paragraph); čl. 10 st. (6) "
        "'iz stavka 3.' (simple adaptation is st. (2)); čl. 24 st. (5) 'Pravna osoba iz stavka 1.'; čl. 41 st. (1) tač. n "
        "'članka 2. toč. 13., 14., 15., 16. i 17.' (reconstruction, item 12, not cited); čl. 69 st. (2) 'Rješenje iz 61. "
        "65., 67. i 68.' and st. (3) 'iz CL 65.'; čl. 74 st. (2) 'odredbe 51. 40. do 55.' (čl. 40 to 55 read) and st. (3) "
        "'iz članka 40.' for the proof of legal interest (čl. 45); čl. 75 st. (5) 'i stavka 1.'; čl. 85 st. (3) 'mjerama iz "
        "stavka 2.' (the measures are ordered in st. (1)); čl. 87 st. (1) item 9 cites čl. 41 for building without a "
        "location permit, item 11 cites čl. 59 st. (5) for occupying neighbouring land (st. (6), as čl. 92 item 11 "
        "cites), item 15 'uvjerenja o završenom objektu' (čl. 61 st. (3) says 'rješenje'); čl. 89 st. (1) item 2 cites "
        "čl. 23 st. (3) for the engineer's qualifications (st. (2), (9)); čl. 91 st. (1) item 5 cites čl. 36 st. (3) for "
        "marking (st. (1)); čl. 93 st. (5) fines the responsible person in a legal person also for the offences of st. "
        "(1), which auditors commit as natural persons.",
        AMENDMENT_NOTE.format(cites="'3/16', the last in 8/25; the Assembly's work programme in 5/18 lists a 'Prijedlog "
                              "izmjene i dopune Zakona o građenju HBŽ', which was not published"),
    ],
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--only", choices=sorted(ACTS))
    parser.add_argument("--dump", action="store_true")
    args = parser.parse_args()
    for slug in ([args.only] if args.only else ACTS):
        build(slug, args.offline, args.dump)
    return 0


if __name__ == "__main__":
    sys.exit(main())
