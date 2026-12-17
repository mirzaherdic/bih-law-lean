#!/usr/bin/env python3
"""Прилог 1 (the List of diseases, conditions and consequences of injury) and Прилог 2 (the proposal form) of the RS
Правилник о условима и поступку за обезбјеђивање медицинске рехабилитације, Službeni glasnik Republike Srpske 49/23,
read glyph by glyph from the Fund's 'Microsoft: Print To PDF' copy of the issue (MH-473).

  python3 scripts/corpus/rs_rehabilitation_annexes_49_23.py FILE.pdf list     print the List's paragraphs
  python3 scripts/corpus/rs_rehabilitation_annexes_49_23.py FILE.pdf form     print the form's paragraphs
  python3 scripts/corpus/rs_rehabilitation_annexes_49_23.py FILE.pdf flags    print what the glyph reader reported
  python3 scripts/corpus/rs_rehabilitation_annexes_49_23.py FILE.pdf joins    print every line-end hyphen undone

FILE is the PDF health_insurance_bylaws.py saves to raw/source.pdf for the 49/23 act (SHA-256 checked against the
glyph table). In that copy Latin letters, digits, punctuation and word spaces are text and every Cyrillic letter is a
filled outline; outline_text.py reads the outlines with the table scripts/corpus/outline_glyphs/rs-pravilnik-o-
medicinskoj-rehabilitaciji-49-23.json (letter case from the height above the baseline, word spaces from the text layer
checked against the gaps).

The List (from under the signature on the PDF's page 5 to page 15) is a ruled table of six columns: diagnosis code
(МКБ), name, the doctor who proposes, medical documentation, time limits for use, duration. Its rules are stroked
paths ('S'), the glyphs filled ones ('f'), so the cells come from the stroked segments alone (stroked_rules): each glyph
belongs to the cell whose rules enclose its middle, as rs_medical_devices_list.page_rows does for a text layer. Within
a cell the glyphs are grouped into printed lines (outline_text.group_lines) and read (outline_text.line_text); a line
with no 'а' or 'е' to measure the x-height on takes the median x-height of the List's lines (letter case). The lines
of a cell are joined as rs_rehabilitation_annexes.cell_text joins them (layout changes only): a space between lines; a
word hyphenated at a line end (a letter and '-' at the end, a lower-case letter next) joined without the hyphen, but for
the compounds in COMPOUNDS, whose hyphen is kept; nothing after a '/' at a line end. A title printed letter-spaced
('1.1. Т У М О Р И') is written without the spaces.

The entry's paragraphs, in the layout of the List of 69/24 (rs_rehabilitation_annexes.py): the header, one line of
six cells joined by " | " (the List of 49/23 has a header of one level); each group title as printed; each row, its six
cells joined by " | ", an empty cell left empty. A row the page break cuts (the part on the next page has an empty
first cell) is one row. The reader stops if a row has another number of cells, the header differs from HEADER, a line
over the table's width is no numbered title, or a glyph is missing from the glyph table.

The form (page 15, from 'ПРИЛОГ 2' under the List to the next act of the issue, which starts at FORM_BOTTOM) is set over
the whole page width: its glyphs are grouped into printed lines in one column. Its title lines are the entry's heading;
every other printed line is a paragraph, as printed (the blanks '____' are text and kept). A label wrapped over two lines
is joined as rs_rehabilitation_annexes.heading_and_body joins it.
"""
import io
import re
import statistics
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import outline_text  # noqa: E402
import pdf_text  # noqa: E402,F401  (vendored pypdf)
import rs_rehabilitation_annexes as annexes  # noqa: E402  (title spacing, form paragraphs)
from pdf_text import pypdf  # noqa: E402
from pypdf.generic import ContentStream  # noqa: E402

TABLE = HERE / "outline_glyphs" / "rs-pravilnik-o-medicinskoj-rehabilitaciji-49-23.json"
FIRST_PAGE, LAST_PAGE = 5, 15
# Page 5: the act's signature block ends above this line; 'ПРИЛОГ 1' and the List's title follow (MH-447).
LIST_TOP = 350.0
# Page 15: the next act of the issue (Правилник о условима и поступку за обезбјеђивање медицинских средстава) starts
# below this line, in two columns; the form ends above it. Checked: the first line read below it in its left column.
FORM_BOTTOM = 165.0
NEXT_ACT = "На основу члана 44. став 12. и члана 101. тачка 3)"
HEADER_Y = 755.0          # the running header (page number, gazette title, date) lies above
EPS = 1.0
COLUMNS = 6
HEADER = ["Шифра дијагнозе (МКБ)", "Назив дијагнозе болести, стања и повреде",
          "Медицинску рехабилитацију предлаже (осим за случајеве директног премјештаја осигураног лица на медицинску "
          "рехабилитацију)", "Медицинска документација", "Рокови за коришћење медицинске рехабилитације", "Трајање"]
LIST_TITLE = ["ПРИЛОГ 1", "ЛИСТА БОЛЕСТИ, СТАЊА И ПОСЉЕДИЦА ПОВРЕДА ЗA КОЈЕ СЕ ОБЕЗБЈЕЂУЈЕ МЕДИЦИНСКА РЕХАБИЛИТАЦИЈА"]
FORM_START = "ПРИЛОГ 2"
# Compounds whose hyphen falls at a line end in a cell of the List and is kept. Counted per read.
COMPOUNDS: dict = {("стручно-", "медицинск"): 0}
CUT: list = []     # codes of the rows a page break cuts, filled by list_and_rest
SPLIT: list = []   # codes of the rows whose right-hand columns are split in two rule rows, filled by list_and_rest
JOINS: list = []   # every line-end hyphen undone or kept: (before, after, kept), filled by join_lines
FLAGS: list = []   # what outline_text.line_text reported, per page


def stroked_rules(reader, page):
    """The stroked straight segments of a page in page space (vertical [(x, y0, y1)], horizontal [(y, x0, x1)]); filled
    paths (the glyphs) are left out."""
    ctm, stack, path, vertical, horizontal = pdf_text.IDENTITY, [], [], [], []

    def point(x, y):
        m = ctm
        return (x * m[0] + y * m[2] + m[4], x * m[1] + y * m[3] + m[5])

    for operands, op in ContentStream(page.get_contents(), reader).operations:
        if op == b"q":
            stack.append(ctm)
        elif op == b"Q":
            ctm = stack.pop() if stack else ctm
        elif op == b"cm":
            ctm = pdf_text.mult(tuple(float(x) for x in operands), ctm)
        elif op == b"m":
            path.append([point(float(operands[0]), float(operands[1]))])
        elif op == b"l" and path:
            path[-1].append(point(float(operands[0]), float(operands[1])))
        elif op in (b"S", b"s"):
            for sub in path:
                for (x0, y0), (x1, y1) in zip(sub, sub[1:]):
                    if abs(x0 - x1) < 0.1 and abs(y0 - y1) > EPS:
                        vertical.append((x0, min(y0, y1), max(y0, y1)))
                    elif abs(y0 - y1) < 0.1 and abs(x0 - x1) > EPS:
                        horizontal.append((y0, min(x0, x1), max(x0, x1)))
            path = []
        elif op in (b"f", b"F", b"f*", b"B", b"b", b"n", b"re"):
            path = []
    return vertical, horizontal


def middle(d: dict) -> tuple[float, float]:
    if d["kind"] == "t":
        return (d["x0"] + d["x1"]) / 2, d["base"] + 0.3 * d["size"]
    return (d["x0"] + d["x1"]) / 2, (d["y0"] + d["y1"]) / 2


def page_rows(reader, page, top: float, bottom: float) -> tuple[list, list]:
    """(rows, outside): the table rows of a page between the baselines top and bottom, top to bottom, each a list of
    cells left to right (each cell a list of glyphs); and the glyphs between top and bottom that lie in no cell."""
    vertical, horizontal = stroked_rules(reader, page)
    cells: dict = {}
    outside = []
    for d in outline_text.page_glyphs(page):
        x, y = middle(d)
        if not (bottom < y < top) or y >= HEADER_Y:
            continue
        left = [v[0] for v in vertical if v[1] - EPS <= y <= v[2] + EPS and v[0] <= x]
        right = [v[0] for v in vertical if v[1] - EPS <= y <= v[2] + EPS and v[0] > x]
        above = [h[0] for h in horizontal if h[1] - EPS <= x <= h[2] + EPS and h[0] > y]
        below = [h[0] for h in horizontal if h[1] - EPS <= x <= h[2] + EPS and h[0] <= y]
        if not (left and right and above and below):
            outside.append(d)
            continue
        key = (round(min(above), 1), round(max(below), 1), round(max(left), 1), round(min(right), 1))
        cells.setdefault(key, []).append(d)
    rows: dict = {}
    for (y_top, y_bottom, x_left, x_right), glyphs in cells.items():
        rows.setdefault((y_top, y_bottom), []).append((x_left, x_right, glyphs))
    out = []
    for (y_top, y_bottom) in sorted(rows, key=lambda k: (-k[0], k[1])):   # a merged (taller) cell before its sub-rows
        found = rows[(y_top, y_bottom)]
        mid = (y_top + y_bottom) / 2
        edges = sorted({round(v[0], 1) for v in vertical if v[1] - EPS <= mid <= v[2] + EPS})
        row = []
        for a, b in zip(edges, edges[1:]):
            row.append([d for c in found if c[0] >= a - EPS and c[1] <= b + EPS for d in c[2]])
        if sum(len(c) for c in row) != sum(len(c[2]) for c in found):
            raise SystemExit(f"rs_rehabilitation_annexes_49_23: glyphs outside the columns of the row at y {y_top}")
        out.append(row)
    return out, outside


def measured_xheight(line: list[dict], table: dict) -> "float | None":
    """The x-height of a printed line, measured as outline_text.line_text measures it (None: no 'а', 'е')."""
    rows = [(d, table.get(d["key"], {})) for d in line if d["kind"] == "o"]
    bases = [d["y0"] for d, r in rows if r and r["char"] not in outline_text.DESCENDERS]
    if not bases:
        return None
    base = statistics.median(bases)
    xh = [d["y1"] - base for d, r in rows if r.get("xheight")]
    return statistics.median(xh) if xh else None


def join_lines(lines: list[str]) -> str:
    """A cell's printed lines as one string (module docstring)."""
    text = ""
    for part in lines:
        if not text:
            text = part
        elif re.search(r"\w-$", text) and part[:1].islower():
            word = re.search(r"(\S+)$", text).group(1)
            compound = [c for c in COMPOUNDS if word.endswith(c[0]) and part.startswith(c[1])]
            for c in compound:
                COMPOUNDS[c] += 1
            JOINS.append((word, part.split(" ")[0], bool(compound)))
            text = text + part if compound else text[:-1] + part
        elif re.search(r"\S/$", text):
            text += part
        else:
            text += " " + part
    return text


def read_lines(glyphs: list[dict], table: dict, xheight: float, page: int) -> list[str]:
    flags: list[str] = []
    out = [" ".join(outline_text.line_text(line, table, flags, xheight, one_letter_words=True).split())
           for line in outline_text.group_lines(glyphs)]
    FLAGS.extend(f"page {page}: {f}" for f in flags)
    out = [t for t in out if t]
    unknown = [t for t in out if outline_text.UNKNOWN in t]
    if unknown:
        raise SystemExit(f"rs_rehabilitation_annexes_49_23: shapes missing from {TABLE.name} on page {page}: {unknown[:3]}")
    return out


def check_file(raw: bytes) -> dict:
    import hashlib
    import json
    meta = json.loads(TABLE.read_text(encoding="utf8"))
    digest = hashlib.sha256(raw).hexdigest()
    if digest != meta["sha256"]:
        raise SystemExit(f"{TABLE.name}: the PDF's SHA-256 is {digest}, not {meta['sha256']}")
    return outline_text.load_table(TABLE)


def pages(raw: bytes, table: dict):
    """(page number, page rows, glyphs outside the table) for pages 5-15, the List's part of each."""
    reader = pypdf.PdfReader(io.BytesIO(raw))
    out = []
    for number in range(FIRST_PAGE, LAST_PAGE + 1):
        page = reader.pages[number - 1]
        top = LIST_TOP if number == FIRST_PAGE else HEADER_Y
        bottom = form_top(page, table) if number == LAST_PAGE else float("-inf")
        rows, outside = page_rows(reader, page, top, bottom)
        if number == LAST_PAGE:
            outside = [d for d in outline_text.page_glyphs(page) if FORM_BOTTOM < middle(d)[1] <= bottom]
        out.append((number, rows, outside))
    return out


def form_top(page, table: dict) -> float:
    """The line between the List and the form on page 15: the top of the line 'ПРИЛОГ 2' (the form draws rules too, so
    the List's rows end there)."""
    glyphs = [d for d in outline_text.page_glyphs(page) if FORM_BOTTOM < middle(d)[1] < HEADER_Y]
    for line in outline_text.group_lines(glyphs):
        if outline_text.line_text(line, table, []) == FORM_START:
            return max(d["y1"] for d in line) + 0.5
    raise SystemExit(f"rs_rehabilitation_annexes_49_23: no {FORM_START!r} on page {LAST_PAGE}")


def list_and_rest(raw: bytes):
    """(title lines, the List's paragraphs, the glyphs under the List on page 15)."""
    table = check_file(raw)
    for c in COMPOUNDS:
        COMPOUNDS[c] = 0
    JOINS.clear()
    CUT.clear()
    SPLIT.clear()
    FLAGS.clear()
    found = pages(raw, table)
    measured = [x for _, rows, _ in found for row in rows if len(row) == COLUMNS for cell in row
                for line in outline_text.group_lines(cell) for x in [measured_xheight(line, table)] if x]
    xheight = statistics.median(measured)
    title, form = [], []
    paragraphs: list[str] = []
    previous = None
    for number, rows, outside in found:
        if number == FIRST_PAGE:
            title = read_lines(outside, table, xheight, number)
        elif number == LAST_PAGE:
            form = outside
        elif outside:
            stray = read_lines(outside, table, xheight, number)
            if stray:
                raise SystemExit(f"rs_rehabilitation_annexes_49_23: text outside the table on page {number}: {stray[:3]}")
        for index, row in enumerate(rows):
            cells = []
            for cell in row:
                joined = len(JOINS)
                cells.append(join_lines(read_lines(cell, table, xheight, number)))
                glyphs = sum(1 for d in cell if d["kind"] == "o" or d["ch"].strip())
                undone = sum(1 for j in JOINS[joined:] if not j[2])
                if glyphs != len(re.sub(r"\s", "", cells[-1])) + undone:
                    raise SystemExit(f"rs_rehabilitation_annexes_49_23: page {number}: a cell of {glyphs} glyphs reads "
                                     f"as {cells[-1]!r}")
            if not paragraphs:   # the header
                if cells != HEADER:
                    raise SystemExit(f"rs_rehabilitation_annexes_49_23: the header differs from HEADER: {cells!r}")
                paragraphs.append(" | ".join(cells))
                continue
            if len(cells) == 1:
                text = annexes.unspace(cells[0])
                if not annexes.TITLE.match(text):
                    raise SystemExit(f"rs_rehabilitation_annexes_49_23: a line over the whole width that is no title: "
                                     f"{text!r}")
                paragraphs.append(text)
                previous = None
                continue
            if len(cells) != COLUMNS:
                raise SystemExit(f"rs_rehabilitation_annexes_49_23: a row of {len(cells)} cells: "
                                 f"{' | '.join(cells)[:120]!r}")
            if not cells[0]:
                if previous is None:
                    raise SystemExit(f"rs_rehabilitation_annexes_49_23: a row with no code: {' | '.join(cells)[:120]!r}")
                if any(b and re.search(r"\w-$", a) for a, b in zip(previous, cells)):
                    raise SystemExit(f"rs_rehabilitation_annexes_49_23: a word hyphenated across a page break: "
                                     f"{previous[0]!r}")
                if index == 0:
                    CUT.append(previous[0])
                elif not SPLIT or SPLIT[-1] != previous[0]:
                    SPLIT.append(previous[0])
                previous[:] = [(a + " " + b).strip() if b else a for a, b in zip(previous, cells)]
                paragraphs[-1] = " | ".join(previous)
                continue
            previous = list(cells)
            paragraphs.append(" | ".join(previous))
    if title != LIST_TITLE:
        raise SystemExit(f"rs_rehabilitation_annexes_49_23: the lines above the List are not {LIST_TITLE!r}: {title!r}")
    unused = [c for c, n in COMPOUNDS.items() if not n]
    if unused:
        raise SystemExit(f"rs_rehabilitation_annexes_49_23: COMPOUNDS not found at a line end: {unused}")
    return title, paragraphs, form, table, xheight


CODE = re.compile(r"(?<![\w.])[A-Z] ?\d\d(?:\.\d+)?(?!\w)")
CYRILLIC_CODE = re.compile(r"^[А-ЯЂЈЉЊЋЏ]\d\d(?:\.\d+)?$")


def check_codes(raw: bytes, paragraphs: list[str]) -> list[str]:
    """Every diagnosis code of the text layer on the List's part of pages 5-15 (pdf_text, independent of the glyph
    reader) is in the entry's first column once, in the same order; returns the codes written there with a Cyrillic
    first letter (an outline glyph, so not in the text layer: its digits are)."""
    reader = pypdf.PdfReader(io.BytesIO(raw))
    interpreter = pdf_text.PageReader(reader)
    table = outline_text.load_table(TABLE)
    layer = []
    for number in range(FIRST_PAGE, LAST_PAGE + 1):
        page = reader.pages[number - 1]
        top = LIST_TOP if number == FIRST_PAGE else HEADER_Y
        bottom = form_top(page, table) if number == LAST_PAGE else float("-inf")
        for line in pdf_text.to_lines(interpreter.page(page)):
            if bottom < line.y < top:
                layer += CODE.findall(pdf_text.unmark(line.text))
    column = " ".join(p.split(" | ")[0] for p in paragraphs[1:] if " | " in p)
    latin = CODE.findall(column)
    cyrillic = [c for c in column.split() if CYRILLIC_CODE.match(c)]
    rest = [w for w in CODE.sub(" ", column).split() if not CYRILLIC_CODE.match(w)]
    if latin != layer or rest:
        raise SystemExit(f"rs_rehabilitation_annexes_49_23: the codes of the entry differ from the text layer's: "
                         f"{len(latin)} against {len(layer)}; not codes: {rest[:5]}")
    return cyrillic


def form_lines(raw: bytes) -> tuple[str, list[str]]:
    """The form's heading and paragraphs (module docstring)."""
    _, _, form, table, xheight = list_and_rest(raw)
    lines = read_lines(form, table, xheight, LAST_PAGE)
    if FORM_START not in lines:
        raise SystemExit(f"rs_rehabilitation_annexes_49_23: no {FORM_START!r} under the List: {lines[:3]!r}")
    lines = lines[lines.index(FORM_START) + 1:]
    nxt = outline_text.read(raw, table, range(LAST_PAGE, LAST_PAGE + 1), {LAST_PAGE: FORM_BOTTOM})
    if not nxt or not nxt[0][0].startswith(NEXT_ACT):
        raise SystemExit(f"rs_rehabilitation_annexes_49_23: the next act does not start under {FORM_BOTTOM}: {nxt[:1]!r}")
    return annexes.heading_and_body(lines)


def entries(raw: bytes) -> list[dict]:
    """The entries "Prilog 1" and "Prilog 2" of 49/23."""
    title, body, _, _, _ = list_and_rest(raw)
    check_codes(raw, body)
    heading, form = form_lines(raw)
    return [{"article": "Prilog 1", "heading": title[1], "paragraphs": body},
            {"article": "Prilog 2", "heading": heading, "paragraphs": form}]


def main() -> int:
    import argparse
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("file")
    parser.add_argument("what", choices=["list", "form", "flags", "joins", "codes"])
    args = parser.parse_args()
    raw = Path(args.file).read_bytes()
    if args.what == "form":
        heading, body = form_lines(raw)
        print(heading)
        print("\n".join(body))
        return 0
    title, body, _, _, _ = list_and_rest(raw)
    if args.what == "list":
        print("\n".join(title))
        print("\n".join(body))
    elif args.what == "codes":
        print("codes with a Cyrillic first letter:", " ".join(check_codes(raw, body)))
        print("rows cut by a page break:", "; ".join(CUT))
        print("rows split in sub-rows:", "; ".join(SPLIT))
    elif args.what == "flags":
        print("\n".join(FLAGS))
    else:
        for before, after, kept in JOINS:
            print(f"{'kept  ' if kept else 'joined'} {before} {after}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
