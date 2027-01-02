#!/usr/bin/env python3
"""The scoring lists (Prilog 1 to 6) of the assessment rulebook of Županija Posavska, for zp_school_staff.py (MH-3558).

  python3 scripts/corpus/zp_assessment_lists.py      print the entries and the points each list can give; write nothing

Prilog 1 and 2 are read from 1/26, Prilog 3 to 6 from 4/24. Each list is a form of ruled tables, read from its ruling lines
(bpk_standards.Table). One paragraph per printed line or table row, cells joined by " | ", empty cells at a row's end left
out; a row a page break divides is put together again. The mark 'Prilog N' is the entry's name, the list's title its heading.
"""
import re
import sys
from collections import Counter
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import bpk_standards as bpk  # noqa: E402
import pdf_text  # noqa: E402
import usk_education as usk  # noqa: E402
import zp_civil_service as zps  # noqa: E402
import zp_education as zp  # noqa: E402

# name: issue, PDF pages, scored indicators of a) to e) (teachers) or a) and b) (associates), each worth 5 points at most
LISTS = {
    "Prilog 1": ("1/26", (39, 45), 25),
    "Prilog 2": ("1/26", (46, 50), 11),
    "Prilog 3": ("4/24", (109, 113), 11),
    "Prilog 4": ("4/24", (114, 118), 11),
    "Prilog 5": ("4/24", (99, 103), 11),
    "Prilog 6": ("4/24", (104, 108), 11),
}
RUNNING = re.compile(r"^(?:Stranica \| \d+ NARODNE NOVINE|Broj \d+ .*NARODNE NOVINE)")
MARK = re.compile(r"^Prilog \d$")
CAPS = re.compile(r"^[A-ZČĆŽŠĐ ,-]+$")
SCORED = re.compile(r"^(?:5 \| 4 \| 3 \| 2 \| 1|Stalno \| Često \| Ponekad \| Rijetko \| Nikad)$")
NUMBER = re.compile(r"^(?:\d+\.|[a-z]\)) \| ")
LETTERS = str.maketrans(*zp.WRONG)
# header cells too narrow for their word, which the page breaks without a hyphen
BROKEN = {"Rijetk o": "Rijetko", "Nika d": "Nikad", "Poneka d": "Ponekad"}


def cells(row: list[list[str]]) -> list[str]:
    out = [" ".join(" ".join(cell).split()).translate(LETTERS) for cell in row]
    return [BROKEN.get(c, c) for c in out]


def lines_of(raw: bytes, hyphens: list) -> list[str]:
    """The printed lines and table rows, from the top of each page to its foot."""
    pages, tables = bpk.read_pages(raw, 1, len(pdf_text.pypdf.PdfReader(__import__("io").BytesIO(raw)).pages))
    out: list[str] = []
    for _, _, lines in pages:
        for line in sorted(lines, key=lambda ln: -ln.y):
            text = " ".join(line.text.translate(LETTERS).split())
            table = bpk.TABLE.match(text)
            if not table:
                if not RUNNING.match(text):
                    out.append(text)
                continue
            for n, row in enumerate(cells(r) for r in tables[int(table[1])].rows(hyphens)):
                if not row[0]:       # the rest of a row the page break divides
                    if n or len([c for c in row if c]) != 1 or not NUMBER.match(out[-1]):
                        raise SystemExit(f"a row with no first cell: {row}")
                    out[-1] = usk.join(out[-1], row[1], hyphens)
                    continue
                while row and not row[-1]:
                    row.pop()
                out.append(" | ".join(row))
    return out


def entry(name: str, raw: bytes, hyphens: list) -> dict:
    lines = lines_of(raw, hyphens)
    marks = [line for line in lines if MARK.match(line)]
    if marks != [name]:
        raise SystemExit(f"{name}: the pages carry the marks {marks}")
    lines.remove(name)
    k, = [i for i, line in enumerate(lines) if line.startswith("LISTA ELEMENATA")]
    heading = lines.pop(k)
    while CAPS.match(lines[k]):
        heading += " " + lines.pop(k)
    return {"article": name, "heading": heading, "paragraphs": lines}


def check(name: str, raw: bytes, item: dict, expected: int) -> None:
    """Every letter and digit of the pages, running heads aside, is in the entry, and the scored rows are counted."""
    def signs(texts):
        return Counter(c for t in texts for c in t if c.isalnum())
    printed = [line.text.translate(LETTERS) for _, _, lines in pdf_text.page_lines(raw, skip_white=True) for line in lines]
    printed = [t for t in printed if not RUNNING.match(" ".join(t.split()))]
    a, b = signs(printed), signs([name, item["heading"], *item["paragraphs"]])
    if a != b:
        raise SystemExit(f"{name}: letters differ from the page text: missing {a - b}, added {b - a}")
    if indicators(item) != expected:
        raise SystemExit(f"{name}: {indicators(item)} scored indicators, not {expected}")


def indicators(item: dict) -> int:
    """The rows under a scale of five degrees."""
    count, scored = 0, False
    for p in item["paragraphs"]:
        if SCORED.match(p):
            scored = True
        elif scored and NUMBER.match(p):
            count += 1
        else:
            scored = False
    return count


def entries(read) -> tuple[list[dict], list[str]]:
    """The six entries and the hyphens at line ends; read(number) gives an issue's bytes."""
    out, hyphens = [], []
    for name, (number, pages, expected) in LISTS.items():
        raw = zps.pages_of(read(number), *pages)
        item = entry(name, raw, hyphens)
        check(name, raw, item, expected)
        out.append(item)
    return out, hyphens


def main() -> int:
    import zp_school_staff as staff
    from zp_school_staff_acts import ASSESSMENT
    found, hyphens = entries(lambda number: staff.read_issue(ASSESSMENT, number))
    for item in found:
        print("##", item["article"], "|", item["heading"], f"| {indicators(item)} indicators, at most {5 * indicators(item)} points")
        print("\n".join(item["paragraphs"]))
    print("Hyphens at line ends:", hyphens)
    return 0


if __name__ == "__main__":
    sys.exit(main())
