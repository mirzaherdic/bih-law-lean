#!/usr/bin/env python3
"""Downloads one act by URL and splits it into articles (corpus/README.md).

  fetch_act.py URL --jurisdiction state --slug zakon-o-... --title "Zakon o ..." \
      --gazette "Službeni glasnik BiH 61/23" [--rank law] [--consolidated] [--force]

Writes, under corpus/<jurisdiction>/<slug>/:
  raw/<file>        the downloaded original (git-ignored)
  meta.json         title, jurisdiction, rank, gazette, source URL, fetched_at, consolidated, notes
  articles.jsonl    one {"article": "čl. 12", "part": "DIO …", "section": "1. …", "heading": "(…)",
                    "paragraphs": ["(1) …"]} per line

Formats: HTML (e.g. sluzbenilist.ba /page/akt/…, fbihvlada.gov.ba law pages), DOCX and legacy
Word .doc (e.g. narodnaskupstinars.net, also inside a .zip; see doc_text.py) and PDF with a text
layer (e.g. parlament.ba, ustavnisud.ba, cantonal gazettes; see pdf_text.py: running headers,
footers, page numbers and footnotes are dropped, hyphenation at line ends undone). Scanned PDFs
are refused (no OCR).

Above each article the splitter records the enclosing division titles as "part" (outermost first,
joined by " / ": "PRVI DIO - OPĆE ODREDBE / I - OSNOVNA NAČELA") and a numbered title over one or
more articles as "section" ("4. Načelo zakonitosti", or "4. … / a) …" for a lettered sub-title).

The text is kept as published; only whitespace is normalised. The splitter refuses acts whose
article numbers are not 1, 2, 3, … in order (e.g. an amending law that quotes new articles),
unless --allow-irregular is given; check such acts by hand.

Constitutions (scripts/corpus/constitutions.py has the commands used): a preamble (--preamble) becomes
the entry "preambula"; annexes ("Aneks I") and amendments printed after the articles ("AMANDMAN I.")
become entries of their own; Roman article numbers give ids "čl. IV"; --qualified-numbers gives
"čl. IV.B.7" for articles numbered anew per chapter and section (FBiH); --numbered-paragraphs,
--line-paragraphs and --title-below fit other paragraph layouts. National Assembly of RS adopted texts (MH-240):
--word-numbering writes Word's automatic paragraph and item numbers ("(1)", "1)") into a DOCX's text, and
--title-above reads the line(s) above "Član N." as the article's title. Extraction artefacts are corrected
with --from, --drop, --replace, --line-start, --join and --translate, and every correction is written to meta.json notes.

Python 3 standard library, plus the vendored pypdf wheel for PDF (requirements.txt).
`--file PATH` splits an already downloaded original instead.
"""
import argparse
import datetime as dt
import html
import io
import json
import re
import sys
import urllib.parse
import urllib.request
import zipfile
from html.parser import HTMLParser
from pathlib import Path
from xml.etree import ElementTree

ROOT = Path(__file__).resolve().parents[2]
USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64) bih-law-corpus (+https://github.com/Mirza-Herdic/bih-law)"
JURISDICTION = re.compile(r"^(state|fbih|rs|brcko|canton-[a-z-]+)$")
SLUG = re.compile(r"^[a-z0-9]+(-[a-z0-9]+)*$")

# "Član 12.", "Članak 12.", "Члан 12.", "Član 12a.", "Član 12. (Naslov)" on a line of its own; the BiH
# Constitution numbers its articles in Roman numerals ("Član IV").
# Unofficial consolidations (e.g. Brčko District) put amended articles in quotation marks: „Član 1
ARTICLE = re.compile(r"^([„“\"]?)(Član|Članak|Члан|ČLAN|ČLANAK|ЧЛАН)\s+(\d+|[IVXLC]+)\s*([a-zа-я]?)\s*\.?\s*(\(.*\))?$")
# The title on the heading's own line, without a full stop after the number (Brčko Statute): "Član 1 Osnovni principi".
ARTICLE_INLINE = re.compile(r"^()(Član|Članak|Члан)\s+(\d+)([a-zа-я]?)\s+([A-ZČĆŽŠĐА-ЯЂЈЉЊЋЏ][^.;:]*)$")
# Annexes and amendments printed after the last article: "Aneks I", "A N E K S U S T A V A …", "AMANDMAN I."
ANNEX = re.compile(r"^(?:(?:Aneks|ANEKS|Анекс|АНЕКС)\s+([IVX]+)\.?|A N E K S\b.*)$")
AMENDMENT = re.compile(r"^(?:AMANDMAN|Amandman|АМАНДМАН|Амандман)\s+([IVXLC]+)\.?$")
PARAGRAPH = re.compile(r"^\((\d+)\)\s*")
# Paragraphs numbered "1.", "2." (BiH Constitution, "član IV, stav 4"), with --numbered-paragraphs and in annexes.
NUMBERED_PARAGRAPH = re.compile(r"^\d{1,2}\.\s*[A-ZČĆŽŠĐА-ЯЂЈЉЊЋЏ„“\"]")
# List items that stay in their paragraph with --line-paragraphs: "1. odlučuje …", "1) …", "a) …", "- …", "(I) …".
LIST_ITEM = re.compile(r"^(\d{1,2}\.\s*[a-zа-шčćžšđђјљњћџ]|\d{1,2}\)\s|[a-zа-шђјљњћџ]\)\s|[-–•▪]\s|\([IVX]+\)\s)")
# A list item ("c. …", "c) …", "1) …"): never part of an article title printed above its heading (titles_above).
TITLE_STOP_ITEM = re.compile(r"^([a-zа-шčćžšđђјљњћџ][.)]|\d{1,2}\))\s")
# Signature block after the last article: "Broj 01,02-02-1-1031/23", "PSBiH broj 123/23", "PSBiH, broj 327/09", "Број: …".
SIGNATURE = re.compile(r"^(PSBiH,?\s+[Bb]roj|Broj|Број|Br\.)\s*:?\s*\S*\d")
# --qualified-numbers (FBiH Constitution): articles are numbered anew in each chapter ("I.", "II .", "VII") and
# lettered section ("A. OPĆE ODREDBE", "VI.A. GRADSKE VLASTI"), and cited as "član IV.B.7".
QUALIFIER_CHAPTER = re.compile(r"^([IVXL]+)\s*\.?\s+\S")
QUALIFIER_LETTER = re.compile(r"^(?:([IVXL]+)\s*\.\s*)?([A-D])\.\s+\S")
# A lettered section with its own chapter number and no articles, only text ("VI.A. GRADSKE VLASTI").
QUALIFIED_SECTION = re.compile(r"^([IVXL]+)\s*\.\s*([A-D])\.\s+\S")
# Part, chapter and section titles between articles.
# "Odjelјak" with the Cyrillic "ј" (U+0458): the FBiH Zakon o bankama 27/17 on the Government's register (MH-117).
DIVISION = re.compile(r"^(DIO|GLAVA|POGLAVLJE|ODJELJAK|ДИО|ГЛАВА|ПОГЛАВЉЕ|ОДЈЕЉАК|Dio|Glava|Poglavlje|Odjel[jј]ak|Глава"
                      r"|Поглавље|Одјељак)\b"
                      # "Prvi dio: Opće odredbe" (FBiH Pravilnik o postupanju u zemljišnoknjižnim stvarima 5/03, MH-419)
                      r"|^(Prvi|Drugi|Treći|Četvrti|Peti|Šesti|Sedmi|Osmi|Deveti|Deseti) dio: ")
# Levels of division titles, outermost first: parts ("PRVI DIO", "DIO PRVI", "ПРВИ ДЕО"),
# chapters ("GLAVA II", "II - UPRAVNI POSTUPAK", "I. OSNOVNA NAČELA", "II LjUDSKA PRAVA") and sections ("ODJELJAK A").
PART = re.compile(r"\b(DIO|DEO|DIJEL|ДИО|ДЕО|Dio|Deo)\b")
CHAPTER = re.compile(r"^(GLAVA|POGLAVLJE|ГЛАВА|ПОГЛАВЉЕ|Glava|Poglavlje|Глава|Поглавље|Г л а в а|G l a v a)\b"
                     r"|^(?![CL][.)]\s)[IVXLC]+\s*(\.(?!\s*\d)|\s-|\s–|$|\s+[A-ZČĆŽŠĐ][A-ZČĆŽŠĐj]|\s+[A-ZČĆŽŠĐ] [A-ZČĆŽŠĐ] [A-ZČĆŽŠĐ])")
# (not "VII.4. (2).", a wrapped reference; "VII M E Đ U N A R O D N I O D N O S I" is spaced out)
SECTION_DIVISION = re.compile(r"^(ODJELJAK|ОДЈЕЉАК|Odjel[jј]ak)\b")
# Numbered titles over one or more articles, as in the administrative procedure laws: "4. Načelo zakonitosti".
NUMBERED_TITLE = re.compile(r"^\d{1,2}[a-zа-я]?\.\s+[A-ZČĆŽŠĐА-ЯЂЈЉЊЋЏ][^.;:!?]*$")
# Lettered titles inside a numbered one: "a) Izvršenje preko drugih osoba".
LETTER_TITLE = re.compile(r"^[a-zа-ш]\)\s+[A-ZČĆŽŠĐА-ЯЂЈЉЊЋЏ][^.;:!?]*$")
# Numbered titles inside a numbered one, only with numbered_subtitles: "1) Prava radnika" under "4. Osnovna prava i
# obaveze", "2.1 Razlozi za otkaz ugovora o radu" under "2. Otkaz ugovora o radu od strane poslodavca" (RS Zakon o
# radu, MH-256), also with a space inside the number ("2. 1. Vanjski provoz - opće odredbe", state customs policy law,
# MH-2227); off by default, as list items look the same.
NUMBER_TITLE = re.compile(r"^(?:\d{1,2}\)|\d{1,2}\.\s?\d{1,2}\.?)\s+[A-ZČĆŽŠĐА-ЯЂЈЉЊЋЏ][^.;:!?,]*$")
# Lettered chapter subdivisions written in capitals: "A. OPĆA NAČELA", "B) DOKAZIVANJE".
LETTER_DIVISION = re.compile(r"^[A-ZА-Я][.)]\s")
# The same in sentence case, only with lettered_titles: "A. Dohodak od nesamostalne djelatnosti" (FBiH Zakon o porezu na
# dohodak, MH-288); off by default, as a line "A. Nešto" can also be an item.
LETTER_SUBTITLE = re.compile(r"^[A-ZА-Я]\.\s+[A-ZČĆŽŠĐА-ЯЂЈЉЊЋЏ][^.;:!?]*$")
# An unnumbered title that amendments put over an inserted article: one short line, no full stop.
INSERTED_TITLE = re.compile(r"^[A-ZČĆŽŠĐА-ЯЂЈЉЊЋЏ][^.;:!?()]{2,60}$")
# parlament.ba consolidated texts quote the final articles of each amending law after "***" (or "*", MH-67).
AMENDMENT_TAIL = re.compile(r"^[„“\"]*Službeni glasnik BiH[“\"]*\s*,?\s*(broj|br\.)\s*\d+/\d+")
# Site furniture that follows the act text.
END_MARKERS = ["Pretplatnici imaju dodatne pogodnosti"]
BLOCK_TAGS = {"p", "div", "br", "tr", "li", "h1", "h2", "h3", "h4", "h5", "h6", "table", "section", "article"}
SKIP_TAGS = {"script", "style", "head", "nav", "footer", "noscript"}


class TextExtractor(HTMLParser):
    """HTML to text, one line per block element; script, style and navigation dropped."""

    def __init__(self) -> None:
        super().__init__(convert_charrefs=True)
        self.parts: list[str] = []
        self.skip = 0

    def handle_starttag(self, tag, attrs):
        if tag in SKIP_TAGS:
            self.skip += 1
        elif tag in BLOCK_TAGS:
            self.parts.append("\n")

    def handle_startendtag(self, tag, attrs):
        if tag in BLOCK_TAGS:
            self.parts.append("\n")

    def handle_endtag(self, tag):
        if tag in SKIP_TAGS:
            self.skip = max(0, self.skip - 1)
        elif tag in BLOCK_TAGS:
            self.parts.append("\n")

    def handle_data(self, data):
        if not self.skip:
            self.parts.append(data)


def html_lines(raw: bytes) -> list[str]:
    text = raw.decode("utf-8", errors="replace")
    extractor = TextExtractor()
    extractor.feed(text)
    return normalise("".join(extractor.parts))


W = "{http://schemas.openxmlformats.org/wordprocessingml/2006/main}"


def roman_numeral(n: int) -> str:
    out = ""
    for value, letters in ((1000, "m"), (900, "cm"), (500, "d"), (400, "cd"), (100, "c"), (90, "xc"), (50, "l"),
                           (40, "xl"), (10, "x"), (9, "ix"), (5, "v"), (4, "iv"), (1, "i")):
        while n >= value:
            out, n = out + letters, n - value
    return out


def number_text(n: int, fmt: str) -> str:
    if fmt == "lowerLetter":
        return chr(ord("a") + (n - 1) % 26) * ((n - 1) // 26 + 1)
    if fmt == "upperLetter":
        return number_text(n, "lowerLetter").upper()
    if fmt == "lowerRoman":
        return roman_numeral(n)
    if fmt == "upperRoman":
        return roman_numeral(n).upper()
    if fmt in ("none", "bullet"):
        return ""
    return str(n)


class WordNumbering:
    """Word's automatic list numbering (word/numbering.xml), which is not part of document.xml's text: the
    Assembly of RS writes the paragraph numbers "(1)" and item numbers "1)" of some laws this way (MH-240).

    Counters belong to the abstract numbering, so lists that share one continue each other's numbers, unless a
    list (w:num) restarts a level with w:startOverride, which takes effect where that list is first used. Using
    a level restarts the levels below it. Only numbering set on the paragraph itself (w:numPr) is rendered; this
    is how the sources seen so far apply it."""

    def __init__(self, xml: bytes | None) -> None:
        self.levels: dict[str, dict[int, tuple[int, str, str]]] = {}   # abstract id -> level -> (start, fmt, text)
        self.lists: dict[str, tuple[str, dict[int, int]]] = {}        # numId -> (abstract id, start overrides)
        self.counters: dict[str, dict[int, int]] = {}
        self.used: set[str] = set()
        if not xml:
            return
        root = ElementTree.fromstring(xml)
        for a in root.iter(f"{W}abstractNum"):
            levels = {}
            for lvl in a.iter(f"{W}lvl"):
                start, fmt, text = lvl.find(f"{W}start"), lvl.find(f"{W}numFmt"), lvl.find(f"{W}lvlText")
                levels[int(lvl.get(f"{W}ilvl"))] = (
                    int(start.get(f"{W}val")) if start is not None else 0,
                    fmt.get(f"{W}val") if fmt is not None else "decimal",
                    text.get(f"{W}val") if text is not None else "")
            self.levels[a.get(f"{W}abstractNumId")] = levels
        for num in root.iter(f"{W}num"):
            overrides = {}
            for o in num.iter(f"{W}lvlOverride"):
                start = o.find(f"{W}startOverride")
                if start is not None:
                    overrides[int(o.get(f"{W}ilvl"))] = int(start.get(f"{W}val"))
            self.lists[num.get(f"{W}numId")] = (num.find(f"{W}abstractNumId").get(f"{W}val"), overrides)

    def label(self, paragraph) -> str:
        """The number Word shows before this paragraph, e.g. "(2)" or "3)"; "" for an unnumbered paragraph."""
        props = paragraph.find(f"{W}pPr/{W}numPr")
        if props is None or props.find(f"{W}numId") is None:
            return ""
        num_id = props.find(f"{W}numId").get(f"{W}val")
        ilvl_node = props.find(f"{W}ilvl")
        ilvl = int(ilvl_node.get(f"{W}val")) if ilvl_node is not None else 0
        if num_id not in self.lists:   # numId 0: numbering removed
            return ""
        abstract, overrides = self.lists[num_id]
        levels = self.levels.get(abstract, {})
        counters = self.counters.setdefault(abstract, {})
        if num_id not in self.used:
            self.used.add(num_id)
            for level, start in overrides.items():
                counters[level] = start - 1
        if ilvl not in levels:
            return ""
        counters[ilvl] = counters.get(ilvl, levels[ilvl][0] - 1) + 1
        for deeper in [k for k in counters if k > ilvl]:
            counters[deeper] = levels.get(deeper, (1, "", ""))[0] - 1
        text = levels[ilvl][2]
        for level, (start, fmt, _) in levels.items():
            if f"%{level + 1}" in text:
                text = text.replace(f"%{level + 1}", number_text(counters.get(level, start), fmt))
        return text


def docx_lines(raw: bytes, word_numbering: bool = False) -> list[str]:
    """One line per Word paragraph. word_numbering puts Word's automatic numbers ("(1)", "1)") before the
    paragraphs that have them (WordNumbering)."""
    with zipfile.ZipFile(io.BytesIO(raw)) as z:
        root = ElementTree.fromstring(z.read("word/document.xml"))
        numbering = WordNumbering(z.read("word/numbering.xml") if "word/numbering.xml" in z.namelist() else None)
    lines = []
    for p in root.iter(f"{W}p"):
        label = numbering.label(p) if word_numbering else ""
        chunks = [label + " "] if label else []
        for node in p.iter():
            if node.tag == f"{W}t":
                chunks.append(node.text or "")
            elif node.tag == f"{W}tab":
                chunks.append(" ")
            elif node.tag in (f"{W}br", f"{W}cr"):
                chunks.append("\n")
        lines.append("".join(chunks))
    return normalise("\n".join(lines))


def normalise(text: str) -> list[str]:
    """Whitespace only: tabs and non-breaking spaces to spaces, runs collapsed, blank lines dropped."""
    text = html.unescape(text).replace("\u00a0", " ").replace("\t", " ").replace("\r", "\n")
    out = []
    for line in text.split("\n"):
        line = re.sub(r"[ \u2000-\u200b]+", " ", line).strip()
        if line:
            out.append(line)
    return out


def lines_of(raw: bytes, name: str, content_type: str, word_numbering: bool = False) -> list[str]:
    lower = name.lower()
    if raw[:5] == b"%PDF-" or lower.endswith(".pdf"):
        from pdf_text import pdf_lines  # noqa: PLC0415 (loads the vendored pypdf only when needed)
        return normalise("\n".join(pdf_lines(raw, ARTICLE)))
    if raw[:2] == b"PK":
        with zipfile.ZipFile(io.BytesIO(raw)) as z:
            names = z.namelist()
            if "word/document.xml" in names:
                return docx_lines(raw, word_numbering)
            docs = [n for n in names if n.lower().endswith((".docx", ".doc"))]
            if len(docs) != 1:
                raise SystemExit(f"zip archive must hold exactly one .docx or .doc, found {names}")
            return lines_of(z.read(docs[0]), docs[0], "", word_numbering)
    if raw[:8] == b"\xd0\xcf\x11\xe0\xa1\xb1\x1a\xe1":
        from doc_text import doc_text  # noqa: PLC0415
        return normalise(doc_text(raw))
    if "html" in content_type or lower.endswith((".html", ".htm")) or raw.lstrip()[:1] == b"<":
        return html_lines(raw)
    raise SystemExit(f"unknown format for {name} ({content_type})")


def heading_of(line: str):
    """(quoted, number, suffix, heading) of an article heading line, or None."""
    m = ARTICLE.match(line) or ARTICLE_INLINE.match(line)
    if not m:
        return None
    return bool(m.group(1)), m.group(3), m.group(4), m.group(5) or ""


def entry_of(line: str):
    """The id of an annex or amendment heading ("Aneks I", "Aneks", "Amandman I"), or None."""
    m = ANNEX.match(line)
    if m:
        return "Aneks" + (f" {m.group(1)}" if m.group(1) else "")
    m = AMENDMENT.match(line)
    if m:
        return f"Amandman {m.group(1)}"
    return None


def roman(text: str) -> int:
    values = {"I": 1, "V": 5, "X": 10, "L": 50, "C": 100}
    total = 0
    for i, c in enumerate(text):
        v = values[c]
        total += -v if i + 1 < len(text) and values[text[i + 1]] > v else v
    return total


def split_preamble(lines: list[str], start: str) -> tuple[list[str], list[str]]:
    """Takes the preamble out of the lines: from the first line starting with `start` to the next title or
    article heading. A line that does not start with a capital letter continues the previous paragraph."""
    for i, line in enumerate(lines):
        if line.startswith(start):
            break
    else:
        raise SystemExit(f"preamble start {start!r} not found")
    end = i
    while end < len(lines) and not (end > i and (heading_of(lines[end]) or is_title(lines[end]))):
        end += 1
    paragraphs: list[str] = []
    for line in lines[i:end]:
        if paragraphs and not re.match(r"[A-ZČĆŽŠĐА-ЯЂЈЉЊЋЏ„“\"]", line):
            paragraphs[-1] += "\n" + line
        else:
            paragraphs.append(line)
    return lines[:i] + lines[end:], paragraphs


def split_articles(lines: list[str], allow_irregular: bool = False, numbered_paragraphs: bool = False,
                   title_below: bool = False, qualified: bool = False, preamble_start: str = "",
                   line_paragraphs: bool = False, title_above: bool = False,
                   numbered_subtitles: bool = False, lettered_titles: bool = False,
                   list_item: "re.Pattern | None" = None) -> list[dict]:
    """Splits an act's lines into articles (and preamble, annexes, amendments; corpus/README.md).

    numbered_paragraphs: paragraphs are numbered "1.", "2." instead of "(1)"; such lines are not section titles.
    title_below: the line under each article heading is the article's title (BiH Constitution).
    qualified: articles are numbered anew per chapter and lettered section; ids become "čl. IV.B.7".
    line_paragraphs: paragraphs are not numbered; each line that is not a list item starts one (RS Constitution).
    title_above: each article's title is printed on the line(s) right above its heading (titles_above).
    preamble_start: the opening words of the preamble, which becomes the entry "preambula".
    numbered_subtitles: a line "1) Prava radnika" or "2.1 Razlozi …" (capital, no punctuation) between articles is a
    sub-title of the numbered section title, recorded like a lettered one ("4. … / 1) …").
    lettered_titles: a line "A. Dohodak od …" (capital letter and full stop, then a title in sentence case) between
    articles is a lettered division title, like "A. OPĆA NAČELA".
    list_item: with line_paragraphs, further lines that are list items and stay in their paragraph (items "a. …",
    "4.1. …" and "2. Preventivni …" of the FBiH Odluka o utvrđivanju osnovnog paketa zdravstvenih prava, MH-400).
    """
    for marker in END_MARKERS:
        for i, line in enumerate(lines):
            if line.startswith(marker):
                lines = lines[:i]
                break
    for i, line in enumerate(lines):
        stars = line.startswith("*") and line.lstrip("*").strip()
        if ((line and not line.strip("*") and i + 1 < len(lines) and AMENDMENT_TAIL.match(lines[i + 1]))
                or (stars and AMENDMENT_TAIL.match(stars))):   # '*** "Službeni glasnik BiH", broj 35/05' (MH-73)
            lines = lines[:i]
            break
    preamble: list[str] = []
    if preamble_start:
        lines, preamble = split_preamble(lines, preamble_start)
    above: dict[int, str] = {}
    if title_above:
        lines, above = titles_above(lines, numbered_subtitles)
    starts = [i for i, line in enumerate(lines) if heading_of(line) or entry_of(line)
              or (qualified and opens_section_text(lines, i))]
    if not any(heading_of(lines[i]) for i in starts):
        raise SystemExit("no article headings (Član/Članak/Члан N.) found")
    articles = [{"article": "preambula", "paragraphs": preamble}] if preamble else []
    titles = Titles(numbered_paragraphs, qualified, numbered_subtitles)
    before = trailing_titles(lines[:starts[0]], numbered_paragraphs, numbered_subtitles, lettered_titles)[1]
    while before and not is_marked_title(before[0]):
        before = before[1:]   # the act's own title in capitals, not a division
    titles.add(before)
    carried = ""   # a title for the next article found at the end of this one
    in_annexes = False
    for k, start in enumerate(starts):
        end = starts[k + 1] if k + 1 < len(starts) else len(lines)
        found = heading_of(lines[start])
        entry = None if found else entry_of(lines[start])
        in_annexes = in_annexes or bool(entry)
        body = lines[start + 1:end]
        if found:
            quoted, number, suffix, heading = found
            number += suffix
            heading = heading or carried or above.get(start, "")
        else:
            quoted, number, heading = False, "", ""
        carried = ""
        if not found and not entry:   # text under a chapter or section title, outside articles ("VI.A. GRADSKE VLASTI")
            leading = [lines[start]]
            while body and is_section_title(body[0]):
                leading.append(body.pop(0))
            titles.add(leading)
        elif entry and not title_below:
            while body and is_division(body[0]) and not NUMBERED_PARAGRAPH.match(body[0]):
                heading = (heading + " " + body.pop(0)).strip()   # "INSTRUMENTI … / KOJI IMAJU …" in capitals
        if title_below and not heading and len(body) > 1 and not starts_paragraph(body[0], True):
            heading, body = body[0], body[1:]
        if (not heading and len(trailing_titles(body, numbered_paragraphs)[0]) > 1 and body[0].startswith("(")
                and body[0].endswith(")") and not PARAGRAPH.match(body[0])):   # not "(brisan Amandmanom C)" alone
            heading, body = body[0], body[1:]
        if (found and not numbered_paragraphs and len(body) > 1 and NUMBERED_TITLE.match(body[0])
                and not is_division(body[0])):
            titles.section = body[0]   # an inserted article that carries its own title below the heading
            body = body[1:]
        if k + 1 == len(starts):
            for i, line in enumerate(body):
                if SIGNATURE.match(line):
                    body = body[:i]
                    break
        following: list[str] = []
        if not in_annexes:
            body, following = trailing_titles(body, numbered_paragraphs, numbered_subtitles, lettered_titles)
        following_number = heading_of(lines[starts[k + 1]]) if k + 1 < len(starts) else None
        if (found and not following and following_number and following_number[2] and len(body) > 1
                and INSERTED_TITLE.match(body[-1]) and re.search(r"[.;:]$", body[-2])):
            carried = body.pop()   # unnumbered title of an inserted article ("Pripremni postupak" over čl. 131a)
        if quoted and body and body[-1][-1:] in "“”\"":
            body[-1] = body[-1][:-1].rstrip()
        paragraphs: list[str] = []
        for line in body:
            if paragraphs and number_carried_over(paragraphs[-1], line):
                paragraphs[-1] += "\n" + line
            elif (starts_paragraph(line, numbered_paragraphs or bool(entry)) or not paragraphs
                    or (line_paragraphs and not LIST_ITEM.match(line)
                        and not (list_item and list_item.match(line)))):
                paragraphs.append(line)
            else:
                paragraphs[-1] += "\n" + line
        if entry:
            article = {"article": entry}
        else:
            article = {"article": "čl. " + ".".join(filter(None, [titles.qualifier() if qualified else "", number]))}
            if titles.part():
                article["part"] = titles.part()
            if titles.section:
                article["section"] = titles.section
        if heading:
            article["heading"] = heading
        article["paragraphs"] = paragraphs
        articles.append(article)
        titles.add(following)
    problems = check_sequence(articles)
    if problems and not allow_irregular:
        raise SystemExit("irregular article sequence (use --allow-irregular after checking by hand):\n  " + "\n  ".join(problems))
    for problem in problems:
        print(f"warning: {problem}", file=sys.stderr)
    return articles


def titles_above(lines: list[str], numbered_subtitles: bool = False) -> tuple[list[str], dict[int, str]]:
    """For acts that print each article's title above its heading ("Predmet zakona" / "Član 1."; National Assembly
    of RS, MH-240): the lines right above an article heading, back to a line that ends a sentence or list item
    (".", ":", ";", ","), a division title (GLAVA …, capitals), another heading or a list item ("c. obraćanje …",
    the last item of the article above printed without a full stop, FBiH Zakon o radu čl. 98, MH-277) or a table row
    (cells joined by " | ", the last row of a table that ends the article above, MH-323), are the
    article's title, joined by spaces when it is wrapped over two lines. Returns the lines without them and, by the
    index of each article heading in those lines, its title. With numbered_subtitles, a numbered sub-title ("2.1.
    Utvrđivanje …", NUMBER_TITLE) also ends the search (RS Zakon o obaveznom zdravstvenom osiguranju, MH-341)."""
    out: list[str] = []
    above: dict[int, str] = {}
    for line in lines:
        if heading_of(line):
            j = len(out)
            while (j > 0 and not re.search(r"[.:;,]$", out[j - 1]) and not is_title(out[j - 1])
                   and not heading_of(out[j - 1]) and not PARAGRAPH.match(out[j - 1])
                   and not TITLE_STOP_ITEM.match(out[j - 1]) and " | " not in out[j - 1]
                   and not (numbered_subtitles and NUMBER_TITLE.match(out[j - 1]))):
                j -= 1
            if j < len(out):
                title = " ".join(out[j:])
                del out[j:]
                above[len(out)] = title
        out.append(line)
    return out, above


def is_section_title(line: str) -> bool:
    return is_title(line) or bool(QUALIFIED_SECTION.match(line))


def opens_section_text(lines: list[str], i: int) -> bool:
    """With --qualified-numbers: whether line i is the first of a run of titles naming a chapter or a lettered
    section ("IV. S T R U K T U R A …", "A. ZAKONODAVSTVO", "VI.A. GRADSKE VLASTI") that is followed by text
    before the next article heading; that text becomes the entry "čl. IV.A"."""
    line = lines[i]
    if not (QUALIFIED_SECTION.match(line) or (is_division(line) and (QUALIFIER_CHAPTER.match(line)
                                                                     or QUALIFIER_LETTER.match(line)))):
        return False
    if i > 0 and is_section_title(lines[i - 1]):
        return False
    j = i + 1
    while j < len(lines) and is_section_title(lines[j]):
        j += 1
    return j < len(lines) and not heading_of(lines[j]) and not entry_of(lines[j])


def number_carried_over(previous: str, line: str) -> bool:
    """A line "(30) dana …" after a paragraph ending mid-sentence ("… u roku od trideset") continues it: the
    figure in brackets repeats the number written out, it does not number a paragraph (Brčko ZUP čl. 203, 228, 250)."""
    match = PARAGRAPH.match(line)
    last = PARAGRAPH.match(previous)
    return bool(match and last and int(match[1]) != int(last[1]) + 1 and not re.search(r"[.:;!?“”\"]$", previous))


def starts_paragraph(line: str, numbered: bool) -> bool:
    return bool(PARAGRAPH.match(line) or (numbered and NUMBERED_PARAGRAPH.match(line)))


MARKER_WORDS = {"DIO", "DEO", "DIJEL", "ДИО", "ДЕО", "Dio", "Deo", "GLAVA", "Glava", "ГЛАВА", "Глава", "POGLAVLJE",
                "Poglavlje", "ПОГЛАВЉЕ", "Поглавље", "ODJELJAK", "Odjeljak", "Odjelјak", "ОДЈЕЉАК", "PRVI", "DRUGI", "TREĆI", "ČETVRTI",
                "PETI", "ŠESTI", "SEDMI", "OSMI", "DEVETI", "DESETI", "ПРВИ", "ДРУГИ", "ТРЕЋИ", "ЧЕТВРТИ", "ПЕТИ",
                "ШЕСТИ", "СЕДМИ", "ОСМИ", "ДЕВЕТИ", "ДЕСЕТИ", "-", "–"}


class Titles:
    """The division titles and the numbered section title in force at the current article."""

    def __init__(self, numbered_paragraphs: bool = False, qualified: bool = False,
                 numbered_subtitles: bool = False) -> None:
        self.levels = ["", "", ""]   # part, chapter, section division
        self.section = ""
        self.numbered_paragraphs = numbered_paragraphs
        self.numbered_subtitles = numbered_subtitles
        self.qualified = qualified
        self.chapter = ""   # for --qualified-numbers: "IV"
        self.letter = ""    # "B"

    def part(self) -> str:
        return " / ".join(t for t in self.levels if t)

    def qualifier(self) -> str:
        return ".".join(filter(None, [self.chapter, self.letter]))

    def qualify(self, title: str) -> None:
        """Follows the chapter number and section letter of a title line (for --qualified-numbers)."""
        if not self.qualified:
            return
        m = QUALIFIER_LETTER.match(title)
        if m:
            if m.group(1) and self.chapter and m.group(1) != self.chapter:
                print(f"warning: section title {title!r} names chapter {m.group(1)} inside chapter {self.chapter}; "
                      f"kept {self.chapter}", file=sys.stderr)
            self.letter = m.group(2)
            return
        m = QUALIFIER_CHAPTER.match(title)
        if m and (not self.chapter or roman(m.group(1)) > roman(self.chapter)):
            self.chapter, self.letter = m.group(1), ""

    def add(self, titles: list[str]) -> None:
        pending = None   # level of a title line that holds only its marker ("PRVI DIO", "Glava I")
        previous = None  # level of the division title just before, for titles wrapped over two lines
        for t in titles:
            t = re.sub(r"\b([GГ]) ([lл]) ([aа]) ([vв]) ([aа])\b", r"\1\2\3\4\5", t)   # "G l a v a I"
            self.qualify(t)
            if QUALIFIED_SECTION.match(t):   # "VI.A. GRADSKE VLASTI": a section of chapter VI
                self.levels[2], self.section = t, ""
                pending = previous = None
                continue
            if LETTER_TITLE.match(t) or (self.numbered_subtitles and NUMBER_TITLE.match(t)):
                self.section = self.section.split(" / ")[0] + " / " + t if self.section else t
                pending = previous = None
                continue
            if NUMBERED_TITLE.match(t) and not is_division(t) and not self.numbered_paragraphs:
                self.section = t
                pending = previous = None
                continue
            wrapped = previous is not None and re.match(r"^[IVXLC]+\s+[A-ZČĆŽŠĐ]", t)   # "… DRŽAVLJANSTVO" / "I GRAĐANSKA PRAVA"
            if PART.search(t) and not wrapped:
                level = 0
            elif CHAPTER.match(t) and not wrapped:
                level = 2 if re.match(r"(POGLAVLJE|ПОГЛАВЉЕ|Poglavlje|Поглавље)\b", t) and re.match(r"(GLAVA|ГЛАВА|Glava|Глава)\b", self.levels[1]) else 1
            elif (SECTION_DIVISION.match(t) or LETTER_DIVISION.match(t)) and not wrapped:
                level = 2
            elif previous is not None:
                self.levels[previous] += (" - " if pending is not None else " ") + t
                pending = None
                continue
            elif self.qualified and self.levels[1]:
                # an unnumbered title inside a chapter ("PARLAMENT FEDERACIJE" under "IV. … / A. ZAKONODAVSTVO")
                deepest = 2 if self.levels[2] else 1
                self.levels[deepest] += " / " + t
                self.section = ""
                continue
            else:
                level = 1
            self.levels[level] = t
            for lower in range(level + 1, 3):
                self.levels[lower] = ""
            self.section = ""
            pending = level if marker_only(t) else None
            previous = level


def marker_only(title: str) -> bool:
    return all(w in MARKER_WORDS or re.fullmatch(r"[IVXLC]+\.?|\d+\.?", w) for w in title.split())


def is_marked_title(line: str) -> bool:
    """A title that names its kind or number (part, chapter, section), unlike an act's title."""
    return bool(PART.search(line) or CHAPTER.match(line) or DIVISION.match(line) or LETTER_DIVISION.match(line)
                or NUMBERED_TITLE.match(line) or LETTER_TITLE.match(line))


def is_title(line: str, numbered_paragraphs: bool = False, numbered_subtitles: bool = False,
             lettered_titles: bool = False) -> bool:
    if numbered_paragraphs and NUMBERED_PARAGRAPH.match(line):
        return False
    return (is_division(line) or bool(NUMBERED_TITLE.match(line) or LETTER_TITLE.match(line) or CHAPTER.match(line))
            or (numbered_subtitles and bool(NUMBER_TITLE.match(line)))
            or (lettered_titles and bool(LETTER_SUBTITLE.match(line))))


def trailing_titles(body: list[str], numbered_paragraphs: bool = False,
                    numbered_subtitles: bool = False, lettered_titles: bool = False) -> tuple[list[str], list[str]]:
    """Splits the division and section titles off the end of an article's lines."""
    i = len(body)
    while i > 0 and is_title(body[i - 1], numbered_paragraphs, numbered_subtitles, lettered_titles):
        if (i > 1 and (LETTER_TITLE.match(body[i - 1]) or NUMBERED_TITLE.match(body[i - 1])
                       or NUMBER_TITLE.match(body[i - 1]))
                and re.search(r"[,;:]$", body[i - 2])):
            break   # the last item of a list ("a) Ustavni sud," / "b) Vrhovni sud"), not a title
        i -= 1
    return body[:i], body[i:]


def is_division(line: str) -> bool:
    """A part/chapter/section title: starts with DIO/GLAVA/…, or is written in capitals only
    (the digraphs Lj, Nj, Dž count as capitals: "II LjUDSKA PRAVA I SLOBODE", also with the Cyrillic 'ј' some RS and FBiH
    texts type for the Latin 'j': "OSNIVANјE I PRESTANAK RADA BANKE", MH-318)."""
    if DIVISION.match(line):
        # not a sentence that starts with the word in sentence case: "Dio djelatnosti doma zdravlja može se pružati …
        # privatnom praksom." (FBiH Zakon o zdravstvenoj zaštiti čl. 85, MH-123)
        return not (line[1:2].islower() and re.search(r"[.;:]$", line) and len(line.split()) >= 5)
    if re.search(r"\d", line) and re.fullmatch(r"[IVXLC\d\s.,;()]+", line):
        return False   # a wrapped cross-reference: "VII.4. (2)."
    letters = [c for c in re.sub(r"(?<=[LNЛН])[jј]|(?<=D)ž", "", line) if c.isalpha()]
    return len(letters) >= 3 and all(c.isupper() for c in letters)


# The letter after an article number ("12a", "271đ"); RS laws also use the Latin digraphs ("30lj", "30nj", MH-306).
# a doubled letter after the number ("Član 19. ee", "Član 19. gg": HNK Zakon o unutrašnjim poslovima, MH-206)
DOUBLED = "|".join(c * 2 for c in "abcdefghijklmnoprstuvz")
SUFFIX = r"(?:lj|nj|dž|" + DOUBLED + r"|[a-zа-яđžšćč])?"


def count_articles(articles: list[dict]) -> int:
    """Numbered articles only: not the preamble, annexes, amendments or text outside articles ("čl. VI.A")."""
    return sum(bool(re.match(r"čl\. ((.+\.)?\d+" + SUFFIX + r"|[IVXLC]+)$", a["article"])) for a in articles)


def check_sequence(articles: list[dict]) -> list[str]:
    """Article numbers run 1, 2, 3, … (I, II, III, …), anew for each qualifier ("čl. IV.B.1"); letters (12a)
    follow their number. The preamble, annexes, amendments and article-less sections are not numbered."""
    problems = []
    previous, last = 0, "čl. 0"
    qualifier = None
    for a in articles:
        if not a["paragraphs"]:
            problems.append(f"{a['article']} has no text")
        m = re.match(r"čl\. (?:(?:(.+)\.)?(\d+)|([IVXLC]+))(" + SUFFIX + ")$", a["article"])   # "čl. 271đ" (RS, MH-256)
        if not m:
            continue
        if m.group(1) != qualifier:
            qualifier, previous = m.group(1), 0
        n = int(m.group(2)) if m.group(2) else roman(m.group(3))
        if m.group(4):
            if n != previous:
                problems.append(f"{a['article']} does not follow {last}")
        elif n != previous + 1:
            problems.append(f"{a['article']} follows {last}")
        else:
            previous = n
        last = a["article"]
    return problems


def prepare(lines: list[str], translate: tuple[str, str] | None = None, replace: list[tuple[str, str]] = (),
            start: str = "", drop: list[tuple[str, str]] = (),
            line_start: list[tuple[str, str]] = (), join: list[str] = ()) -> tuple[list[str], list[str]]:
    """Corrections of the extracted text before splitting, each reported as a note for meta.json:
    translate  (FROM, TO) characters a PDF font maps to wrong code points ("ţ" for "ž"), all lines
    line_start (OLD, NEW) OLD at the start of a line becomes NEW, every such line (a font that prints a
               sentence-initial "Š" as "š")
    join       the line starting with this is joined (with a space) to the line after it: a paragraph the
               source breaks inside a sentence, which --line-paragraphs would split
    replace    (OLD, NEW) a whole line OLD becomes NEW: lines split at newlines in NEW, nothing if NEW is empty
    start      the text starts at the first line equal to this (skips a table of contents)
    drop       (START, END) lines from the first line starting with START up to the next line starting with END
    """
    notes = []
    if translate:
        source, target = translate
        if len(source) != len(target):
            raise SystemExit("--translate needs two strings of the same length")
        table = str.maketrans(source, target)
        counts = {c: sum(line.count(c) for line in lines) for c in source}
        lines = [line.translate(table) for line in lines]
        pairs = ", ".join(f"'{a}' to '{b}' ({counts[a]}×)" for a, b in zip(source, target) if counts[a])
        notes.append(f"Characters the PDF's fonts map to wrong code points were corrected: {pairs}.")
    for old, new in line_start:
        hits = [i for i, line in enumerate(lines) if line.startswith(old)]
        if not hits:
            raise SystemExit(f"--line-start: no line starts with {old!r}")
        for i in hits:
            lines[i] = new + lines[i][len(old):]
        notes.append(f"{old!r} at the start of a line replaced by {new!r} ({len(hits)}×): "
                     + "; ".join(repr(lines[i][:40] + "…") for i in hits) + ".")
    for first in join:
        hits = [i for i, line in enumerate(lines[:-1]) if line.startswith(first)]
        if len(hits) != 1:
            raise SystemExit(f"--join: {len(hits)} lines start with {first!r}, expected 1")
        i = hits[0]
        notes.append(f"Line break inside a sentence removed: {lines[i][-30:]!r} / {lines[i + 1][:30]!r}.")
        lines[i:i + 2] = [lines[i] + " " + lines[i + 1]]
    for old, new in replace:
        hits = [i for i, line in enumerate(lines) if line == old]
        if not hits:
            raise SystemExit(f"--replace: no line {old!r}")
        for i in reversed(hits):
            lines[i:i + 1] = [part.strip() for part in new.split("\n") if part.strip()]
        what = "removed" if not new.strip() else "replaced by " + " / ".join(repr(x.strip()) for x in new.split("\n"))
        notes.append(f"Extracted line {old!r} {what} ({len(hits)}×).")
    if start:
        if start not in lines:
            raise SystemExit(f"--from: no line {start!r}")
        i = lines.index(start)
        notes.append(f"The text is read from the line {start!r}; the {i} lines before it (title page, contents) are skipped.")
        lines = lines[i:]
    for first, last in drop:
        i = next((n for n, line in enumerate(lines) if line.startswith(first)), None)
        j = next((n for n, line in enumerate(lines) if i is not None and n > i and line.startswith(last)), None)
        if i is None or j is None:
            raise SystemExit(f"--drop: no line starting with {first!r} followed by one starting with {last!r}")
        notes.append(f"Lines {first!r} … up to {last!r} ({j - i} lines) are left out.")
        lines = lines[:i] + lines[j:]
    return lines, notes


def download(url: str) -> tuple[bytes, str, str]:
    request = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(request, timeout=120) as response:
        raw = response.read()
        content_type = response.headers.get("Content-Type", "")
        disposition = response.headers.get("Content-Disposition", "")
    m = re.search(r'filename="?([^";]+)"?', disposition)
    name = m.group(1) if m else Path(urllib.parse.urlparse(url).path).name
    return raw, content_type, name


def raw_name(name: str, content_type: str, raw: bytes) -> str:
    name = re.sub(r"[^A-Za-z0-9._-]+", "_", name).strip("_") or "source"
    if "." not in name:
        name += ".pdf" if raw[:4] == b"%PDF" else ".zip" if raw[:2] == b"PK" else ".html" if "html" in content_type else ".bin"
    return name


def repealed(articles: list[dict], given: list[list[str]]) -> dict:
    """meta.json 'repealed' (MH-271): {article: {"by": …, "footnote": …}}; each article must be printed without text."""
    texts = {a["article"]: a["paragraphs"] for a in articles}
    out = {}
    for art, by, footnote in given:
        if art not in texts:
            raise SystemExit(f"--repealed: no article {art!r} in the text")
        if any(p.strip() for p in texts[art]):
            raise SystemExit(f"--repealed: {art} has text; only an article printed without text can be recorded")
        out[art] = {"by": by, "footnote": footnote}
    return out


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("url", help="official source URL of the act")
    parser.add_argument("--jurisdiction", required=True, help="state, fbih, rs, brcko or canton-<name>")
    parser.add_argument("--slug", required=True, help="lower-case ASCII title, e.g. zakon-o-upravnom-postupku")
    parser.add_argument("--title", required=True, help="exact title of the act")
    parser.add_argument("--gazette", required=True, help='gazette numbers of the version read, e.g. "Službeni glasnik BiH 61/23"')
    parser.add_argument("--rank", default="law", choices=["constitution", "law", "bylaw"])
    parser.add_argument("--consolidated", action="store_true", help="the source is a consolidated text")
    parser.add_argument("--domain", action="append", default=[], metavar="NAME",
                        help="legal domain, the main one first (repeatable; names: legal_domains.py list); needed for an act "
                             "that has no domains.json yet, together with --issue (MH-955)")
    parser.add_argument("--issue", default="", help="the issue that assigns the --domain values (MH-123)")
    parser.add_argument("--file", help="split this already downloaded original instead of downloading")
    parser.add_argument("--allow-irregular", action="store_true", help="accept gaps or repeats in article numbers")
    parser.add_argument("--force", action="store_true", help="overwrite an existing articles.jsonl")
    parser.add_argument("--note", action="append", default=[],
                        help="a note for meta.json (repeatable): which amendments the text includes, checks made, quirks")
    parser.add_argument("--repealed", nargs=3, action="append", default=[], metavar=("ARTICLE", "BY", "FOOTNOTE"),
                        help="an article printed without text whose repeal only a footnote of the source states "
                             "(repeatable, MH-271): its id ('čl. IV.B.6'), the repealing act ('Amendment XLVI') and the "
                             "footnote copied verbatim; written to meta.json 'repealed' and read by scripts/lint as deleted")
    layout = parser.add_argument_group("layout (constitutions)")
    layout.add_argument("--preamble", metavar="WORDS", default="",
                        help='opening words of the preamble, kept as the entry "preambula"')
    layout.add_argument("--numbered-paragraphs", action="store_true",
                        help='paragraphs are numbered "1.", "2." (BiH Constitution), not "(1)"')
    layout.add_argument("--line-paragraphs", action="store_true",
                        help="paragraphs are not numbered: each line that is not a list item starts one (RS Constitution)")
    layout.add_argument("--word-numbering", action="store_true",
                        help='DOCX: write Word\'s automatic paragraph and item numbers ("(1)", "1)") into the text '
                             '(National Assembly of RS, MH-240)')
    layout.add_argument("--title-above", action="store_true",
                        help="the line(s) right above each article heading are the article's title (National Assembly of RS)")
    layout.add_argument("--title-below", action="store_true",
                        help="the line under each article heading is the article's title (BiH Constitution)")
    layout.add_argument("--qualified-numbers", action="store_true",
                        help='articles are numbered anew per chapter and lettered section: ids "čl. IV.B.7" (FBiH Constitution)')
    fixes = parser.add_argument_group("corrections of the extracted text (each is recorded in meta.json notes)")
    fixes.add_argument("--from", dest="start", metavar="LINE", default="",
                       help="start at the first line equal to LINE (skips a table of contents)")
    fixes.add_argument("--drop", nargs=2, action="append", default=[], metavar=("START", "END"),
                       help="leave out the lines from one starting with START up to the next starting with END")
    fixes.add_argument("--replace", nargs=2, action="append", default=[], metavar=("OLD", "NEW"),
                       help="replace the whole line OLD (an extraction artefact) by NEW; a newline in NEW splits it, "
                            "an empty NEW removes the line")
    fixes.add_argument("--line-start", nargs=2, action="append", default=[], metavar=("OLD", "NEW"),
                       help="replace OLD at the start of every line that starts with it by NEW, e.g. --line-start š Š")
    fixes.add_argument("--join", action="append", default=[], metavar="START",
                       help="join the one line starting with START to the next line (a sentence broken across lines)")
    fixes.add_argument("--translate", nargs=2, metavar=("FROM", "TO"),
                       help="map characters a PDF font encodes wrongly, e.g. --translate ţĉĈ žčČ")
    args = parser.parse_args()
    if not JURISDICTION.match(args.jurisdiction):
        parser.error("jurisdiction must be state, fbih, rs, brcko or canton-<name>")
    if not SLUG.match(args.slug):
        parser.error("slug must be lower-case ASCII words joined by hyphens")

    folder = ROOT / "corpus" / args.jurisdiction / args.slug
    if (folder / "articles.jsonl").exists() and not args.force:
        raise SystemExit(f"{folder / 'articles.jsonl'} exists; use --force to replace it")
    sys.path.insert(0, str(Path(__file__).resolve().parent))
    import legal_domains
    domain_problems = legal_domains.ingest_problems(folder, args.domain, args.issue)
    if domain_problems:   # before anything is downloaded or written
        parser.error("; ".join(domain_problems))
    if args.file:
        raw, content_type, name = Path(args.file).read_bytes(), "", Path(args.file).name
    else:
        raw, content_type, name = download(args.url)
    lines, fix_notes = prepare(lines_of(raw, name, content_type, args.word_numbering), args.translate, args.replace, args.start, args.drop,
                                args.line_start, args.join)
    articles = split_articles(lines, args.allow_irregular, args.numbered_paragraphs, args.title_below,
                              args.qualified_numbers, args.preamble, args.line_paragraphs, args.title_above)

    (folder / "raw").mkdir(parents=True, exist_ok=True)
    (folder / "raw" / raw_name(name, content_type, raw)).write_bytes(raw)
    meta = {
        "title": args.title,
        "jurisdiction": args.jurisdiction,
        "rank": args.rank,
        "gazette": args.gazette,
        "source_urls": [args.url],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": args.consolidated,
        "articles": count_articles(articles),
    }
    if args.note or fix_notes:
        meta["notes"] = args.note + fix_notes
    if args.repealed:
        meta["repealed"] = repealed(articles, args.repealed)
    if (folder / "meta.json").exists():   # a re-fetch keeps the note that norms.jsonl is partial (MH-63)
        old = json.loads((folder / "meta.json").read_text(encoding="utf8"))
        if old.get("norms_partial"):
            meta["norms_partial"] = old["norms_partial"]
        if old.get("published"):   # first publication date, read by scripts/lint (MH-259)
            meta["published"] = old["published"]
        if old.get("validity"):   # structured validity dates, checked by validity.py (MH-358)
            meta["validity"] = old["validity"]
        if old.get("consolidation") and meta.get("consolidated"):   # who consolidated it, officially or not (MH-673)
            meta["consolidation"] = old["consolidation"]
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with open(folder / "articles.jsonl", "w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    if args.domain:
        legal_domains.write_domains(folder, args.domain, args.issue)
    extra = len(articles) - meta["articles"]
    print(f"{folder.relative_to(ROOT)}: {meta['articles']} articles" + (f" and {extra} other entries" if extra else ""))
    return 0


if __name__ == "__main__":
    sys.exit(main())
