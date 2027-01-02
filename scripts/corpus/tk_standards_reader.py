"""Reads an act of Službene novine Tuzlanskog kantona by position (MH-3201; used by tk_standards.py).

The gazette sets its text in two columns, parts of some pages across both, always with a first-line indent. So:
  * a line that crosses the gutter divides its page into bands; a band is read left column first, then the right one;
  * an indented line starts a paragraph or list item, a line at the edge of its column goes on the one before;
  * bold 'Član N.' opens an article, the bold lines under it are its title, other bold lines a division;
  * a ruled table is read from its ruling lines (bpk_standards.Table), one paragraph per row, cells joined by ' | '.
"""
import io
import re
import sys
import unicodedata
from collections import Counter
from dataclasses import dataclass
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bpk_standards as bpk  # noqa: E402
import pdf_text  # noqa: E402
import tk_education as tk  # noqa: E402

YU = dict(zip("abcčćdđefghijklmnoprsštuvzžwqxABCČĆDĐEFGHIJKLMNOPRSŠTUVZŽWQX[]@^\\{}`~|",
              "абцчћдђефгхијклмнопрсштувзжњљџАБЦЧЋДЂЕФГХИЈКЛМНОПРСШТУВЗЖЊЉЏШЋЖЧЂшћжчђ"))
YU["“"] = "„"
# the column edges of the issues from 2022 on, by the page's parity
EDGES = {"": ({0: 57, 1: 301}, {0: 62, 1: 306})}
GUTTER, TOP, BOTTOM = 297.5, 780, 40     # the running header's baseline is above TOP (764 in the issues to 2019)
ARTICLE = re.compile(r"^(Član|Članak|Члан|Чланак)\s?(\d+)\s?([a-zа-ш]?)\.?$")
FIGURE = re.compile(r"^[\d,]+$")
LABEL = re.compile(r"^(\(\d+[a-zа-ш]?\)|[^\W\d_]{1,2}\)|\d{1,2}\.?\)|\d{1,2}\.\s|[-–•−])")


@dataclass
class Item:
    page: int
    text: str
    bold: bool
    indent: float        # from the edge of its column
    centred: bool
    row: bool = False


def decoded(piece, kind: str):
    if kind == "yu" and ("Cir-" in piece.font or "Cirilica" in piece.font):
        piece.text = "".join(YU.get(c, c) for c in piece.text)
    return piece


def superscripts(text: str) -> str:
    """'m' + a raised 2 or 3 is m² or m³."""
    text = re.sub(f"{pdf_text.MARK_OPEN}\\s*([23])\\s*{pdf_text.MARK_CLOSE}", lambda m: "²³"[int(m[1]) - 2], text)
    return pdf_text.unmark(text)


def edges(lines: list, common: dict | None = None) -> dict:
    """The left and right edge of each column: the commonest start and end of its wide lines."""
    out = {}
    for side in (0, 1):
        wide = [ln for ln in lines if (ln.x0 > GUTTER - 20) == bool(side) and ln.x1 - ln.x0 > 120]
        if wide:
            starts = Counter(round(ln.x0) for ln in wide)
            usual = [s for s in starts if starts[s] + starts[s + 1] >= 3] or list(starts)
            out[side] = (min(usual), max(ln.x1 for ln in wide))
    for side, (left, right) in out.items():     # a page whose column holds list items only: the edge the other pages have
        if common and side in common and 8 < left - common[side] < 40:
            out[side] = (common[side], right)
    return out


def page_items(number: int, page, reader, interpreter, kind: str, top: float = TOP, common: dict | None = None) -> list[Item]:
    horizontal, vertical = bpk.ruled_segments(reader, page)
    tables = [bpk.Table(*c) for c in bpk.clusters(horizontal, vertical)]
    tables = [t for t in tables if t.box[2] - t.box[0] > 100 and t.box[1] < top]     # smaller ones are outlines of bold letters
    rest = []
    for piece in interpreter.page(page):
        piece = decoded(piece, kind)
        table = next((t for t in tables if t.holds(piece)), None)
        if table:
            table.add(piece)
        elif BOTTOM < piece.y < top:
            rest.append(piece)
    lines = pdf_text.to_lines(rest)
    sides = edges(lines, common)
    full = lambda x0, x1: x0 < GUTTER - 12 and x1 > GUTTER + 12  # noqa: E731
    things = [(ln.y, ln.x0, ln.x1, ln) for ln in lines] + [((t.box[3] - 8), t.box[0], t.box[2], t) for t in tables if t.pieces]
    things += [(s[1], s[0], s[2], None) for s in horizontal if s[2] - s[0] > 400 and s[1] < top     # the dashed line between two acts
               and not any(t.box[1] - 5 < s[1] < t.box[3] + 5 for t in tables)]
    things.sort(key=lambda t: -t[0])
    ordered, band = [], []

    def flush():
        ordered.extend([t for t in band if t[1] < GUTTER - 12] + [t for t in band if t[1] >= GUTTER - 12])
        band.clear()
    for thing in things:
        if full(thing[1], thing[2]):
            flush()
            ordered.append(thing)
        else:
            band.append(thing)
    flush()
    out = []
    for _, x0, x1, thing in ordered:
        if thing is None:
            continue
        if isinstance(thing, bpk.Table):
            out += [Item(number, row, False, 0, False, True) for row in table_rows(thing)]
            continue
        side = int(x0 >= GUTTER - 12)
        left, right = sides.get(side, (x0, x1))
        if full(x0, x1) and 1 in sides:
            right = sides[1][1]
        elif side and x0 - left > 250:
            left = sides[0][0]
        a, b = x0 - left, right - x1
        out.append(Item(number, unicodedata.normalize("NFC", superscripts(thing.text)), "Bold" in thing.font_start and "Bold" in thing.font_end,
                        a, a > 25 and abs(a - b) < 12 or a > 60))
    return out


def figures(table) -> list[str]:
    """A table ruled as one column whose figures stand at its right edge (12/22, p. 1416–1417): the figure of each row as a cell."""
    out = []
    for r in range(len(table.ys) - 1):
        pieces = table.pieces.get((r, 0), [])
        right = [p for p in pieces if FIGURE.match(p.text.strip()) and p.x0 > table.box[2] - 32]
        right = right if any(p.text.strip().isdigit() for p in right) else []
        table.pieces[r, 0] = [p for p in pieces if p not in right]
        out.append("".join(p.text.strip() for p in sorted(right, key=lambda p: p.x0)))
    return out


def table_rows(table) -> list[str]:
    beside = figures(table) if len(table.xs) == 2 else []
    for pieces in table.pieces.values():     # left to right on each baseline, a raised figure on that of its word
        base: list[float] = []
        size = max((p.size for p in pieces), default=0)
        for y in sorted({p.y for p in pieces if p.size > 0.85 * size}, reverse=True):
            if not base or base[-1] - y > 0.4 * size:
                base.append(y)
        pieces.sort(key=lambda p: (min(range(len(base)), key=lambda i: abs(base[i] - p.y + (0.35 * size if p.size < 0.85 * size else 0))), p.x0))
    table.pieces = {key: pieces for key, pieces in table.pieces.items() if pieces}
    beside = [f for r, f in enumerate(beside) if (r, 0) in table.pieces]
    out = []
    for number, row in enumerate(table.rows([])):
        row += [[beside[number]]] if beside and beside[number] else []
        cells = [superscripts(" ".join(" ".join(cell).split())) for cell in row]
        while cells and not cells[-1]:
            cells.pop()
        out.append(" | ".join(cells).strip())
    return out


class NoForms(pdf_text.PageReader):
    """Leaves out what a page draws through forms (8/19, p. 778: clipped copies of whole pages, each showing one table)."""

    def run(self, operations, resources, ctm, depth):
        return super().run([o for o in operations if o[1] != b"Do"], resources, ctm, depth)


def read(raw: bytes, first: int, last: int, kind: str = "", top: float = TOP) -> list[Item]:
    """The items of the pages first … last (1-based). kind: 'glyph' (fonts without a map to letters), 'yu' (Cyrillic drawn on Latin
    code points, no forms)."""
    reader = pdf_text.pypdf.PdfReader(io.BytesIO(raw))
    interpreter = tk.GlyphReader(reader, None, False) if kind == "glyph" else (NoForms if kind == "yu" else pdf_text.PageReader)(reader, None, False)
    return [item for n in range(first, last + 1) for item in page_items(n, reader.pages[n - 1], reader, interpreter, kind, top, EDGES[kind][n % 2] if kind in EDGES else None)]
