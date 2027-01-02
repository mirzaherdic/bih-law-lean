#!/usr/bin/env python3
"""Ingests the three bylaws of Zeničko-dobojski kanton on higher and preschool education that hold tables (MH-3206).

  python3 scripts/corpus/zdk_ruled_education_bylaws.py [ACT …] [--offline] [--dump]

The standards of higher education (4/13), the minimum conditions for scientific titles (4/18) and the pedagogical standards
of preschool education (2/11), from the gazette's issues on zdk.ba. Pages, tables, checks and the files written are
zdk_school_standards.py's; its acts are in zdk_ruled_education_bylaws_acts.py. Added here:
- a page that mixes full-width text or tables with two columns is read in bands: what stands above a full-width row, left
  column before right, comes before that row (in_bands);
- layout repairs ("edits"), each found once and each keeping every letter and digit (zdk_pupil_bylaws.check_edit);
- the preschool standards have chapters I to X and no articles: a chapter is the entry 'čl. I' … 'čl. X' (chapters). Its
  tables of working hours have no lines: a figure at the end of a row stands after ' | ', and a figure set beside an item
  closes that item. Its two ruled tables hold several rows in one cell; they are set out row by row in "tables", and the
  letters of each must be those of the page.
"""
import io
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import zdk_ruled_education_bylaws_acts as data  # noqa: E402
import zdk_school_standards as reader  # noqa: E402
from zdk_pupil_bylaws import bare, check_edit  # noqa: E402

ROMAN = ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X"]
CHAPTER = re.compile(r"^([IVX]+)\.? (?=[A-ZČĆĐŠŽ]{3})")
VALUE = re.compile(r"^(?:\d+(?:,\d+)?|-)$")
LAST_VALUE = re.compile(r" (\d+(?:,\d+)?)((?: (?:sati|ekonoma?|uposleni(?:k|ka)|servirka|spremačica))?)$")
read_rows, split_articles, span_rows = reader.read, reader.split, reader.span


def in_bands(rows: list, columns: bool = True) -> list:
    out, band = [], []
    for number in sorted({r.page for r in rows}):
        page = sorted((r for r in rows if r.page == number), key=lambda r: (-round(r.y), r.x))
        for r in page:
            wide = r.x < 280 and r.x1 > 310
            r.column = 0 if wide or not columns else int(r.x > 283)
            if wide or not columns:
                out += sorted(band, key=lambda b: b.column) + [r]
                band = []
            else:
                band.append(r)
        out += sorted(band, key=lambda b: b.column)
        band = []
    return out


def read(raw: bytes, first: int, last: int) -> list:
    """Full-width pages ("plain", 0-based) are read down the page: their narrow right-hand rows are figures, not a column."""
    rows = read_rows(raw, first, last)
    if (first, last) != data.PRESCHOOL_PAGES:
        return in_bands(rows)
    interpreter = reader.pdf_text.PageReader(reader.pdf_text.pypdf.PdfReader(io.BytesIO(raw)), None, True)
    printed: dict = {}   # where the first letter of a line stands: this issue indents with spaces
    for number in range(first, last + 1):
        for piece in interpreter.page(interpreter.reader.pages[number]):
            if piece.text.strip():
                key = (number, round(piece.y), piece.x0 > 283)
                printed[key] = min(piece.x0, printed.get(key, piece.x0))
    plain = range(*data.PLAIN)
    rows = in_bands([r for r in rows if r.page not in plain]) + in_bands([r for r in rows if r.page in plain], columns=False)
    for r in rows:
        r.x = printed.get((r.page, round(r.y), r.x > 283), r.x)
    return rows


def split(act: dict, rows: list) -> tuple[list[dict], dict]:
    articles, log = (chapters if "tables" in act else split_articles)(act, rows)
    for edit in act.get("edits", ()):
        check_edit(act["title"], edit)
        name, old, new = edit
        paragraphs = next(a for a in articles if a["article"] == name)["paragraphs"]
        joined = "\f".join(paragraphs)
        if joined.count(old) != 1:
            raise SystemExit(f"{act['title']}: {name}: {old[:70]!r} found {joined.count(old)} times")
        paragraphs[:] = joined.replace(old, new).split("\f")
    return articles, log


def chapters(act: dict, rows: list) -> tuple[list[dict], dict]:
    entries: list[dict] = []
    log: dict = {"joins": [], "breaks": [], "cited": []}
    tables = list(act["tables"])
    title, previous, value, listed = False, None, "", None

    def join(a: str, b: str) -> str:
        if re.search(r"[a-zčćđšž]-$", a) and re.match(r"[a-zčćđšž]", b):
            word = re.sub(r"[.,;:)]+$", "", a.rsplit(" ", 1)[-1] + b.split(" ", 1)[0])
            log["joins"].append(word)
            return (a[:-1] if word in act["divided"] else a) + b
        return f"{a} {b}"

    for r in rows:
        text, hours = r.text, r.page in range(*data.PLAIN)
        if re.match(r"^_+$", text):
            continue
        m = CHAPTER.match(text) if r.bold else None
        if m:
            entries.append({"article": f"čl. {m[1]}", "heading": text[m.end():], "paragraphs": []})
            title, previous = True, None
            continue
        paragraphs = entries[-1]["paragraphs"]
        if title and r.bold and re.match(r"^[A-ZČĆĐŠŽ ,-]+\)?$", text):
            entries[-1]["heading"] += " " + text
            continue
        title = False
        if r.table:
            lines = tables.pop(0)
            if sorted(bare("".join(lines))) != sorted(bare("".join(reader.table_lines(r.table)))):
                raise SystemExit(f"{act['title']}: the rows of the table on page {r.page + 1} are not its text")
            paragraphs.append("\n".join(lines))
            previous = None
            continue
        if hours and VALUE.match(text):
            value = f" | {text}"
            continue
        item = re.match(r"^(?:\d{1,2}\. |-|[a-d]\) |\d\.\d\. |/|Ukupno)", text)
        if value and (item or r.y < previous.y - 14):
            paragraphs[-1] += value
            value = ""
        if hours:
            text = LAST_VALUE.sub(r" | \1\2", text)
        x = r.x - act["edges"][r.column]
        if previous is None or r.bold != previous.bold or re.match(r"^\d\.\d\. ", text) or previous.text.startswith("Ukupno"):
            paragraphs.append(text)
            listed = x if item else None
        elif item:
            paragraphs[-1] += "\n" + text
            listed = x
        elif 10 < x < 30 and (listed is None or abs(x - listed - 19) > 4) and not hours:
            paragraphs.append(text)
            listed = None
        else:
            paragraphs[-1] = join(paragraphs[-1], text)
        previous = r
    if value:
        entries[-1]["paragraphs"][-1] += value
    if tables:
        raise SystemExit(f"{act['title']}: {len(tables)} tables not placed")
    return entries, log


def check_chapters(act: dict, rows: list, entries: list[dict]) -> None:
    """Every letter of the pages stands in the chapters; only figures beside an item and the table cells change place."""
    if [e["article"] for e in entries] != [f"čl. {n}" for n in ROMAN]:
        raise SystemExit(f"chapters read: {[e['article'] for e in entries]}")
    ours = "".join(re.sub(r"^čl\. ", "", e["article"]) + e["heading"] + "".join(e["paragraphs"]) for e in entries)
    page = "".join("".join(reader.table_lines(r.table)) if r.table else r.text for r in rows)
    if sorted(bare(ours)) != sorted(bare(page)):
        raise SystemExit(f"{act['title']}: the chapters do not hold the letters of the pages")


def check(act: dict, rows: list, articles: list[dict]) -> None:
    (check_chapters if "tables" in act else check_articles)(act, rows, articles)


def span(rows: list, start: str, end: str) -> list:
    item = next(i for i, r in enumerate(rows) if r.text == data.ITEMS[end])   # the pages hold the acts printed before it
    return span_rows(rows[item:], start, end)


check_articles = reader.check
reader.ACTS, reader.ISSUES = data.ACTS, data.ISSUES
reader.read, reader.split, reader.check, reader.span = read, split, check, span

if __name__ == "__main__":
    sys.exit(reader.main())
