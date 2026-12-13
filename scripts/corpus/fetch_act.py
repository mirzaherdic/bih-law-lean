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

# "Član 12.", "Članak 12.", "Члан 12.", "Član 12a.", "Član 12. (Naslov)" on a line of its own.
# Unofficial consolidations (e.g. Brčko District) put amended articles in quotation marks: „Član 1
ARTICLE = re.compile(r"^([„“\"]?)(Član|Članak|Члан|ČLAN|ČLANAK|ЧЛАН)\s+(\d+)\s*([a-zа-я]?)\s*\.?\s*(\(.*\))?$")
PARAGRAPH = re.compile(r"^\((\d+)\)\s*")
# Signature block after the last article: "Broj 01,02-02-1-1031/23", "PSBiH broj 123/23", "Број: …".
SIGNATURE = re.compile(r"^(PSBiH\s+)?(Broj|Број|Br\.)\s*:?\s*\S*\d")
# Part, chapter and section titles between articles.
DIVISION = re.compile(r"^(DIO|GLAVA|POGLAVLJE|ODJELJAK|ДИО|ГЛАВА|ПОГЛАВЉЕ|ОДЈЕЉАК|Dio|Glava|Poglavlje|Odjeljak)\b")
# Levels of division titles, outermost first: parts ("PRVI DIO", "DIO PRVI", "ПРВИ ДЕО"),
# chapters ("GLAVA II", "II - UPRAVNI POSTUPAK", "I. OSNOVNA NAČELA") and sections ("ODJELJAK A").
PART = re.compile(r"\b(DIO|DEO|DIJEL|ДИО|ДЕО|Dio|Deo)\b")
CHAPTER = re.compile(r"^(GLAVA|POGLAVLJE|ГЛАВА|ПОГЛАВЉЕ|Glava|Poglavlje|Г л а в а|G l a v a)\b|^[IVXLC]+\s*(\.|\s-|\s–|$)")
SECTION_DIVISION = re.compile(r"^(ODJELJAK|ОДЈЕЉАК|Odjeljak)\b")
# Numbered titles over one or more articles, as in the administrative procedure laws: "4. Načelo zakonitosti".
NUMBERED_TITLE = re.compile(r"^\d{1,2}[a-zа-я]?\.\s+[A-ZČĆŽŠĐА-ЯЂЈЉЊЋЏ][^.;:!?]*$")
# Lettered titles inside a numbered one: "a) Izvršenje preko drugih osoba".
LETTER_TITLE = re.compile(r"^[a-zа-ш]\)\s+[A-ZČĆŽŠĐА-ЯЂЈЉЊЋЏ][^.;:!?]*$")
# Lettered chapter subdivisions written in capitals: "A. OPĆA NAČELA", "B) DOKAZIVANJE".
LETTER_DIVISION = re.compile(r"^[A-ZА-Я][.)]\s")
# An unnumbered title that amendments put over an inserted article: one short line, no full stop.
INSERTED_TITLE = re.compile(r"^[A-ZČĆŽŠĐА-ЯЂЈЉЊЋЏ][^.;:!?()]{2,60}$")
# parlament.ba consolidated texts quote the final articles of each amending law after "***".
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


def docx_lines(raw: bytes) -> list[str]:
    w = "{http://schemas.openxmlformats.org/wordprocessingml/2006/main}"
    with zipfile.ZipFile(io.BytesIO(raw)) as z:
        root = ElementTree.fromstring(z.read("word/document.xml"))
    lines = []
    for p in root.iter(f"{w}p"):
        chunks = []
        for node in p.iter():
            if node.tag == f"{w}t":
                chunks.append(node.text or "")
            elif node.tag == f"{w}tab":
                chunks.append(" ")
            elif node.tag in (f"{w}br", f"{w}cr"):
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


def lines_of(raw: bytes, name: str, content_type: str) -> list[str]:
    lower = name.lower()
    if raw[:5] == b"%PDF-" or lower.endswith(".pdf"):
        from pdf_text import pdf_lines  # noqa: PLC0415 (loads the vendored pypdf only when needed)
        return normalise("\n".join(pdf_lines(raw, ARTICLE)))
    if raw[:2] == b"PK":
        with zipfile.ZipFile(io.BytesIO(raw)) as z:
            names = z.namelist()
            if "word/document.xml" in names:
                return docx_lines(raw)
            docs = [n for n in names if n.lower().endswith((".docx", ".doc"))]
            if len(docs) != 1:
                raise SystemExit(f"zip archive must hold exactly one .docx or .doc, found {names}")
            return lines_of(z.read(docs[0]), docs[0], "")
    if raw[:8] == b"\xd0\xcf\x11\xe0\xa1\xb1\x1a\xe1":
        from doc_text import doc_text  # noqa: PLC0415
        return normalise(doc_text(raw))
    if "html" in content_type or lower.endswith((".html", ".htm")) or raw.lstrip()[:1] == b"<":
        return html_lines(raw)
    raise SystemExit(f"unknown format for {name} ({content_type})")


def split_articles(lines: list[str], allow_irregular: bool = False) -> list[dict]:
    for marker in END_MARKERS:
        for i, line in enumerate(lines):
            if line.startswith(marker):
                lines = lines[:i]
                break
    for i, line in enumerate(lines[:-1]):
        if line == "***" and AMENDMENT_TAIL.match(lines[i + 1]):
            lines = lines[:i]
            break
    starts = [i for i, line in enumerate(lines) if ARTICLE.match(line)]
    if not starts:
        raise SystemExit("no article headings (Član/Članak/Члан N.) found")
    articles = []
    titles = Titles()
    preamble = trailing_titles(lines[:starts[0]])[1]
    while preamble and not is_marked_title(preamble[0]):
        preamble = preamble[1:]   # the act's own title in capitals, not a division
    titles.add(preamble)
    carried = ""   # a title for the next article found at the end of this one
    for k, start in enumerate(starts):
        end = starts[k + 1] if k + 1 < len(starts) else len(lines)
        m = ARTICLE.match(lines[start])
        quoted = bool(m.group(1))
        number = m.group(3) + m.group(4)
        heading = m.group(5) or carried
        carried = ""
        body = lines[start + 1:end]
        if (not heading and len(body) > 1 and body[0].startswith("(") and body[0].endswith(")")
                and not PARAGRAPH.match(body[0])):
            heading, body = body[0], body[1:]
        if len(body) > 1 and NUMBERED_TITLE.match(body[0]) and not is_division(body[0]):
            titles.section = body[0]   # an inserted article that carries its own title below the heading
            body = body[1:]
        if k + 1 == len(starts):
            for i, line in enumerate(body):
                if SIGNATURE.match(line):
                    body = body[:i]
                    break
        body, following = trailing_titles(body)
        following_number = ARTICLE.match(lines[starts[k + 1]]) if k + 1 < len(starts) else None
        if (not following and following_number and following_number.group(4) and len(body) > 1
                and INSERTED_TITLE.match(body[-1]) and re.search(r"[.;:]$", body[-2])):
            carried = body.pop()   # unnumbered title of an inserted article ("Pripremni postupak" over čl. 131a)
        if quoted and body and body[-1][-1:] in "“”\"":
            body[-1] = body[-1][:-1].rstrip()
        paragraphs: list[str] = []
        for line in body:
            if PARAGRAPH.match(line) or not paragraphs:
                paragraphs.append(line)
            else:
                paragraphs[-1] += "\n" + line
        article = {"article": f"čl. {number}"}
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


MARKER_WORDS = {"DIO", "DEO", "DIJEL", "ДИО", "ДЕО", "Dio", "Deo", "GLAVA", "Glava", "ГЛАВА", "Глава", "POGLAVLJE",
                "Poglavlje", "ПОГЛАВЉЕ", "ODJELJAK", "Odjeljak", "ОДЈЕЉАК", "PRVI", "DRUGI", "TREĆI", "ČETVRTI",
                "PETI", "ŠESTI", "SEDMI", "OSMI", "DEVETI", "DESETI", "ПРВИ", "ДРУГИ", "ТРЕЋИ", "ЧЕТВРТИ", "ПЕТИ",
                "ШЕСТИ", "СЕДМИ", "ОСМИ", "ДЕВЕТИ", "ДЕСЕТИ", "-", "–"}


class Titles:
    """The division titles and the numbered section title in force at the current article."""

    def __init__(self) -> None:
        self.levels = ["", "", ""]   # part, chapter, section division
        self.section = ""

    def part(self) -> str:
        return " / ".join(t for t in self.levels if t)

    def add(self, titles: list[str]) -> None:
        pending = None   # level of a title line that holds only its marker ("PRVI DIO", "Glava I")
        previous = None  # level of the division title just before, for titles wrapped over two lines
        for t in titles:
            t = re.sub(r"\b([GГ]) ([lл]) ([aа]) ([vв]) ([aа])\b", r"\1\2\3\4\5", t)   # "G l a v a I"
            if LETTER_TITLE.match(t):
                self.section = self.section.split(" / ")[0] + " / " + t if self.section else t
                pending = previous = None
                continue
            if NUMBERED_TITLE.match(t) and not is_division(t):
                self.section = t
                pending = previous = None
                continue
            if PART.search(t):
                level = 0
            elif CHAPTER.match(t):
                level = 1
            elif SECTION_DIVISION.match(t) or LETTER_DIVISION.match(t):
                level = 2
            elif previous is not None:
                self.levels[previous] += (" - " if pending is not None else " ") + t
                pending = None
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


def is_title(line: str) -> bool:
    return is_division(line) or bool(NUMBERED_TITLE.match(line) or LETTER_TITLE.match(line) or CHAPTER.match(line))


def trailing_titles(body: list[str]) -> tuple[list[str], list[str]]:
    """Splits the division and section titles off the end of an article's lines."""
    i = len(body)
    while i > 0 and is_title(body[i - 1]):
        i -= 1
    return body[:i], body[i:]


def is_division(line: str) -> bool:
    """A part/chapter/section title: starts with DIO/GLAVA/…, or is written in capitals only."""
    if DIVISION.match(line):
        return True
    letters = [c for c in line if c.isalpha()]
    return len(letters) >= 3 and all(c.isupper() for c in letters)


def check_sequence(articles: list[dict]) -> list[str]:
    problems = []
    previous = 0
    for a in articles:
        m = re.match(r"čl\. (\d+)([a-zа-я]?)$", a["article"])
        n, suffix = int(m.group(1)), m.group(2)
        if suffix:
            if n != previous:
                problems.append(f"{a['article']} does not follow čl. {previous}")
        elif n != previous + 1:
            problems.append(f"{a['article']} follows čl. {previous}")
        else:
            previous = n
        if not a["paragraphs"]:
            problems.append(f"{a['article']} has no text")
    return problems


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


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("url", help="official source URL of the act")
    parser.add_argument("--jurisdiction", required=True, help="state, fbih, rs, brcko or canton-<name>")
    parser.add_argument("--slug", required=True, help="lower-case ASCII title, e.g. zakon-o-upravnom-postupku")
    parser.add_argument("--title", required=True, help="exact title of the act")
    parser.add_argument("--gazette", required=True, help='gazette numbers of the version read, e.g. "Službeni glasnik BiH 61/23"')
    parser.add_argument("--rank", default="law", choices=["constitution", "law", "bylaw"])
    parser.add_argument("--consolidated", action="store_true", help="the source is a consolidated text")
    parser.add_argument("--file", help="split this already downloaded original instead of downloading")
    parser.add_argument("--allow-irregular", action="store_true", help="accept gaps or repeats in article numbers")
    parser.add_argument("--force", action="store_true", help="overwrite an existing articles.jsonl")
    parser.add_argument("--note", action="append", default=[],
                        help="a note for meta.json (repeatable): which amendments the text includes, checks made, quirks")
    args = parser.parse_args()
    if not JURISDICTION.match(args.jurisdiction):
        parser.error("jurisdiction must be state, fbih, rs, brcko or canton-<name>")
    if not SLUG.match(args.slug):
        parser.error("slug must be lower-case ASCII words joined by hyphens")

    folder = ROOT / "corpus" / args.jurisdiction / args.slug
    if (folder / "articles.jsonl").exists() and not args.force:
        raise SystemExit(f"{folder / 'articles.jsonl'} exists; use --force to replace it")
    if args.file:
        raw, content_type, name = Path(args.file).read_bytes(), "", Path(args.file).name
    else:
        raw, content_type, name = download(args.url)
    articles = split_articles(lines_of(raw, name, content_type), args.allow_irregular)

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
        "articles": len(articles),
    }
    if args.note:
        meta["notes"] = args.note
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with open(folder / "articles.jsonl", "w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    print(f"{folder.relative_to(ROOT)}: {len(articles)} articles")
    return 0


if __name__ == "__main__":
    sys.exit(main())
