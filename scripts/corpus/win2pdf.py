#!/usr/bin/env python3
"""Text of PDFs made with Win2PDF whose letters outside Latin-1 are drawn as outlines (Brčko register, 2000–2001).

  win2pdf.py FILE.pdf [--raw]      print the lines, as pdf_text.py does

The Assembly of Brčko District posts its early laws (e.g. Zakon o upravnim sporovima, Službeni glasnik Brčko
Distrikta BiH 4/00, MH-254) as PDFs printed with Win2PDF. Their fonts are standard Type 1 fonts with WinAnsi
encoding, which has no č, ć, đ, š, ž or their capitals (nor typographic quotation marks): Win2PDF draws those
glyphs as filled paths between the text glyphs, in reading order, so the text layer reads "Br ko", "lan 1".

pdf_text.PageReader passes each filled path to outline() below, which reads it by the number of points in each
of its subpaths (the base letter and the diacritic or the counter), checked against the diacritic's position.
The table was built from 4/00 (each class looked at in context; about 800 glyphs) and extended from the Zakon o
sprečavanju pranja novca 14/03 (MH-320: the bold š, ž, Ć of its headings and the en dash). A second table (SERIF) reads
the Courier of the Zakon o registru zemljišta i prava na zemljištu 11/01 (MH-392), whose caron and acute accent have
the same point counts and are told apart by their shape. The Times of the Zakon o zaštiti od klevete 14/03 was added
in MH-2332, more of its capitals and the bold đ of the headings of the Zakon o platnim transakcijama 5/01 in MH-3141. A path the table does not know
gives U+FFFD, so the caller can refuse text that still holds one (the Cyrillic lettering of the Assembly's stamp
under the signature is such a path).

Python 3 standard library plus the vendored pypdf wheel (requirements.txt).
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import pdf_text  # noqa: E402

UNKNOWN = "�"
# Point counts of the subpaths (sorted) -> letter, for letters with a diacritic above the base letter:
# a caron (8 points) or an acute accent (5 points). Regular, bold and the stamp's font draw some differently.
ACCENTED = {
    (8, 21): "č", (5, 21): "ć", (8, 35): "š", (8, 14): "ž",
    (8, 20): "Č", (8, 24): "Č", (8, 27): "Č", (8, 32): "Š", (8, 37): "Š", (8, 11): "Ž", (8, 13): "Ž",
    (8, 28): "š", (8, 15): "ž", (5, 20): "Ć",
    # Times New Roman, regular and bold, as drawn by the Zakon o zaštiti od klevete 14/03 (MH-2332).
    (8, 22): "č", (5, 22): "ć", (5, 24): "ć", (8, 34): "š", (8, 18): "ž", (8, 19): "ž", (8, 26): "Č", (8, 40): "Š",
    # The same fonts in the headings of the Zakon o platnim transakcijama 5/01 (MH-3141); its Ž has the counts of the bold ž (8, 18).
    (5, 27): "Ć", (5, 26): "Ć", (8, 41): "Š", (8, 17): "Ž",
}
# A letter with a diacritic is about 0.74 em tall in lower case and 0.94 em in capitals. Some lower-case bold letters
# have the point counts of a regular capital (the bold č of 14/03 is drawn like the regular Č, (8, 20)): a "capital"
# lower than this is read in lower case.
CAPITAL_MIN = 0.85
# Letters with a counter (inner subpath) instead of a diacritic.
BARRED = {(10, 23): "đ", (15, 16): "Đ", (11, 33): "đ", (10, 30): "đ"}
# Courier (regular, bold and their italics) as drawn by the Zakon o registru zemljišta i prava na zemljištu 11/01 (MH-392):
# its caron and acute accent both have 12 to 14 points, so the point counts give only the base letter, and the accent's
# shape gives the diacritic: a caron is a V (lowest point in the middle), an acute accent a slanted stroke (lowest point at
# the left). Built from 11/01, every class looked at in context (about 4,800 glyphs). Capitals are at least 0.76 em tall,
# lower-case letters at most 0.68 em.
SERIF = {
    (14, 30): "c", (14, 39): "c", (13, 29): "c", (13, 37): "c", (13, 38): "c", (13, 44): "c", (12, 31): "c", (12, 38): "c",
    (14, 46): "s", (14, 48): "s", (13, 45): "s", (13, 46): "s", (13, 49): "s", (13, 55): "s",
    (14, 21): "z", (14, 23): "z", (13, 20): "z", (13, 21): "z", (13, 23): "z", (13, 25): "z",
}
SERIF_CAPITAL_MIN = 0.72
SERIF_BARRED = {(10, 38): "đ", (10, 42): "đ", (21, 30): "Đ", (21, 31): "Đ"}


def outline(subpaths, size):
    """The letter a filled path draws, (mark, rise) for a quotation mark, or UNKNOWN."""
    points = [p for sub in subpaths for p in sub]
    xs, ys = [x for x, _ in points], [y for _, y in points]
    left, right, bottom, top = min(xs), max(xs), min(ys), max(ys)
    height = (top - bottom) or 1.0
    key = tuple(sorted(len(sub) for sub in subpaths))
    if key in ACCENTED:
        accent = min(subpaths, key=len)
        # The diacritic sits above the base letter.
        if min(y for _, y in accent) - bottom >= 0.6 * height:
            letter = ACCENTED[key]
            if key == (8, 18) and height >= CAPITAL_MIN * size:
                return "Ž"
            return letter.lower() if letter.isupper() and height < CAPITAL_MIN * size else letter
        return UNKNOWN
    if key in BARRED:
        return BARRED[key]
    if key in SERIF_BARRED:
        return SERIF_BARRED[key]
    if key in SERIF:
        accent = min(subpaths, key=len)
        if min(y for _, y in accent) - bottom < 0.6 * height:
            return UNKNOWN
        ax = [x for x, _ in accent]
        low = min(y for _, y in accent)
        lows = [x for x, y in accent if y - low < 0.02 * size]
        where = (sum(lows) / len(lows) - min(ax)) / ((max(ax) - min(ax)) or 1.0)
        base = SERIF[key]
        if 0.3 < where < 0.7:
            letter = {"c": "č", "s": "š", "z": "ž"}[base]
        elif where <= 0.3 and base == "c":
            letter = "ć"
        else:
            return UNKNOWN
        return letter.upper() if height >= SERIF_CAPITAL_MIN * size else letter
    if key == (7,) and height < 0.1 * size and 0.45 * size < right - left < 0.65 * size:
        return "–"  # en dash (0.556 em wide in Helvetica), drawn as a flat bar
    if key in ((10,), (10, 10), (17, 17)) and height < 0.3 * size:
        # Quotation mark(s) shaped like commas, set above the baseline: the closing mark (”, ’) has its tail,
        # a single lowest point, at the left; the opening mark (“, ‘) has a flat bottom.
        sub = subpaths[0]
        low = min(y for _, y in sub)
        low_x = sum(x for x, y in sub if y - low < 0.05 * height) / sum(1 for _, y in sub if y - low < 0.05 * height)
        closing = low_x < min(x for x, _ in sub) + 0.25 * (max(x for x, _ in sub) - min(x for x, _ in sub))
        mark = ("”" if closing else "“") if len(key) == 2 else ("’" if closing else "‘")
        return mark, 0.45
    return UNKNOWN


def page_lines(raw: bytes):
    return pdf_text.page_lines(raw, outline=outline)


def pdf_lines(raw: bytes, protect=None) -> list[str]:
    """The text as paragraph lines (pdf_text.pdf_lines with the outlined letters read)."""
    return pdf_text.paragraphs(pdf_text.drop_footnotes(pdf_text.drop_running(page_lines(raw), protect)), protect)


def main() -> int:
    import argparse
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("file")
    parser.add_argument("--raw", action="store_true", help="lines per page as laid out, nothing dropped or joined")
    args = parser.parse_args()
    raw = Path(args.file).read_bytes()
    if args.raw:
        for bottom, top, lines in page_lines(raw):
            for line in lines:
                print(f"{line.y:7.1f} {line.font_start:>14} {line.text}")
            print("\f")
    else:
        print("\n".join(pdf_lines(raw)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
