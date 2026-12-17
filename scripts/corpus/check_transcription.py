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

cross_check(...) checks the Cyrillic too, where the outlines can be read glyph by glyph (outline_text.py, MH-455):
it compares a machine reading of the pages with the transcription word by word, from the act's enacting sentence to
its 'Број: …' line, and returns every difference that is not one of the act's accepted differences (each a known
artefact of the reader, with its reason), and every accepted difference that no longer occurs.
Python 3 standard library plus the vendored pypdf wheel (requirements.txt).
"""
import argparse
import difflib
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


def transcription_lines(path: Path) -> list[str]:
    """The transcription's lines as the ingest reads them: comments and page marks skipped, '+CONT+ ' lines joined to
    the line before, [[x]] read as x."""
    lines: list[str] = []
    for line in path.read_text(encoding="utf8").split("\n"):
        if not line.strip() or line.startswith("#") or line.startswith("=== str. "):
            continue
        line = line.replace("[[", "").replace("]]", "")
        if line.startswith("+CONT+ ") and lines:
            lines[-1] += " " + line[len("+CONT+ "):]
        else:
            lines.append(line)
    return lines


def act_words(lines: list[str], start: str, end: str) -> list[str]:
    """The words from the first occurrence of start to the end of the first occurrence of end after it."""
    text = " ".join(" ".join(lines).split())
    i = text.find(start)
    j = text.find(end, i + 1) if i >= 0 else -1
    if i < 0 or j < 0:
        raise ValueError(f"{start[:40]!r} … {end!r} not found")
    return text[i:j + len(end)].split()


def cross_check(transcription: Path, machine: list[str], start: str, end: str,
                accepted: "list[tuple[str, str, str]]") -> tuple[list[str], int]:
    """(problems, words compared): the transcription against a machine reading of the same pages (paragraphs of
    outline_text.py), word by word between start and end. accepted lists (machine words, transcription words, reason)
    for differences that are artefacts of the reader (a title set letter-spaced, a hyphen at a line end); each must
    occur exactly as often as it is listed."""
    have = act_words(transcription_lines(transcription), start, end)
    want = act_words(machine, start, end)
    left = [(m, t) for m, t, _ in accepted]
    problems = []
    for op, i1, i2, j1, j2 in difflib.SequenceMatcher(None, want, have, autojunk=False).get_opcodes():
        if op == "equal":
            continue
        pair = (" ".join(want[i1:i2]), " ".join(have[j1:j2]))
        if pair in left:
            left.remove(pair)
            continue
        problems.append(f"{transcription.name}: the outlines read …{' '.join(want[max(0, i1 - 5):i1])} [{pair[0]}]…, "
                        f"the transcription has [{pair[1]}]")
    problems += [f"{transcription.name}: accepted difference [{m}] / [{t}] does not occur" for m, t in left]
    return problems, len(have)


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
