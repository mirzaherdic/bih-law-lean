#!/usr/bin/env python3
"""Прилог 1 (the List of diseases, conditions and consequences of injury) and Прилог 2 (the proposal form) of the RS
Правилник о условима и поступку за обезбјеђивање медицинске рехабилитације, as first published (Službeni glasnik
Republike Srpske 69/24) and as replaced by the amending rulebook 53/26 (its čl. 1 and 2; MH-467).

  python3 scripts/corpus/rs_rehabilitation_annexes.py FILE.pdf list    print the List's paragraphs
  python3 scripts/corpus/rs_rehabilitation_annexes.py FILE.pdf form    print the form's paragraphs
  python3 scripts/corpus/rs_rehabilitation_annexes.py FILE.pdf joins   print every line-end hyphen the reader undid

FILE is the Fund's PDF of 69/24 or of 53/26 (both have a text layer). health_insurance_bylaws.py calls entries() on the
two files it saved to raw/ and appends the entries after the articles (corpus/README.md: annexes of a bylaw are entries
after the articles, named as the act names them): "Prilog 1" and "Prilog 2" in the 53/26 version (in force), then
"Prilog 1 (69/24)" and "Prilog 2 (69/24)" as first published (the version 69/24 čl. 16a's citation 'број 69/24' may
name, and the one in force from 14. 8. 2024 until 53/26 took effect).

The List is a ruled table of 11 columns: diagnosis code (МКБ), name, the doctor who proposes, then for the first
rehabilitation and for its renewal four columns each (medical documentation, time limit for use, prior approval by a
decision of the Fund, duration). Cells are read from the table's rules by rs_medical_devices_list.page_rows (each glyph
in the cell whose rules enclose its middle). Layout only changes (corpus/README.md allows whitespace and hyphenation
changes only): within a cell its lines are joined by a space, and a gap of more than SPACE_GAP of the font size
between two glyphs of a line is a word space; a word hyphenated at a line end (a letter and '-' at the
end, a lower-case letter next) is joined without the hyphen, but for the compounds in COMPOUNDS, whose hyphen is kept;
a title printed letter-spaced ('Т У М О Р И') is written without the spaces.

The entry's paragraphs, as fbih_capital.py and rs_medical_devices_list.py write tables: the header first, three lines
of 11 cells joined by " | " (the List's header has three levels under the merged cells of the first three columns:
'Медицинска документација / рокови …' over the eight others, 'Прва рехабилитација' and 'Обнова рехабилитације' over
four each, then the eight column names; a merged cell is repeated in each column and line it covers); then each group
title ('1. НЕУРОЛОШКА ОБОЉЕЊА', '1.1. ТУМОРИ') as printed, and each row, its 11 cells joined by " | ", an empty cell
left empty. A row the page break cuts (the part on the next page has an empty first cell) is one row. The reader
stops if a row has another number of cells or the header differs from HEADER.

The form is read from the text layer, line by line in content-stream order, from the line after 'ПРИЛОГ 2' to the
first line of the next act of the issue (FORM_END); the running header of a page is dropped. Its title lines are the
entry's heading. A line is joined to the one before when that one ends with a letter, a comma or a hyphenated word
and the line starts with a lower-case letter (a label wrapped over two lines); every other line is a paragraph, as
printed (blanks '____' and boxes '□' kept).
"""
import io
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import pdf_text  # noqa: E402  (vendored pypdf and the glyph reader)
import rs_medical_devices_list as table  # noqa: E402  (table rules and cells)
from pdf_text import pypdf  # noqa: E402

LIST_START = "ПРИЛОГ 1"
FORM_START = "ПРИЛОГ 2"
COLUMNS = 11
# The three header lines, as the List prints them (the first three cells span all of them).
FIRST = ["Шифра дијагнозе (МКБ)", "Назив дијагнозе болести, стања и повреде",
         "Медицинску рехабилитацију предлаже (осим за случајеве директног премјештаја осигураног лица на медицинску "
         "рехабилитацију)"]
OVER = "Медицинска документација / рокови за коришћење медицинске рехабилитације / трајање / начин упућивања"
KINDS = ["Прва рехабилитација", "Обнова рехабилитације"]
NAMES = ["Медицинска документација", "Рок за коришћење", "Претходно одобрење - Рјешење Фонда", "Трајање"]
HEADER = [FIRST + [OVER] * 8, FIRST + [KINDS[0]] * 4 + [KINDS[1]] * 4, FIRST + NAMES * 2]
TITLE = re.compile(r"^\d+\.(?:\d+\.)*\s")
SPACED = re.compile(r"(?<!\S)(?:[А-ЯЂЈЉЊЋЏ] ){3,}[А-ЯЂЈЉЊЋЏ](?!\S)")
RUNNING = re.compile(r"СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број \d+")
# The first line of the act printed after the form, per issue.
FORM_END = {"69/24": "На основу члана 42. став 3. Закона о здравственој доку-",
            "53/26": "Републичка управа за геодетске и"}
# A word space in the List: the cells are justified, and in a tight line the gap between words is 0.15 to 0.2 of the
# font size (pdf_text's 0.2 misses it: 'налаздоктораме-' in 53/26); inside a word the glyphs are at most 0.03 apart.
SPACE_GAP = 0.1
# Compounds whose hyphen falls at a line end in a cell of the List and is kept (see joins). Counted per read.
COMPOUNDS: dict = {}
CUT: list = []     # codes of the rows a page break cuts, filled by list_lines
JOINS: list = []   # every line-end hyphen undone or kept: (before, after, kept), filled by cell_text


def unspace(text: str) -> str:
    """'1.1. Т У М О Р И' → '1.1. ТУМОРИ' (letter spacing is layout)."""
    return SPACED.sub(lambda m: m.group(0).replace(" ", ""), text)


def cell_text(pieces) -> str:
    """A cell's glyphs as one string: its lines joined as the module docstring says."""
    text = ""
    for line in pdf_text.to_lines(pieces, space_gap=SPACE_GAP):
        part = pdf_text.unmark(line.text)
        if not text:
            text = part
        elif re.search(r"\w-$", text) and part[:1].islower():
            word = re.search(r"(\S+)$", text).group(1)
            compound = [c for c in COMPOUNDS if word.endswith(c[0]) and part.startswith(c[1])]
            for c in compound:
                COMPOUNDS[c] += 1
            JOINS.append((word, part.split(" ")[0], bool(compound)))
            text = text + part if compound else text[:-1] + part
        elif re.search(r"\S/$", text):
            text += part
        else:
            text += " " + part
    return text


def marker_y(lines, texts, wanted):
    return lines[texts.index(wanted)].y if wanted in texts else None


def rows(raw: bytes) -> list[list[str]]:
    """All rule rows of the List, in order, from 'ПРИЛОГ 1' to 'ПРИЛОГ 2'."""
    reader = pypdf.PdfReader(io.BytesIO(raw))
    interpreter = pdf_text.PageReader(reader)
    out, inside = [], False
    for page in reader.pages:
        lines = pdf_text.to_lines(interpreter.page(page))
        texts = [pdf_text.unmark(line.text) for line in lines]
        top = None
        if not inside:
            top = marker_y(lines, texts, LIST_START)
            if top is None:
                continue
            inside = True
        bottom = marker_y(lines, texts, FORM_START)
        out += table.page_rows(reader, page, interpreter, top, bottom, cell=cell_text)
        if bottom is not None:
            return out
    raise SystemExit(f"rs_rehabilitation_annexes: no {FORM_START!r} after the List")


def list_lines(raw: bytes) -> list[str]:
    """The paragraphs of the List's entry (module docstring), checked."""
    for c in COMPOUNDS:
        COMPOUNDS[c] = 0
    JOINS.clear()
    CUT.clear()
    found = rows(raw)
    first = next(i for i, cells in enumerate(found) if len(cells) == 1)
    head = found[:first]
    shapes = [len(r) for r in head]
    if shapes != [COLUMNS, 4, 5, COLUMNS]:
        raise SystemExit(f"rs_rehabilitation_annexes: the header is not the four rule rows expected: {head!r}")
    if (head[0][:3] != FIRST or any(head[0][3:]) or head[1] != ["", "", "", OVER] or head[2] != ["", "", ""] + KINDS
            or head[3] != ["", "", ""] + NAMES * 2):
        raise SystemExit(f"rs_rehabilitation_annexes: the header differs from HEADER: {head!r}")
    out = [" | ".join(line) for line in HEADER]
    previous = None
    for cells in found[first:]:
        if len(cells) == 1:
            if not TITLE.match(cells[0]):
                raise SystemExit(f"rs_rehabilitation_annexes: a line over the whole width that is no title: {cells[0]!r}")
            out.append(unspace(cells[0]))
            previous = None
            continue
        if len(cells) != COLUMNS:
            raise SystemExit(f"rs_rehabilitation_annexes: a row of {len(cells)} cells: {' | '.join(cells)[:120]!r}")
        if not cells[0]:
            if previous is None:
                raise SystemExit(f"rs_rehabilitation_annexes: a row with no code: {' | '.join(cells)[:120]!r}")
            if any(b and re.search(r"\w-$", a) for a, b in zip(previous, cells)):
                raise SystemExit(f"rs_rehabilitation_annexes: a word hyphenated across a page break: {previous[0]!r}")
            CUT.append(previous[0])
            previous[:] = [(a + " " + b).strip() if b else a for a, b in zip(previous, cells)]
            out[-1] = " | ".join(previous)
            continue
        previous = list(cells)
        out.append(" | ".join(previous))
    unused = [c for c, n in COMPOUNDS.items() if not n]
    if unused:
        raise SystemExit(f"rs_rehabilitation_annexes: COMPOUNDS not found at a line end: {unused}")
    return out


def form_lines(raw: bytes, issue: str) -> tuple[str, list[str]]:
    """The form's heading and paragraphs (module docstring)."""
    reader = pypdf.PdfReader(io.BytesIO(raw))
    interpreter = pdf_text.PageReader(reader)
    texts, inside = [], False
    for page in reader.pages:
        for line in pdf_text.to_lines(interpreter.page(page)):
            text = pdf_text.unmark(line.text)
            if not inside:
                inside = text == FORM_START
                continue
            if text == FORM_END[issue]:
                return heading_and_body(texts)
            if not RUNNING.search(text):
                texts.append(text)
    raise SystemExit(f"rs_rehabilitation_annexes: no {FORM_END[issue]!r} after the form")


def heading_and_body(texts: list[str]) -> tuple[str, list[str]]:
    """The title lines (all capitals) are the heading; the rest are paragraphs, wrapped labels joined."""
    n = 0
    while n < len(texts) and texts[n] == texts[n].upper():
        n += 1
    heading = unspace(" ".join(texts[:n]))
    body: list[str] = []
    for text in texts[n:]:
        if body and text[:1].islower() and re.search(r"(\w|,|\w-)$", body[-1]):
            body[-1] = body[-1][:-1] + text if re.search(r"\w-$", body[-1]) else body[-1] + " " + text
        else:
            body.append(text)
    return heading, body


def list_title(raw: bytes) -> str:
    """The List's title: the lines between 'ПРИЛОГ 1' and the table, joined (53/26 breaks it in two)."""
    reader = pypdf.PdfReader(io.BytesIO(raw))
    interpreter = pdf_text.PageReader(reader)
    for page in reader.pages:
        texts = [pdf_text.unmark(line.text) for line in pdf_text.to_lines(interpreter.page(page))]
        if LIST_START in texts:
            i = texts.index(LIST_START) + 1
            title = []
            while texts[i] == texts[i].upper() and not texts[i].startswith("Ши"):
                title.append(texts[i])
                i += 1
            return " ".join(title)
    raise SystemExit(f"rs_rehabilitation_annexes: no {LIST_START!r}")


def entries(raw: bytes, issue: str, suffix: str = "") -> list[dict]:
    """The entries "Prilog 1<suffix>" and "Prilog 2<suffix>" of one version."""
    body = list_lines(raw)
    heading, form = form_lines(raw, issue)
    return [{"article": "Prilog 1" + suffix, "heading": list_title(raw), "paragraphs": body},
            {"article": "Prilog 2" + suffix, "heading": heading, "paragraphs": form}]


def main() -> int:
    import argparse
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("file")
    parser.add_argument("what", choices=["list", "form", "joins"])
    parser.add_argument("--issue", choices=sorted(FORM_END), default="53/26", help="for 'form': the file's issue")
    args = parser.parse_args()
    raw = Path(args.file).read_bytes()
    if args.what == "form":
        heading, body = form_lines(raw, args.issue)
        print(heading)
        print("\n".join(body))
    else:
        body = list_lines(raw)
        if args.what == "list":
            print(list_title(raw))
            print("\n".join(body))
        else:
            for before, after, kept in JOINS:
                print(f"{'kept  ' if kept else 'joined'} {before} {after}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
