#!/usr/bin/env python3
"""Прилог 1 (the List of medical devices) of the RS Правилник о условима и поступку за обезбјеђивање медицинских
средстава, as replaced by the amending rulebook of Službeni glasnik Republike Srpske 28/26 (its čl. 1; MH-456).

  python3 scripts/corpus/rs_medical_devices_list.py FILE.pdf [--groups 5]   print the rows (FILE: the 28/26 pages)

health_insurance_bylaws.py calls annex_entry() on the 28/26 file it saved to raw/ and appends the entry "Prilog 1"
after the articles (corpus/README.md: annexes of a bylaw are entries after the articles, named as the act names them).

The List is a table of 15 columns printed over many gazette pages, its cells several narrow lines high. The text
layer gives each cell's lines, but cells on one baseline run together and lines alone do not say which column a word
is in, so the cells are read from the table's own rules: the PDF draws every cell border as a stroked line, and each
glyph belongs to the cell whose vertical rules (left and right) and horizontal rules (above and below) enclose its
middle. Layout only changes: within a cell its lines are joined by a space, and a word hyphenated at a line end
(a letter and '-' at the end, a lower-case letter next) is joined without the hyphen, but for the compounds in
COMPOUNDS (corpus/README.md allows
whitespace and hyphenation changes only); after a '/' that follows a letter or full stop at a line end no space is put ('Акрилат/' + 'метал.').

The entry's paragraphs, as fbih_capital.py writes tables (MH-322): the two header rows first, each a line of its 15
cells joined by " | " (a header cell merged over several columns or both rows repeated in each); then each title row
(a group '5. ДЕНТАЛНА МЕДИЦИНСКА СРЕДСТВА' or subgroup '5.1. …', one cell over the whole width) and each note
printed over the whole width under a subgroup's rows ('Прво одобравање …', '* У одређеним …'), as printed; then each
device row, its 15 cells joined by " | ", an empty cell left empty. A row the page break cuts is one row: the part on
the next page (its first column empty) is appended cell by cell. The reader stops the build if a row has another
number of cells, or a device row's number is not the next one of its subgroup (or, right after a note, 1.: the
List numbers the rows after the note under 1.6 anew with no title, kept as printed and listed in RESTARTS).
"""
import io
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import pdf_text  # noqa: E402  (vendored pypdf and the glyph reader)
from pdf_text import pypdf  # noqa: E402
from pypdf.generic import ContentStream  # noqa: E402

START = "ПРИЛОГ 1"
TITLE = "ЛИСТА МЕДИЦИНСКИХ СРЕДСТАВА КОЈА СЕ ФИНАНСИРАЈУ ИЗ СРЕДСТАВА ОБАВЕЗНОГ ЗДРАВСТВЕНОГ ОСИГУРАЊЕ"
END = "ПРИЛОГ 2"
COLUMNS = 15
# The header as printed (two rows; 'Надлежност за прописивање или одобравање мед. средства' spans three columns).
HEADER_TOP = ["Редни бр.", "Шифра мед. средства", "Назив медицинског средства", "Медицинско средство предлаже",
              "Надлежност за прописивање или одобравање мед. средства",
              "Надлежност за прописивање или одобравање мед. средства",
              "Надлежност за прописивање или одобравање мед. средства",
              "Медицинско средство подлијеже враћању", "Оцјена функционалности",
              "Могућа поправка мед. средства у току рока трајања",
              "Рок траjaња медицинског средства / количина медицинског средства",
              "Медицинске индикације и услови за остваривање права на медицинско средство",
              "Израда – стандард материјала медицинског средства", "Уговорни испоручилац", "Члан из Правилника"]
SUB = {4: "Изабр. др породичне мед./педијатар", 5: "Доктор специјалиста", 6: "Рјешење Фонда"}
HEADING = re.compile(r"^\d+\.(?:\d+\.?)*\s?[^\d\s|.]")
ROW = re.compile(r"^(\d+)\.$")
EPS = 1.0
# Compounds the List writes with a hyphen that falls at a line end: the hyphen is kept (no space). Read on the text:
# 'Еластично-компресивна' is printed with its hyphen inside a line too; the others join two words ('кољено-титан',
# 'кољено-челик': knee joint and its material; 'анатомско-контактно', 'уздужно-овално') or a Latin name and a Serbian
# suffix ('Cobb-ов'). Every other line-end hyphen before a lower-case letter is a syllable break (the List writes
# 'вишеосовинско', 'термопластичне', 'цервикоторакостернална', 'максилофацијалне' inside a line). Counted per build.
COMPOUNDS = {("Cobb-", "ов"): 0, ("Еластично-", "компресивн"): 0, ("анатомско-", "контактно"): 0,
             ("кољено-", "титан"): 0, ("кољено-", "челик"): 0, ("уздужно-", "овално"): 0}
RESTARTS: list = []   # device rows numbered 1. again after a note with no title before them (filled by lines())


def rules(reader, page):
    """The stroked straight segments of a page in page space: (vertical [(x, y0, y1)], horizontal [(y, x0, x1)])."""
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
        elif op == b"re":
            x, y, w, h = (float(v) for v in operands)
            path.append([point(x, y), point(x + w, y), point(x + w, y + h), point(x, y + h), point(x, y)])
        elif op in (b"S", b"s", b"f", b"F", b"f*", b"B", b"b", b"n"):
            if op != b"n":
                for sub in path:
                    for (x0, y0), (x1, y1) in zip(sub, sub[1:]):
                        if abs(x0 - x1) < 0.1 and abs(y0 - y1) > EPS:
                            vertical.append((x0, min(y0, y1), max(y0, y1)))
                        elif abs(y0 - y1) < 0.1 and abs(x0 - x1) > EPS:
                            horizontal.append((y0, min(x0, x1), max(x0, x1)))
            path = []
    return vertical, horizontal


def cell_text(pieces):
    """A cell's glyphs as one string: its lines (pdf_text.to_lines) joined as the module docstring says."""
    text = ""
    for line in pdf_text.to_lines(pieces):
        part = pdf_text.unmark(line.text)
        if not text:
            text = part
        elif re.search(r"\w-$", text) and part[:1].islower():
            compound = [c for c in COMPOUNDS if text.endswith(c[0]) and part.startswith(c[1])]
            for c in compound:
                COMPOUNDS[c] += 1
            text = text + part if compound else text[:-1] + part
        elif re.search(r"\S/$", text):
            text += part
        else:
            text += " " + part
    return text


def page_rows(reader, page, interpreter, top=None, bottom=None, cell=None):
    """The table rows of a page, top to bottom: each a list of cell texts, left to right. top/bottom: only glyphs below
    / above these baselines (the first and last page of the List hold other text). cell: the function that joins a
    cell's glyphs (cell_text; rs_rehabilitation_annexes.py passes its own)."""
    cell = cell or cell_text
    vertical, horizontal = rules(reader, page)
    cells: dict = {}
    for p in interpreter.page(page):
        if not p.text.strip():
            continue
        x, y = (p.x0 + p.x1) / 2, p.y + 0.3 * p.size
        if (top is not None and p.y >= top) or (bottom is not None and p.y <= bottom):
            continue
        left = [v[0] for v in vertical if v[1] - EPS <= y <= v[2] + EPS and v[0] <= x]
        right = [v[0] for v in vertical if v[1] - EPS <= y <= v[2] + EPS and v[0] > x]
        above = [h[0] for h in horizontal if h[1] - EPS <= x <= h[2] + EPS and h[0] > y]
        below = [h[0] for h in horizontal if h[1] - EPS <= x <= h[2] + EPS and h[0] <= y]
        if not (left and right and above and below):
            continue   # outside the table (running header, page number)
        key = (round(min(above), 1), round(max(below), 1), round(max(left), 1), round(min(right), 1))
        cells.setdefault(key, []).append(p)
    rows: dict = {}
    for (y_top, y_bottom, x_left, x_right), pieces in cells.items():
        rows.setdefault((y_top, y_bottom), []).append((x_left, x_right, pieces))
    out = []
    for (y_top, y_bottom) in sorted(rows, key=lambda k: -k[0]):
        found = sorted(rows[(y_top, y_bottom)], key=lambda c: c[0])
        # the cell borders of this row: every vertical rule crossing its middle, so that empty cells are kept
        middle = (y_top + y_bottom) / 2
        edges = sorted({round(v[0], 1) for v in vertical if v[1] - EPS <= middle <= v[2] + EPS})
        texts = []
        for a, b in zip(edges, edges[1:]):
            inside = [c for c in found if c[0] >= a - EPS and c[1] <= b + EPS]
            texts.append(" ".join(cell(c[2]) for c in inside))
        out.append(texts)
    return out


def table(raw: bytes) -> list[list[str]]:
    """All rows of the List, in order, from the first page after the title to the line before 'ПРИЛОГ 2'."""
    reader = pypdf.PdfReader(io.BytesIO(raw))
    interpreter = pdf_text.PageReader(reader)
    rows, inside = [], False
    for page in reader.pages:
        lines = pdf_text.to_lines(interpreter.page(page))
        texts = [pdf_text.unmark(line.text) for line in lines]
        top = bottom = None
        if not inside:
            if TITLE not in texts:
                continue
            inside = True
            top = lines[texts.index(TITLE)].y
        if END in texts:
            bottom = lines[texts.index(END)].y
        rows += page_rows(reader, page, interpreter, top, bottom)
        if bottom is not None:
            return rows
    raise SystemExit(f"rs_medical_devices_list: no {END!r} after the List")


def lines(raw: bytes) -> list[str]:
    """The paragraphs of the entry "Prilog 1" (module docstring), checked."""
    for c in COMPOUNDS:
        COMPOUNDS[c] = 0
    rows = table(raw)
    first = next(i for i, cells in enumerate(rows) if len(cells) == 1)
    head = rows[:first]
    if len(head) != 3 or len(head[0]) != COLUMNS or len(head[2]) != COLUMNS:
        raise SystemExit(f"rs_medical_devices_list: the header is not the three rule rows expected: {head!r}")
    merged = [c for c in head[1] if c]
    top = [merged[0] if i in SUB else c for i, c in enumerate(head[0])]
    sub = [head[2][i] if i in SUB else c for i, c in enumerate(head[0])]
    if top != HEADER_TOP or sub != [SUB.get(i, h) for i, h in enumerate(HEADER_TOP)] or len(merged) != 1:
        raise SystemExit(f"rs_medical_devices_list: the header differs from HEADER_TOP and SUB: {top!r} {sub!r}")
    RESTARTS.clear()
    after_note = False
    out, expected, previous = [" | ".join(top), " | ".join(sub)], None, None
    body = rows[first:]
    for cells in body:
        if len(cells) == 1:
            out.append(cells[0])   # a title, or a note printed over the whole width under a subgroup's rows
            after_note = not HEADING.match(cells[0])
            if not after_note:
                expected = 1
            previous = None
            continue
        if len(cells) != COLUMNS:
            raise SystemExit(f"rs_medical_devices_list: a row of {len(cells)} cells: {' | '.join(cells)[:120]!r}")
        if not cells[0] and previous is not None:   # the rest of a row the page break cut
            previous[:] = [(a + " " + b).strip() if b else a for a, b in zip(previous, cells)]
            out[-1] = " | ".join(previous)
            continue
        number = ROW.match(cells[0])
        if number and after_note and int(number.group(1)) == 1 != expected:   # numbering starts again, no title
            RESTARTS.append(f"{cells[1]} {cells[2]}")
            expected = 1
        after_note = False
        if not number or int(number.group(1)) != expected:
            raise SystemExit(f"rs_medical_devices_list: row {cells[0]!r} where {expected}. was expected "
                             f"({' | '.join(cells)[:100]!r})")
        expected += 1
        previous = list(cells)
        out.append(" | ".join(previous))
    unused = [c for c, n in COMPOUNDS.items() if not n]
    if unused:
        raise SystemExit(f"rs_medical_devices_list: COMPOUNDS not found at a line end: {unused}")
    return out


def annex_entry(raw: bytes) -> dict:
    return {"article": "Prilog 1", "heading": TITLE, "paragraphs": lines(raw)}


def main() -> int:
    import argparse
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("file")
    parser.add_argument("--groups", help="only the rows of these groups (comma-separated numbers)")
    args = parser.parse_args()
    groups = set(args.groups.split(",")) if args.groups else None
    group = None
    for line in lines(Path(args.file).read_bytes()):
        title = re.match(r"^(\d+)\. ", line)
        if title and HEADING.match(line) and " | " not in line:
            group = title.group(1)
        if groups is None or group in groups or group is None:
            print(line)
    return 0


if __name__ == "__main__":
    sys.exit(main())
