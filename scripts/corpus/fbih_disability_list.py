#!/usr/bin/env python3
"""Reads the table of the FBiH Lista invaliditeta (Službene novine FBiH 63/21, U.O. 10/21) from its gazette pages (MH-1571).

Used by fbih_medical_assessment.py; `python3 scripts/corpus/fbih_disability_list.py FILE.pdf` prints the rows.

The table has three columns without rules: number, description, percentage. Its cells are told apart by position: a line
at a column's left edge starts a point ("12. …"), an item ("a) …"), a title or a note; a line set in from it continues
the one above; a percentage stands in its own column, on a baseline of its own where the description has several lines.
A percentage goes to the row whose lines it stands beside. One paragraph per point, cells joined by " | " (corpus/README.md,
"Annexes printed as tables"): "12. | PSEUDOARTROZA NADLAKTICE\\na) … | 50%". A title is a row with an empty number,
" | LAKAT". Python 3 standard library and the vendored pypdf.
"""
import io
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import pdf_text  # noqa: E402

START, END = "R.B. OPIS OŠTEĆENJA PROC.", "Član 13."
PERCENT = re.compile(r"\d+(?:\s?[-–/]\s?\d+)?\s?%\s?,?")
TRAILING = re.compile(r"^(.*?\S)\s+(" + PERCENT.pattern + r")$")
POINT = re.compile(r"(\d{1,3})\.\s*(.*)")
ITEM = re.compile(r"([a-z])\s?\.?\)\s*(.*)")
NOTE = re.compile(r"(DODATAK|Dodatak|Napomena)\s?:")
# Titles not printed in capitals, and capitals that do not open a title row.
TITLES = ("Neurotski poremećaji, poremećaji vezani uz stres", "Shizofrenija, shizotipni i sumanuti",
          "Procjena oštećenja vidnih funkcija u odnosu na stanje vidnog polja", "GUŠTERAČA ( PANKREAS )",
          "TROVANJA INTOKSIKACIJE")
# Sentences the page starts on a line of their own inside a row, though set in like a continuation.
SENTENCES = ("Zbir procenata više", "Procjena oštećenja vidnih funkcija u odnosu na najbolje", "Ako su promjene obostrane pod",
             "Ocjena invaliditeta po osnovu epilepsije", "Nakon toga cijeniti")
GRID = "SLABIJE OKO"   # the table of visual acuity under point 90
GRID_ROWS = ["0,8-1,0", "0,6-0,7", "0,5", "0,4", "0,3", "0,2", "0,1", "0,08", "0,05", "0,02", "0,00"]


class Row:
    def __init__(self, kind, text, y, edge):
        self.kind, self.lines, self.percents, self.edge = kind, [[text, [y]]], [], edge   # line: text, baselines (page, column edge, y)


def cells(raw: bytes):
    """(page, column edge, baseline, x, text, percentage or None) of the table's lines, in reading order."""
    reader = pdf_text.pypdf.PdfReader(io.BytesIO(raw))
    pages = pdf_text.PageReader(reader, None, False)
    on = False
    for number, page in enumerate(reader.pages):
        pieces = pages.page(page)
        for line in pdf_text.to_lines(pieces):
            if line.text.startswith(END) and on:
                return
            if line.y > 750:   # the running header
                continue
            if on:
                edge = 60 if line.x0 < 300 else 305
                text, percent = re.sub("\ue000o\ue001", "°", line.text), None   # a raised "o" is the degree sign
                if PERCENT.fullmatch(text) and line.x0 > edge + 190:
                    text, percent = "", text
                elif m := TRAILING.match(text):
                    glyphs = sorted((p for p in pieces if abs(p.y - line.y) < 1.5 and line.x0 - 1 <= p.x0 <= line.x1 + 1
                                     and p.text.strip()), key=lambda p: p.x0)
                    size, start = len(re.sub(r"\s", "", m[2])), None
                    for p in reversed(glyphs):
                        size -= len(p.text.strip())
                        if size <= 0:
                            start = p.x0
                            break
                    if start and start > edge + 190:
                        text, percent = m[1], m[2]
                yield number, edge, line.y, line.x0, text, percent
            on = on or line.text.startswith(START)


def grid(lines: list[str]) -> list[str]:
    """The table of visual acuity: the better eye's acuity by row, the worse eye's by column."""
    head = next(line for line in lines if line.startswith("0,5 0,4"))
    out = ["Oštrina vida: BOLJE OKO \\ SLABIJE OKO | " + " | ".join(head.split()) + " (T.O. u %)"]
    for line in lines[lines.index(head) + 1:]:
        if line.startswith("T.O."):
            continue
        tokens = [t for t in line.split() if not re.fullmatch(r"[A-Z]{1,2}", t)]
        if len(tokens) != 10 or tokens[0] != GRID_ROWS[len(out) - 1]:
            raise SystemExit(f"visual acuity table: unexpected row {line!r}")
        out.append(" | ".join(tokens))
    if len(out) != len(GRID_ROWS) + 1:
        raise SystemExit("visual acuity table: rows missing")
    return out


def rows(raw: bytes) -> list[Row]:
    out: list[Row] = []
    loose, in_grid, grid_lines = [], False, []
    for page, edge, y, x, text, percent in cells(raw):
        place = (page, edge, y)
        if text == GRID:
            in_grid = True
        if in_grid:
            if text.startswith(TITLES[2]):
                in_grid = False
                out[-1].lines += [[line, []] for line in grid(grid_lines)]
            else:
                grid_lines.append(text + (f" {percent}" if percent else ""))
                continue
        if text:
            at_edge, last = x < edge + 4, out[-1] if out else None
            item = ITEM.match(text)
            letter = ""   # of the last item under this point; point 148 opens with its item a)
            for r in reversed(out):
                m = ITEM.match(re.sub(r"^\d+\.\s*", "", r.lines[0][0]))
                if r.kind in ("item", "point"):
                    letter = m[1] if m else ""
                    break
            if text.startswith("GLAVA "):
                out.append(Row("title", text, place, edge))
            elif at_edge and (m := POINT.match(text)) and int(m[1]) == 1 + max(
                    [int(POINT.match(r.lines[0][0])[1]) for r in out if r.kind == "point"], default=0):
                out.append(Row("point", text, place, edge))
            elif NOTE.match(text):
                out.append(Row("note", text, place, edge))
            elif item and x < edge + 12 and item[1] in ("a" if not letter else letter + chr(ord(letter) + 1)):
                out.append(Row("item", text, place, edge))
            elif text.startswith(TITLES) or at_edge and (len(text) > 2 and text == text.upper() and re.search("[A-ZŠĐČĆŽ]{3}", text)):
                out.append(Row("title", text, place, edge))
            elif at_edge and last.kind == "title":   # a text under a title, over the points
                out.append(Row("note", text, place, edge))
            elif text.startswith("- ") or text.startswith(SENTENCES) or not re.match("[a-zšđčćž–]", text) and (
                    at_edge or last.kind == "note" and x < last.last_x - 5):
                last.lines.append([text, [place]])
            else:
                line = last.lines[-1]
                line[0] = pdf_text.join(line[0], text)
                line[1].append(place)
            out[-1].last_x = x
        if percent:
            loose.append((place, percent))
    for place, percent in loose:   # beside which line of which row
        page, edge, y = place
        best = min(((max(0, y - max(ys), min(ys) - y), i, j) for i, r in enumerate(out) for j, l in enumerate(r.lines)
                    if (ys := [q[2] for q in l[1] if q[:2] == (page, edge)])), default=None)
        if best is None or best[0] > 5:
            raise SystemExit(f"percentage {percent} at {place} stands beside no row")
        line = out[best[1]].lines[best[2]]
        line[0] += f" | {percent}"
    # 3 n): the page prints the three percentages one line above the three parts they belong to (8 % beside the lead-in).
    n = next(r for r in out if r.lines[0][0].startswith("n) Djelimični gubitak više prstiju:"))
    texts = [line[0].split(" | ") for line in n.lines[:4]]
    if [t[1:] for t in texts] != [["8%"], ["6%"], ["4%"], []]:
        raise SystemExit("point 3 n): percentages not where they were")
    for line, text, percent in zip(n.lines, texts, ["", " | 8%", " | 6%", " | 4%"]):
        line[0] = text[0] + percent
    return out


def paragraphs(raw: bytes) -> list[str]:
    out: list[str] = []
    for row in rows(raw):
        text = "\n".join(line[0] for line in row.lines)
        if row.kind == "title":
            out.append(" | " + text)
        elif row.kind == "point":
            out.append(re.sub(r"^(\d+\.)\s*", r"\1 | ", text))
        elif row.kind == "item":
            out[-1] += "\n" + text
        else:
            out.append(text)
    numbers = [int(m[1]) for p in out if (m := re.match(r"(\d+)\. \| ", p))]
    if numbers != list(range(1, len(numbers) + 1)):
        raise SystemExit("points out of sequence")
    return ["R.B. | OPIS OŠTEĆENJA | PROC."] + out


if __name__ == "__main__":
    print("\n¶ ".join(paragraphs(Path(sys.argv[1]).read_bytes())))
