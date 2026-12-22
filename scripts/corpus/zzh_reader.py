#!/usr/bin/env python3
"""Reads the pages of Narodne novine Županije Zapadnohercegovačke that the canton's Ministry of Education posts as
'Microsoft: Print To PDF' copies with every glyph drawn as a filled path (MH-211).

  zzh_reader.py FILE.pdf --table TABLE.json [--pages 1-3] [--raw]

The copies (corpus/sources/canton-zapadnohercegovacki.md, "ŽZH: education laws (MH-211)") carry no text layer and no
font: each letter, digit and punctuation mark of the gazette page is one filled path, and the same glyph always has
the same path operators and size, so outline_text.py's shape keys identify it. A table made once from drawings of
each shape (outline_text.py --clusters, --sheet) gives its character and, for a shape whose 180° turn has the same key
('(' and ')', '„' and '“', the bold '6' and '9'), the rule that tells the two apart by where its path starts. The
table lists the SHA-256 of every file it was made for.

This module reads such a page in the gazette's layout (Croatian, Latin script, two columns, 9-point Times):

  1. glyphs below the running header (STRANICA … BROJ …, NARODNE NOVINE, ŽUPANIJE ZAPADNOHERCEGOVAČKE: above
     HEADER_Y) are kept, the page is split into its two columns and each column into lines (outline_text);
  2. word spaces come from the gaps between glyph boxes alone (there are no text spaces). Justified lines are
     compressed or letter-spaced ('e v i d e n c i j e  o  t o m e'), so a gap is a word space when it is wider than
     a threshold that follows the line's median gap (threshold()), moved for glyphs whose box lies inside or beyond
     their advance ('j', '1', punctuation: OFFSET_AFTER, OFFSET_BEFORE);
     A line (or part of one) that the copy keeps as text (17/15: the last line of a paragraph with extra word spacing;
     MH-795) is read from its characters, whose own spaces are the word spaces;
  3. printed lines become logical lines (paragraphs, list items, titles) by what they start with and where: a line
     that opens with a paragraph number '(N)', a list label 'a)' / '-' (a number '1.' only after a colon or another
     numbered item: elsewhere it is a cited article wrapped to a new line, 'članku' / '38. ovog Zakona'), 'Članak N.', or a title (a line set
     in bold: the gazette sets article headings, their titles and division titles in bold) starts one; so does a
     line indented from its column's left edge after a line that ends a sentence, unless it continues a list item
     (the gazette sets list items with a hanging indent); every other line continues the one before, across columns
     and pages. A hyphen at a line end is kept and reported for the caller to resolve.

Python 3 standard library plus the vendored pypdf wheel (requirements.txt).
"""
import argparse
import hashlib
import io
import json
import re
import statistics
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import outline_text as ot  # noqa: E402
import pypdf  # noqa: E402

# Bold commas and full stops are up to 3.4 points high: they join the line beside them (letters are 4.5 and more).
ot.SMALL_GLYPH = 3.6

UNKNOWN = ot.UNKNOWN
# The running header's lowest glyphs end at y ≈ 766 (the masthead's second line); body text starts below 760.
HEADER_Y = 762.0
# Gaps between glyph boxes, in points, measured on 20/17. Justified lines are compressed or letter-spaced, so the
# gaps inside words and between them both follow the line's median gap: in a compressed line (median 0.0) gaps inside
# words reach 0.5 and word spaces start at 1.2; at median 0.24, 0.6 and 1.3 ('problemima u ponašanju'); at 0.48, 0.8
# and 1.8 ('od prvog'); in a letter-spaced line (median 0.84) 1.2 and 4.8. A word space is a gap wider than the
# median plus MEDIAN_MARGIN. Next to some glyphs the box lies inside the glyph's advance or reaches beyond it, which
# OFFSET_AFTER and OFFSET_BEFORE add: after 'j' the box ends at its stem (1.1 to 1.4 inside a word); before 'j' its
# hook reaches under the letter before (inside a word the gap is negative; 'osnovi javnih' 1.8); '1' is narrow inside
# its advance ('1[1.7]5'); a parenthesis, quotation mark or punctuation sits close to its word. Two digits of one
# number stand up to the median plus 1.52 apart (468 pairs on 20/17): DIGITS is their offset.
MEDIAN_MARGIN = 0.75
OFFSET_AFTER = {"j": 0.35, "1": 0.9, "(": 0.9, "„": 0.9, "/": 0.9}
OFFSET_BEFORE = {"j": -0.7, "1": 0.9, ")": 0.9, ".": 0.9, ",": 0.9, ":": 0.9, ";": 0.9, "“": 0.9, "/": 0.9,
                 "’": 0.9}
DIGITS = 1.3


def threshold(median: "float | None") -> float:
    """The word-space gap for a line whose median gap is `median` (None: a line of fewer than six gaps)."""
    return 1.85 if median is None else max(median, 0.0) + MEDIAN_MARGIN


BOLD_KEYS: set = set()


def load(table_path: Path, raw: bytes) -> dict:
    meta = json.loads(table_path.read_text(encoding="utf8"))
    digest = hashlib.sha256(raw).hexdigest()
    if digest not in meta["sha256"]:
        raise SystemExit(f"{table_path.name}: no labels for a file with SHA-256 {digest}: label its glyphs first")
    return {r["key"]: r for r in meta["glyphs"]}


def line_text(line: list[dict], table: dict) -> tuple[str, bool]:
    """The printed line's text and whether it is set in bold (most of its letters are bold shapes)."""
    for d in line:
        if d["kind"] == "t":
            d["bold"] = False
            continue
        row = table.get(d["key"])
        d["ch"] = ot.turned(row, d.get("start", (0.0, 0.0))) if row else UNKNOWN
        d["bold"] = bool(row and row.get("bold"))
    gaps = [b["x0"] - a["x1"] for a, b in zip(line, line[1:])]
    drawn = [g for g, a, b in zip(gaps, line, line[1:]) if a["kind"] == b["kind"] == "o"]
    base = threshold(statistics.median(drawn) if len(drawn) >= 6 else None)
    out = []
    for i, d in enumerate(line):
        out.append(d["ch"])
        if i < len(gaps) and not d["kind"] == line[i + 1]["kind"] == "t":
            nxt = line[i + 1]["ch"]
            off = OFFSET_BEFORE[nxt] if nxt == "j" else max(OFFSET_AFTER.get(d["ch"], 0.0), OFFSET_BEFORE.get(nxt, 0.0))
            if d["ch"].isdigit() and nxt.isdigit():
                off = DIGITS
            if gaps[i] > base + off:
                out.append(" ")
    letters = [d for d in line if d["ch"].isalpha()]
    bold = bool(letters) and sum(d["bold"] for d in letters) > len(letters) / 2
    if letters and all(d["kind"] == "t" for d in letters):   # the only titles kept as text are set in capitals
        bold = all(d["ch"].isupper() for d in letters)
    return re.sub(" {2,}", " ", "".join(out)).strip(), bold


def printed_lines(raw: bytes, table: dict, pages: "range | None" = None,
                  one_column: tuple = ()) -> list[dict]:
    """Every printed line below the running header: text, bold, page, column, x0 and the column's left edge. The pages
    numbered in `one_column` are set over the whole width."""
    reader = pypdf.PdfReader(io.BytesIO(raw))
    out = []
    for number, page in enumerate(reader.pages, start=1):
        if pages and number not in pages:
            continue
        items = [d for d in ot.page_glyphs(page) if d["y1"] < HEADER_Y and d["y1"] - d["y0"] < 30
                 and d["x1"] - d["x0"] < 30]
        for c, column in enumerate([items] if number in one_column else ot.page_columns(items)):
            lines = ot.group_lines(column)
            if not lines:
                continue
            starts = sorted(min(d["x0"] for d in line) for line in lines)
            left = starts[len(starts) // 10]
            for line in lines:
                text, bold = line_text(line, table)
                out.append({"text": text, "bold": bold, "page": number, "column": c,
                            "x0": min(d["x0"] for d in line), "x1": max(d["x1"] for d in line),
                            "y": min(d["y0"] for d in line), "left": left})
    return out


PARAGRAPH = re.compile(r"^\(\d+ ?\)\s?(?=\S)")
ITEM = re.compile(r"^(?:[a-zčćžšđ]{1,2}\)|\d{1,2}\)|\d{1,2}\.\s|[-–•]\s)")
ARTICLE = re.compile(r"^Članak\s+\d+\s*[a-z]?\.?$")


TITLE_START = re.compile(r"^(Članak\s|POGLAVLJE\b|Poglavlje\b|Odjeljak\b|ODJELJAK\b|DIO\b|GLAVA\b|[IVXLC]+\.\s|\()")
LABEL_ONLY = re.compile(r"^(Članak\s+\d+\s*[a-z]?\.?|POGLAVLJE\s+[IVXLC]+\.?)$")


def logical_lines(lines: list[dict], indent: float = 6.0) -> list[str]:
    """Printed lines into logical lines (see the module's docstring, step 3). Bold lines are titles: a bold line
    continues the title on the line before unless it opens a title of its own (TITLE_START: an article heading, a
    division, a heading in parentheses) or the title before is complete (a bare 'Članak N.' or 'POGLAVLJE N.', or a
    heading closed by ')'). Lines of one logical line are joined by '\n' here; the caller joins them."""
    out: list[str] = []
    kinds: list[str] = []   # "title", "item", "text" for each logical line
    for ln in lines:
        text = ln["text"].strip()
        if not text:
            continue
        indented = ln["x0"] - ln["left"] > indent
        if ln["bold"] or ARTICLE.match(text):
            if (out and kinds[-1] == "title" and not TITLE_START.match(text) and not LABEL_ONLY.match(out[-1])
                    and not out[-1].endswith(")")):
                out[-1] += "\n" + text
            else:
                out.append(text)
                kinds.append("title")
        elif PARAGRAPH.match(text) and not (out and kinds[-1] != "title" and not out[-1].endswith((".", ":", ";"))
                                            and text[PARAGRAPH.match(text).end():][:1].islower()):
            # '(3) ovog članka' after 'stavkom' is a wrapped citation, not paragraph (3)
            out.append(text)
            kinds.append("text")
        elif ITEM.match(text) and (not re.match(r"\d", text) or out and (out[-1].endswith(":") or kinds[-1] == "item"
                                                                          and re.match(r"\d", out[-1]))) \
                and (indented or not out or kinds[-1] != "text" or out[-1].endswith((":", ";", ".")) or kinds[-1] == "item"):
            out.append(text)
            kinds.append("item")
        elif not out or kinds[-1] == "title":
            out.append(text)
            kinds.append("text")
        elif indented and out[-1].endswith((".", ":")) and (kinds[-1] != "item" or text[:1].isupper()
                                                             or text[:1] in "„\""):
            out.append(text)
            kinds.append("text")
        else:
            out[-1] = out[-1] + "\n" + text   # a continuation, joined by the caller
    return out


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("pdf", type=Path)
    parser.add_argument("--table", type=Path, required=True)
    parser.add_argument("--pages")
    parser.add_argument("--raw", action="store_true")
    args = parser.parse_args()
    raw = args.pdf.read_bytes()
    table = load(args.table, raw)
    pages = None
    if args.pages:
        a, _, b = args.pages.partition("-")
        pages = range(int(a), int(b or a) + 1)
    lines = printed_lines(raw, table, pages)
    if args.raw:
        for ln in lines:
            print(f"{ln['page']:>2}{'ab'[ln['column']]} {ln['x0'] - ln['left']:6.1f} {'B' if ln['bold'] else ' '} {ln['text']}")
    else:
        for t in logical_lines(lines):
            print(t.replace("\n", " ⏎ "))
    return 0


if __name__ == "__main__":
    sys.exit(main())
