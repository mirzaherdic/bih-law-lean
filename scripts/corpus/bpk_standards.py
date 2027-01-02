#!/usr/bin/env python3
"""Ingests the pedagogical standards of Bosansko-podrinjski kanton Goražde (MH-3010) from Službene novine
Bosansko-podrinjskog kantona Goražde.

  python3 scripts/corpus/bpk_standards.py [--offline] [--only SLUG] [--show ISSUE] [--base SLUG]

Three bylaws of the cantonal Ministry of education and one of the Government, each in its current version (amend.py,
edit lists in scripts/corpus/amendments/canton-bosansko-podrinjski-<slug>.json):

  * preschool: 9/10 (item 570) with 12/14 (item 647), 4/18 (item 254) and 1/22 (item 65);
  * primary: 10/23 (item 840) with 7/24 (891), 7/25 (746), 10/25 (1100), the correction in 13/25, 13/25 (1368),
    9/26 (821) and its correction in 10/26;
  * secondary: 10/23 (item 839) with 7/25 (747), 10/25 (1101), 4/26 (346) and 14/26 (1339);
  * higher education: 13/26 (item 1238), as published (split_decision).

The issues are read from bpkg.gov.ba like the canton's laws (bpk_education.py), but these acts are mostly tables, so
their pages are read with the ruling lines (read_pages): each ruled table becomes rows of cells, a cell over several
rows or columns given once, in the row and column it begins in. A row is one line, its cells joined by " | " (empty
cells at the end left out). The rest is bpk_education's: masthead dropped, lines rejoined, each hyphen at a line end
decided (vocabulary of the pages read, then the lists "compounds" and "divided").

The primary and secondary standards are split into articles (split_articles); the preschool standards have no article
or chapter number, only titled parts, which become 'čl. I', 'čl. II', … in their order (split_parts; the numbers are
ours). --show prints the text of one amending act as the check reads it; --base prints an act's lines before any edit.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
import bpk_education as bpk  # noqa: E402
import pdf_text  # noqa: E402
import usk_education as usk  # noqa: E402
from pypdf.generic import ContentStream  # noqa: E402

TABLE = re.compile(r"^\u27e6(\d+)\u27e7$")


def ruled_segments(reader, page) -> tuple[list, list]:
    """The thin filled rectangles (or stroked lines) a page draws: (horizontal, vertical), each (x0, y0, x1, y1)."""
    contents = page.get_contents()
    if contents is None:
        return [], []
    matrix, stack, path, drawn, current = (1, 0, 0, 1, 0, 0), [], [], [], (0, 0)

    def at(x, y):
        return (matrix[0] * x + matrix[2] * y + matrix[4], matrix[1] * x + matrix[3] * y + matrix[5])

    def box(a, b):
        return (min(a[0], b[0]), min(a[1], b[1]), max(a[0], b[0]), max(a[1], b[1]))

    for operands, op in ContentStream(contents, reader).operations:
        if op == b"q":
            stack.append(matrix)
        elif op == b"Q" and stack:
            matrix = stack.pop()
        elif op == b"cm":
            matrix = pdf_text.mult(tuple(float(v) for v in operands), matrix)
        elif op == b"re":
            x, y, w, h = (float(v) for v in operands)
            path.append(box(at(x, y), at(x + w, y + h)))
        elif op == b"m":
            current = at(*(float(v) for v in operands))
        elif op == b"l":
            point = at(*(float(v) for v in operands))
            path.append(box(current, point))
            current = point
        elif op in (b"f", b"F", b"f*", b"S", b"s", b"B", b"B*", b"b", b"b*"):
            drawn += path
            path = []
        elif op == b"n":
            path = []
    return ([r for r in drawn if r[3] - r[1] < 2 and r[2] - r[0] >= 3],
            [r for r in drawn if r[2] - r[0] < 2 and r[3] - r[1] >= 3])


def clusters(horizontal: list, vertical: list, near: float = 2.5) -> list[tuple[list, list]]:
    """The ruled tables of a page: segments that touch, with at least two vertical ones."""
    segments = [("h", s) for s in horizontal] + [("v", s) for s in vertical]
    parent = list(range(len(segments)))

    def root(i):
        while parent[i] != i:
            parent[i] = parent[parent[i]]
            i = parent[i]
        return i

    for i, (_, a) in enumerate(segments):
        for j in range(i):
            b = segments[j][1]
            if a[0] <= b[2] + near and b[0] <= a[2] + near and a[1] <= b[3] + near and b[1] <= a[3] + near:
                parent[root(i)] = root(j)
    groups: dict[int, tuple[list, list]] = {}
    for i, (kind, s) in enumerate(segments):
        groups.setdefault(root(i), ([], []))[kind == "v"].append(s)
    return [g for g in groups.values() if len(g[1]) >= 2 and len(g[0]) >= 2]


def levels(values: list[float], near: float = 3.0) -> list[float]:
    out: list[list[float]] = []
    for v in sorted(values):
        if out and v - out[-1][-1] <= near:
            out[-1].append(v)
        else:
            out.append([v])
    return [sum(g) / len(g) for g in out]


class Table:
    """A ruled table: its cells are the areas its segments close (a cell over several rows or columns has no segment
    inside), each given to the row it begins in."""

    def __init__(self, horizontal: list, vertical: list):
        self.xs = levels([s[0] for s in vertical])
        self.ys = levels([s[1] for s in horizontal])[::-1]      # from the top
        self.box = (self.xs[0], self.ys[-1], self.xs[-1], self.ys[0])
        columns, rows = len(self.xs) - 1, len(self.ys) - 1
        self.owner = {(r, c): (r, c) for r in range(rows) for c in range(columns)}

        def covered(parts, a, b):
            return sum(max(0, min(b, q) - max(a, p)) for p, q in parts) > 0.5 * (b - a)

        def merge(a, b):
            a, b = self.owner[a], self.owner[b]
            keep, drop = min(a, b), max(a, b)
            for key, value in self.owner.items():
                if value == drop:
                    self.owner[key] = keep

        for r in range(rows):
            for c in range(columns):
                if c + 1 < columns and not covered([(s[1], s[3]) for s in vertical if abs(s[0] - self.xs[c + 1]) < 3],
                                                   self.ys[r + 1], self.ys[r]):
                    merge((r, c), (r, c + 1))
                if r + 1 < rows and not covered([(s[0], s[2]) for s in horizontal if abs(s[1] - self.ys[r + 1]) < 3],
                                                self.xs[c], self.xs[c + 1]):
                    merge((r, c), (r + 1, c))
        self.pieces: dict[tuple[int, int], list] = {}

    def holds(self, piece) -> bool:
        x, y = (piece.x0 + piece.x1) / 2, piece.y + 0.3 * piece.size
        return self.box[0] < x < self.box[2] and self.box[1] < y < self.box[3]

    def add(self, piece) -> None:
        x, y = (piece.x0 + piece.x1) / 2, piece.y + 0.3 * piece.size
        c = max(i for i in range(len(self.xs) - 1) if self.xs[i] <= x)
        r = max(i for i in range(len(self.ys) - 1) if self.ys[i] >= y)
        self.pieces.setdefault(self.owner[r, c], []).append(piece)

    def rows(self, hyphens: list) -> list[list[list[str]]]:
        """Rows of cells, each cell its printed lines (joined unless the next one opens a list item)."""
        out = []
        for r in range(len(self.ys) - 1):
            row = []
            for c in range(len(self.xs) - 1):
                if self.owner[r, c] != (r, c):
                    continue
                lines: list[str] = []
                for line in pdf_text.to_lines(self.pieces.get((r, c), [])):
                    text = pdf_text.unmark(line.text)
                    if lines and not re.match(r"^([-–•o\uf0b7]\s|\d+[.)]\s|[a-zčćđšž]\)\s)", text):
                        lines[-1] = usk.join(lines[-1], text, hyphens)
                    else:
                        lines.append(text)
                row.append(lines)
            if any(row):
                out.append(row)
        return out


def read_pages(raw: bytes, first: int, last: int):
    """Pages first..last (1-based) as pdf_text lines, each ruled table one line '⟦k⟧' where its text is drawn; the
    tables, and the hyphens at line ends inside their cells."""
    reader = pdf_text.pypdf.PdfReader(__import__("io").BytesIO(raw))
    interpreter = pdf_text.PageReader(reader, None, True)
    pages, tables = [], []
    for number in range(first, last + 1):
        page = reader.pages[number - 1]
        found = [Table(*c) for c in clusters(*ruled_segments(reader, page))]
        lines, run, seen = [], [], set()
        for piece in interpreter.page(page):
            table = next((t for t in found if t.holds(piece)), None)
            if table is None:
                run.append(piece)
                continue
            if piece.text.strip() or id(table) in seen:
                table.add(piece)
            if id(table) not in seen and piece.text.strip():
                seen.add(id(table))
                lines += pdf_text.to_lines(run)
                run = []
                tables.append(table)
                x0, _, x1, y1 = table.box
                lines.append(pdf_text.Line(x0, x1, y1, 11, "T", "T", f"\u27e6{len(tables) - 1}\u27e7", {11: 1}))
        lines += pdf_text.to_lines(run)
        box = page.mediabox
        pages.append((float(box.bottom), float(box.top), lines))
    return pages, tables


def joined(pages: list) -> tuple[list[str], list[tuple[str, str]]]:
    """usk_education.joined_lines, a table's line never joined to its neighbours, footnotes kept."""
    out, hyphens, previous = [], [], None
    for lines in pdf_text.drop_running(pages, usk.PROTECT):
        for i, line in enumerate(lines):
            if (previous is not None and not TABLE.match(line.text) and not TABLE.match(previous.text)
                    and pdf_text.joins(previous, line, i > 0, usk.PROTECT, usk.ITEM)):
                out[-1] = usk.join(out[-1], line.text, hyphens)
            else:
                out.append(line.text)
            previous = line
    return [pdf_text.unmark(t).replace(pdf_text.SOFT_HYPHEN, "") for t in out], hyphens


# Running lines, also where the layout step glued them to a line of text.
RUNNING = re.compile(r"(Бр[оo]ј|Broj|Brој) \d+\s*[–-]\s*(страна|strana|странa)\s?-?\d*"
                     r"|(?<![\d.])\d{1,2}\.\s?[^\W\d_]+ ?/[^\W\d_]+\s\d{4}\b\.?")
LABEL = re.compile(r"^([a-zčćđšž][).]\s|\d{1,2}[).]\s?|[-–•º*]+\s?\S|o\s[A-ZČĆĐŠŽ]|[а-шђјљњћџ]\)\s)")
NUMBERED = re.compile(r"^\((\d+)\)\s")
HEADING = re.compile(r"^Član (\d+)\.?$")
DIVISION = re.compile(r"^([IVX]+)(?:\s?[-–]\s?|\s(?=BROJ))[A-ZČĆĐŠŽ][A-ZČĆĐŠŽ ,–-]+$")
CAPITALS = re.compile(r"^[A-ZČĆĐŠŽ][A-ZČĆĐŠŽ ,–-]+$")

# Characters of a symbol font, which the text layer gives as private-use code points.
SYMBOLS = str.maketrans({"\uf02a": "*", "\uf03a": ":", "\uf0b7": "•"})


def rows_text(table: Table, hyphens: list, act: dict) -> list[str]:
    out = []
    for row in table.rows(hyphens):
        cells = []
        for cell in row:
            text = " ".join(" ".join(cell).split())
            for spaced in act.get("letters", ()):     # turned header cells, whose letters the text layer spaces apart
                if len(spaced) > 8 and squeeze(text) == squeeze(spaced):
                    text = spaced
            cells.append(text)
        while cells and not cells[-1]:
            cells.pop()
        if cells:
            out.append(" | ".join(cells).strip())
    return out


def squeeze(text: str) -> str:
    return re.sub(r"[\s|\-\u00ad„“”\"‘’,]", "", text)


LATIN_LOOK_ALIKE = str.maketrans("аоејсрхуАОЕЈСРХУКМНТВ", "aoejcpxyAOEJCPXYKMHTB")


def latin_words(line: str) -> str:
    """Reads the Cyrillic letters that look like Latin ones as Latin, in a text printed in Latin ('osposobl\u0458avanje')."""
    return line.translate(LATIN_LOOK_ALIKE)


def text_lines(raw: bytes, act: dict) -> list:
    """The act's lines from 'start' to its signature: text (str) and table rows (tuple of one str), hyphens at line ends
    decided."""
    pages, tables = read_pages(raw, *act["pages"])
    lines, hyphens = joined(pages)
    first = next(i for i, line in enumerate(lines) if re.match(act["start"], line))
    last = next(i for i in range(first, len(lines)) if re.match(act.get("end", r"(Broj|Број)\s?:"), lines[i]))
    items: list[str] = []            # a table's row is marked with a leading U+27E6
    for line in lines[first:last]:
        found = TABLE.match(line)
        if found:
            items += ["\u27e6" + row for row in rows_text(tables[int(found[1])], hyphens, act)]
            continue
        line = " ".join(RUNNING.sub(" ", line).split())
        if line and not bpk.MASTHEAD.match(line):
            items.append(line)
    items = [line.translate(SYMBOLS) for line in items]
    if act.get("latin"):             # a Latin text that types Cyrillic ј and the like inside its words (MH-3208)
        items = [latin_words(line) for line in items]
        hyphens = [(latin_words(a), latin_words(b)) for a, b in hyphens]
    elif any(bpk.CYRILLIC.search(line) for line in items):
        items = [bpk.look_alikes(line)[0] for line in items]
        hyphens = [(bpk.look_alikes(a)[0], bpk.look_alikes(b)[0]) for a, b in hyphens]
    for old, new in act.get("breaks", ()):       # a line break the layout step missed (checked)
        k = next((k for k, line in enumerate(items) if old + " " + new in line), None)
        if k is None:
            raise SystemExit(f"no {old!r} / {new!r} to break")
        x, y = items[k].split(old + " " + new, 1)
        items[k:k + 1] = [x + old, new + y]
    for start, before in act.get("move", ()):    # a footnote read below the line that follows its page
        k = next(k for k, line in enumerate(items) if line.startswith(start))
        line = items.pop(k)
        items.insert(next(k for k, other in enumerate(items) if other.startswith(before)), line)
    merged: list[str] = []
    rejoined = act.get("rejoin", ())
    used = set()
    for line in items:
        previous = merged[-1] if merged else "\u27e6"
        if line[0] != "\u27e6" and previous[0] != "\u27e6":
            pair = next((p for p in rejoined if previous.endswith(p[0]) and line.startswith(p[1])), None)
            if pair or not LABEL.match(line) and (line[0].islower() or previous.endswith("-")):
                used.add(pair)
                merged[-1] = usk.join(previous, line, hyphens)
                continue
        merged.append(line)
    if set(rejoined) - used:
        raise SystemExit(f"line breaks not found: {sorted(set(rejoined) - used)}")
    words, compounds = bpk.vocabulary(lines[:first] + merged + lines[last:], hyphens)
    merged, _, _ = bpk.decide_hyphens(merged, hyphens, words, compounds, act)
    for wrong, right in act.get("fixes", ()):
        if sum(line.count(wrong) for line in merged) != 1:
            raise SystemExit(f"{wrong!r} not found once")
        merged = [line.replace(wrong, right) for line in merged]
    return merged


def split_articles(lines: list[str], act: dict) -> list[dict]:
    """Articles with part (division), section and heading. The gazette prints a division title above the article's number
    or right below it; both go to the article. Text under a division before the next article is an entry 'čl. XI'."""
    articles: list[dict] = []
    part, section, numeral = "", "", ""
    waiting = False                  # a division title was read and no article or text followed yet
    lines = list(lines)
    lines = lines[next(i for i, line in enumerate(lines) if DIVISION.match(line)):]
    i = 0
    while i < len(lines):
        line = lines[i]
        i += 1
        found = DIVISION.match(line)
        if found:
            while i < len(lines) and CAPITALS.match(lines[i]) and not DIVISION.match(lines[i]):
                line = usk.join(line, lines[i], []) if line.endswith("-") else line + " " + lines[i]
                i += 1
            part, section, numeral = line, "", found[1]
            if articles and not articles[-1]["paragraphs"]:
                articles[-1]["part"] = part
            else:
                waiting = True
            continue
        if line in act["sections"]:
            section = line
            if articles and not articles[-1]["paragraphs"]:
                articles[-1]["section"] = section
            continue
        found = HEADING.match(line)
        if found or waiting:
            articles.append({"article": f"čl. {found[1] if found else numeral}", "part": part, "section": section,
                             "heading": "", "paragraphs": []})
            waiting = False
            if found:
                continue
        a = articles[-1]
        if not a["paragraphs"] and not a["heading"] and line in act["headings"]:
            a["heading"] = line
        elif not a["paragraphs"] or (NUMBERED.match(line) and line[:24] not in act.get("inline", ())):
            a["paragraphs"].append(line.lstrip("\u27e6"))
        else:
            a["paragraphs"][-1] += "\n" + line.lstrip("\u27e6")
    missing = [t for t in act["headings"] if t not in [a["heading"] for a in articles]]
    missing += [t for t in act["sections"] if t not in lines]
    if missing:
        raise SystemExit(f"titles not found: {missing}")
    return [{k: v for k, v in a.items() if v} for a in articles]


ROMAN = ("I II III IV V VI VII VIII IX X XI XII XIII XIV XV XVI XVII XVIII XIX XX XXI XXII XXIII XXIV XXV XXVI XXVII "
         "XXVIII XXIX XXX XXXI XXXII XXXIII").split()


def split_decision(lines: list[str]) -> list[dict]:
    """The articles of the higher-education decision: part 'DIO …', section 'POGLAVLJE …', heading in brackets."""
    articles: list[dict] = []
    part, section, i = "", "", 0
    while i < len(lines):
        line = lines[i]
        i += 1
        if line.startswith(("DIO ", "POGLAVLJE ")):
            while not HEADING.match(lines[i]) and not lines[i].startswith("POGLAVLJE "):
                line = usk.join(line, lines[i], []) if line.endswith("-") else f"{line} {lines[i]}"
                i += 1
            part, section = (line, "") if line.startswith("DIO ") else (part, line)
            continue
        found = HEADING.match(line)
        if found:
            heading = lines[i]
            i += 1
            while not heading.endswith(")"):
                heading = usk.join(heading, lines[i], []) if heading.endswith("-") else f"{heading} {lines[i]}"
                i += 1
            articles.append({"article": f"čl. {found[1]}", "part": part, "section": section, "heading": heading,
                             "paragraphs": []})
            continue
        paragraphs = articles[-1]["paragraphs"]
        if not paragraphs or NUMBERED.match(line):
            paragraphs.append(line.lstrip("\u27e6"))
        else:
            paragraphs[-1] += "\n" + line.lstrip("\u27e6")
    return [{k: v for k, v in a.items() if v} for a in articles]


def split_parts(lines: list[str], act: dict) -> list[dict]:
    """The titled parts of the preschool standards as entries 'čl. I' …: every printed paragraph is a paragraph, with the
    list items and table rows below it; an item 'N.' is a paragraph of its own unless it goes on a list that a line
    ending in ':' opened."""
    entries: list[dict] = []
    i, k = 0, 0
    titles = act["parts"]
    while i < len(lines):
        if k < len(titles) and lines[i] == titles[k][1][0]:
            part, printed = titles[k]
            if lines[i:i + len(printed)] != list(printed):
                raise SystemExit(f"title {printed} not as printed: {lines[i:i + len(printed)]}")
            name = "čl. " + ROMAN[k] if k + 1 < len(titles) else "Završne odredbe"
            title = ""
            for line in printed:
                title = f"{title} {line}".strip()
            entries.append({"article": name, **({"part": part} if part else {}), "heading": title, "paragraphs": []})
            i, k = i + len(printed), k + 1
            continue
        line = lines[i]
        i += 1
        if line in act["drop"]:      # a title over several parts, in their "part"
            continue
        paragraphs = entries[-1]["paragraphs"]
        label = LABEL.match(line)
        number = re.match(r"^(\d{1,2})\.", line)
        if number and paragraphs:        # goes on a list opened by ':' ("… se formiraju:", "1. …", "2. …")
            before = [re.match(r"^(\d{1,2})\.", row) for row in paragraphs[-1].split("\n")[1:]]
            before = [int(m[1]) for m in before if m]
            label = (before[-1] + 1 if before else 1) == int(number[1]) and (before or paragraphs[-1].endswith(":"))
        if paragraphs and (line[0] == "\u27e6" or label):
            paragraphs[-1] += "\n" + line.lstrip("\u27e6")
        else:
            paragraphs.append(line.lstrip("\u27e6"))
    if k != len(titles):
        raise SystemExit(f"part not found: {titles[k]}")
    return entries


def annex(name: str, title: str) -> dict:
    """The entry of an annex printed as pictures, from its transcription (transcribed/<name>): one paragraph per table row
    or printed line, a numbered list item joined to the paragraph above it."""
    lines = (HERE / "transcribed" / name).read_text(encoding="utf8").splitlines()
    lines = [line for line in lines if line and not line.startswith(("# ", "=== str. "))]
    if lines[0] != title:
        raise SystemExit(f"{name}: starts {lines[0]!r}, not {title!r}")
    paragraphs: list[str] = []
    for line in lines[1:]:
        if re.match(r"^\d+\. ", line):
            paragraphs[-1] += "\n" + line
        else:
            paragraphs.append(line)
    return {"article": "Prilog 1", "paragraphs": paragraphs}


def fetch(number: str, folder: Path, offline: bool) -> bytes:
    raw = usk.fetch(ISSUES[number][0], folder / "raw" / bpk.raw_name(number), offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != ISSUES[number][3]:
        raise SystemExit(f"{number}: SHA-256 {digest} differs from the file read in MH-3010 ({ISSUES[number][3]})")
    return raw


def check_inserted(edits: list[dict], texts: dict[str, str]) -> None:
    """Every text an edit inserts is in its amending act, spaces, hyphens, commas, quotation marks and cell borders
    aside. "inflected": a word replaced in its other cases; "image": the rows of a table printed as a picture (14/26),
    read on the page."""
    for edit in edits:
        if edit.get("inflected"):
            continue
        source = next(k for k in texts if edit["by"].startswith(AMENDING[k]["issue"] + " ")
                      and ("ispravka" in k) == ("ispravka" in edit["by"]))
        for words in usk.inserted(edit):
            for line in words.split("\n"):
                if line not in edit.get("image", ()) and squeeze(line) not in texts[source]:
                    raise SystemExit(f"{edit['by']} {edit.get('article')}: {line!r} not in the amending act")


def build(slug: str, offline: bool) -> list[dict]:
    act = ACTS[slug]
    folder = ROOT / "corpus" / bpk.JURISDICTION / slug
    lines = text_lines(fetch(act["issue"], folder, offline), act)
    split = split_parts if "parts" in act else split_articles
    articles = split_decision(lines) if act.get("decision") else split(lines, act)
    names = [a["article"] for a in articles]
    if names != act["expected"]:
        raise SystemExit(f"{slug}: entries {names}")
    if "annex" in act:
        articles.append(annex(*act["annex"]))
    texts = {}
    for key in act["amendments"]:
        amending = AMENDING[key]
        texts[key] = squeeze(" ".join(line.lstrip("\u27e6") for line in
                                      text_lines(fetch(amending["issue"], folder, offline), amending)))
    path = HERE / "amendments" / f"{bpk.JURISDICTION}-{slug}.json"
    edits = json.loads(path.read_text(encoding="utf8")) if act["amendments"] else []
    check_inserted(edits, texts)
    log = amend.apply(articles, edits)
    numbers = list(dict.fromkeys([act["issue"]] + [AMENDING[k]["issue"] for k in act["amendments"]]))
    count = sum(a["article"].startswith("čl. ") for a in articles)
    meta = {
        "title": act["title"], "jurisdiction": bpk.JURISDICTION, "rank": "bylaw",
        "gazette": f"{bpk.GAZETTE_NAME} " + ", ".join(numbers),
        "source_urls": [ISSUES[n][0] for n in numbers],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count,
        "published": {"issue": act["issue"], "date": ISSUES[act["issue"]][1],
                      "source": f"the issue's masthead ('{ISSUES[act['issue']][2]}')"},
        "notes": act["notes"] + COMMON_NOTE,
    }
    meta_path = folder / "meta.json"
    if meta_path.exists():
        old = json.loads(meta_path.read_text(encoding="utf8"))
        if offline:
            meta["fetched_at"] = old["fetched_at"]
    folder.mkdir(parents=True, exist_ok=True)
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles),
                                           encoding="utf8")
    meta_path.write_text(json.dumps(meta, ensure_ascii=False, indent=1) + "\n", encoding="utf8")
    print(f"{slug}: {len(articles)} entries, {len(log)} edits")
    return articles

# Each issue: its file on bpkg.gov.ba, its date and masthead, and the SHA-256 of the file read.
ISSUES = {
    "9/10": ("https://bpkg.gov.ba/dokumenti/sluzbene_novine/2010/novine-09-10.pdf", "2010-07-08",
             "Godina XIII–Broj 9, 08.jul/srpanj 2010.",
             "9c3855abbd722fd43023dc40c6b8295bd0a4b28fc5091c27b70aed0043737b7c"),
    "12/14": ("https://bpkg.gov.ba/media/images/2011/07/novine-12-14.pdf", "2014-09-12",
             "Godina XVII–Broj 12, 12. septembar/rujan 2014.",
             "47c3c080082fdeefcb34e36099f57a9d448977af5551cd6067e8e32c12df263c"),
    "4/18": ("https://bpkg.gov.ba/media/images/2011/07/novine-04-18.pdf", "2018-03-21",
             "Godina XXI–Broj 4, 21.mart/ožujak 2018.",
             "876878fa7fa17025ed3f979053ed2eeabb34511b2618cdbb28649ec381786be9"),
    "1/22": ("https://bpkg.gov.ba/media/images/2022/01/novine-1-22.pdf", "2022-01-19",
             "Godina XXV–Broj 1, 19.januar/siječanj 2022.",
             "90df2697b4f2e6b65d856e56bec04e1d152ecb935899771c499a0d55b62aeb38"),
    "10/23": ("https://bpkg.gov.ba/media/images/2011/07/Broj-10.pdf", "2023-08-29",
             "Godina XXVI–Broj 10, 29. avgust/kolovoz 2023.",
             "9f871cacb2f4fad85c355e9262b6bd7ad92e10258e38e7c42cbb3d88cd0e8bce"),
    "7/24": ("https://bpkg.gov.ba/media/images/2024/08/novine-07-24-1.pdf", "2024-08-02",
             "Година XXVII– Брoj 7, 2. август/коловоз 2024.",
             "ddb5cc38ff788b859301a982715a5c69d655186520227d34019481efe51cb787"),
    "7/25": ("https://bpkg.gov.ba/media/images/2011/07/Broj-7-2.pdf", "2025-07-14",
             "Година XXVIII– Брoj 7, 14. јул/српањ 2025.",
             "952d9fc9102407fcb764ddcb25568e76e4a52795a956773482a693f1e73431e6"),
    "10/25": ("https://bpkg.gov.ba/media/images/2025/10/novine-10-25.pdf", "2025-10-28",
             "Година XXVIII– Брoj 10, 28. октобар/листопад 2025.",
             "7bef62dd223b6e9d04d93bd7c402b2b38cdae95bd83f873433b823d804b68844"),
    "13/25": ("https://bpkg.gov.ba/media/images/2026/01/novine-13-25.pdf", "2025-12-29",
             "Година XXVIII– Брoj 13, 29. децембар/просинац 2025.",
             "a02116da9cbf7032258a489089c9fc64e8ce6fa844e4f41761f0c552cf1b5d18"),
    "4/26": ("https://bpkg.gov.ba/media/images/2011/07/novine-4-26-1.pdf", "2026-03-31",
             "Godina XXIX–Broj 4, 31. mart/ožujak 2026.",
             "6133397484c1a22885e4dd8efee9b0ace1cbb663331b7bc69eb62a783d87e374"),
    "9/26": ("https://bpkg.gov.ba/media/images/2011/07/novine-9-26.pdf", "2026-07-17",
             "Година XXIX– Брoj 9, 17. јул/српањ 2026.",
             "7d891ddf935d107d09a9e39faac39c9702ee5f6382dc5f669195faf1dbd06dcc"),
    "10/26": ("https://bpkg.gov.ba/media/images/2026/08/novine-10-26.pdf", "2026-08-05",
             "Godina XXIX–Broj 10, 5. august/kolovoz 2026.",
             "1e3cdc167f6bfa7f757beee855b2847956e5499f0ed6b0f4e3ef6f37bfe61c87"),
    "13/26": ("https://bpkg.gov.ba/media/images/2011/07/novine-13-26.pdf", "2026-11-16",
             "Godina XXIX–Broj 13, 16. novembar/studeni 2026.",
             "8ab2d972f8bbb3023484d180b27af7b79cf2393a1572dcdc0e7419dc50d17e0f"),
    "14/26": ("https://bpkg.gov.ba/media/images/2011/07/novine-14-26.pdf", "2026-12-01",
             "Godina XXIX Broj 14, 1. decembar/prosinac 2026.",
             "c59b08f9b7a2549b7a82e4e81735c13e000c64721e8b580bc6963008f2574b8d"),
}

# The amending acts: the issue, the pages (1-based) and the line each starts at (its first operative line).
AMENDING = {
    "12/14": {"issue": "12/14", "pages": (82, 84), "title": "Izmjene 12/14", "start": r"U Pedagoškim standardima i",
              "end": r"Ovi Pedagoški standardi",
              "fixes": (("Medicinsk i radnik", "Medicinski radnik"), ("Defekt olog", "Defektolog"))},
    "4/18": {"issue": "4/18", "pages": (184, 188), "title": "Izmjene 4/18", "start": r"U Pedagoškim standardima i"},
    "1/22": {"issue": "1/22", "pages": (88, 91), "title": "Izmjene 1/22", "start": r"U Pedagoškim standardima i",
             "compounds": ("edukacijsko-rehabilitacijske",)},
    "7/24": {"issue": "7/24", "pages": (124, 126), "title": "Izmjene 7/24", "start": r"У Педагошким стандардима"},
    "7/25": {"issue": "7/25", "pages": (151, 153), "title": "Izmjene 7/25 (osnovno)",
             "start": r"У Педагошким стандардима", "compounds": ("педагошко-психолошку",)},
    "7/25 srednje": {"issue": "7/25", "pages": (153, 155), "title": "Izmjene 7/25 (srednje)",
                     "start": r"У Педагошким стандардима", "compounds": ("педагошко-психолошку",)},
    "10/25": {"issue": "10/25", "pages": (128, 130), "title": "Izmjene 10/25 (osnovno)",
              "start": r"У Педагошким стандардима"},
    "10/25 srednje": {"issue": "10/25", "pages": (130, 132), "title": "Izmjene 10/25 (srednje)",
                      "start": r"У Педагошким стандардима"},
    "13/25 ispravka": {"issue": "13/25", "pages": (238, 239), "title": "Ispravka 13/25",
                       "start": r"У објављеним Педагошким"},
    "13/25": {"issue": "13/25", "pages": (227, 228), "title": "Izmjene 13/25", "start": r"У Педагошким стандардима"},
    "4/26": {"issue": "4/26", "pages": (251, 254), "title": "Izmjene 4/26", "start": r"U Pedagoškim standardima i"},
    "9/26": {"issue": "9/26", "pages": (49, 50), "title": "Izmjene 9/26", "start": r"У Педагошким стандардима"},
    "10/26 ispravka": {"issue": "10/26", "pages": (136, 136), "title": "Ispravka 10/26",
                       "start": r"U Pedagoškim standardima i nor-mativima o"},
    "14/26": {"issue": "14/26", "pages": (56, 56), "title": "Izmjene 14/26",
              "start": r"U Pedagoškim standardima i nor-mativima za srednje"},
}

TURNED = (          # čl. 14 of the primary and čl. 15 of the secondary standards: column titles printed turned
    "REDOVNA NASTAVA",
    "PREGLED PISMENIH ZADATAKA I PROGRAMOM PREDVIĐENIH KONTROLNIH GRAFIČKIH RADOVA",
    "OSTALI OBLICI NEPOSREDNOG ODGOJNO-OBRAZOV. RADA (razredništvo, dopunska, dodatna, fakultativna nastava i "
    "slobodne aktivnosti)*",
    "OSTALI OBLICI NEPOSREDNOG ODGOJNO-OBRAZOV. RADA (razredništvo, dopunska, dodatna, fakultativna nastava i "
    "slobodne aktivnosti)",
    "PRIPREMA ZA (1+2+3) Prosječno 50% vremena", "UKUPNO (1+2+3+4)",
    "OSTALI POSLOVI (stručno usavršavanje, administracija, stručni organi, dežurstvo, inovacije....)", "SVEGA (5+6)",
)

COMMON_NOTE = [
    "Source: the whole issues of Službene novine Bosansko-podrinjskog kantona Goražde that the Government of the canton "
    "posts on bpkg.gov.ba ('Službene novine BPK Goražde', "
    "https://bpkg.gov.ba/sluzbene-novine/7102/sluzbene-novine-bpk-gorazde/, one PDF per issue). The recipe checks each "
    "file's SHA-256 (scripts/corpus/bpk_standards.py).",
    "Text as extracted: the issue's text layer; masthead, running lines, the enacting clause above the title and the "
    "signature are left out; line-end hyphens decided word by word (bpk_education.decide_hyphens), hyphens and misprints "
    "printed inside a line kept. The act as published was compared with a second extraction of the same pages: no letter "
    "or number is missing.",
    "Tables: one row per line, its cells joined by ' | ', in the paragraph above them. A cell over several rows or "
    "columns is given once, in the row and column it begins in; empty cells at the end of a row are left out, so the "
    "columns of a short row are those of the header's first cells. Items printed on several lines of one cell stand "
    "one after the other in it.",
    "Amendment check (2026-12-29): all 257 issues on bpkg.gov.ba from 2009 to 15/26 were read as text and searched, in "
    "Latin and Cyrillic, for every act whose title names standards or normatives of preschool, primary, secondary or "
    "higher education. Two issues, 4/16 and 7/16, are mostly scans without a text layer and could not be searched; "
    "later acts cite none of these standards with either. Not checked: issues after 15/26.",
]

_GROUPS = "PEDAGOŠKI NORMATIVI / DJEČIJI VRTIĆ / SREDSTVA ZA VRTIĆKE GRUPE"
_GROUP = "PEDAGOŠKI NORMATIVI / DJEČIJI VRTIĆ / SREDSTVA ZA JEDNU VRTIĆKU GRUPU"

ACTS = {
    "pedagoski-standardi-i-normativi-za-osnovni-odgoj-i-obrazovanje": {
        "title": "Pedagoški standardi i normativi za osnovni odgoj i obrazovanje", "issue": "10/23", "item": 840,
        "pages": (114, 155), "start": r"I - UVOD$", "end": r"Broj: 10-34-2268/23", "letters": TURNED,
        "divided": ("pred-kabinet", "samo-stalnu", "van-nastavnim"),
        "compounds": ("jezičko-umjetničko", "prirodno-matematičko", "obrazovno-odgojnog"),
        "breaks": (("škola 15 25 35", "Osnovna"), ("škola 6 12 24", "Specijalna"),
                   ("faktura i računa", "Blagovremena"), ("instituci-jama", "Uredno"), ("uposle-nika", "Prikupljanje"),
                   ("u trezor", "Obavljanje")),
        "rejoin": (("kantona", "Goražde (u daljem"), ("od 35", "- 45")),
        "expected": [f"čl. {n}" for n in range(1, 76)], "sections": (),
        "annex": ("canton-bosansko-podrinjski-pedagoski-standardi-osnovni-10-23-prilog-1.txt", "Prilog br. 1"),
        "headings": ("Priprema po jednom času za različite oblike neposrednog odgojno-obrazovnog rada",
                     "Ostali redovni i vanredni poslovi", "Ostala planiranja i programiranja", "Opća nastavna sredstva",
                     "(Rukovalac nastavnom tehnikom i EMIS odgovorna osoba)",
                     "Globalni pregled obaveza nastavnika u okviru radne sedmice za punu nastavnu normu"),
        "inline": ("(4) Analitičko-studijski",),
        "amendments": ("7/24", "7/25", "10/25", "13/25 ispravka", "13/25", "9/26", "10/26 ispravka"),
        "notes": [
            "Not an official consolidated text: none was found. The text is the act as the Ministarstvo za "
            "obrazovanje, mlade, nauku, kulturu i sport published it in 10/23 (item 840, Broj: 10-34-2268/23 "
            "of 5. 7. 2023; in force on adoption, čl. 75) with its amendments applied edit by edit "
            "(scripts/corpus/amendments/canton-bosansko-podrinjski-pedagoski-standardi-i-normativi-za-osnovni-odgoj-i-obrazovanje.json): "
            "7/24 (item 891, čl. 24 st. (4)), 7/25 (item 746, čl. 28), 10/25 (item 1100, čl. 16 and 35 st. "
            "(8)) with its correction in 13/25 (Broj: 10-34-3479-1/25), 13/25 (item 1368, čl. 35 st. (4)), "
            "9/26 (item 821, čl. 35 st. (5) and the new (9)) with its correction in 10/26 (Broj: "
            "10-34-2716-2/26 of 20. 7. 2026). Every text an edit inserts was checked against the amending "
            "act's gazette text. The gazette cites the act as '10/23, 07/24, 07/25, 10/25, 13/25 – Ispravka, "
            "13/25' (9/26), which agrees. Čl. 74 ends the standards 13/16, 4/20, 7/21, 8/21, 7/22, 9/22.",
            "Script: the base is in Latin. 7/24, 7/25, 10/25, 13/25 and 9/26 are printed in Cyrillic, so the "
            "words they wrote stand in Cyrillic inside the Latin text (čl. 24 st. (4), 28, 35 st. (4), (5), "
            "(8), (9)); the correction 10/26 is in Latin.",
            "Prilog broj 1 (gazette pp. 2176–2193; printed 'Prilog br. 1'), the tables of teaching equipment by "
            "subject that čl. 50 and 73 make part of the act, is printed as 18 pages of pictures with no text layer. It is "
            "the entry 'Prilog 1', transcribed by hand (MH-3185, scripts/corpus/transcribed/"
            "canton-bosansko-podrinjski-pedagoski-standardi-osnovni-10-23-prilog-1.txt): one paragraph per table row or "
            "line printed over the table's width; a row whose first cell is empty starts with '| ' (Hemija row 15, four lines in one ruled row, is four rows). Second check against "
            "the pictures: see corpus/sources/canton-bosansko-podrinjski--education.md. No amending act changes the annex.",
            "Prilog 1, unreadable: one mark in the unit column (Geografija, Štampani materijal, row 15), given as '[…]'. "
            "Read with a doubt: 'Šestar' (Matematika, Pribor, row 3) and 'Šuplji' (row 16), whose caron the cell's edge "
            "cuts off. '•' stands for the small raised square printed for a multiplication sign ('2 m • 0,5 m') or a bullet; '„' and "
            "'»' in the unit column are printed ditto marks.",
            "Prilog 1, kept as printed: 'NJ' for the unit W ('350 NJ') and in 'Otpornik' for the ohm, 'LJ metar'; 'I' for 1 in five number cells; ']' for j ('ti]ela', "
            "'pod]ela', 'Fotografi]e', 'um]etnika'); 'Č0VJEKA', 'C02', '0,1 1', '199 ml', '1v+1m'; '?' as the optimum of "
            "'Mornarske ljestve'; '11' as the unit of 'Metarska vrpca'; 'Unutraštnji', 'sotoni tenis', 'piranske', "
            "'embriologijja', 'historjskih', 'fotoapatarat', 's a', 'Maketa u uređaja'. Row numbers the tables skip: Tehnička kultura 5, Fizika (pribor od "
            "stakla) 9, Historija 18 and (potrošni materijal) 3. Empty number cells are empty in the gazette.",
            "Correction 10/26 applied literally: in čl. 35 st. (9) it puts, in place of the words '1 "
            "извршилац', the sentence 'Radno mjesto portira organizuje se u dvije smjene …', which gives "
            "'портир – Radno mjesto portira organizuje se … u prvoj i drugoj smjeni: III или IV степен стручне "
            "спреме'.",
            "Kept as printed: čl. 14, the row 'Nastavnici predmeta sa normom 18 časova' gives '31' in column 2, "
            "where the row's sum (24) needs 3; čl. 31, the item '(4) Analitičko-studijski rad' is "
            "numbered like a paragraph but is an item of the list in st. (2), and is kept inside it; "
            "'opti-malnog', 'knji-ge', 'dru-štvenom', 'ošteće-ja', 'čl-anovima' inside lines.",
        ],
    },
    "pedagoski-standardi-i-normativi-za-srednje-obrazovanje-i-odgoj": {
        "title": "Pedagoški standardi i normativi za srednje obrazovanje i odgoj", "issue": "10/23", "item": 839,
        "pages": (86, 114), "start": r"I - UVOD$", "end": r"Broj: 10-34-2267/23", "letters": TURNED,
        "compounds": ("administrativno-finansijskog",),
        "move": (("1 Ukoliko se praktična", "Napomena: Direktor škole"),),
        "fixes": (("Nastavnici praktične nastave1 |", "Nastavnici praktične nastave¹ |"),
                  ("1 Ukoliko se praktična", "¹ Ukoliko se praktična")),
        "expected": [f"čl. {n}" for n in range(1, 22)] + ["čl. XI"] + [f"čl. {n}" for n in range(24, 30)]
                    + ["čl. XIII"] + [f"čl. {n}" for n in range(30, 37)],
        "sections": (
            "1. Struktura radne sedmice stručnog saradnika pedagoga, psihologa, pedagoga-psihologa",
            "2. Struktura radne sedmice stručnog saradnika bibliotekara",
            "3. Struktura radne sedmice stručnog saradnika socijalnog radnika",
            "4. Struktura radne sedmice stručnog saradnika defektologa",
            "1. Poslovi i radni zadaci direktora", "2. Poslovi i radni zadaci pomoćnika direktora", "1. Sekretar",
            "2. Referent za administrativno-finansijske i računovodstvene poslove"),
        "headings": ("(Rukovalac nastavnom tehnikom i EMIS odgovorna osoba)",),
        "amendments": ("7/25 srednje", "10/25 srednje", "4/26", "14/26"),
        "notes": [
            "Not an official consolidated text: none was found. The text is the act as the Ministarstvo za "
            "obrazovanje, mlade, nauku, kulturu i sport published it in 10/23 (item 839, Broj: 10-34-2267/23 "
            "of 5. 7. 2023, under čl. 16 of the Zakon o srednjem obrazovanju i odgoju; in force on adoption, "
            "čl. 35) with its amendments applied edit by edit "
            "(scripts/corpus/amendments/canton-bosansko-podrinjski-pedagoski-standardi-i-normativi-za-srednje-obrazovanje-i-odgoj.json): "
            "7/25 (item 747, čl. 24), 10/25 (item 1101, čl. 11 and 15), 4/26 (item 346, čl. 18 with its "
            "title), 14/26 (item 1339, čl. 21 st. (2)). Every text an edit inserts was checked against the "
            "amending act's gazette text. 14/26 cites the act as '10/23, 07/25, 10/25, 04/26', which agrees. "
            "Čl. 36 ends the standards 11/17, 12/18, 4/20, 7/21, 8/21, 7/22, 8/22, 6/23.",
            "The table of čl. 21 st. (2) is a picture in 14/26; its rows were transcribed by reading the page.",
            "Script: the base, 4/26 and 14/26 are in Latin; 7/25 and 10/25 are printed in Cyrillic, so the "
            "words they wrote stand in Cyrillic inside the Latin text (čl. 11, 24).",
            "Article numbers: the gazette prints no čl. 22 and 23. The text it prints without an article "
            "number under 'XI - SARADNICI U ŠKOLI' (before čl. 24) is the entry 'čl. XI', and that under 'XIII "
            "– ADMINISTRATIVNO-FINANSIJSKO OSOBLJE' (before čl. 30) the entry 'čl. XIII'; these two ids are "
            "ours.",
            "Paragraphs: čl. 10 numbers its paragraphs (1), (2) and then begins again with (1)–(16), as "
            "printed. The footnote ¹ of the table in čl. 15 st. (1), printed below st. (5) at the foot of the "
            "page, is put with its table.",
        ],
    },
    "pedagoski-standardi-i-normativi-za-predskolski-odgoj-i-obrazovanje": {
        "title": "Pedagoški standardi i normativi za predškolski odgoj i obrazovanje Bosansko-podrinjskog kantona "
                 "Goražde", "issue": "9/10", "item": 570,
        "pages": (63, 99), "start": r"UVOD$", "end": r"Broj:10–38-1725/10",
        "divided": ("cjelokupno-ga", "sva-ka", "sve-ga"),
        "compounds": ("odgojno-obrazovnih", "ekonom-vozač", "kuharica-servirka"),
        "breaks": (("ekonom-vozač", "Poslovi pripremanja"), ("djece", "**kao saradnici"),
                   ("vrem-enom", "Zdravstveni radnici")), "fixes": (("antropome trijska", "antropometrijska"),),
        "rejoin": (("e) i", "f) donosi"), ("po djetetu", "(otvorenog"), ("za odgojno", "– obrazovni"),
                   ("zaštitom", "(vanjske"), ("vajanje", "(250"), ("sosa", "(male")),
        "parts": (
            ("", ("UVOD",)),
            ("", ("OPĆA POLAZIŠTA PEDAGOŠKIH", "STANDARDA I NORMATIVA")),
            ("", ("ORGANIZACIJSKE FORME", "PREDŠKOLSKOG ODGOJA", "I OBRAZOVANJA")),
            ("", ("PROGRAMSKA ORIJENTACIJA",)),
            ("", ("VRSTE PROGRAMA",)),
            ("", ("OBLICI ODGOJNO-OBRAZOVNOG", "RADA")),
            ("", ("KLASIFIKACIJA PREDŠKOLSKIH", "USTANOVA")),
            ("", ("PRIPREMNE GRUPE",)),
            ("", ("OSNOVNI USLOVI", "ZA PEDAGOŠKI RAD")),
            ("", ("BROJ DJECE U ODGOJNIM", "GRUPAMA")),
            ("", ("BROJ STRUČNIH RADNIKA I SARADNIKA",)),
            ("", ("ODGAJATELJI",)),
            ("", ("STRUKTURA I OPIS POSLOVA", "U OKVIRU 40 – SATNE RADNE", "SEDMICE")),
            ("", ("MJERE ZDRAVSTVENE", "ZAŠTITE I PREHRANE DJECE", "U DJEČIJEM VRTIĆU")),
            ("", ("HIGIJENSKO-TEHNIČKI ZAHTJEVI", "ZA PROSTORE U DJEČJEM VRTIĆU")),
            ("", ("UNAPREĐENJE UČESTVOVANJA", "PORODICE")),
            ("PEDAGOŠKI NORMATIVI", ("DJEČIJE JASLICE", "SREDSTVA ZA ODGOJNO - OBRAZOVNI RAD")),
            ("PEDAGOŠKI NORMATIVI", ("DJEČIJI VRTIĆ",)),
            (_GROUPS, ("CENTAR ZA VANJSKE", "I UNUTRAŠNJE AKTIVNOSTI")),
            (_GROUP, ("CENTAR AKTIVNOSTI ZA", "UMJETNOST/ ART CENTAR")),
            (_GROUP, ("CENTAR ZA MATEMATIKU/MANIPULATIVNI CENTAR",)),
            (_GROUP, ("CENTAR ZA POČETNO ČITANJE I PISANJE",)),
            (_GROUP, ("BLOK CENTAR/CENTAR ZA GRAĐENJE",)),
            (_GROUP, ("PORODIČNO/DRAMSKI CENTAR",)),
            (_GROUP, ("NAUČNI CENTAR",)),
            (_GROUP, ("CENTAR ZA KUHANJE",)),
            ("", ("NORMATIVI KVALITETA",)),
            ("NORMATIVI KVALITETA", ("ORGANIZACIJA PROSTORA",)),
            ("NORMATIVI KVALITETA", ("ORGANIZACIJA RADA I STRATEGIJE PODUČAVANJA",)),
            ("NORMATIVI KVALITETA", ("SARADNJA SA PORODICOM",)),
            ("NORMATIVI KVALITETA", ("PRAĆENJE I DOKUMENTOVANJE",)),
            ("", ("ZAVRŠNE ODEDBE",)),
        ),
        "drop": ("PEDAGOŠKI NORMATIVI", "SREDSTVA ZA VRTIĆKE GRUPE", "SREDSTVA ZA JEDNU", "VRTIĆKU GRUPU"),
        "expected": [f"čl. {n}" for n in ROMAN[:31]] + ["Završne odredbe"],
        "amendments": ("12/14", "4/18", "1/22"), "notes": [
            "Not an official consolidated text: none was found. The text is the act as the cantonal Ministry "
            "of education published it in 9/10 (item 570, Broj: 10–38-1725/10 of 29. 6. 2010; in force on "
            "adoption; it ended the standards 12/01) with its amendments applied edit by edit "
            "(scripts/corpus/amendments/canton-bosansko-podrinjski-pedagoski-standardi-i-normativi-za-predskolski-odgoj-i-obrazovanje.json): "
            "12/14 (item 647, Broj: 10-38-2504/14), 4/18 (item 254, Broj: 10-38-1079/18), 1/22 (item 65, Broj: "
            "10-34-3985/21). Every text an edit inserts was checked against the amending act's gazette text. "
            "10/26 cites the act as '09/10, 12/14, 04/18, 01/22', which agrees.",
            "Form of the entries: the act numbers neither articles nor chapters. Its titled parts, in their "
            "order, are the entries 'čl. I' … 'čl. XXXI', and its closing part is 'Završne odredbe'; the "
            "numerals are OURS, not the gazette's, so a citation outside this corpus names the part's title "
            "(the entry's 'heading'). A title over several parts is in their 'part'. Paragraphs are the "
            "printed ones, cited by position.",
            "Where 12/14 and 1/22 edit 'Rukovodno osoblje', the administrative or the technical staff in the "
            "part 'Broj stručnih radnika i saradnika', those headings are printed under 'ODGAJATELJI' (čl. "
            "XII); the edits are made where the words stand.",
            "Applying 12/14: t. 4 announces 'Rukovodno osoblje' but gives the table of the expert staff, and "
            "replaces that table (čl. XI; its footnotes kept). T. 5 ('zdravstveni radnik' becomes 'medicinski "
            "radnik') and t. 9 ('učitelj' becomes 'odgajatelj') are applied to every case form in the text, "
            "which gives in one place 'odgajatelj-odgajatelji djece'. T. 8 replaces the whole part on "
            "technical staff by the kitchen posts, as it says.",
            "Applying 4/18: its chapter replaces the text from 'Stručni suradnici' to the item 'Sarađuje sa "
            "zdravstvenom …'; the lists of the speech therapist and the special-needs teacher printed below "
            "the health worker's stay. Applying 1/22: t. 4 leaves the paragraph 'Zavisno od potreba …' in "
            "place.",
            "Kept as printed: 'ZAVRŠNE ODEDBE', 'Nziv sredstava', 'dogajateljima', 'raditelja' and other "
            "misprints. Letters the text layer spaces apart in 'antropome trijska' are joined.",
        ],
    },
    "odluka-o-standardima-i-normativima-visokog-obrazovanja": {
        "title": "Odluka o standardima i normativima za obavljanje djelatnosti visokog obrazovanja na području "
                 "Bosansko-podrinjskog kantona Goražde", "issue": "13/26", "item": 1238, "decision": True,
        "pages": (41, 59), "start": r"DIO PRVI", "end": r"Broj: 03-34-2583/26",
        "divided": ("pristup-ne",), "compounds": ("nastavno-umjetničko", "računovodstveno-finansijski"),
        "rejoin": (("opterećenje od", "10 (deset)"), ("okviru 40", "- satne"), ("komunikacije.", "Na konsultacijama"),
                   ("materijal,", "i) rječnici")),
        "fixes": (("umjetničkoistraži vačkog", "umjetničkoistraživačkog"), ("(EH EA)", "(EHEA)"),
                  ("(10)Viso", "(10) Viso"), ("(11)Lic", "(11) Lic"), ("(12)Viso", "(12) Viso"),
                  ("40- satne", "40-satne"), ("Informatičko- tehnički", "Informatičko-tehnički"),
                  ("600 m 2", "600 m2"), ("700 m 2", "700 m2"), ("900 m 2", "900 m2")),
        "expected": [f"čl. {n}" for n in range(1, 52)], "amendments": (), "notes": [
            "The act as published in 13/26 (item 1238; Government of the canton, 29. 10. 2026, Broj: "
            "03-34-2583/26, under čl. 24 st. (2) of the Zakon o visokom obrazovanju 3/26); in force on the day "
            "after publication, 17. 11. 2026 (čl. 51). No amending act was found. Čl. 50 ends the Odluka of "
            "the same title in 12/14 (item 629), which is not ingested.",
            "Kept as printed: čl. 12 st. (3) repeats st. (2); čl. 30, on student services, repeats the library "
            "table of čl. 29 with its column titles 'Broj bibliotekara' and 'Broj viših knjižničara'; čl. 23 "
            "gives the lecturers 5, 5, 10, 5, 15 hours, čl. 18 other numbers for the same week; misprints such "
            "as 'proctor', 'realizeje', 'minamalno', 'optrećenje', 'jedn-om', 'normativema'.",
            "In the table of čl. 12 st. (1) the numeral 'I' covers two rows: the row 'b) Grupna nastava …' "
            "belongs to it.",
        ],
    },
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n", 1)[0])
    parser.add_argument("--offline", action="store_true", help="use the issues in each act's raw/ folder")
    parser.add_argument("--only", choices=sorted(ACTS))
    parser.add_argument("--show", choices=sorted(AMENDING), help="print an amending act's text and stop")
    parser.add_argument("--base", choices=sorted(ACTS), help="print an act's lines before any edit and stop")
    args = parser.parse_args()
    if args.show or args.base:
        slug = args.base or next(s for s, a in ACTS.items() if args.show in a["amendments"])
        act = ACTS[slug] if args.base else AMENDING[args.show]
        print("\n".join(text_lines(fetch(act["issue"], ROOT / "corpus" / bpk.JURISDICTION / slug, args.offline), act)))
        return 0
    for slug in [args.only] if args.only else ACTS:
        build(slug, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
