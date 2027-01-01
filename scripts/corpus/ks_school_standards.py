#!/usr/bin/env python3
"""Ingests the pedagogical standards of Kanton Sarajevo for primary and secondary schools (MH-3179): Službene novine Kantona
Sarajevo 3/25, with the amendment 29/25 applied.

  python3 scripts/corpus/ks_school_standards.py [--offline] [--show]

Source: gazette pages posted by the Ministry for Upbringing and Education (mo.ks.gov.ba). 3/25 is a file of 103 pages with a text layer,
in two columns; most of the act is ruled tables. Each page is read by position (read_items): the ruling lines give the tables
(bpk_standards.Table), the rest is running text, left column before right. A table row is one paragraph, its cells joined by ' | '; a
row that a column end cuts is put together again. Text a table prints in one cell over its whole width (profile requirements, titles) is
running text. Running text is justified without indents, so a paragraph ends where a line ends short of the margin (act_paragraphs).
Line-end hyphens: Words. Six glyphs have no letter in the text layer (A, B, C of a formula; ∅, Ω, °): read from their outlines.

29/25 draws most of its glyphs as outlines and keeps the rest as text: its two articles are transcribed from both
(transcribed/canton-sarajevo-school-standards-29-25.txt); edits in amendments/canton-sarajevo-<slug>.json.

Entries: čl. 1-4 of the decision; 'Prilog', the introduction (UVOD); 'Prilog I.1' … 'I.17', the chapters of OSNOVNA ŠKOLA, and
'Prilog II.1' … 'II.17', those of SREDNJA ŠKOLA (the Roman numerals are ours). check() compares every printed character of the pages with
the entries. --show prints the paragraphs and writes nothing.
"""
import argparse
import datetime as dt
import hashlib
import io
import json
import re
import sys
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
import bpk_standards as bpk  # noqa: E402
import pdf_text  # noqa: E402
import usk_education as usk  # noqa: E402
from ks_school_bylaws import GAP, MO  # noqa: E402
from pypdf.generic import ContentStream  # noqa: E402

SLUG = "odluka-o-pedagoskim-standardima-i-normativima-za-odgoj-i-obrazovanje-u-osnovnoj-i-srednjoj-skoli"
TITLE_OF_ACT = "Odluka o pedagoškim standardima i normativima za odgoj i obrazovanje u osnovnoj i srednjoj školi"
READ = "2027-01-01"
TEXTS = [
    {"issue": "3/25", "date": "2025-01-23", "sha": "04df8fdea48961ddaf86e7ecbd7ceb75f58ce6b3623513243277deded08dbead",
     "url": "2025-01/Pedago%C5%A1ki%20standardi%20i%20normativi%20za%20%20odgoj%20i%20obrazovanje%20u%20O%C5%A0%20i%20S%C5%A0%20%20%20SNKS%203%2025.pdf"},
    {"issue": "29/25", "date": "2025-07-24", "sha": "e1e5b7d2a7451c70d04d12eefbefac89b2274793d22fe800ce84be184e81827a",
     "url": "2025-08/Odluka%20o%20izmjeni%20i%20dopuni%20Odluke%20o%20pedago%C5%A1kim%20standardima%20i%20normativima%20za%20odgoj%20i%20"
            "obrazovanje%20u%20O%C5%A0%20i%20S%C5%A0%20SN%20kS%2029%2025.pdf"},
]
AMENDING = HERE / "transcribed" / "canton-sarajevo-school-standards-29-25.txt"
EDITS = HERE / "amendments" / f"canton-sarajevo-{SLUG}.json"
NUMBER, ANNEX_NUMBER = "Broj 02-04-1065-5/25", "Broj 02-04-1065-5.1/25"
CHAPTERS = 17      # of each of the two parts

LABEL = re.compile(r"^([-∙•–]\s|\d{1,2}(\.\d+)*\.\s|\d{1,2}\)\s|[a-zčćđšž]\)\s|\(\d+\)\s|[IVX]+\.\s)")
ENDS = re.compile(r"[.,;:)]$|^[^a-zčćđšž]+$")
TITLE = re.compile(r"^\d+(\.\d+)*\.\s[^a-zčćđšž]{4,}$")
WORD = re.compile(r"[^\W\d_]+")
SYMBOLS = str.maketrans({"\ue01f": "A", "\ue020": "B", "\ue021": "C", "\ue008": "∅", "\ue004": "Ω", "\ue007": "°"})
KEEP = set("""dokumentaciono-informacionog DOKUMENTACIONO-INFORMACIONI individualno-prilagođenom govorno-jezičke pedagog-psiholog
akušersko-ginekološka keramičar-podopolagač moler-farbar prirodno-matematičkom pedagogije-psihologije finansijsko-računovodstvene crno-bijeli
društveno-logičke e-knjigama filter-papiri kulturno-historijskih kulturno-historijskim pedagoško-psihološke tehničko-didaktičkog
edukacijsko-rehabilitacijskog""".split())
DIVIDE = {"REHABI-LITACIJU", "DOKUMENTACI-ONO", "Koli-čina"}
CUT = {"informa|cioni", "kombinova|na", "Minimaln|o", "Optimaln|o"}
PREFIXES = {"odgojno-"}
SAME = ("Pedagoških standarda", "Primjer 2:")   # read on the page: the sentence or the example goes on
CAPS = re.compile(r"^[^a-zčćđšž]*[A-ZČĆĐŠŽ]{2}[^a-zčćđšž]*$")


def segments(reader, page) -> tuple[list, list]:
    """The thin rectangles the page's form draws, in page points: (horizontal, vertical)."""
    horizontal, vertical = [], []
    height, width = float(page.mediabox.height), float(page.mediabox.width)
    for form in page["/Resources"]["/XObject"].values():
        form = form.get_object()
        scale = width / float(form["/BBox"][2])
        matrix, stack, path = (1, 0, 0, 1, 0, 0), [], []
        for operands, op in ContentStream(form, reader).operations:
            if op == b"q":
                stack.append(matrix)
            elif op == b"Q":
                matrix = stack.pop()
            elif op == b"cm":
                matrix = pdf_text.mult(tuple(float(v) for v in operands), matrix)
            elif op == b"re":
                x, y, w, h = (float(v) for v in operands)
                a, b, c, d, e, f = matrix
                xs = sorted((a * x + c * y + e, a * (x + w) + c * (y + h) + e))
                ys = sorted((b * x + d * y + f, b * (x + w) + d * (y + h) + f))
                path.append((xs[0] * scale, height - ys[1] * scale, xs[1] * scale, height - ys[0] * scale))
            elif op in (b"f", b"f*"):
                for s in path:
                    if s[3] - s[1] < 2 and s[2] - s[0] >= 2:
                        horizontal.append(s)
                    elif s[2] - s[0] < 2 and s[3] - s[1] >= 2:
                        vertical.append(s)
                path = []
            elif op == b"n":
                path = []
    return [s for s in horizontal if s[2] - s[0] < 300], vertical


def column(x: float) -> int:
    return int(x >= 298)


def spaced(pieces: list) -> list:
    """pdf_text's lines, each with 'loose': its widest word space in ems. A justified line stretches its spaces; the last line of a
    paragraph does not (0.25 to 0.27), even where it happens to reach the margin."""
    lines = pdf_text.to_lines(pieces, GAP)
    for line in lines:
        on = sorted((p for p in pieces if abs(p.y - line.y) < 1 and line.x0 - 1 <= p.x0 <= line.x1 and p.text.strip()), key=lambda p: p.x0)
        line.loose = max([(b.x0 - a.x1) / b.size for a, b in zip(on, on[1:])] + [0])
    return lines


def read_items(raw: bytes) -> list:
    """(page, Line | Table) in reading order: left column, right column, each from the top."""
    reader = pdf_text.pypdf.PdfReader(io.BytesIO(raw))
    interpreter = pdf_text.PageReader(reader, None, True)
    out = []
    for number, page in enumerate(reader.pages, 1):
        tables = [bpk.Table(*c) for c in bpk.clusters(*segments(reader, page))]
        rest = []
        for piece in interpreter.page(page):
            table = next((t for t in tables if t.holds(piece)), None)
            (table.add if table else rest.append)(piece)
        items = [(column(t.box[0] + 5), -t.box[3], t) for t in tables]
        for side in (0, 1):
            pieces = [p for p in rest if column(p.x0) == side and p.y < 742]
            items += [(side, -line.y - line.size, line) for line in spaced(pieces)]
        out += [(number, item) for _, _, item in sorted(items, key=lambda i: i[:2])]
    return out


def symbols(text: str) -> str:
    return pdf_text.unmark(text).translate(SYMBOLS)


def cells_of(table) -> list[list]:
    """Rows of cells (lines, room left of the cell's right edge per line); None for a place a cell from a row above covers."""
    out = []
    for r in range(len(table.ys) - 1):
        row = []
        for c in range(len(table.xs) - 1):
            owner = table.owner[r, c]
            if owner != (r, c):
                if owner[0] < r and owner[1] == c:
                    row.append(None)
                continue
            right = table.xs[1 + max(k[1] for k, v in table.owner.items() if v == (r, c))]
            row.append([(symbols(line.text), right - line.x1, line.loose) for line in spaced(table.pieces.get((r, c), []))])
        if any(row):
            out.append(row)
    return out


class Words:
    """Decides line ends: 'odgojno-' + 'obrazovni' keeps its hyphen, 'kom-' + 'binovane' loses it, 'informa' + 'cioni' (a word cut by
    its narrow cell without a hyphen) is one word. The words are those the act prints inside its lines."""

    def __init__(self, lines: list[str]):
        self.inside = Counter()
        for line in lines:
            words = WORD.findall(line)
            self.inside.update(w.lower() for w in words[1:-1])
        self.kept, self.divided, self.cut, self.open = Counter(), Counter(), Counter(), Counter()
        self.slashed = 0

    def join(self, a: str, b: str, room: float | None = None) -> str:
        last, first = re.search(r"[^\W\d_]*-?$", a)[0], re.match(r"[^\W\d_]*", b)[0]
        if a.endswith("-") and not a.endswith(" -") and last != "-" and first:
            whole, compound = (last[:-1] + first).lower(), (last + first).lower()
            pair = f"{last}{first}"
            if pair in KEEP or pair not in DIVIDE and (first[0].isupper() and not last[:-1].isupper() or last.lower() in PREFIXES):
                self.kept[pair] += 1
                return a + b
            if pair not in DIVIDE and not self.inside[whole]:
                self.open[pair] += 1
            self.divided[pair] += 1
            return a[:-1] + b
        if a.endswith("/-"):
            self.slashed += 1
            return a[:-1] + b
        if a.endswith("/"):
            return a + b
        pair = f"{last}|{first}"
        if room is not None and pair in CUT:
            self.cut[pair] += 1
            return a + b
        return a + " " + b


def act_paragraphs(items: list, words: Words) -> list[str]:
    """The act's paragraphs: a table row is one (cells joined by ' | '), running text is split where a justified line ends short or the
    next line opens a list item. A row cut by the end of a column goes on in the next column's table, whose first cell is then empty."""
    flow: list = []      # ("text", text, short) or ("row", cells)
    for page, item in items:
        if isinstance(item, bpk.Table):
            for k, row in enumerate(cells_of(item)):
                if len(row) == 1 or sum(bool(c) for c in row) == 1 and row[0] and len(row[0]) > 3:
                    flow += [("text", text, room > 12, k > 0 and n == 0, loose) for n, (text, room, loose) in enumerate(next(c for c in row if c))]
                else:
                    flow.append(("row", row, k == 0, page))
        else:
            right = 290 if column(item.x0) == 0 else 535
            flow.append(("text", symbols(item.text), item.x1 < right - 4, False, item.loose))
    out: list[str] = []
    rows: list = []
    previous = None
    for entry in flow:
        if entry[0] == "row":
            row = entry[1]
            if entry[2] and previous == "row" and not row[0] and entry[3] and any(row) :
                last = rows[-1]
                if len(last) != len(row):
                    raise SystemExit(f"page {entry[3]}: a row of {len(row)} cells goes on from one of {len(last)}: {row}")
                for i, cell in enumerate(row):
                    if cell:
                        last[i] = (last[i] or []) + cell
            else:
                rows.append(list(row))
                out.append(rows[-1])
            previous = "row"
            continue
        _, text, short, opens, loose = entry
        if previous in (None, "row") or previous[0] or opens or LABEL.match(text) and ENDS.search(out[-1]):
            title = previous not in (None, "row") and TITLE.match(out[-1]) and CAPS.match(text) and not LABEL.match(text) \
                and not text.startswith(("OPREMA", "PROSTOR", "NAMJE", "NASTAVNA SREDSTVA"))
            if title:
                out[-1] = words.join(out[-1], text)
            else:
                out.append(text)
        else:
            if out[-1][-1] in ".:;" and text[0].isupper() and previous[1] < 0.285 and not text.startswith(SAME):
                out.append(text)      # a last line that reaches the margin: its word spaces are not stretched
            else:
                out[-1] = words.join(out[-1], text, 0)
        previous = (short, loose)
    return [p if isinstance(p, str) else row_text(p, words) for p in out]


def row_text(row: list, words: Words) -> str:
    cells = []
    for cell in row:
        text, room = "", None
        for line, left, _ in cell or []:
            text = words.join(text, line, room) if text else line
            room = left
        cells.append(text)
    while cells and not cells[-1]:
        cells.pop()
    return " | ".join(cells).strip()


def entries(lines: list[str]) -> list[dict]:
    """čl. 1-4, 'Prilog' (UVOD), 'Prilog I.1' … 'Prilog II.17'."""
    out: list[dict] = []
    part, count = None, 0
    body = lines[lines.index("Član 1."):lines.index(NUMBER)]
    for line in body:
        if found := re.fullmatch(r"Član (\d)\.", line):
            out.append({"article": f"čl. {found[1]}", "paragraphs": []})
        else:
            out[-1]["paragraphs"].append(line)
    for line in lines[lines.index("UVOD"):lines.index(ANNEX_NUMBER)]:
        found = re.fullmatch(r"(\d{1,2})\. [A-ZČĆĐŠŽ][^a-zčćđšž|]+", line)
        if line == "UVOD":
            out.append({"article": "Prilog", "heading": line, "paragraphs": []})
        elif line in ("OSNOVNA ŠKOLA", "SREDNJA ŠKOLA"):
            part, count = line, 0
        elif part and found and int(found[1]) == count + 1:
            count += 1
            out.append({"article": f"Prilog {'I' if part[0] == 'O' else 'II'}.{count}", "part": part, "heading": line, "paragraphs": []})
        else:
            out[-1]["paragraphs"].append(line)
    names = ["čl. 1", "čl. 2", "čl. 3", "čl. 4", "Prilog"] + [f"Prilog {p}.{n}" for p in ("I", "II") for n in range(1, CHAPTERS + 1)]
    if [e["article"] for e in out] != names or not all(e["paragraphs"] for e in out):
        raise SystemExit(f"entries: {[e['article'] for e in out]}")
    return out


def check(printed: list[str], articles: list[dict], words: Words) -> None:
    """Every printed character (spaces and line-end hyphens apart) between 'Član 1.' and the number of the annex is in the entries."""
    a, b = Counter(), Counter()
    for line in printed[printed.index("Član 1."):printed.index(ANNEX_NUMBER)]:
        a.update(re.sub(r"\s", "", line))
    for e in articles:
        b.update(re.sub(r"[\s|]", "", e.get("heading", "") + "".join(e["paragraphs"])))
    start = printed.index(NUMBER)
    left = printed[start:printed.index("UVOD")] + ["Član 1.", "Član 2.", "Član 3.", "Član 4.", "OSNOVNA ŠKOLA", "SREDNJA ŠKOLA"]
    for line in left:
        a.subtract(re.sub(r"\s", "", line))
    difference = {c: a[c] - b[c] for c in a | b if a[c] != b[c] and c != "|"}
    if difference != {"-": sum(words.divided.values()) + words.slashed}:
        raise SystemExit(f"characters printed and not in the entries: {difference}, hyphens undone: {sum(words.divided.values())}")
    if words.open:
        raise SystemExit(f"line ends to decide: {dict(words.open)}")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the files in raw/")
    parser.add_argument("--show", action="store_true", help="print the paragraphs, write nothing")
    args = parser.parse_args()
    folder = ROOT / "corpus" / "canton-sarajevo" / SLUG
    files = []
    for text in TEXTS:
        files.append(usk.fetch(MO + text["url"], folder / "raw" / f"{text['issue'].replace('/', '-')}.pdf", args.offline))
        if hashlib.sha256(files[-1]).hexdigest() != text["sha"]:
            raise SystemExit(f"{text['issue']}: the file is not the one read on {READ}")
    items = read_items(files[0])
    printed = []
    for _, item in items:
        if isinstance(item, bpk.Table):
            printed += [t for row in cells_of(item) for c in row for t, *_ in c or []]
        else:
            printed.append(symbols(item.text))
    words = Words(printed)
    lines = act_paragraphs(items, words)
    if args.show:
        print("\n".join(lines))
        return 0
    articles = entries(lines)
    check(printed, articles, words)
    edits = json.loads(EDITS.read_text(encoding="utf8"))
    amending = AMENDING.read_text(encoding="utf8").splitlines()
    for edit in edits:
        if edit["text"] not in amending:
            raise SystemExit(f"{edit['by']}: the text is not in the transcription")
    log = amend.apply(articles, edits)
    meta = {
        "title": TITLE_OF_ACT, "jurisdiction": "canton-sarajevo", "rank": "bylaw", "gazette": "Službene novine Kantona Sarajevo 3/25, 29/25",
        "published": {"issue": "3/25", "date": "2025-01-23",
                      "source": "the running header of the gazette pages ('Četvrtak, 23. 1. 2025.') and the act list of the issue on sluzbenilist.ba"},
        "source_urls": [MO + t["url"] for t in TEXTS], "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": 4, "notes": NOTES + ["Edits applied: " + "; ".join(log) + "."],
    }
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (folder / "articles.jsonl").open("w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    print(f"{SLUG}: {len(articles)} entries, {sum(len(a['paragraphs']) for a in articles)} paragraphs, kept {dict(words.kept)}, "
          f"divided {dict(words.divided)}, cut {dict(words.cut)}")
    return 0


NOTES = [
    "Decision of the Government of Kanton Sarajevo, Broj 02-04-1065-5/25 of 16. 1. 2025 (the standards themselves: Broj 02-04-1065-5.1/25), published on 23. 1. 2025. By čl. 4 it is in force from the day of "
    "adoption and applies from 1. 9. 2025. By čl. 3 the two decisions on pedagogical standards for primary and for secondary schools (10/24, 21/24, 35/24) cease when its application begins.",
    "No official consolidated text. Applied here: Odluka o izmjeni i dopuni …, 29/25 (24. 7. 2025; Broj 02-04-38588-42/25 of 9. 7. 2025), in force from adoption and applied from 1. 9. 2025, the same day as the "
    "act itself: it replaces row 1.9. of the table of school premises in chapter 1 of primary school and adds row 1.9.a. The act as published in 3/25 was therefore never applied without it.",
    "Amendment check (2027-01-01, MH-3179): the act lists of 2025 and 2026 (to 51/26) name no other act amending, correcting or repealing it.",
    "Entries: čl. 1-4 of the decision; 'Prilog', the introduction (UVOD); 'Prilog I.1' to 'Prilog I.17', the chapters of OSNOVNA ŠKOLA, and 'Prilog II.1' to 'Prilog II.17', those of SREDNJA ŠKOLA. The act prints both "
    "parts with chapters 1 to 17 and without a number for the part: I and II are ours, and 'Prilog' is what 29/25 calls the standards. Point numbers inside a chapter (4.2.3., 2.3.1.4.) are paragraphs of its entry. A table row is one "
    "paragraph, its cells joined by ' | '; a cell that spans several rows is given in the first, and the following rows open with an empty cell. Where one "
    "cell lists several items, the units and quantities beside them follow in the same order, separated by spaces ('kom. kom. | 2 20').",
    "Kept as printed: words run together ('stimulaciji,procjenistanja', 'rehabilitaciji,poticanje', 'iprimjena', 'sobaricei'), '2. 3.1.', '4. 1.', 'Red .br.', '1. 1. Pedagog. 1 izvršilac', 'NASTAVNA SREDSTAVA', brackets left open in "
    "the lists of chapter 6 of secondary school, a numbered table under 2.3.1.1. that goes from 6 to 9, 'namjenjen' and the row label '1.9.a.' where the text of 29/25 says '1.9a.'.",
    "Text as read (scripts/corpus/ks_school_standards.py): 3/25 from the text layer of the Ministry's 103 gazette pages, the tables from their ruling lines; every printed character was compared with the entries. A, B, C (a formula), ∅, Ω "
    "and ° have no letter in the text layer and were read from their shapes. 29/25 draws most glyphs as outlines: transcribed from renderings. Paragraph ends are not marked in print where a last line fills the column; there they were "
    "placed by sentence end and word spacing.",
    "SHA-256: " + "; ".join(f"{t['issue']} {t['sha']}" for t in TEXTS) + ".",
]

if __name__ == "__main__":
    sys.exit(main())
