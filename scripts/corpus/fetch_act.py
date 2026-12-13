#!/usr/bin/env python3
"""Downloads one act by URL and splits it into articles (corpus/README.md).

  fetch_act.py URL --jurisdiction state --slug zakon-o-... --title "Zakon o ..." \
      --gazette "Službeni glasnik BiH 61/23" [--rank law] [--consolidated] [--force]

Writes, under corpus/<jurisdiction>/<slug>/:
  raw/<file>        the downloaded original (git-ignored)
  meta.json         title, jurisdiction, rank, gazette, source URL, fetched_at, consolidated
  articles.jsonl    one {"article": "čl. 12", "part": "DIO …", "heading": "(…)", "paragraphs": ["(1) …"]} per line

Formats: HTML (e.g. sluzbenilist.ba /page/akt/…, fbihvlada.gov.ba law pages), DOCX (e.g.
narodnaskupstinars.net, also inside a .zip) and PDF with a text layer (e.g. parlament.ba,
ustavnisud.ba, cantonal gazettes; see pdf_text.py: running headers, footers, page numbers and
footnotes are dropped, hyphenation at line ends undone). Scanned PDFs are refused (no OCR).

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
ARTICLE = re.compile(r"^(Član|Članak|Члан|ČLAN|ČLANAK|ЧЛАН)\s+(\d+)\s*([a-zа-я]?)\s*\.?\s*(\(.*\))?$")
PARAGRAPH = re.compile(r"^\((\d+)\)\s*")
# Signature block after the last article: "Broj 01,02-02-1-1031/23", "PSBiH broj 123/23", "Број: …".
SIGNATURE = re.compile(r"^(PSBiH\s+)?(Broj|Број|Br\.)\s*:?\s*\S*\d")
# Part, chapter and section titles between articles.
DIVISION = re.compile(r"^(DIO|GLAVA|POGLAVLJE|ODJELJAK|ДИО|ГЛАВА|ПОГЛАВЉЕ|ОДЈЕЉАК|Dio|Glava|Poglavlje|Odjeljak)\b")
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
            docs = [n for n in names if n.lower().endswith(".docx")]
            if len(docs) != 1:
                raise SystemExit(f"zip archive must hold exactly one .docx, found {names}")
            return docx_lines(z.read(docs[0]))
    if "html" in content_type or lower.endswith((".html", ".htm")) or raw.lstrip()[:1] == b"<":
        return html_lines(raw)
    raise SystemExit(f"unknown format for {name} ({content_type})")


def split_articles(lines: list[str], allow_irregular: bool = False) -> list[dict]:
    for marker in END_MARKERS:
        for i, line in enumerate(lines):
            if line.startswith(marker):
                lines = lines[:i]
                break
    starts = [i for i, line in enumerate(lines) if ARTICLE.match(line)]
    if not starts:
        raise SystemExit("no article headings (Član/Članak/Члан N.) found")
    articles = []
    part = ""
    preamble = lines[:starts[0]]
    while preamble and is_division(preamble[-1]):
        if DIVISION.match(preamble[-1]):
            part = preamble[-1]
            break
        preamble = preamble[:-1]
    for k, start in enumerate(starts):
        end = starts[k + 1] if k + 1 < len(starts) else len(lines)
        m = ARTICLE.match(lines[start])
        number = m.group(2) + m.group(3)
        heading = m.group(4) or ""
        body = lines[start + 1:end]
        if not heading and body and body[0].startswith("(") and body[0].endswith(")") and not PARAGRAPH.match(body[0]):
            heading, body = body[0], body[1:]
        if k + 1 == len(starts):
            for i, line in enumerate(body):
                if SIGNATURE.match(line):
                    body = body[:i]
                    break
        next_part = ""
        while body and is_division(body[-1]):
            if DIVISION.match(body[-1]) and not next_part:
                next_part = body[-1]
            body = body[:-1]
        paragraphs: list[str] = []
        for line in body:
            if PARAGRAPH.match(line) or not paragraphs:
                paragraphs.append(line)
            else:
                paragraphs[-1] += "\n" + line
        article = {"article": f"čl. {number}"}
        if part:
            article["part"] = part
        if heading:
            article["heading"] = heading
        article["paragraphs"] = paragraphs
        articles.append(article)
        part = next_part or part
    problems = check_sequence(articles)
    if problems and not allow_irregular:
        raise SystemExit("irregular article sequence (use --allow-irregular after checking by hand):\n  " + "\n  ".join(problems))
    for problem in problems:
        print(f"warning: {problem}", file=sys.stderr)
    return articles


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
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with open(folder / "articles.jsonl", "w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    print(f"{folder.relative_to(ROOT)}: {len(articles)} articles")
    return 0


if __name__ == "__main__":
    sys.exit(main())
