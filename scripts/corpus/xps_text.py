#!/usr/bin/env python3
"""Reads the text of an XPS file whose Cyrillic letters are drawn as outlines, one filled path per glyph (MH-2893).

  xps_text.py FILE.xps --table TABLE.json [--raw]     the printed lines, columns in reading order
  xps_text.py FILE.xps --shapes OUT.json              list the glyph shapes, for labelling

The Microsoft XPS Document Writer's copy of a gazette page keeps Latin letters, digits, punctuation and every word space as
text (<Glyphs UnicodeString=…>) and draws each Cyrillic letter as a <Path> of its own. The coordinates of one letter jitter by
a device pixel, but the sequence of its path operators with their point counts stays the same. So a glyph is identified by that
sequence and by its height in whole pixels: a table (JSON, made once per file, bound to its SHA-256) maps both to a letter.
A shape missing from the table stops the run. Lines are grouped by baseline and ordered from left to right; the word
spaces are the file's own. Compare scripts/corpus/outline_text.py, which does this for PDFs. Python 3 standard library only.
"""
import argparse
import hashlib
import html
import io
import json
import re
import sys
import zipfile
from collections import defaultdict
from pathlib import Path

PAIR = re.compile(r"(-?[\d.]+(?:e-?\d+)?),(-?[\d.]+(?:e-?\d+)?)")
WIDTHS = {**dict.fromkeys("0123456789_„“”", 0.5), **dict.fromkeys(" .,", 0.25), **dict.fromkeys(":;/", 0.278),
          **dict.fromkeys("()-", 0.333)}   # of Times New Roman, in ems, where a run names no advance


def attribute(tag: str, name: str) -> str:
    found = re.search(rf'\b{name}="([^"]*)"', tag)
    return html.unescape(found[1]) if found else ""


def operators(data: str) -> str:
    """The path's operators with the number of points each takes ('M1L1C6…'), without the fill rule."""
    data = re.sub(r"^\s*F\s*\d", "", data)
    return "".join(op + (str(len(PAIR.findall(points))) if op not in "zZ" else "")
                   for op, points in re.findall(r"([A-Za-z])([^A-Za-z]*)", data))


def pages(raw: bytes) -> list[list[dict]]:
    """Per page, every glyph: kind 'o' (outline: ops, h) or 't' (text: ch), with x0, x1, y0 and y1 (y down, 1/96 inch)."""
    archive = zipfile.ZipFile(io.BytesIO(raw))
    shared: dict[str, str] = {}
    for name in archive.namelist():
        if name.endswith(".dict"):
            shared.update(re.findall(r'<PathGeometry x:Key="(\w+)"[^>]*?Figures="([^"]*)"', archive.read(name).decode("utf-8-sig")))
    numbers = sorted(int(m[1]) for n in archive.namelist() if (m := re.fullmatch(r"Documents/1/Pages/(\d+)\.fpage", n)))
    out = []
    for number in numbers:
        text = archive.read(f"Documents/1/Pages/{number}.fpage").decode("utf-8-sig")
        items: list[dict] = []
        for tag in re.findall(r"<(?:Path|Glyphs) [^>]*>", text):
            if tag.startswith("<Path"):
                if not attribute(tag, "Fill"):
                    continue   # a rule
                data = attribute(tag, "Data")
                key = re.search(r"StaticResource (\w+)", data)
                data = shared[key[1]] if key else data
                dx, dy = ([float(v) for v in attribute(tag, "RenderTransform").split(",")] or [0.0] * 6)[4:6] \
                    if attribute(tag, "RenderTransform") else (0.0, 0.0)
                points = [(float(a) + dx, float(b) + dy) for a, b in PAIR.findall(data)]
                xs, ys = [p[0] for p in points], [p[1] for p in points]
                items.append({"kind": "o", "ops": operators(data), "h": round(max(ys) - min(ys)), "x0": min(xs), "x1": max(xs),
                              "y0": min(ys), "y1": max(ys), "data": data})
            else:
                size, x, y = (float(attribute(tag, k)) for k in ("FontRenderingEmSize", "OriginX", "OriginY"))
                advances = attribute(tag, "Indices").split(";")
                for i, ch in enumerate(attribute(tag, "UnicodeString")):
                    given = re.fullmatch(r"\d*,([\d.]+)", advances[i]) if i < len(advances) else None
                    width = (float(given[1]) / 100 if given else WIDTHS.get(ch, 0.6)) * size
                    items.append({"kind": "t", "ch": ch, "x0": x, "x1": x + width, "y0": y - 0.6 * size, "y1": y, "size": size})
                    x += width
        out.append(items)
    return out


def load_table(path: Path, raw: bytes) -> dict:
    table = json.loads(path.read_text(encoding="utf8"))
    digest = hashlib.sha256(raw).hexdigest()
    if digest != table["sha256"]:
        raise SystemExit(f"{path.name}: the file's SHA-256 is {digest}, not {table['sha256']}: label its glyphs again")
    return {(row["ops"], h): row["char"] for row in table["shapes"] for h in row["heights"]}


def shapes(raw: bytes) -> list[dict]:
    found: dict[str, list] = defaultdict(list)
    for number, items in enumerate(pages(raw), start=1):
        for g in items:
            if g["kind"] == "o":
                found[g["ops"]].append({"page": number, **{k: g[k] for k in ("h", "x0", "x1", "y0", "y1", "data")}})
    return [{"ops": k, "count": len(v), "samples": v} for k, v in sorted(found.items(), key=lambda kv: -len(kv[1]))]


def read(raw: bytes, table_path: Path) -> list[list[dict]]:
    """pages() with a character for every glyph; a shape the table lacks stops the run."""
    table = load_table(table_path, raw)
    out = pages(raw)
    for number, items in enumerate(out, start=1):
        for g in items:
            if g["kind"] == "t":
                continue
            if (g["ops"], g["h"]) not in table:
                raise SystemExit(f"{table_path.name}: page {number}, x {g['x0']:.0f}, y {g['y0']:.0f}: a shape without a label")
            g["ch"] = table[g["ops"], g["h"]]
            if g["ch"] == "“" and (first_move(g["data"]) or 0) > 0:   # the same outline turned by 180°
                g["ch"] = "”"
            if g["ch"] == "–" and g["x1"] - g["x0"] > 8:   # a rule on the line: a blank to fill in
                g["ch"] = "_____"
    return out


def first_move(data: str) -> float:
    """How far the outline's first curve goes to the right: '“' begins to the left, '”' to the right."""
    points = PAIR.findall(data)
    return float(points[2][0]) - float(points[0][0])


def lines(items: list[dict], gap: float = 1.6) -> list[dict]:
    """The glyphs of one column as printed lines (text, x0, x1, y), top to bottom. A gap wider than `gap` with no space
    glyph in it is a word space too."""
    rows: list[list] = []
    on_line = [g for g in items if (g["ch"].isalnum() or g["ch"] == "_") and g["ch"] not in "друјцђљњџфЏЦДЈ"]   # letters that stand on the baseline
    for g in sorted(on_line, key=lambda g: g["y1"]):
        if rows and g["y1"] - rows[-1][0] < 5:
            rows[-1][1] += 1
            rows[-1][0] += (g["y1"] - rows[-1][0]) / rows[-1][1]
        else:
            rows.append([g["y1"], 1, []])
    for g in items:
        middle = {"“": g["y1"] + 6, "”": g["y1"] + 6, "–": g["y1"] + 3, ",": g["y0"] + 1}.get(g["ch"], g["y1"]) if g["kind"] == "o" \
            else g["y1"]
        row = min(rows, key=lambda r: abs(r[0] - middle))
        if abs(row[0] - middle) > 6:
            if g["ch"] == " ":   # an empty line's
                continue
            raise SystemExit(f"{g['ch']!r} at x {g['x0']:.0f}, y {g['y0']:.0f} stands on no line")
        row[2].append(g)
    out = []
    for y, _, row in rows:
        row.sort(key=lambda g: g["x0"] + g["x1"])
        text, right = "", None
        for g in row:
            if right is not None and g["ch"] != " " and not text.endswith(" ") and g["x0"] - right > gap \
                    and not (g["ch"].isdigit() and text[-1].isdigit()):
                text += " "
            text += g["ch"]
            right = g["x1"]
        ink = [g for g in row if g["ch"] != " "]
        if ink:
            out.append({"text": " ".join(text.split()), "x0": min(g["x0"] for g in ink), "x1": max(g["x1"] for g in ink), "y": y})
    return out


def columns(items: list[dict]) -> tuple[list[dict], list[dict]]:
    """The page's two columns, split at the x near the middle that the fewest glyphs cover."""
    ink = [g for g in items if g["ch"] != " "]
    middle = min(range(380, 431), key=lambda x: (sum(g["x0"] <= x <= g["x1"] for g in ink), abs(x - 405)))
    left = [g for g in items if (g["x0"] + g["x1"]) / 2 < middle]
    return left, [g for g in items if (g["x0"] + g["x1"]) / 2 >= middle]


def join(pieces: list[str]) -> str:
    """Printed lines into one text; a word divided at a line end is put together."""
    out = ""
    for piece in pieces:
        if re.search(r"[^\W\d_]-$", out) and re.match(r"[а-яђјљњћџ]", piece):
            out = out[:-1] + piece
        else:
            out = f"{out} {piece}".strip()
    return out


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("xps", type=Path)
    parser.add_argument("--table", type=Path)
    parser.add_argument("--shapes", type=Path)
    args = parser.parse_args()
    raw = args.xps.read_bytes()
    if args.shapes:
        args.shapes.write_text(json.dumps(shapes(raw), ensure_ascii=False), encoding="utf8")
        return 0
    for number, items in enumerate(read(raw, args.table), start=1):
        for column in columns(items):
            for line in lines(column):
                print(f"{number} {line['x0']:6.1f} {line['y']:6.1f} {line['text']}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
