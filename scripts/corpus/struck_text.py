#!/usr/bin/env python3
"""Reads a consolidated PDF of parlament.ba without the words it prints struck through (MH-878; the method is MH-870's).

  python3 scripts/corpus/struck_text.py FILE.pdf      prints the lines with struck-through words, as [[words]]

The Parliamentary Assembly's unofficial consolidated texts print the words an amending law deleted with a line drawn over
them, and a plain text extraction reads them as law. struck_lines() finds the strokes (a filled rectangle at most 2 pt
high, 1.5 to 4 pt above the baseline of the glyphs it crosses; an underline lies below the baseline) and marks those
glyphs; without_struck() leaves them out. Python 3 standard library and the vendored pypdf.
"""
import io
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import pdf_text  # noqa: E402
from fetch_act import ARTICLE  # noqa: E402

MARK = "\u0336"   # combining long stroke: follows every struck character until the lines are built
EMPTY = re.compile(r"^(\(\d+\)|\d+[a-z]?[.)])$")   # the number of a paragraph or item whose text is all struck


def strokes(page) -> list[tuple[float, float, float]]:
    """(left, right, y) of the page's thin filled rectangles: underlines and strike-throughs."""
    found, pending = [], []
    for operands, operator in page.get_contents().operations:
        if operator == b"re":
            pending.append([float(x) for x in operands])
        elif operator in (b"f", b"F", b"f*"):
            found += pending
            pending = []
        elif operator in (b"n", b"S"):
            pending = []
    return [(x, x + w, y) for x, y, w, h in found if 0 < h <= 2 and w >= 1]


def struck_lines(raw: bytes) -> list[str]:
    """The PDF's paragraph lines with MARK after every struck-through character."""
    reader = pdf_text.pypdf.PdfReader(io.BytesIO(raw))
    interpreter = pdf_text.PageReader(reader)
    pages = []
    for page in reader.pages:
        pieces = interpreter.page(page)
        baselines = {round(p.y, 2) for p in pieces}
        through = [s for s in strokes(page) if any(1.5 <= s[2] - y <= 4 for y in baselines)]
        for p in pieces:
            width = max(p.x1 - p.x0, 0.01)
            if any(1.5 <= y - p.y <= 4 and min(p.x1, right) - max(p.x0, left) > width / 2 for left, right, y in through):
                p.text = "".join(c + MARK for c in p.text)
        pages.append((float(page.mediabox.bottom), float(page.mediabox.top),
                      sorted(pdf_text.to_lines(pieces), key=lambda line: -line.y)))   # page 6 draws its top lines last
    return pdf_text.paragraphs(pdf_text.drop_footnotes(pdf_text.drop_running(pages, ARTICLE)), ARTICLE)


def without_struck(lines: list[str]) -> list[str]:
    out = []
    for line in lines:
        text = re.sub(r"\s+", " ", re.sub(f"[^{MARK}]{MARK}", "", line)).strip()
        if MARK in line and (not text or EMPTY.match(text)):
            continue
        out.append(text)
    return [line for line in out if line]


def main() -> int:
    if len(sys.argv) != 2:
        print(__doc__, file=sys.stderr)
        return 2
    article = ""
    for line in struck_lines(Path(sys.argv[1]).read_bytes()):
        plain = line.replace(MARK, "")
        article = plain if re.match(r"Član \d+[a-z]?\.$", plain) else article
        if MARK in line:
            print(article, "|", re.sub(f"(?:[^{MARK}]{MARK})+", lambda m: "[[" + m[0].replace(MARK, "") + "]]", line))
    return 0


if __name__ == "__main__":
    sys.exit(main())
