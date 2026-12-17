#!/usr/bin/env python3
"""Reads the text of a PDF whose letters are drawn as vector outlines, one filled path per glyph (MH-414).

  outline_text.py FILE.pdf --table TABLE.json [--pages 1-6] [--skip-top 1:515] [--skip-below 5:350] [--raw]
  outline_text.py FILE.pdf --clusters OUT.json                                          list the glyph shapes
  outline_text.py FILE.pdf --sheet OUT.png --clusters C.json [--first N --count M]        draw them for labelling

'Microsoft: Print To PDF' copies of gazette pages (Službeni glasnik Republike Srpske 71/23 as the RS Pension Fund posts
it) keep the Latin letters, digits, punctuation and word spaces as text but draw every Cyrillic letter as a filled path
in its own 'q … cm … f Q' block: the cm puts the glyph on the page, the path is the glyph's outline. The same letter at
the same size has the same path operators ('m', 'l', 'c', 'h' in order) and nearly the same size; only the coordinates
jitter by a device pixel. So a glyph is identified by its shape key: the operator string and the width and height of
its outline rounded to whole units of its own coordinate space. A table (JSON, one {"key", "char"} per shape, made once
per file from drawings of each shape: --sheet) maps keys to letters; this module then reads the page mechanically:

  1. glyphs: outline glyphs with their page boxes, text glyphs (font widths, ToUnicode, TJ offsets) with theirs;
  2. columns: the page split at the emptiest vertical strip near its middle; a band above `header_y` (running header)
     and, per page, everything above --skip-top (the masthead of the first page) are dropped;
  3. lines: glyphs grouped by vertical centre, ordered by their left edge;
  4. letter case: the small letters of the font are small capitals (к/К, о/О, т/Т … differ only in size), so a letter's
     case comes from its height above the line's baseline compared with the line's x-height (the height of 'а' and 'е',
     whose small and capital forms differ in shape); letters with ascenders (б, ђ, ћ, ф, ј, italic д) take the
     table's case ("fixed_case");
  5. text glyphs whose ToUnicode gives a C1 control (U+0080-U+009F) are read as the cp1252 character of that code
     (Print To PDF passes the font's codes through: U+0093, U+0094 for '“', '”');
  6. paragraphs: a line indented from the column's left edge (a first line, a list item, a centred title) starts a new
     line of output; other lines continue the one before, across columns and pages; a word hyphenated at a line end is
     joined when the next line goes on in lower case.

A scan traced to filled paths (Službeni glasnik Republike Srpske 106/23 as the Fund posts it, MH-461) is read the same
way: its trace repeats each letter, digit and punctuation mark as one fixed path. Its pages have no /Font resource and
no text, so a line with no text glyph takes its word spaces from the gaps alone (TEXTLESS_SPACE_GAP) and closes up
letter-spaced words; glyphs lower than SMALL_GLYPH (commas, quotation marks) join the nearest line of taller glyphs; a
shape whose 180° turn has the same key ('(' and ')') is told apart by where its path starts (turned).

A shape missing from the table reads as U+FFFD; the caller must refuse text that holds it. Python 3 standard library
plus the vendored pypdf wheel (requirements.txt).
"""
import argparse
import json
import re
import statistics
import struct
import sys
import zlib
from collections import defaultdict
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import pdf_text  # noqa: E402,F401  (puts the vendored pypdf on sys.path and checks its version)
import pypdf  # noqa: E402

NUM = re.compile(r"-?\d+(?:\.\d+)?")
PATH_OPS = ("m", "l", "c", "v", "y", "re", "h")
IGNORED = ("J", "j", "w", "M", "d", "gs", "rg", "RG", "g", "G", "W", "W*", "n", "S", "s", "Tr", "i", "ri")
UNKNOWN = "�"
DESCENDERS = set("руфдцџјщРУФДЦЏЈ")
# Glyph gaps in points on 9-point gazette text (71/23, pages 1-6): within words at most 1.2 (after 'ј'), between
# words 1.5 to 7; a space the text layer puts between glyphs closer than PHANTOM_GAP is dropped, a gap wider than
# SPACE_GAP with no space is a word space unless its neighbours are as wide (a letter-spaced word, 'д о н о с и').
PHANTOM_GAP = 1.0
SPACE_GAP = 1.45
# A line with no text glyph at all (106/23: a scan traced to paths, no text layer; MH-461) has no text spaces, so every
# word space comes from the gaps. Measured on 106/23 (pages 1-5, page scale cm 0.75 with y flipped, body text 9 pt)
# against the hand transcription: gaps inside words at most 1.5 pt, word spaces from 1.6 pt; next to '1' (its outline
# is narrow inside its advance) gaps inside numbers reach 1.7 pt, word spaces before it start at 2.7 pt; before 'ј'
# (its hook reaches under the letter before) gaps inside words are at most 0.4 pt, word spaces from 1.2 pt. A run of
# words of one or two glyphs, each starting with a letter, that holds three or more one-glyph words is a letter-spaced
# word ('д о н о с и'; 'П РА В И Л Н И К', whose 'РА' is kerned) and is closed up.
TEXTLESS_SPACE_GAP = 1.55
TEXTLESS_GAP_AFTER = {"1": 2.0}
TEXTLESS_GAP_BEFORE = {"ј": 0.8, "1": 2.0}
LETTER_SPACED_RUN = 3
# Outline glyphs lower than this (points) are commas, full stops, hyphens and quotation marks: they sit below or above
# the middle of their line, so they join the nearest line of taller glyphs instead of forming lines of their own
# (106/23, a line of years 'бр. 115/18, 111/21, …' whose digits lift its middle away from its commas; MH-461).
SMALL_GLYPH = 3.0


def mult(m, n):
    a, b, c, d, e, f = m
    A, B, C, D, E, F = n
    return (a * A + b * C, a * B + b * D, c * A + d * C, c * B + d * D, e * A + f * C + E, e * B + f * D + F)


def apply(m, x, y):
    return m[0] * x + m[2] * y + m[4], m[1] * x + m[3] * y + m[5]


def parse_page(page) -> tuple[list, list]:
    """(outlines, texts): outlines as (ctm, path lines), texts as (font, size, Tm, ctm, TJ/Tj operand line)."""
    lines = page.get_contents().get_data().decode("latin1").split("\n")
    ctm, stack, path = (1.0, 0.0, 0.0, 1.0, 0.0, 0.0), [], []
    outlines, texts = [], []
    font = size = tm = None
    in_text = False
    for raw in lines:
        s = raw.strip()
        if not s:
            continue
        op = s.split()[-1]
        if s == "q":
            stack.append(ctm)
        elif s == "Q":
            ctm = stack.pop()
        elif op == "cm":
            ctm = mult(tuple(float(x) for x in s.split()[:6]), ctm)
        elif s == "BT":
            in_text = True
        elif s == "ET":
            in_text = False
        elif in_text:
            if op == "Tf":
                font, size = s.split()[0], float(s.split()[1])
            elif op == "Tm":
                tm = tuple(float(x) for x in s.split()[:6])
            elif op in ("TJ", "Tj"):
                texts.append((font, size, tm, ctm, s))
        elif op in ("f", "f*", "F", "B", "B*", "b", "b*"):
            outlines.append((ctm, tuple(path)))
            path = []
        elif op in PATH_OPS:
            path.append(s)
        elif op in IGNORED or s in IGNORED:
            if op in ("n", "S", "s"):
                path = []
        else:
            raise ValueError(f"unknown operator line: {s[:80]!r}")
    return outlines, texts


def bbox(path) -> tuple[float, float, float, float]:
    xs, ys = [], []
    for s in path:
        nums = [float(x) for x in NUM.findall(s)]
        if s.endswith(" re"):
            x, y, w, h = nums
            xs += [x, x + w]
            ys += [y, y + h]
        else:
            xs += nums[0::2]
            ys += nums[1::2]
    return min(xs), min(ys), max(xs), max(ys)


def shape_key(path) -> str:
    ops = "".join("h" if s == "h" else s.split()[-1] for s in path)
    x0, y0, x1, y1 = bbox(path)
    return f"{ops}|{round(x1 - x0)}|{round(y1 - y0)}"


def fonts(page) -> dict:
    """font resource name → (widths by CID, ToUnicode by CID); none for a page with no /Font resource (a scan traced
    to paths, 106/23: every glyph is an outline, MH-461)."""
    out = {}
    for name, f in page["/Resources"].get("/Font", {}).items():
        f = f.get_object()
        widths: dict[int, float] = {}
        if "/DescendantFonts" in f:
            w = list(f["/DescendantFonts"][0].get_object().get("/W", []))
            i = 0
            while i < len(w):
                first = int(w[i])
                if isinstance(w[i + 1], (list, pypdf.generic.ArrayObject)):
                    for j, v in enumerate(w[i + 1]):
                        widths[first + j] = float(v)
                    i += 2
                else:
                    for c in range(first, int(w[i + 1]) + 1):
                        widths[c] = float(w[i + 2])
                    i += 3
        uni: dict[int, str] = {}
        if "/ToUnicode" in f:
            cmap = f["/ToUnicode"].get_object().get_data().decode("latin1")
            for block in re.findall(r"beginbfchar(.*?)endbfchar", cmap, re.S):
                for a, b in re.findall(r"<([0-9A-Fa-f]+)>\s*<([0-9A-Fa-f]+)>", block):
                    uni[int(a, 16)] = "".join(chr(int(b[i:i + 4], 16)) for i in range(0, len(b), 4))
            for block in re.findall(r"beginbfrange(.*?)endbfrange", cmap, re.S):
                for a, b, c in re.findall(r"<([0-9A-Fa-f]+)>\s*<([0-9A-Fa-f]+)>\s*<([0-9A-Fa-f]+)>", block):
                    for code in range(int(a, 16), int(b, 16) + 1):
                        uni[code] = chr(int(c, 16) + code - int(a, 16))
        out[str(name)] = (widths, uni)
    return out


def page_glyphs(page) -> list[dict]:
    """Every glyph of the page with its box in PDF points (y up): outline glyphs carry their shape key ("key"),
    text glyphs their character ("ch"), size and baseline."""
    outlines, texts = parse_page(page)
    items = []
    for ctm, path in outlines:
        x0, y0, x1, y1 = bbox(path)
        (ax, ay), (bx, by) = apply(ctm, x0, y0), apply(ctm, x1, y1)
        sx, sy = (float(v) for v in NUM.findall(path[0])[:2])
        items.append({"kind": "o", "key": shape_key(path), "x0": min(ax, bx), "x1": max(ax, bx),
                      "y0": min(ay, by), "y1": max(ay, by),
                      "start": ((sx - x0) / ((x1 - x0) or 1), (sy - y0) / ((y1 - y0) or 1))})
    info = fonts(page)
    for font, size, tm, ctm, s in texts:
        widths, uni = info[font]
        m = mult(tm, ctm)
        operand = s[:s.rfind("]") + 1] if s.startswith("[") else "[" + s[:s.rfind(")") + 1] + "]"
        advance = 0.0
        for tok in re.findall(r"<[0-9A-Fa-f]+>|-?\d+(?:\.\d+)?", operand):
            if not tok.startswith("<"):
                advance -= float(tok) / 1000 * size
                continue
            for i in range(1, len(tok) - 1, 4):
                code = int(tok[i:i + 4], 16)
                w = widths.get(code, 500.0) / 1000 * size
                x, y = apply(m, advance, 0)
                x2, _ = apply(m, advance + w, 0)
                sz = abs(m[3]) * size
                ch = uni.get(code, UNKNOWN)
                if len(ch) == 1 and 0x80 <= ord(ch) <= 0x9F:   # the font's cp1252 code passed through ('\x93' for '“')
                    ch = bytes([ord(ch)]).decode("cp1252", errors="replace")
                items.append({"kind": "t", "ch": ch, "x0": x, "x1": x2, "y0": y,
                              "y1": y + 0.68 * sz, "size": sz, "base": y})
                advance += w
    return items


def load_table(path: Path) -> dict:
    rows = json.loads(path.read_text(encoding="utf8"))["glyphs"]
    return {r["key"]: r for r in rows}


def turned(row: dict, start: tuple) -> str:
    """The row's character, or for a shape whose 180° turn has the same key ('(' and ')', '“' and '”' in 106/23,
    MH-461) the one row["start"] = {"axis": "x" or "y", "low": char, "high": char} gives by where the path starts in its
    own box (below or above half along the axis, in the outline's coordinates)."""
    if "start" not in row:
        return row["char"]
    rule = row["start"]
    return rule["high"] if start[0 if rule["axis"] == "x" else 1] > 0.5 else rule["low"]


def group_lines(items: list[dict]) -> list[list[dict]]:
    def centre(d):
        return d["base"] + 0.3 * d["size"] if d["kind"] == "t" and d["ch"] == " " else (d["y0"] + d["y1"]) / 2

    def small(d):
        return d["kind"] == "o" and d["y1"] - d["y0"] < SMALL_GLYPH
    lines, current, cy = [], [], None
    for d in sorted((d for d in items if not small(d)), key=lambda d: -centre(d)):
        c = centre(d)
        if current and abs(c - cy) > 2.6:
            lines.append(current)
            current = []
        current.append(d)
        cy = c if len(current) == 1 else (cy * (len(current) - 1) + c) / len(current)
    if current:
        lines.append(current)
    spans = [(min(d["y0"] for d in line), max(d["y1"] for d in line)) for line in lines]
    for d in (d for d in items if small(d)):   # a comma or a quotation mark joins the line it touches or is nearest
        c = centre(d)
        far = [max(lo - c, c - hi, 0.0) for lo, hi in spans]
        best = min(range(len(lines)), key=lambda i: far[i], default=None)
        if best is not None and far[best] <= 2.6:
            lines[best].append(d)
        else:
            lines.append([d])
            spans.append((d["y0"], d["y1"]))
    lines.sort(key=lambda line: -statistics.median(centre(d) for d in line))
    return [sorted(line, key=lambda d: d["x0"]) for line in lines]


def line_text(line: list[dict], table: dict, flags: list[str], fallback_xheight: "float | None" = None,
              one_letter_words: bool = False) -> str:
    """The line's text. fallback_xheight: the x-height (points) for a line that holds no x-height letter ('а', 'е'), used
    before the estimate from the size of its text glyphs (a short cell of a table, 'ДА', 'до 21 дан'; the caller measures
    it on the other lines of the same size, MH-473). one_letter_words: a glyph with a wide gap (no text space) on both
    sides and a narrow one beyond each is a word of one letter, so both gaps are word spaces ('медицине и рехабилитације'
    in a line of 49/23's List whose text layer has no space at all, MH-473); without it two wide gaps in a row read as a
    letter-spaced word and stay closed."""
    chars = []
    for d in line:
        if d["kind"] == "o":
            row = table.get(d["key"])
            d["ch"] = turned(row, d.get("start", (0.0, 0.0))) if row else UNKNOWN
            d["row"] = row or {}
    bases = [d["y0"] for d in line if d["kind"] == "o" and d["ch"] not in DESCENDERS and d["ch"] != UNKNOWN]
    tbases = [d["base"] for d in line if d["kind"] == "t"]
    base = statistics.median(bases) if bases else (statistics.median(tbases) if tbases else None)
    xh = [d["y1"] - base for d in line if d["kind"] == "o" and d["row"].get("xheight")] if base is not None else []
    sizes = [d["size"] for d in line if d["kind"] == "t"]
    xheight = (statistics.median(xh) if xh else fallback_xheight if fallback_xheight is not None
               else 0.46 * statistics.median(sizes) if sizes else None)
    # word spaces: the text layer's spaces, checked against the gaps between the glyphs they stand between
    visible = [d for d in line if not (d["kind"] == "t" and d["ch"] == " ")]
    gaps = [b["x0"] - a["x1"] for a, b in zip(visible, visible[1:])]
    spaced = [any(s["kind"] == "t" and s["ch"] == " " and a["x0"] <= s["x0"] < b["x0"] for s in line)
              for a, b in zip(visible, visible[1:])]

    def narrow(j):   # a neighbouring gap inside a word (no text space, glyphs close)
        return j < 0 or j >= len(gaps) or spaced[j] or gaps[j] < SPACE_GAP
    after = {}
    textless = not any(d["kind"] == "t" for d in line)
    if textless and visible:   # no text layer: the gaps alone decide (MH-461)
        wide = [g > TEXTLESS_GAP_BEFORE.get(b["ch"], TEXTLESS_GAP_AFTER.get(a["ch"], TEXTLESS_SPACE_GAP))
                for g, a, b in zip(gaps, visible, visible[1:])]
        starts = [0] + [i + 1 for i, w in enumerate(wide) if w]   # the first glyph of each word
        lengths = [b - a for a, b in zip(starts, starts[1:] + [len(visible)])]
        k = 0
        while k < len(lengths):
            j = k
            while j < len(lengths) and lengths[j] <= 2 and visible[starts[j]]["ch"].isalpha():
                j += 1
            if sum(1 for n in range(k, j) if lengths[n] == 1) >= LETTER_SPACED_RUN:
                word = "".join(visible[i]["ch"] for i in range(starts[k], starts[j - 1] + lengths[j - 1]))
                flags.append(f"letter-spaced word closed up: {word!r}")
                for n in range(k, j - 1):
                    wide[starts[n + 1] - 1] = False
            k = max(j, k + 1)
        for i, a in enumerate(visible[:-1]):
            after[id(a)] = wide[i]
    for i, (a, b) in enumerate(zip(visible, visible[1:]) if not textless else ()):
        space = spaced[i]
        if space and gaps[i] < PHANTOM_GAP:
            flags.append(f"space dropped between {a['ch']!r} and {b['ch']!r} (glyphs {gaps[i]:.2f} pt apart)")
            space = False
        elif not space and gaps[i] > SPACE_GAP and (narrow(i - 1) and narrow(i + 1) or one_letter_words and (
                (narrow(i - 1) and not narrow(i + 1) and narrow(i + 2))
                or (not narrow(i - 1) and narrow(i - 2) and narrow(i + 1)))):
            flags.append(f"space added between {a['ch']!r} and {b['ch']!r} (glyphs {gaps[i]:.2f} pt apart)")
            space = True
        after[id(a)] = space
    line = [d for d in visible]
    for d in line:
        ch = d["ch"]
        if d["kind"] == "o" and ch != UNKNOWN and not d["row"].get("fixed_case"):
            if xheight is None:
                flags.append(f"no x-height for {ch!r}")
            else:
                ratio = (d["y1"] - base) / xheight
                ch = ch.upper() if ratio > 1.22 else ch.lower()
                if 1.12 < ratio < 1.32:
                    flags.append(f"case of {ch!r} uncertain (height {ratio:.2f} x-heights)")
        chars.append(ch + (" " if after.get(id(d)) else ""))
    return "".join(chars).strip()


def page_columns(items: list[dict]) -> list[list[dict]]:
    cover = defaultdict(int)
    for d in items:
        for x in range(int(d["x0"]), int(d["x1"]) + 1):
            cover[x] += 1
    split = min(range(250, 350), key=lambda x: cover[x])
    return [[d for d in items if (d["x0"] + d["x1"]) / 2 < split], [d for d in items if (d["x0"] + d["x1"]) / 2 >= split]]


def read(raw: bytes, table: dict, pages: "range | None" = None, skip_top: "dict | None" = None,
         header_y: float = 755.0, report: "list | None" = None,
         skip_below: "dict | None" = None) -> list[tuple[str, float, float]]:
    """(text, x0 of the line, its column's left edge) per printed line, columns in reading order. `skip_below`
    ({page: y}) drops what lies below y on that page (an annex set across both columns under the act's end, MH-447)."""
    import io
    reader = pypdf.PdfReader(io.BytesIO(raw))
    out = []
    for number, page in enumerate(reader.pages, start=1):
        if pages and number not in pages:
            continue
        top = min(header_y, (skip_top or {}).get(number, header_y))
        bottom = (skip_below or {}).get(number, float("-inf"))
        items = [d for d in page_glyphs(page) if bottom <= d["y0"] < top and d["y1"] - d["y0"] < 30
                 and d["x1"] - d["x0"] < 30]
        for column in page_columns(items):
            lines = group_lines(column)
            flags: list[str] = []
            texts = [(line_text(line, table, flags), line) for line in lines]
            texts = [(t, line) for t, line in texts if t]
            if not texts:
                continue
            left = statistics.median(sorted(min(d["x0"] for d in line) for _, line in texts)[:max(1, len(texts) // 3)])
            for t, line in texts:
                out.append((t, min(d["x0"] for d in line), left))
            if report is not None:
                report += [f"page {number}: {f}" for f in flags]
    return out


def paragraphs(lines: list[tuple[str, float, float]], indent: float = 3.0, breaks: tuple = ("Број:",)) -> list[str]:
    """Printed lines into paragraphs: an indented line starts one, others continue it (hyphenation undone); a line
    opening with one of `breaks` (the signature block's 'Број: …', set flush left), or a numbered paragraph '(2) …'
    printed flush left after a line that ends a sentence, always starts one."""
    out: list[str] = []
    for text, x0, left in lines:
        numbered = re.match(r"\(\d+\) ", text) and out and out[-1].endswith((".", ":"))
        if out and x0 - left <= indent and not text.startswith(breaks) and not numbered:
            prev = out[-1]
            if re.search(r"[^\W\d_]-$", prev) and re.match(r"[a-zčćžšđа-яђјљњћџ]", text):
                out[-1] = prev[:-1] + text
            else:
                out[-1] = prev + " " + text
        else:
            out.append(text)
    return out


def checked_lines(raw: bytes, table_path: Path, pages: "range | None" = None, skip_top: "dict | None" = None,
                  report: "list | None" = None, skip_below: "dict | None" = None) -> list[str]:
    """The paragraphs of the file the table was made for (its SHA-256 is checked)."""
    import hashlib
    meta = json.loads(table_path.read_text(encoding="utf8"))
    digest = hashlib.sha256(raw).hexdigest()
    if digest != meta["sha256"]:
        raise SystemExit(f"{table_path.name}: the PDF's SHA-256 is {digest}, not {meta['sha256']}: label its glyphs again")
    return paragraphs(read(raw, load_table(table_path), pages, skip_top, report=report, skip_below=skip_below))


# --- labelling helpers -------------------------------------------------------------------------------------------

def clusters(raw: bytes) -> list[dict]:
    """Every shape key with its count and a few sample paths, most frequent first."""
    import io
    reader = pypdf.PdfReader(io.BytesIO(raw))
    found: dict[str, list] = defaultdict(list)
    for page in reader.pages:
        for _, path in parse_page(page)[0]:
            found[shape_key(path)].append(list(path))
    rows = sorted(found.items(), key=lambda kv: -len(kv[1]))
    return [{"id": i, "key": k, "count": len(v), "samples": v[:3]} for i, (k, v) in enumerate(rows)]


def raster(path, scale: float, ox: float, oy: float, w: int, h: int) -> bytearray:
    subs, cur, pos = [], [], (0.0, 0.0)
    for s in path:
        nums = [float(x) for x in NUM.findall(s)]
        op = "h" if s == "h" else s.split()[-1]
        if op == "m":
            if cur:
                subs.append(cur)
            cur = [(nums[0], nums[1])]
            pos = cur[-1]
        elif op == "l":
            cur.append((nums[0], nums[1]))
            pos = cur[-1]
        elif op == "c":
            x0, y0 = pos
            x1, y1, x2, y2, x3, y3 = nums
            for k in range(1, 7):
                t = k / 6
                u = 1 - t
                cur.append((u ** 3 * x0 + 3 * u * u * t * x1 + 3 * u * t * t * x2 + t ** 3 * x3,
                            u ** 3 * y0 + 3 * u * u * t * y1 + 3 * u * t * t * y2 + t ** 3 * y3))
            pos = (x3, y3)
        elif op == "h" and cur:
            cur.append(cur[0])
            pos = cur[0]
    if cur:
        subs.append(cur)
    edges = [(a[0] * scale + ox, a[1] * scale + oy, b[0] * scale + ox, b[1] * scale + oy)
             for sub in subs for a, b in zip(sub, sub[1:])]
    bm = bytearray(w * h)
    for row in range(h):
        yc = row + 0.5
        xs = sorted((x0 + (yc - y0) * (x1 - x0) / (y1 - y0), 1 if y1 > y0 else -1)
                    for x0, y0, x1, y1 in edges if (y0 <= yc < y1) or (y1 <= yc < y0))
        wind = 0
        for i, (x, d) in enumerate(xs):
            wind += d
            if wind and i + 1 < len(xs):
                for c in range(max(0, int(x + 0.5)), min(w, int(xs[i + 1][0] + 0.5))):
                    bm[row * w + c] = 1
    return bm


DIGITS = {"0": "111101101101111", "1": "010110010010111", "2": "111001111100111", "3": "111001111001111",
          "4": "101101111001001", "5": "111100111001111", "6": "111100111101111", "7": "111001010010010",
          "8": "111101111101111", "9": "111101111001111"}


def sheet(rows: list[dict], out: Path, scale: float = 6.0, cols: int = 4) -> None:
    """A PNG grid: each shape's id and up to three samples (the outline's y axis points down, as on the page)."""
    gw, gh = int(11 * scale), int(17 * scale)
    cellw = 60 + 3 * gw
    height = ((len(rows) + cols - 1) // cols) * gh
    img = [[255] * (cols * cellw) for _ in range(height)]
    for n, row in enumerate(rows):
        r, c = divmod(n, cols)
        X, Y = c * cellw, r * gh
        for k, ch in enumerate(str(row["id"])):
            for i in range(5):
                for j in range(3):
                    if DIGITS[ch][i * 3 + j] == "1":
                        for a in range(3):
                            for b in range(3):
                                img[Y + gh // 2 - 8 + i * 3 + a][X + 4 + k * 12 + j * 3 + b] = 0
        for k, path in enumerate(row["samples"][:3]):
            x0 = bbox(path)[0]
            bm = raster(path, scale, 4 - x0 * scale, 8 * scale, gw - 4, gh)
            for yy in range(gh):
                for xx in range(gw - 4):
                    if bm[yy * (gw - 4) + xx]:
                        img[Y + yy][X + 60 + k * gw + xx] = 0
        for yy in range(gh):
            img[Y + yy][X] = 150
        for xx in range(cellw):
            img[Y][X + xx] = 150
    data = b"".join(b"\x00" + bytes(line) for line in img)

    def chunk(t, d):
        return struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d) & 0xFFFFFFFF)
    out.write_bytes(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", cols * cellw, height, 8, 0, 0, 0, 0))
                    + chunk(b"IDAT", zlib.compress(data, 9)) + chunk(b"IEND", b""))


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("pdf", type=Path)
    parser.add_argument("--table", type=Path)
    parser.add_argument("--pages", help="e.g. 1-6")
    parser.add_argument("--skip-top", action="append", default=[], help="PAGE:Y, drop what lies above Y on PAGE")
    parser.add_argument("--skip-below", action="append", default=[], help="PAGE:Y, drop what lies below Y on PAGE")
    parser.add_argument("--raw", action="store_true", help="printed lines with their indent, not paragraphs")
    parser.add_argument("--clusters", type=Path)
    parser.add_argument("--sheet", type=Path)
    parser.add_argument("--first", type=int, default=0)
    parser.add_argument("--count", type=int, default=40)
    args = parser.parse_args()
    raw = args.pdf.read_bytes()
    if args.sheet:
        rows = json.loads(args.clusters.read_text(encoding="utf8"))
        sheet(rows[args.first:args.first + args.count], args.sheet)
        return 0
    if args.clusters:
        args.clusters.write_text(json.dumps(clusters(raw), ensure_ascii=False), encoding="utf8")
        return 0
    pages = None
    if args.pages:
        a, _, b = args.pages.partition("-")
        pages = range(int(a), int(b or a) + 1)
    skip = {int(p): float(y) for p, y in (s.split(":") for s in args.skip_top)}
    report: list[str] = []
    below = {int(p): float(y) for p, y in (s.split(":") for s in args.skip_below)}
    lines = read(raw, load_table(args.table), pages, skip, report=report, skip_below=below)
    if args.raw:
        for text, x0, left in lines:
            print(f"{x0 - left:6.1f} {text}")
    else:
        print("\n".join(paragraphs(lines)))
    for r in report:
        print(r, file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())
