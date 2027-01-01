#!/usr/bin/env python3
"""Text of a PDF with a text layer, as lines for fetch_act.py.

  pdf_text.py FILE.pdf [--raw]      print the lines (--raw: before headers are dropped and lines joined)

pypdf (vendored wheel, pinned in requirements.txt) reads the file's objects, fonts and content
streams. The glyphs are laid out here rather than with pypdf's extract_text, because that ignores
/ActualText: InDesign PDFs such as the BiH Constitution draw word spaces and soft hyphens with
the same glyph and tell them apart only by /ActualText.

Steps:
  1. glyphs with their positions, /ActualText replacing the glyphs it covers;
  2. glyphs into lines by baseline, in content-stream order (keeps columns apart);
  3. running headers, footers and page numbers dropped (same text, digits aside, at the top or
     bottom edge of many pages, or a bare page number in the margin; see drop_running);
  4. footnotes and their marks dropped (listed on stderr; see drop_footnotes);
  5. lines of one paragraph joined; hyphenation at line ends and soft hyphens undone
     (corpus/README.md allows whitespace and hyphenation changes only).

No OCR: pages without a text layer give no lines, and a PDF without any text is refused.
"""
import gzip
import hashlib
import io
import json
import math
import os
import re
import sys
import tempfile
import time
import unicodedata
import zlib
from dataclasses import dataclass, field
from pathlib import Path

PYPDF_VERSION = "7.3.1"
PYPDF_WHEEL = Path(__file__).resolve().parent / "vendor" / f"pypdf-{PYPDF_VERSION}-py3-none-any.whl"
# The vendored wheel first: this module uses pypdf's Font class, which is not public API.
sys.path.insert(0, str(PYPDF_WHEEL))
import pypdf  # noqa: E402
from pypdf.generic import ContentStream, DictionaryObject, NameObject  # noqa: E402
from pypdf.generic._font import Font  # noqa: E402

if pypdf.__version__ != PYPDF_VERSION:
    raise ImportError(f"pdf_text.py needs pypdf {PYPDF_VERSION} from {PYPDF_WHEEL}, got {pypdf.__version__}")

IDENTITY = (1.0, 0.0, 0.0, 1.0, 0.0, 0.0)
MARGIN = 0.12            # top and bottom share of the page searched for running headers and footers
SOFT_HYPHEN = "\u00ad"
# Gap between glyphs, as a share of the font size, read as a word space. Tightly justified gazette columns
# need less: Službene novine Kantona Sarajevo 24/17 sets word gaps from 0.15 em (ks_spatial.py uses 0.08).
SPACE_GAP = 0.2
MARK_OPEN, MARK_CLOSE = "\ue000", "\ue001"   # private-use characters put around superscripts
PAGE_NUMBER = re.compile(r"^[-–—\s]*((Strana|Stranica|Str\.|Страна|Стр\.)\s*)?\d{1,4}[-–—\s]*$", re.IGNORECASE)
# Lines that start a new unit and are never joined to the line before.
ITEM = re.compile(r"^(\(\d+[a-zа-я]?\)|\d+[a-zа-я]?\.\s|\d{1,2}\)\s|[a-zа-шђјљњћџ][).]\s|[ivx]{1,4}\.\s|[-–•▪]\s)")
# A line that ends inside a cross-reference ("u vezi s članom", "člana 290. stav") goes on with
# the number on the next line ("45. stav 4."), which would otherwise look like a list item.
REFERENCE_END = re.compile(r"((?:^|\s)\(?(član|člana|članu|članom|čl\.|stav|stava|stavu|st\.|tačka|tačke|tački|t\.|"
                           r"члан|члана|члану|чланом|чл\.|став|става|ст\.|тачка|тачке|т\.)|\d+\.\s*(i|и))$")


@dataclass
class Piece:
    """Text drawn at one place: one glyph, or the /ActualText of a marked span."""
    x0: float
    x1: float
    y: float
    size: float
    font: str
    text: str


@dataclass
class Line:
    x0: float
    x1: float
    y: float
    size: float
    font_start: str
    font_end: str
    text: str
    chars: dict = field(default_factory=dict)   # characters per font size, for the line's size


def mult(m, n):
    """m × n for PDF matrices [a b c d e f] (row vectors: the point is multiplied from the left)."""
    a, b, c, d, e, f = m
    a2, b2, c2, d2, e2, f2 = n
    return (a * a2 + b * c2, a * b2 + b * d2, c * a2 + d * c2, c * b2 + d * d2,
            e * a2 + f * c2 + e2, e * b2 + f * d2 + f2)


def translate(tx, ty, m):
    return mult((1.0, 0.0, 0.0, 1.0, tx, ty), m)


class PageReader:
    """Interprets a page's content stream (and its form XObjects) into Pieces."""

    def __init__(self, reader: pypdf.PdfReader, outline=None, skip_white: bool = False):
        self.reader = reader
        # skip_white: drop glyphs filled in white or drawn invisibly (Tr 3). Službeni glasnik USK pads indents
        # with white full stops (".....samouprave", "(1).Na", MH-148); they advance the line but are not seen.
        self.skip_white = skip_white
        self.fonts: dict = {}
        self.warned = False   # something was reported on stderr: page_lines does not cache such a result
        self.pieces: list[Piece] = []
        # outline(subpaths, size) -> str | (str, rise) | None: reads a filled path drawn between glyphs as a
        # letter (Win2PDF draws letters its fonts lack as outlines: win2pdf.py). subpaths are point lists in
        # page space (y up), size the font size of the last glyph drawn. The letter's baseline is its lowest
        # point, or `rise` em below it (quotation marks). None (the default): paths are ignored.
        self.outline = outline

    def font(self, resources, name):
        """(identity, Font) of a font resource; None (its text is skipped) if it cannot be read."""
        fonts = (resources.get("/Font") or DictionaryObject()).get_object()
        ref = fonts.raw_get(name) if name in fonts else None
        if ref is None:
            self.warned = True
            print(f"pdf: font {name} not in the page resources; its text is skipped", file=sys.stderr)
            return None
        key = (ref.idnum, ref.generation) if hasattr(ref, "idnum") else id(ref)
        if key not in self.fonts:
            try:
                font = Font.from_font_resource(ref.get_object())
            except Exception as error:  # noqa: BLE001 (a broken font must not stop the whole act)
                self.warned = True
                print(f"pdf: font {name} unreadable ({error}); its text is skipped", file=sys.stderr)
                self.fonts[key] = None
            else:
                # Font identity for joining lines: the base font without the subset prefix ("ABCDEF+").
                self.fonts[key] = (re.sub(r"^[A-Z]{6}\+", "", font.name), font)
        return self.fonts[key]

    def page(self, page) -> list[Piece]:
        self.pieces = []
        contents = page.get_contents()
        if contents is not None:
            self.run(contents.operations, page.get("/Resources") or DictionaryObject(), IDENTITY, 0)
        return self.pieces

    def run(self, operations, resources, ctm, depth):
        resources = resources.get_object()
        gs = {"ctm": ctm, "font": None, "size": 0.0, "Tc": 0.0, "Tw": 0.0, "Tz": 1.0, "TL": 0.0, "Ts": 0.0,
              "white": False, "Tr": 0}
        stack = []
        tm = tlm = IDENTITY
        spans: list = []   # marked-content stack: None, or [actual_text, pieces drawn inside]
        subpaths: list = []   # the path under construction (only kept when self.outline is set)

        def point(x, y):
            m = gs["ctm"]
            return (x * m[0] + y * m[2] + m[4], x * m[1] + y * m[3] + m[5])

        def show(data):
            nonlocal tm
            data = data.original_bytes if hasattr(data, "original_bytes") else bytes(data)
            if gs["font"] is None:
                return
            key, font = gs["font"]
            size, tz = gs["size"], gs["Tz"]
            codes = font.decode(data)
            texts = font.get_unicode_characters(codes)
            default = font.character_widths.get("default", 500.0)
            single_byte = isinstance(font.encoding, dict)
            for code, text in zip(codes, texts):
                width = font.character_widths.get(code, default) / 1000.0
                start = mult(tm, gs["ctm"])
                advance = (width * size + gs["Tc"] + (gs["Tw"] if single_byte and code == " " else 0.0)) * tz
                tm = translate(advance, 0.0, tm)
                end = mult(tm, gs["ctm"])
                scale = math.hypot(start[2], start[3]) or 1.0
                rise = gs["Ts"] * scale
                piece = Piece(start[4], end[4], start[5] + rise, size * scale, key, clean(text))
                if self.skip_white and (gs["white"] or gs["Tr"] in (3, 7)):
                    continue
                actual = next((s for s in reversed(spans) if s is not None), None)
                if actual is not None:
                    actual[1].append(piece)
                elif piece.text:
                    self.pieces.append(piece)

        for operands, op in operations:
            if self.outline is not None and op in (b"m", b"l", b"c", b"v", b"y", b"h", b"n", b"f", b"F", b"f*"):
                if op == b"m":
                    subpaths.append([point(float(operands[0]), float(operands[1]))])
                elif op in (b"l", b"c", b"v", b"y") and subpaths:
                    subpaths[-1].append(point(float(operands[-2]), float(operands[-1])))
                elif op == b"n":
                    subpaths = []
                elif op in (b"f", b"F", b"f*"):
                    self.outline_piece(subpaths, spans)
                    subpaths = []
                continue
            if op == b"q":
                stack.append(dict(gs))
            elif op == b"Q":
                if stack:
                    gs = stack.pop()
            elif op == b"cm":
                gs["ctm"] = mult(tuple(float(x) for x in operands), gs["ctm"])
            elif op == b"BT":
                tm = tlm = IDENTITY
            elif op == b"Tf":
                gs["font"] = self.font(resources, operands[0])
                gs["size"] = float(operands[1])
            elif op == b"Tc":
                gs["Tc"] = float(operands[0])
            elif op == b"Tw":
                gs["Tw"] = float(operands[0])
            elif op == b"Tz":
                gs["Tz"] = float(operands[0]) / 100.0
            elif op == b"TL":
                gs["TL"] = float(operands[0])
            elif op == b"Ts":
                gs["Ts"] = float(operands[0])
            elif op == b"Tr":
                gs["Tr"] = int(operands[0])
            elif op in (b"g", b"rg", b"k", b"sc", b"scn"):
                values = [float(x) for x in operands if isinstance(x, (int, float))]
                gs["white"] = bool(values) and (all(v == 1.0 for v in values) if op != b"k"
                                                else all(v == 0.0 for v in values))
            elif op in (b"Td", b"TD"):
                tx, ty = float(operands[0]), float(operands[1])
                if op == b"TD":
                    gs["TL"] = -ty
                tm = tlm = translate(tx, ty, tlm)
            elif op == b"Tm":
                tm = tlm = tuple(float(x) for x in operands)
            elif op == b"T*":
                tm = tlm = translate(0.0, -gs["TL"], tlm)
            elif op == b"Tj":
                show(operands[0])
            elif op in (b"'", b'"'):
                if op == b'"':
                    gs["Tw"], gs["Tc"] = float(operands[0]), float(operands[1])
                tm = tlm = translate(0.0, -gs["TL"], tlm)
                show(operands[-1])
            elif op == b"TJ":
                for item in operands[0]:
                    if isinstance(item, (int, float)):
                        tm = translate(-float(item) / 1000.0 * gs["size"] * gs["Tz"], 0.0, tm)
                    else:
                        show(item)
            elif op in (b"BMC", b"BDC"):
                spans.append(self.actual_text(operands, resources))
            elif op == b"EMC":
                if spans:
                    span = spans.pop()
                    if span is not None and span[1]:
                        self.close_span(span, spans)
            elif op == b"Do" and depth < 10:
                xobject = (resources.get("/XObject") or DictionaryObject()).get_object().get(operands[0])
                xobject = xobject.get_object() if xobject is not None else None
                if xobject is not None and xobject.get("/Subtype") == "/Form":
                    matrix = tuple(float(x) for x in xobject.get("/Matrix", IDENTITY))
                    inner = ContentStream(xobject, self.reader).operations
                    self.run(inner, xobject.get("/Resources") or resources, mult(matrix, gs["ctm"]), depth + 1)

    def outline_piece(self, subpaths, spans):
        """A Piece for a filled path that self.outline reads as a letter, placed where the path is drawn."""
        if not subpaths or not self.pieces or any(s is not None for s in spans):
            return
        last = next((p for p in reversed(self.pieces) if p.text.strip()), self.pieces[-1])
        text = self.outline(subpaths, last.size)
        if text:
            text, rise = text if isinstance(text, tuple) else (text, 0.0)
            xs = [x for sub in subpaths for x, _ in sub]
            ys = [y for sub in subpaths for _, y in sub]
            self.pieces.append(Piece(min(xs), max(xs), min(ys) - rise * last.size, last.size, last.font, text))

    def actual_text(self, operands, resources):
        if len(operands) < 2:
            return None
        props = operands[1]
        if isinstance(props, NameObject):
            props = (resources.get("/Properties") or DictionaryObject()).get_object().get(props)
        props = props.get_object() if props is not None else None
        if isinstance(props, DictionaryObject) and "/ActualText" in props:
            return [clean(str(props["/ActualText"])), []]
        return None

    def close_span(self, span, spans):
        text, drawn = span
        first = drawn[0]
        piece = Piece(min(p.x0 for p in drawn), max(p.x1 for p in drawn), first.y, first.size, first.font, text)
        outer = next((s for s in reversed(spans) if s is not None), None)
        if outer is not None:
            outer[1].append(Piece(piece.x0, piece.x1, piece.y, piece.size, piece.font, ""))
        elif text:
            self.pieces.append(piece)


def clean(text: str) -> str:
    """Drops control characters, byte order marks and zero-width spaces (not soft hyphens)."""
    return "".join(c for c in text if unicodedata.category(c) != "Cc" and c not in "\ufeff\u200b")


def to_lines(pieces: list[Piece], space_gap: float = SPACE_GAP) -> list[Line]:
    """Pieces in stream order into lines: same baseline and not moving left, else a new line.

    A gap wider than space_gap times the font size between two glyphs is a word space (for PDFs that
    position words instead of drawing space glyphs).

    Superscripts (smaller and raised) stay on their line, wrapped in MARK_OPEN and MARK_CLOSE so
    that footnote marks can go with their footnotes (drop_footnotes)."""
    lines: list[Line] = []
    last_x0 = 0.0
    for p in pieces:
        cur = lines[-1] if lines else None
        size = min(p.size, cur.size) if cur else p.size
        baseline = cur and abs(p.y - cur.y) <= 0.4 * size
        superscript = cur and p.size < 0.85 * cur.size and 0 < p.y - cur.y <= 0.6 * cur.size
        # A line that so far holds only a superscript (a footnote's number) and goes on lower.
        lowered = (cur and len(cur.text.strip()) <= 3 and p.size > 1.15 * cur.size
                   and 0 < cur.y - p.y <= 0.6 * p.size and MARK_OPEN not in cur.text)
        if (baseline or superscript or lowered) and p.x0 >= last_x0 - 0.5 * size:
            if lowered:
                cur.text = MARK_OPEN + cur.text.strip() + MARK_CLOSE
                cur.y, cur.size, cur.font_start, cur.font_end = p.y, p.size, p.font, p.font
            if p.x0 - cur.x1 > space_gap * size and not cur.text.endswith(" ") and not p.text.startswith(" "):
                cur.text += " "
            cur.text += MARK_OPEN + p.text + MARK_CLOSE if superscript else p.text
            cur.x1 = max(cur.x1, p.x1)
            if not superscript:
                cur.font_end = p.font
                cur.chars[p.size] = cur.chars.get(p.size, 0) + len(p.text)
        else:
            lines.append(Line(p.x0, p.x1, p.y, p.size, p.font, p.font, p.text, {p.size: len(p.text)}))
        last_x0 = p.x0
    for line in lines:
        line.size = max(line.chars, key=line.chars.get)
        line.text = re.sub(r"\s+", " ", line.text.replace(MARK_CLOSE + MARK_OPEN, "")).strip()
    return [line for line in lines if unmark(line.text).strip()]


def unmark(text: str) -> str:
    return text.replace(MARK_OPEN, "").replace(MARK_CLOSE, "")


def drop_running(pages: list[tuple[float, float, list[Line]]], protect=None) -> list[list[Line]]:
    """Drops running headers, footers and page numbers.

    pages: (bottom, top, lines) per page. A line in the top or bottom margin goes if it is a bare
    page number, or if its text with digits masked recurs in the same margin on at least
    max(2, 30%) of the pages at the page's edge: with nothing between it and the top (header) or
    the bottom (footer) of the page but page numbers and other such lines. Lines on one baseline
    are taken together, so a body line that ends a column at the foot of a page does not count
    while the other column has text on that baseline or below it, nor does one with more text
    below it in its own column (MH-311: 'мијења се и гласи:' fell in the bottom margin on two of
    the three pages of RS 70/20 and was dropped). Lines matching `protect` (article headings)
    always stay.
    """
    def key(line, bottom, top):
        height = top - bottom
        if line.y >= top - MARGIN * height:
            zone = "top"
        elif line.y <= bottom + MARGIN * height:
            zone = "bottom"
        else:
            return None
        if protect is not None and protect.match(line.text):
            return None
        return zone, re.sub(r"\d+", "#", line.text).casefold()

    def recurring(lines_of_pages):
        counts: dict = {}
        for bottom, top, lines in lines_of_pages:
            for k in {key(line, bottom, top) for line in lines} - {None}:
                counts[k] = counts.get(k, 0) + 1
        return {k for k, n in counts.items() if n >= needed}

    def edge(lines, bottom, top, keys):
        """The lines at the top and bottom edge of a page whose keys are in `keys` or that are page numbers."""
        rows: list[list[Line]] = []
        for line in sorted(lines, key=lambda line: -line.y):
            if rows and abs(rows[-1][0].y - line.y) <= 0.4 * min(line.size, rows[-1][0].size):
                rows[-1].append(line)
            else:
                rows.append([line])
        found = []
        for ordered in (rows, rows[::-1]):
            for row in ordered:
                if not all((k := key(line, bottom, top)) is not None and (k in keys or PAGE_NUMBER.match(line.text))
                           for line in row):
                    break
                found += row
        return found

    needed = max(2, math.ceil(0.3 * len(pages)))
    # Candidates: recurring anywhere in a margin; then counted again at the page edges only.
    candidates = recurring(pages)
    keys = recurring([(bottom, top, edge(lines, bottom, top, candidates)) for bottom, top, lines in pages])
    out = []
    for bottom, top, lines in pages:
        dropped = {id(line) for line in edge(lines, bottom, top, keys)}
        out.append([line for line in lines if id(line) not in dropped
                    and not (key(line, bottom, top) is not None and PAGE_NUMBER.match(line.text))])
    return out


def drop_footnotes(pages: list[list[Line]]) -> list[list[Line]]:
    """Drops footnotes and their marks; other superscripts become plain text.

    Footnotes: the lines below a page's lowest body-size line, in a smaller size (body size: the
    size with the most characters in the document), the first of them starting with a
    superscript, a number or "*". A superscript in the text that matches the mark a footnote on
    the same page starts with is dropped too. Dropped footnotes are listed on stderr: they are
    editorial notes (amendment history, sources), not the act's text, but worth a look.
    """
    marked = re.compile(rf"\s*{MARK_OPEN}([^{MARK_CLOSE}]*){MARK_CLOSE}")
    start = re.compile(rf"{MARK_OPEN}([^{MARK_CLOSE}]*){MARK_CLOSE}|(\d+)\s|(\*+)")
    chars: dict = {}
    for line in (line for lines in pages for line in lines):
        chars[round(line.size, 1)] = chars.get(round(line.size, 1), 0) + len(line.text)
    body = max(chars, key=chars.get) if chars else 0.0
    out = []
    for number, lines in enumerate(pages, 1):
        lowest_body = min((line.y for line in lines if line.size >= 0.9 * body), default=0.0)
        notes = sorted((line for line in lines if line.size < 0.9 * body and line.y < lowest_body),
                       key=lambda line: -line.y)
        if notes and not start.match(notes[0].text):
            notes = []   # small print that does not start with a footnote mark
        glued = None
        if not notes:
            notes, glued = body_size_footnote(lines, body)
        marks = {next(g for g in m.groups() if g).strip() for line in notes if (m := start.match(line.text))}
        if glued:
            marks.add(glued)
        for note in notes:
            print(f"pdf: page {number}: footnote dropped: {unmark(note.text)}", file=sys.stderr)
        kept = []
        for line in lines:
            if any(line is note for note in notes):
                continue
            line.text = marked.sub(lambda m: "" if m.group(1).strip() in marks else m.group(0), line.text)
            if glued:
                line.text = re.sub(rf"(?<=[^\W\d]){MARK_OPEN}?{glued}{MARK_CLOSE}?(?=[)\s.,;:]|$)", "", line.text, count=1)
            line.text = unmark(line.text).strip()
            if line.text:
                kept.append(line)
        out.append(kept)
    return out


def body_size_footnote(lines: list[Line], body: float) -> tuple[list[Line], str | None]:
    """A footnote printed in the body size, with a mark that is a plain digit glued to a word.

    Some parlament.ba texts print the note on the consolidation ("Neslužbeni prečišćeni tekst1")
    in the body size. Taken as a footnote only when all of these hold: it is the last block on
    the page, separated from the text above by a gap of at least five body sizes, its first line
    starts with a number glued to a word ("1Neslužbeni"), and a line above ends a word with
    the same number ("tekst1"). Returns the footnote lines and the mark.
    """
    ordered = sorted(lines, key=lambda line: -line.y)
    for i in range(1, len(ordered)):
        if ordered[i - 1].y - ordered[i].y < 5 * body:
            continue
        m = re.match(r"^(\d{1,2})[^\W\d]", unmark(ordered[i].text))
        if not m:
            continue
        mark = m.group(1)
        below = ordered[i:]
        if any(below[k - 1].y - below[k].y >= 5 * body for k in range(1, len(below))):
            continue   # not the last block on the page
        if any(re.search(rf"[^\W\d]{mark}(?=[)\s.,;:]|$)", unmark(line.text)) for line in ordered[:i]):
            return below, mark
    return [], None


def is_heading(text: str) -> bool:
    letters = [c for c in text if c.isalpha()]
    return len(letters) >= 3 and all(c.isupper() for c in letters)


def joins(a: Line, b: Line, same_page: bool, protect=None, item=ITEM) -> bool:
    """Whether line b continues the paragraph of line a (item: the pattern of a line that starts a list item)."""
    if protect is not None and (protect.match(a.text) or protect.match(b.text)):
        return False
    if item.match(b.text) and not REFERENCE_END.search(a.text.replace(SOFT_HYPHEN, "")):
        return False
    if is_heading(a.text) or is_heading(b.text):
        return False
    if a.font_end != b.font_start or abs(a.size - b.size) > 0.1 * a.size:
        return False
    if same_page and not 0 < a.y - b.y <= 1.7 * a.size:
        return False
    hyphenated = a.text.endswith(SOFT_HYPHEN) or re.search(r"\w-$", a.text)
    return bool(hyphenated) or b.text[:1].islower() or not re.search(r"[.:;!?]$", a.text)


def join(a: str, b: str) -> str:
    if a.endswith(SOFT_HYPHEN):
        return a[:-1] + b
    if re.search(r"[^\W\d_]-$", a) and b[:1].islower():
        return a[:-1] + b
    return a + " " + b


def paragraphs(pages: list[list[Line]], protect=None, item=ITEM) -> list[str]:
    out: list[str] = []
    previous = None
    for lines in pages:
        for i, line in enumerate(lines):
            if previous is not None and joins(previous, line, i > 0, protect, item):
                out[-1] = join(out[-1], line.text)
            else:
                out.append(line.text)
            previous = line
    return [text.replace(SOFT_HYPHEN, "") for text in out]


def syllable_space(pieces: list[Piece], i: int) -> bool:
    """A space glyph that the next glyph on the line draws over from the space's own start: a syllable break, not a
    word space. The Ministry of Labour's copy of Službeni glasnik Republike Srpske 134/11 marks every hyphenation point
    of its text so ("Про гла ша вам"), with a zero-width space or one the next glyph steps back over; after a word space
    the next glyph starts at least a fifth of an em further on (MH-405)."""
    p = pieces[i]
    if p.text != " " or i + 1 == len(pieces):
        return False
    q = pieces[i + 1]
    return abs(q.y - p.y) <= 0.4 * p.size and abs(q.x0 - p.x0) <= 0.05 * p.size


CACHE_DAYS = 14          # an entry not used for this long is deleted


def cache_path(raw: bytes, *options) -> Path | None:
    """Where page_lines keeps its result for these bytes and options; None when caching is off (PDF_TEXT_CACHE=off).

    A gazette issue takes seconds to read and a session reads the same one many times. The key covers all the
    result depends on: the PDF, the options, this file, pypdf and Python (its Unicode tables). The folder is
    $PDF_TEXT_CACHE, else ~/.cache/bih-law-lean/pdf-text; it can be deleted at any time."""
    setting = os.environ.get("PDF_TEXT_CACHE", "")
    if setting == "off":
        return None
    try:
        folder = Path(setting) if setting else Path(
            os.environ.get("XDG_CACHE_HOME") or Path.home() / ".cache") / "bih-law-lean" / "pdf-text"
        key = hashlib.sha256(repr((options, PYPDF_VERSION, sys.version)).encode())
        key.update(hashlib.sha256(Path(__file__).read_bytes()).digest())
        key.update(hashlib.sha256(raw).digest())
    except (OSError, RuntimeError):
        return None
    return folder / f"{key.hexdigest()}.json.gz"


def encode_pages(pages) -> bytes:
    return json.dumps([[bottom, top, [[*list(vars(line).values())[:-1], list(line.chars.items())] for line in lines]]
                       for bottom, top, lines in pages]).encode()


def decode_pages(data: bytes):
    return [(bottom, top, [Line(*values, {size: n for size, n in chars}) for *values, chars in lines])
            for bottom, top, lines in json.loads(data)]


def read_cache(path: Path):
    """The cached pages, new objects on every call (callers change them); None if there is no usable entry."""
    try:
        pages = decode_pages(gzip.decompress(path.read_bytes()))
        os.utime(path)
        return pages
    except (OSError, EOFError, ValueError, TypeError, zlib.error):
        return None


def write_cache(path: Path, pages) -> None:
    """Stores pages for read_cache. A cache that cannot be written never stops the work."""
    temporary = None
    try:
        data = encode_pages(pages)
        if decode_pages(data) != pages:
            return
        path.parent.mkdir(parents=True, exist_ok=True)
        with tempfile.NamedTemporaryFile(dir=path.parent, suffix=".tmp", delete=False) as file:
            temporary = Path(file.name)
            file.write(gzip.compress(data, 1))
        temporary.replace(path)   # atomic: sessions share the folder
        for old in path.parent.glob("*.json.gz"):
            if old.stat().st_mtime < time.time() - CACHE_DAYS * 86400:
                old.unlink(missing_ok=True)
    except (OSError, ValueError, TypeError):
        if temporary:
            temporary.unlink(missing_ok=True)


def page_lines(raw: bytes, space_gap: float = SPACE_GAP, outline=None,
               syllable_spaces: bool = False, skip_white: bool = False) -> list[tuple[float, float, list[Line]]]:
    """syllable_spaces: drop zero-width spaces that mark syllable breaks (syllable_space); skip_white: drop
    glyphs filled in white or drawn with an invisible render mode (PageReader).

    The result is cached outside the repository (cache_path), except with `outline` or while a caller has replaced
    a function of this module (ks_health.py: clean), whose code the key cannot name."""
    changed = outline is not None or (clean, to_lines, syllable_space, PageReader, Font, pypdf.PdfReader) != ORIGINALS
    path = None if changed else cache_path(raw, space_gap, syllable_spaces, skip_white)
    cached = read_cache(path) if path else None
    if cached is not None:
        return cached
    reader = pypdf.PdfReader(io.BytesIO(raw))
    if reader.is_encrypted:
        reader.decrypt("")
    interpreter = PageReader(reader, outline, skip_white)
    pages = []
    for page in reader.pages:
        box = page.mediabox
        pieces = interpreter.page(page)
        if syllable_spaces:
            pieces = [p for i, p in enumerate(pieces) if not syllable_space(pieces, i)]
        pages.append((float(box.bottom), float(box.top), to_lines(pieces, space_gap)))
    if not any(lines for _, _, lines in pages):
        raise SystemExit("the PDF has no text layer (scanned?); OCR is out of scope")
    if path and not interpreter.warned:
        write_cache(path, pages)
    return pages


ORIGINALS = (clean, to_lines, syllable_space, PageReader, Font, pypdf.PdfReader)


def pdf_lines(raw: bytes, protect=None, syllable_spaces: bool = False) -> list[str]:
    """The text of a PDF as paragraph lines, running headers and footers dropped."""
    return paragraphs(drop_footnotes(drop_running(page_lines(raw, syllable_spaces=syllable_spaces), protect)), protect)


def main() -> int:
    import argparse
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("file")
    parser.add_argument("--raw", action="store_true", help="lines per page as laid out, nothing dropped or joined")
    args = parser.parse_args()
    raw = Path(args.file).read_bytes()
    if args.raw:
        for number, (_, _, lines) in enumerate(page_lines(raw), 1):
            print(f"--- page {number}")
            for line in lines:
                print(f"{line.y:7.1f} {line.font_start:>12} {line.text}")
        return 0
    sys.path.insert(0, str(Path(__file__).resolve().parent))
    from fetch_act import ARTICLE  # noqa: PLC0415
    for line in pdf_lines(raw, ARTICLE):
        print(line)
    return 0


if __name__ == "__main__":
    sys.exit(main())
