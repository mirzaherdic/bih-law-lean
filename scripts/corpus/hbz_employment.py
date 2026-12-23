#!/usr/bin/env python3
"""Ingests the police pay law, the budget users' pay law, the civil servants law, the labour law and the decree on admission to
public-sector employment of Kanton 10 / Hercegbosanska županija (roadmap phase 5; MH-828, MH-885, MH-898, MH-974).

  python3 scripts/corpus/hbz_employment.py [--offline] [--only SLUG] [--dump]

  * Zakon o plaćama i naknadama policijskih službenika Kantona 10, Narodne novine Hercegbosanske županije 8/22 (item 304,
    pp. 758-764), amended by 1/24 (item 2, pp. 7-10);
  * Zakon o plaćama i naknadama korisnika Proračuna Hercegbosanske županije, 8/22 (item 305, pp. 764-776), corrected
    by 9/22 (item 376, p. 875) and amended by 1/24 (item 1, pp. 5-7; MH-885);
  * Zakon o državnim službenicima i namještenicima u tijelima državne službe u Hercegbosanskoj županiji, 1/14 (item 4,
    pp. 4-32), amended by 5/16 (item 141), 1/22 (item 5) and 10/22 (item 378);
  * Zakon o radu, 10/22 (item 380, pp. 881-913; MH-898), as published: no amending act was found;
  * Uredba o postupku prijema u radni odnos u javnom sektoru u Hercegbosanskoj županiji, 4/23 (item 119, pp. 304-308;
    MH-974), as published: no amending act was found. Its application form, printed in 5/23 (item 216), is not ingested.

No official consolidated text of any of them exists: the first publication is read from the issue and each amending law is
applied by scripts/corpus/amend.py (edit lists scripts/corpus/amendments/canton-10-<slug>.json).

Source: whole issues in the Government's gazette archive (https://www.vladahbz.com/narodne-novine/), all with a text
layer. Reading: pdf_text.page_lines on the laws' pages; articles, titles and divisions are the bold lines, and a new
paragraph or list item is a line that opens with a printed label ('1.', '(1)', 'a)', '1)'); every other line continues
the one before, except the breaks listed in an act's "breaks" (each read on the page). A hyphen at a line end is a
division or a compound's as in the canton's other recipes (zdk_health.dehyphenate, hbz_internal_affairs.combined_words). A table of pay grades ("tables") is one line per row, its cells joined by " | ".

--offline uses the issues already in the acts' raw/ folders; --dump prints the articles before the amendments.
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
import amend  # noqa: E402
import hbz_internal_affairs as hbz  # noqa: E402
import usk_education as usk  # noqa: E402
import zdk_health  # noqa: E402
from fetch_act import count_articles  # noqa: E402
from hbz_employment_notes import NOTES  # noqa: E402
from pypdf import PdfReader, PdfWriter  # noqa: E402

JURISDICTION = "canton-10"
GAZETTE_NAME = "Narodne novine Hercegbosanske županije"
ARCHIVE = "https://www.vladahbz.com/narodne-novine/"
FILES = "https://www.vladahbz.com/sadrzaj/"

ZPN = "zakon-o-placama-i-naknadama-policijskih-sluzbenika-kantona-10"
ZPK = "zakon-o-placama-i-naknadama-korisnika-proracuna-hercegbosanske-zupanije"
ZOR = "zakon-o-radu"
UPR = "uredba-o-postupku-prijema-u-radni-odnos-u-javnom-sektoru-u-hercegbosanskoj-zupaniji"
ZDS = "zakon-o-drzavnim-sluzbenicima-i-namjestenicima-u-tijelima-drzavne-sluzbe-u-hercegbosanskoj-zupaniji"

# "pages": the act's 0-based pages in the file; "start": the first line of its title, after which the text is read;
# "end": the first line of its signature block.
ISSUES = {
    "1/14": {"url": FILES + "dokumenti/narodne-novine/2014/BROJ_1_2014.pdf", "date": "2014-01-13", "sha256": "6cb0261335ce397cdf35a80c56c80b348a3b14da6797ca393546f463c26a5370",
             "dated_by": "the running header, '13. siječnja 2014. … Broj 1'"},
    "5/16": {"url": FILES + "dokumenti/narodne-novine/2016/NARODNE%20NOVINE%205_2016.pdf", "date": "2016-06-14",
             "sha256": "2dc87ff2d64323ae4751fddb71e6e5077fe6921e59661322b8c2986347cb5588", "dated_by": "the masthead, 'BROJ 5 LIVNO, 14. LIPNJA 2016. godine'"},
    "1/22": {"url": FILES + "slike/objave/2022/05/Narodne-novine-broj-1.compressed.pdf", "date": "2022-01-07",
             "sha256": "aa8a1381a6902ca4326f24a83453a7f338fc0a63bb3c859b7d9a853445becf33", "dated_by": "the masthead, 'BROJ 1 LIVNO, 7. siječnja 2022. godine'"},
    "8/22": {"url": FILES + "slike/objave/2022/10/narodne-novine-broj-8.pdf", "date": "2022-07-14", "sha256": "a92579875fc4191cad04b6d6c576d60f521fbf942289f664573a2c1a1ead6095",
             "dated_by": "the masthead, 'BROJ 8 LIVNO, 14. SRPNJA 2022. godine'"},
    "9/22": {"url": FILES + "slike/objave/2022/10/narodne-novine-broj-9.pdf", "date": "2022-09-08", "sha256": "0309dc11c4bbaec48b837a3809fad082993ae319741b81963ae3c90dbe2ad9df",
             "dated_by": "the masthead, 'BROJ 9 LIVNO, 08. RUJNA 2022. godine'"},
    "10/22": {"url": FILES + "slike/objave/2022/10/Narodne-novine-broj-10.pdf", "date": "2022-09-13",
              "sha256": "ddda9d943a66ac7333925e6d7ddbfd6ee2c55d1de08740589cb595c2ad5aa994", "dated_by": "the masthead, 'BROJ 10 LIVNO, 13. RUJNA 2022. godine'"},
    "4/23": {"url": FILES + "slike/objave/2023/05/narodne-novine-4.pdf", "date": "2023-04-19", "sha256": "341b75d7e741fd457caa78b41e917023d5a4625a7592f19a06a7356d8c6c3feb",
             "dated_by": "the masthead, 'BROJ 4 LIVNO, 19. TRAVNJA 2023. godine'"},
    "1/24": {"url": FILES + "slike/objave/2024/01/narodne-novine-1.pdf", "date": "2024-01-23", "sha256": "ddb3988c3e488225e001a010ec33a1a17b6bb0b785af1eb99a5aa1ac1aea8698",
             "dated_by": "the masthead, 'BROJ 1 LIVNO, 23. SIJEČNJA 2024. godine'"},
}
ACTS = {
    ZPN: {"title": "Zakon o plaćama i naknadama policijskih službenika Kantona 10", "base": "8/22", "expected": 35,
          "pages": range(1, 8), "start": "ZAKON O PLAĆAMA I NAKNADAMA", "end": "Bosna i Hercegovina",
          "amendments": {"1/24": {"pages": range(6, 10), "start": "ZAKON O IZMJENAMA I DOPUNAMA",
                                  "title": "POLICIJSKIH SLUŽBENIKA KANTONA 10", "end": "Bosna i Hercegovina"}},
          "breaks": (), "lines": (), "rows": True, "divisions": (), "compounds": ()},
    ZPK: {"title": "Zakon o plaćama i naknadama korisnika Proračuna Hercegbosanske županije", "base": "8/22", "expected": 65,
          "pages": range(7, 21), "start": "ZAKON O PLAĆAMA I NAKNADAMA", "end": "Bosna i Hercegovina",
          "after": "KORISNIKA PRORAČUNA",
          # 9/22 closes with the correction, unsigned: it runs to the end of the page
          "amendments": {"9/22": {"pages": range(94, 95), "start": "ISPRAVAK", "title": "ISPRAVAK", "end": None},
                         "1/24": {"pages": range(4, 7), "start": "ZAKON O IZMJENAMA I DOPUNAMA",
                                  "title": "HERCEGBOSANSKE ŽUPANIJE", "end": "Bosna i Hercegovina"}},
          "breaks": (), "lines": (), "rows": False,
          "divisions": ("arhi-var", "Herceg-Sbosanske"), "compounds": ("Administrativno-pravno",),   # read in their sentences
          "tables": ("čl. 10", "čl. 21", "čl. 22", "čl. 23", "čl. 46", "čl. 47")},
    ZOR: {"title": "Zakon o radu", "base": "10/22", "expected": 179, "pages": range(4, 37), "start": "ZAKON",
          "end": "Bosna i Hercegovina", "after": "o radu", "amendments": {}, "dotted": True,
          "breaks": (("čl. 159", "Pored poslova inspekcijskog nadzora"),), "lines": (), "rows": False,
          "divisions": ("prekvali-ficira", "sposob-nu"), "compounds": ("mirovinsko-invalidskom",)},   # read in their sentences
    UPR: {"title": "Uredba o postupku prijema u radni odnos u javnom sektoru u Hercegbosanskoj županiji", "rank": "bylaw", "base": "4/23",
          "expected": 22, "pages": range(3, 8), "start": "UREDBU", "end": "Bosna i Hercegovina", "after": "O POSTUPKU PRIJEMA U RADNI",
          "amendments": {},
          "breaks": (("čl. 6", "(2 Rok za podnošenje"),), "lines": (), "rows": False,   # '(2' printed without its ')'
          # read in their sentences; 'poslove-' / 'putem inspektora rada' is a dash set without a space, kept as printed
          "divisions": ("pres-likama,",), "compounds": ("poslove-putem",)},
    ZDS: {"title": "Zakon o državnim službenicima i namještenicima u tijelima državne službe u Hercegbosanskoj županiji",
          "base": "1/14", "expected": 119, "pages": range(3, 32), "start": "ZAKON", "end": "Bosna i Hercegovina",
          "amendments": {"5/16": {"pages": range(1, 3), "start": "ZAKON O IZMJENI I DOPUNI",
                                  "title": "HERCEGBOSANSKOJ ŽUPANIJI", "end": "Bosna i Hercegovina"},
                         "1/22": {"pages": range(187, 189), "start": "ZAKON O IZMJENAMA ZAKONA", "title": "ŽUPANIJI",
                                  "end": "Bosna i Hercegovina"},
                         "10/22": {"pages": range(1, 3), "start": "ZAKON", "title": "Hercegbosanskoj županiji",
                                   "end": "Bosna i Hercegovina"}},
          # a paragraph with no label, set flush at the column's edge (read on the page)
          "breaks": (("čl. 56", "Državni službenik iz stavka 1. ovog članka"), ("čl. 106", "Međusobna prava")), "rows": False,
          # a line of its own inside a paragraph: the closing sentence of čl. 26 st. 6 ('ovog stavka'), the unlabelled
          # first item of čl. 58 st. 1 and the two lists with dashes of čl. 80 st. 1
          "lines": (("čl. 26", "U slučajevima iz točke a) i b)"), ("čl. 58", "troškove prijevoza na posao"),
                    ("čl. 80", "Za namještenike")),
          # read in their sentences
          "divisions": ("pristra-nosti;", "zet-kom", "re-menih", "god-ne.", "držav-noga", "neuposle-nosti,",
                        "transformira-nje,", "novinamaHerceg-bosanske", "ute-melji"),
          "compounds": ("ove-točke", "mirovinsko-invalidskog")},
}

ARTICLE = re.compile(r"^Članak (\d+)\s?\.?<?\s*(\(.*)?$")
DIVISION = re.compile(r"^(DIO|POGLAVLJE)\b|^[IVX]+(\s?-|\.) [A-ZČĆŽŠĐ]{2}")
SECTION = re.compile(r"^\d\. [A-ZČĆŽŠĐ]")   # '1. Plaća', a bold title inside a division
GRADE = re.compile(r"^([IVX]+|1)\.(\s|$)")   # čl. 21 prints its first grade '1.'
COEFFICIENT = re.compile(r"(?:^|\s)(\d[.,]\d\d)$")
LABEL = re.compile(r"^(\(\s?(\d+|l)\s?\)|\d{1,2}\.(?=\s|[A-ZČĆŽŠĐ])|[a-zčćžšđ]{1,2}\)|\d{1,2}\))")
PARAGRAPH = re.compile(r"^(\(\s?(\d+|l)\s?\)|\d{1,2}\.(?=\s|[A-ZČĆŽŠĐ]))")

# an act with "dotted" items: '(1)' opens a paragraph, '1.' and 'a.' are its list items
DOTTED = re.compile(r"^(\d{1,2}|[a-zčćžšđ])\. ?(?=[^\W\d])")
NUMBERED = re.compile(r"^\(\s?(\d+|l)\s?\)")


def fetch(number: str, folder: Path, offline: bool) -> bytes:
    issue = ISSUES[number]
    raw = usk.fetch(issue["url"], folder / "raw" / f"NN-HBZ-{number.replace('/', '-')}.pdf", offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != issue["sha256"]:
        raise SystemExit(f"{number}: SHA-256 {digest}, expected {issue['sha256']}")
    return raw


def page_lines(raw: bytes, pages: range) -> list:
    """The pages' lines, running headers (above the columns) dropped."""
    reader, writer = PdfReader(io.BytesIO(raw)), PdfWriter()
    for i in pages:
        writer.add_page(reader.pages[i])
    out = io.BytesIO()
    writer.write(out)
    return [(top, bottom, [line for line in lines if line.y < 765 and line.text.strip()])
            for top, bottom, lines in pdf_text.page_lines(out.getvalue(), skip_white=True)]


def squeeze(text: str) -> str:
    return re.sub(r"\s+", " ", text).strip()


def cut(pages: list, spec: dict, title: str) -> list:
    """The act's lines from the first line of its title to the line before its signature block."""
    lines = [line for _, _, page in pages for line in page]
    starts = [i for i, line in enumerate(lines) if squeeze(line.text) == spec["start"] and "Bold" in line.font_start
              and ("after" not in spec or squeeze(lines[i + 1].text) == spec["after"])]
    if not starts:   # 8/22 opens its next law, on its last page, with the same line: the first one is the act's
        raise SystemExit(f"{title}: title not found")
    if spec["end"] is None:
        return lines[starts[0]:]
    end = next((i for i in range(starts[0], len(lines)) if squeeze(lines[i].text) == spec["end"]), None)
    if end is None:
        raise SystemExit(f"{title}: no signature block")
    return lines[starts[0]:end]


def join(a: str, b: str, hyphens: list) -> str:
    return squeeze(usk.join(a, b, hyphens))


def parse(lines: list, act: dict) -> tuple[list[dict], list, list[str]]:
    """The articles, the line-end hyphens and the continuation lines that follow a line ending a sentence (to be read:
    a paragraph with no label of its own)."""
    articles, hyphens, suspects = [], [], []
    dio, chapter, section, open_title, current = "", "", "", None, None
    paragraph = NUMBERED if act.get("dotted") else PARAGRAPH
    for line in lines:
        text, bold = squeeze(line.text), "Bold" in line.font_start
        m = ARTICLE.match(text)
        if m and bold:
            part = " / ".join(p for p in (dio, chapter) if p)
            current = {"article": f"čl. {m.group(1)}", "part": part, "section": section, "heading": m.group(2) or "", "paragraphs": []}
            articles.append(current)
            open_title = "heading"
        elif bold and DIVISION.match(text):
            if text.startswith("DIO"):
                dio, chapter, open_title = text, "", "dio"
            else:
                chapter, open_title = text, "chapter"
            current, section = None, ""
        elif bold and open_title != "heading" and SECTION.match(text):
            section, open_title, current = text, None, None
        elif bold and open_title == "dio":
            dio = join(dio, text, hyphens)
        elif bold and open_title == "chapter":
            chapter = join(chapter, text, hyphens)
        elif bold and open_title == "heading" and not (LABEL.match(text) and current["heading"]):
            current["heading"] = join(current["heading"], text, hyphens) if current["heading"] else text
        elif current is None:
            continue   # the act's title
        else:
            open_title = None
            paragraphs = current["paragraphs"]
            if current["article"] in act.get("tables", ()) and paragraphs and len(paragraphs) == 1 and not text.startswith("(2)"):
                table_line(current, text, hyphens)
                continue
            row = act["rows"] and re.match(r"^[IVX]+ [A-ZČĆŽŠĐ].* \d,\d\d$", text)
            if act.get("dotted") and paragraphs and (follows(paragraphs[-1], text)):
                paragraphs[-1] += "\n" + text
            elif act.get("dotted") and paragraphs and NUMBERED.match(text) and paragraphs[-1].endswith(".,"):
                paragraphs.append(text)   # čl. 55 of the labour law closes st. (3) with '.,'
            elif not paragraphs or paragraph.match(text) and not mid_sentence(paragraphs[-1], text):
                paragraphs.append(text)
            elif any(text.startswith(b) for a, b in act["breaks"] if a == current["article"]):
                paragraphs.append(text)
            elif row or (LABEL.match(text) or act.get("dotted") and DOTTED.match(text)) and not mid_sentence(paragraphs[-1], text) or text.startswith("Platni") or (
                    text.startswith("- ")) or any(text.startswith(b) for a, b in act["lines"] if a == current["article"]):
                paragraphs[-1] += "\n" + text
            else:
                if re.search(r"[.;:]$", paragraphs[-1]):
                    suspects.append(f"{current['article']}: {paragraphs[-1][-40:]!r} / {text[:40]!r}")
                head, _, last = paragraphs[-1].rpartition("\n")
                paragraphs[-1] = (head + "\n" if head else "") + join(last, text, hyphens)
    for a in articles:
        for key in ("part", "section", "heading"):
            if not a[key]:
                del a[key]
    return articles, hyphens, suspects


def follows(paragraph: str, text: str) -> bool:
    """A dotted label that is the next one of the paragraph's list, also after an item that ends with ',' or 'ili'."""
    m, lines = DOTTED.match(text), paragraph.split("\n")[1:]
    labels = [d.group(1) for d in map(DOTTED.match, lines) if d]
    if not m or not labels:
        return False
    last = labels[-1]
    return m.group(1) == (str(int(last) + 1) if last.isdigit() else chr(ord(last) + 1))


def table_line(article: dict, text: str, hyphens: list) -> None:
    """A line of a pay grade table, printed cell by cell (grade, post, coefficient), added to the article's first
    paragraph: the heading row, then one line per row, "I. | post | 9,80"."""
    rows = article["paragraphs"][0].split("\n")
    done = len(rows) > 1 and COEFFICIENT.search(rows[-1]) is not None
    if len(rows) == 1:
        rows.append(text)
    elif GRADE.match(text) and (done or rows[-1].endswith("jent")):
        rows[-1] = heading_row(rows[-1]) if not done else rows[-1]
        grade, _, rest = text.partition(" ")
        rows.append(f"{grade} | {rest}" if rest else f"{grade} |")
    elif done:
        raise SystemExit(f"{article['article']}: table line {text!r} after a finished row")
    else:
        rows[-1] = rows[-1] + " " + text if rows[-1].endswith("|") else join(rows[-1], text, hyphens)
    if rows[-1].count("|") == 1:
        rows[-1] = COEFFICIENT.sub(r" | \1", rows[-1])
    article["paragraphs"][0] = "\n".join(rows)


def heading_row(text: str) -> str:
    """'Platni razred Radno mjesto Koefici-jent' with its cells separated; the hyphen is decided with the others."""
    return re.sub(r"^(Platni razred) (Radno mjesto) (?=Koefici)", r"\1 | \2 | ", text)


def mid_sentence(before: str, text: str) -> bool:
    """A label at the start of a line that continues a sentence: 'iz stavka' / '(1) ovog članka', 'članku' / '10.
    stavak 1.', '31.' / '12. u godini'."""
    if re.search(r"\b(stav(ak|ka|ku|kom|ci|aka|cima|kama)|član(ak|ka|ku|kom|ci|aka|cima)|toč(ka|ke|ki|kom|kama)|alinej\w+|od|do|i|ili|dvanaest|broj:?)$|,$", before):
        return not re.match(r"^[a-zčćžšđ]\)", text) or not before.endswith(",")
    return False


def dehyphenated(articles: list[dict], hyphens: list, words: collections.Counter, act: dict) -> tuple[list, list, list]:
    """zdk_health.dehyphenate on every text of the act, one line per text."""
    slots = [(a, key, i) for a in articles for key in ("part", "section", "heading", "paragraphs") if key in a
             for i in (range(len(a[key])) if key == "paragraphs" else (None,))]
    texts = [a[key] if i is None else a[key][i].replace("\n", "\x00") for a, key, i in slots]
    lines, divisions, compounds = zdk_health.dehyphenate(texts, hyphens, hbz.combined_words(words, hyphens), act)
    for (a, key, i), text in zip(slots, lines):
        if i is None:
            a[key] = text
        else:
            a[key][i] = text.replace("\x00", "\n")
    return articles, divisions, compounds


def check_words(lines: list, articles: list[dict], title: str) -> None:
    """Every letter and digit of the act's lines, from the first division on, is in the articles in the same order."""
    start = next(i for i, line in enumerate(lines) if DIVISION.match(squeeze(line.text)) and "Bold" in line.font_start)
    source = re.sub(r"[\W_]+", "", "".join(line.text for line in lines[start:]))
    built, part, section = "", [], ""
    for a in articles:
        now = a.get("part", "").split(" / ")
        built += "".join(p for k, p in enumerate(now) if now[:k + 1] != part[:k + 1])
        if a.get("section", "") != section or now != part:
            section = a.get("section", "")
            built += section
        part = now
        built += "Članak" + a["article"][4:] + a.get("heading", "") + "".join(a["paragraphs"])
    built = re.sub(r"[\W_]+", "", built)
    if source != built:
        k = next((i for i, (x, y) in enumerate(zip(source, built)) if x != y), min(len(source), len(built)))
        raise SystemExit(f"{title}: text differs from the pages at {source[k - 40:k + 40]!r} / {built[k - 40:k + 40]!r}")


def amending_text(raw: bytes, spec: dict, number: str) -> tuple[str, list, list]:
    """An amending law's text from the line after its title to its signature, as one line without divisions."""
    pages = page_lines(raw, spec["pages"])
    if number == "10/22":   # the issue prints the act's title in two faces and three laws on the page
        lines = [line for _, _, page in pages for line in page]
        k = next(i for i, line in enumerate(lines) if squeeze(line.text).startswith("o dopuni Zakona o državnim"))
        end = next(i for i in range(k, len(lines)) if squeeze(lines[i].text) == spec["end"])
        lines = lines[k:end]
    else:
        lines = cut(pages, spec, number)
    k = next(i for i, line in enumerate(lines) if squeeze(line.text) == spec["title"])
    text, hyphens = "", []
    for line in lines[k + 1:]:
        text = join(text, squeeze(line.text), hyphens) if text else squeeze(line.text)
    words = hbz.combined_words(zdk_health.inline_words(pages), hyphens)
    out, divisions, compounds = zdk_health.dehyphenate([text], hyphens, words,
                                                       {"title": number, "divisions": spec.get("divisions", ())})
    return out[0], divisions, compounds


def articles_of(slug: str, offline: bool, dump: bool) -> tuple[list[dict], dict]:
    act, folder = ACTS[slug], ROOT / "corpus" / JURISDICTION / slug
    pages = page_lines(fetch(act["base"], folder, offline), act["pages"])
    lines = cut(pages, act, act["title"])
    articles, hyphens, suspects = parse(lines, act)
    check_words(lines, articles, act["title"])
    articles, divisions, compounds = dehyphenated(articles, hyphens, zdk_health.inline_words(pages), act)
    if [a["article"] for a in articles] != [f"čl. {n}" for n in range(1, act["expected"] + 1)]:
        raise SystemExit(f"{act['title']}: articles {[a['article'] for a in articles]}")
    if dump:
        for a in articles:
            print(f"\n## {a['article']} | {a.get('part', '')} | {a.get('heading', '')}")
            print("\n".join("¶ " + p for p in a["paragraphs"]))
        print("\n".join(["", "SUSPECTS"] + suspects), file=sys.stderr)
        return articles, {}
    if not act["amendments"]:
        return articles, {"divisions": divisions, "compounds": compounds, "edits": 0}
    texts, read = {}, []
    for number, spec in act["amendments"].items():
        texts[number], joined, kept = amending_text(fetch(number, folder, offline), spec, number)
        read.append(f"{number}: divided words joined {len(joined)}, compounds kept {', '.join(kept) or 'none'}")
    edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{slug}.json").read_text(encoding="utf8"))
    usk.check_inserted(edits, texts)
    log = amend.apply(articles, edits)
    return articles, {"divisions": divisions, "compounds": compounds, "read": read, "log": log, "edits": len(edits)}


def build(slug: str, offline: bool, dump: bool) -> None:
    act, folder = ACTS[slug], ROOT / "corpus" / JURISDICTION / slug
    articles, report = articles_of(slug, offline, dump)
    if dump:
        return
    numbers = [act["base"], *act["amendments"]]
    base = ISSUES[act["base"]]
    files = "; ".join(f"{n}: {ISSUES[n]['url']} (SHA-256 {ISSUES[n]['sha256'][:12]}…)" for n in numbers)
    meta = {
        "title": act["title"],
        "jurisdiction": JURISDICTION,
        "rank": act.get("rank", "law"),
        "gazette": f"{GAZETTE_NAME} " + ", ".join(numbers),
        "published": {"issue": act["base"], "date": base["date"], "source": f"{ARCHIVE} ({base['dated_by']})"},
        "source_urls": [ISSUES[n]["url"] for n in numbers],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": NOTES[slug] + [
            f"Source: whole issues in the Government's gazette archive ({ARCHIVE}), all with a text layer: {files}.",
            "Text as extracted (scripts/corpus/hbz_employment.py): a line that opens with a printed label starts a "
            "paragraph or list item, every other line continues the one before; every letter and digit was compared with "
            "the pages. Hyphens at line ends: " + f"{len(report['divisions'])} divided words joined, compounds kept: "
            + (", ".join(report["compounds"]) or "none") + "." + (
                " The amending laws' texts, read the same way before the inserted words were checked against them: "
                + "; ".join(report["read"]) + "." if act["amendments"] else ""),
            *([f"Edits applied ({report['edits']}): " + "; ".join(report["log"]) + "."] if act["amendments"] else []),
        ],
    }
    folder.mkdir(parents=True, exist_ok=True)
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    path = folder / "meta.json"
    if path.exists():
        previous = json.loads(path.read_text(encoding="utf8"))
        for key in ("norms_partial", "validity"):
            if key in previous:
                meta[key] = previous[key]
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {count_articles(articles)} articles; {report['edits']} edits")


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
