#!/usr/bin/env python3
"""Checks a hand transcription of 'Print To PDF' pages against what text those pages do carry (MH-416).

  check_transcription.py TRANSCRIPTION.txt FILE.pdf REGION [REGION …]

PDFs printed with 'Microsoft: Print To PDF' (the RS Health Insurance Fund's copies of Službeni glasnik Republike Srpske
44/23, 48/23 and 72/23) draw the Cyrillic letters as vector outlines but keep digits, Latin letters and punctuation as
text. The Cyrillic is transcribed by hand from renderings (render_outlines.py --text); this checks the rest: every
character of the transcription that is not a Cyrillic letter or a space must be, in order, the text of the PDF inside
the REGIONs, and nothing more. A REGION is PAGE:X0,Y0,X1,Y1 (page from 0, PDF points, origin bottom left), given in
reading order (a column, then the next); inside a region text is read top to bottom, left to right. Lines of the
transcription starting with '#' or '=== str. ' are skipped, '+CONT+ ' is dropped and [[x]] counts as x. A hyphen
that ends a printed line may be missing from the transcription (a word hyphenated at the line end, joined).

check(...) returns the problems (empty when the two agree); the ingest scripts call it on every build.
Python 3 standard library plus the vendored pypdf wheel (requirements.txt).
"""
import argparse
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import pdf_text  # noqa: E402,F401  (puts the vendored pypdf on sys.path)
import pypdf  # noqa: E402

SOFT = ""   # a hyphen at the end of a printed line: the hyphenation of a word, or a hyphen the word has
CYRILLIC = re.compile(r"[Ѐ-ӿ\s]")
# The fonts' /ToUnicode maps give the Windows-1252 code of these characters, not their Unicode value.
CP1252 = {"\x91": "‘", "\x92": "’", "\x93": "“", "\x94": "”", "\x96": "–", "\x97": "—", "\x84": "„", "\x85": "…"}


def runs(reader, page: int) -> list[tuple[float, float, str]]:
    """(x, y, text) of every piece of text the page shows, at its start point in page space."""
    out = []

    def visit(text, cm, tm, font, size):
        if text and text.strip():
            x = tm[4] * cm[0] + tm[5] * cm[2] + cm[4]
            y = tm[4] * cm[1] + tm[5] * cm[3] + cm[5]
            out.append((x, y, "".join(CP1252.get(c, c) for c in text)))

    reader.pages[page].extract_text(visitor_text=visit)
    return out


def region_text(reader, region: str, line_gap: float = 3.0) -> str:
    page, box = region.split(":")
    x0, y0, x1, y1 = (float(v) for v in box.split(","))
    inside = [r for r in runs(reader, int(page)) if x0 <= r[0] < x1 and y0 <= r[1] < y1]
    inside.sort(key=lambda r: (-r[1], r[0]))
    lines: list[list[tuple[float, float, str]]] = []
    for r in inside:   # pieces less than line_gap points apart vertically are one line
        if lines and abs(lines[-1][0][1] - r[1]) < line_gap:
            lines[-1].append(r)
        else:
            lines.append([r])
    text = ["".join(t for _, _, t in sorted(line)).rstrip() for line in lines]
    return "".join(t[:-1] + SOFT if t.endswith("-") else t for t in text)


def transcription_text(path: Path, drawn: str = "") -> str:
    out = []
    for line in path.read_text(encoding="utf8").split("\n"):
        if line.startswith("#") or line.startswith("=== str. "):
            continue
        line = line.removeprefix("+CONT+ ").replace("[[", "").replace("]]", "")
        out.append(line)
    return "".join(c for line in out for c in CYRILLIC.sub("", line) if c not in drawn)


def compare(want: str, have: str) -> "tuple[int, int] | None":
    """None if have (the transcription's characters) is want (the text layer's, line-end hyphens marked SOFT), each
    line-end hyphen matching a hyphen of the transcription or nothing (every way is tried); else the furthest point
    (i in want, j in have) the two agree up to."""
    states, seen, best = [(0, 0)], set(), (0, 0)
    while states:
        i, j = states.pop()
        if (i, j) in seen:
            continue
        seen.add((i, j))
        best = max(best, (i, j))
        if i == len(want) and j == len(have):
            return None
        if i < len(want) and want[i] == SOFT:
            states.append((i + 1, j))
            if j < len(have) and have[j] == "-":
                states.append((i + 1, j + 1))
        elif i < len(want) and j < len(have) and want[i] == have[j]:
            states.append((i + 1, j + 1))
    return best


def check(transcription: Path, pdf: Path, regions: list[str], drawn: str = "") -> list[str]:
    """drawn: other characters the PDF draws as outlines (the middle dot of 48/23 čl. 25 st. 2), not compared."""
    reader = pypdf.PdfReader(str(pdf))
    want = "".join(region_text(reader, r) for r in regions).replace(" ", "")
    have = transcription_text(transcription, drawn)
    where = compare(want, have)
    if where is None:
        return []
    i, j = where
    want = want.replace(SOFT, "-")
    return [f"{transcription.name}: differs from the text layer of {pdf.name}: transcription "
            f"…{have[max(0, j - 30):j]}[{have[j:j + 30]}]… against the PDF …{want[max(0, i - 30):i]}[{want[i:i + 30]}]…"]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("transcription", type=Path)
    parser.add_argument("pdf", type=Path)
    parser.add_argument("regions", nargs="+")
    parser.add_argument("--drawn", default="", help="other characters the PDF draws as outlines, not compared")
    args = parser.parse_args()
    problems = check(args.transcription, args.pdf, args.regions, args.drawn)
    print("\n".join(problems) or "transcription agrees with the text layer")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
