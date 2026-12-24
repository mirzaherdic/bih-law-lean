#!/usr/bin/env python3
"""Text of old Službeni glasnik Republike Srpske pages whose Latin edition uses a YU font.

  yu_font.py FILE.pdf               print the decoded paragraph lines (input for fetch_act.split_articles)
  yu_font.py --decode "TEXT"        decode one string

Gazette pages from around 2002 (e.g. Zakon o opštem upravnom postupku, Službeni glasnik RS 13/02, MH-57)
were set in a "YU" font that draws Serbian Latin letters on ASCII code points, so their text layer reads
"Slu`beni glasnik", "^lan 1.", "re{ewe". decode() maps them back:

  ~ č   ` ž   { š   } ć   | đ   w nj   q lj   x dž   ^ Č   @ Ž   [ Š   ] Ć   \\ Đ   W Nj/NJ   Q Lj/LJ

The font draws Dž on X too, but X stays X: these pages use it in Roman numerals ("Glava X") and print no
word starting with Dž in capitals.

W and Q become "NJ" and "LJ" inside words written in capitals ("PROGLA[EWU" is "PROGLAŠENJU"), else
"Nj" and "Lj" ("Wegov" is "Njegov"). The code points are taken as letters everywhere: these pages print
no brackets, braces, tildes or the letters w and q of their own (check the counts decode_counts() gives
before using this on another source).

The Cyrillic edition of the same years uses the YU Cyrillic font ("CirTimes"), which draws the Cyrillic letters on
the same ASCII keys (a а, c ц, q љ, w њ, x џ, ~ ч, { ш, } ћ, | ђ, ` ж; capitals likewise, ^ Ч, [ Ш, ] Ћ, \\ Ђ,
@ Ж). Its text layer then reads like the Latin edition ("zemqi{ne kwige"), but the page shows Cyrillic: the font's
glyph widths are those of Cyrillic letters (i 542, r 530, l 509 per mille, against 278, 333, 278 in Times New Roman),
and the typesetter switches to a Latin font for Roman numerals and Latin names. cyrillic_paragraphs() reads such a
PDF glyph by glyph and decodes only the text drawn in a font whose name contains "CirTimes" (decode_cyrillic), so
that the page's Latin text (Roman numerals "XIV", "Zepter") stays Latin (MH-402, RS Zakon o zemljišnim knjigama 67/03).

gazette_lines() reads such a PDF with pdf_text.py's layout step and differs from pdf_text.pdf_lines in two
ways: the text is decoded first, so article headings ("Član 22.") at the top of a column are recognised
and not dropped as running headers; and lines are joined into paragraphs by the first-line indent, not by
punctuation, because a sentence can end at the end of a line inside a paragraph. A line starts a new
paragraph when it is indented from its column's left edge (paragraph starts, list items) or centred
(titles, article headings: in from both edges by the same distance); other lines continue the paragraph
before them, also across columns and pages.
"""
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

SIMPLE = {"~": "č", "`": "ž", "{": "š", "}": "ć", "|": "đ", "w": "nj", "q": "lj", "x": "dž",
          "^": "Č", "@": "Ž", "[": "Š", "]": "Ć", "\\": "Đ"}
DIGRAPH = {"W": ("Nj", "NJ"), "Q": ("Lj", "LJ")}
INDENT_MIN = 4.0      # points from the column edge that mark a paragraph start
CENTRED_MIN = 30.0    # points from the column edge beyond which a line is a centred title
COLUMN_SPAN = 60.0    # how far right of a column edge a line may start and still belong to that column
CENTRE_TOLERANCE = 3.0  # points by which the left and right margins of a centred title may differ


def decode(text: str) -> str:
    """The text with the YU font's code points replaced by the letters they draw."""
    out = "".join(SIMPLE.get(c, c) for c in text)

    def digraph(m: re.Match) -> str:
        before, letter, after = m.group(1), m.group(2), m.group(3)
        capitals = after.isupper() if after.isalpha() else before.isupper()
        return before + DIGRAPH[letter][1 if capitals else 0] + after

    # Twice, so that adjacent digraphs ("WQ") each see their neighbours.
    for _ in range(2):
        out = re.sub(r"(^|.)([WQ])(.|$)", digraph, out)
    return out


CYRILLIC_KEYS = dict(zip("abcdefghijklmnopqrstuvwxz`{}|~ABCDEFGHIJKLMNOPQRSTUVWXZ@[]\\^",
                         "абцдефгхијклмнопљрстувњџзжшћђчАБЦДЕФГХИЈКЛМНОПЉРСТУВЊЏЗЖШЋЂЧ"))
CYRILLIC_FONT = "CirTimes"


def decode_cyrillic(text: str) -> str:
    """The text drawn in a YU Cyrillic font, in Cyrillic letters (y and Y draw no letter of their own: kept)."""
    return "".join(CYRILLIC_KEYS.get(c, c) for c in text)


def decode_counts(text: str) -> dict[str, int]:
    """How many times each encoded code point occurs (for the meta.json note and for checking a new source)."""
    return {c: text.count(c) for c in list(SIMPLE) + list(DIGRAPH) if text.count(c)}


def columns(lines) -> list[tuple[float, float]]:
    """(left, right) edges of the text columns on a page. Only full lines count: lines at least 80% as
    wide as the usual width of a full line (the 90th percentile, so that a masthead across the page does not
    count). Their starts are grouped (a gap of more than COLUMN_SPAN begins a new column); a group of two or
    more lines is a column whose left edge is its leftmost start and whose right edge is its furthest end."""
    widths = sorted(line.x1 - line.x0 for line in lines)
    widest = widths[int(0.9 * (len(widths) - 1))] if widths else 0.0
    full = [line for line in lines if line.x1 - line.x0 >= 0.8 * widest]
    groups: list[list[float]] = []
    for x in sorted(line.x0 for line in full):
        if groups and x - groups[-1][-1] <= COLUMN_SPAN:
            groups[-1].append(x)
        else:
            groups.append([x])
    edges = [g[0] for g in groups if len(g) >= 2]
    out = []
    for left in edges:
        ends = [line.x1 for line in full if -1.0 <= line.x0 - left <= COLUMN_SPAN]
        out.append((left, max(ends)))
    return out


def gaps(line, cols: list[tuple[float, float]]) -> tuple[float, float]:
    """Distances of the line from its column's left and right edges (the column whose span holds its start)."""
    best = None
    for left, right in cols:
        if left - 1.0 <= line.x0 <= right:
            best = (line.x0 - left, right - line.x1)
    return best if best is not None else (CENTRED_MIN + 1, CENTRED_MIN + 1)


def is_centred(left: float, right: float) -> bool:
    """A title: well in from the left, or in from both sides by about the same distance."""
    return left >= CENTRED_MIN or (left >= INDENT_MIN and right >= INDENT_MIN and abs(left - right) <= CENTRE_TOLERANCE)


def paragraphs(pages, protect=None) -> list[tuple[str, bool]]:
    """Lines of each page (in reading order) joined into paragraphs by indentation, as (text, centred).

    A centred line that starts with a small letter continues the centred title before it ("Načelo zaštite
    prava stranaka i" / "zaštite javnog interesa"), unless it is a lettered title ("a) Dostavljanje …")."""
    from pdf_text import join  # noqa: PLC0415
    out: list[tuple[str, bool]] = []
    previous_open = False      # whether the last paragraph may go on (not a title or heading)
    previous_centred = False
    for lines in pages:
        cols = columns(lines)
        for line in lines:
            text = re.sub(r"\s+", " ", line.text).strip()
            if not text:
                continue
            gap, right = gaps(line, cols)
            heading = protect is not None and protect.match(text)
            centred = is_centred(gap, right) or bool(heading)
            if previous_open and gap < INDENT_MIN and not heading:
                out[-1] = (join(out[-1][0], text), False)
            elif (previous_centred and centred and not heading and text[:1].islower()
                    and not re.match(r"^[a-zа-ш]\)", text)):
                out[-1] = (out[-1][0] + " " + text, True)
            else:
                out.append((text, centred))
            previous_open = not centred
            previous_centred = centred
    return out


def gazette_paragraphs(raw: bytes) -> list[tuple[str, bool]]:
    """Decoded (paragraph, centred) pairs of an old RS gazette PDF, running headers, footers and page
    numbers dropped. Centred lines are titles and article headings."""
    from fetch_act import ARTICLE  # noqa: PLC0415
    from pdf_text import drop_running, page_lines  # noqa: PLC0415
    pages = page_lines(raw)
    for _, _, lines in pages:
        for line in lines:
            line.text = decode(line.text)
    return paragraphs(drop_running(pages, ARTICLE), ARTICLE)


def cyrillic_paragraphs(raw: bytes) -> list[tuple[str, bool]]:
    """(paragraph, centred) pairs of an old RS gazette PDF of the Cyrillic edition, as gazette_paragraphs() gives them:
    text drawn in a YU Cyrillic font decoded to Cyrillic, text in any other font (Roman numerals) kept as drawn."""
    import io  # noqa: PLC0415
    from fetch_act import ARTICLE  # noqa: PLC0415
    from pdf_text import PageReader, drop_running, pypdf, to_lines  # noqa: PLC0415  (the vendored wheel)
    reader = pypdf.PdfReader(io.BytesIO(raw))
    interpreter = PageReader(reader)
    pages = []
    for page in reader.pages:
        pieces = interpreter.page(page)
        for piece in pieces:
            if CYRILLIC_FONT in piece.font:
                piece.text = decode_cyrillic(piece.text)
        box = page.mediabox
        pages.append((float(box.bottom), float(box.top), to_lines(pieces)))
    return paragraphs(drop_running(pages, ARTICLE), ARTICLE)


def gazette_lines(raw: bytes) -> list[str]:
    """The paragraphs of gazette_paragraphs() as plain lines."""
    return [text for text, _ in gazette_paragraphs(raw)]


def drop_overprint(pieces: list, tolerance: float = 0.5) -> list:
    """Glyphs drawn again at (almost) the same place, as Windows printer drivers fake bold type (four passes, a
    quarter of a point apart), kept once: without this a bold title is read four times."""
    seen: dict[tuple[str, int, int], list] = {}
    out = []
    for piece in pieces:
        cx, cy = round(piece.x0), round(piece.y)
        near = (p for dx in (-1, 0, 1) for dy in (-1, 0, 1) for p in seen.get((piece.text, cx + dx, cy + dy), ()))
        if any(abs(p.x0 - piece.x0) <= tolerance and abs(p.y - piece.y) <= tolerance for p in near):
            continue
        seen.setdefault((piece.text, cx, cy), []).append(piece)
        out.append(piece)
    return out


def overprinted_lines(raw: bytes) -> list[str]:
    """The paragraphs of a typeset copy in the Latin YU font whose bold type is overprinted (UIO copy of the Zakon o
    Upravi za indirektno oporezivanje, MH-1512): one column, paragraphs told apart by pdf_text's layout step."""
    import io  # noqa: PLC0415
    from fetch_act import ARTICLE  # noqa: PLC0415
    from pdf_text import PageReader, drop_footnotes, drop_running, pypdf, to_lines  # noqa: PLC0415
    from pdf_text import paragraphs as layout_paragraphs  # noqa: PLC0415
    reader = pypdf.PdfReader(io.BytesIO(raw))
    interpreter = PageReader(reader)
    pages = []
    for page in reader.pages:
        lines = to_lines(drop_overprint(interpreter.page(page)))
        for line in lines:
            line.text = decode(line.text)
        pages.append((float(page.mediabox.bottom), float(page.mediabox.top), lines))
    return layout_paragraphs(drop_footnotes(drop_running(pages, ARTICLE)), ARTICLE)


def main() -> int:
    import argparse
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("file", nargs="?")
    parser.add_argument("--decode", metavar="TEXT")
    args = parser.parse_args()
    if args.decode is not None:
        print(decode(args.decode))
    elif args.file:
        for line in gazette_lines(Path(args.file).read_bytes()):
            print(line)
    else:
        parser.error("give a PDF file or --decode TEXT")
    return 0


if __name__ == "__main__":
    sys.exit(main())
