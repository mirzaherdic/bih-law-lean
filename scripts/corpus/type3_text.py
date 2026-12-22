#!/usr/bin/env python3
"""Reads PDFs whose text is set in Type 3 fonts without Unicode maps: every glyph is a small drawing (MH-808).

  type3_text.py FILE.pdf … --sheet OUT.png --order ORDER.json     draw the distinct glyph shapes for labelling
  type3_text.py FILE.pdf --table TABLE.json --measure            write each drawing's width into the table
  type3_text.py FILE.pdf --table TABLE.json                       print the lines

The Ministry for Upbringing and Education of Kanton Sarajevo (mo.ks.gov.ba) posts older gazette pages as PDFCreator
files: each font is a Type 3 font, its glyphs named by code ('/2', '/3', …), with no /ToUnicode, so pdf_text.py gives
'/' for every letter. The letters are exact vector drawings, though: the same letter of the same typeface is the same
drawing, byte for byte, in every font of every file. So a glyph is identified by the SHA-1 of its drawing (the
/CharProcs stream; the first line, its advance width and box, is left out). A table (scripts/corpus/outline_glyphs/,
{"files": {name: SHA-256}, "glyphs": {key: letter}}), labelled once from the sheet, maps drawings to letters; this
module writes a /ToUnicode map into each font (in memory only; one private code point per drawing) and pdf_text.py's
interpreter places the glyphs. A drawing the table lacks stops the reading: none is guessed.

These fonts give every glyph an advance of one em and move back between glyphs, so the file does not say how wide a
letter is, and a word space cannot be told from the gap. The width of each drawing is measured instead: the usual
distance (the mode, in hundredths of an em) from it to the next glyph on its line, over all the files of the table, or
the Times width where it is rare (`measure`, kept in the table as "advance"). Word spaces are then gaps wider than
`gap` em; a space glyph is only a gap like any other (some 2008 and 2009 pages draw one inside words: 'zahtje v').

The sheet draws the shapes in the order of ORDER.json, 24 to a row, each with its baseline and the left and right ends
of its advance width in grey (a comma and an apostrophe, 'l' and '1' differ there).
"""
import argparse
import hashlib
import io
import json
import sys
from collections import Counter, defaultdict
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import pdf_text  # noqa: E402  (puts the vendored pypdf first on sys.path)
import pypdf  # noqa: E402
import render_outlines  # noqa: E402
from pypdf.generic import (ContentStream, DecodedStreamObject, NameObject)  # noqa: E402

# Times advances in em: for drawings too rare to measure, and as the upper bound of the marks that are nearly always
# followed by a word space (a measured ')' would include the space).
TIMES = {**dict.fromkeys("ijlt", 0.28), **dict.fromkeys("fr", 0.33), **dict.fromkeys("sš", 0.39), "J": 0.45,
         **dict.fromkeys("aczčćež", 0.44), "m": 0.8, "w": 0.72, "M": 0.92, **dict.fromkeys("SŠPF", 0.58), "I": 0.36,
         **dict.fromkeys("CČĆRB", 0.68), **dict.fromkeys("ELTZŽ", 0.63), **dict.fromkeys("ADĐGHKNOQUVX", 0.73),
         "%": 0.9, "–": 0.5, "+": 0.56, "\"": 0.45}
MARKS = {**dict.fromkeys(".,", 0.25), **dict.fromkeys(":;/", 0.29), **dict.fromkeys("()-", 0.34), "\"": 0.42, "–": 0.5}


def advance(table: dict, key: str) -> float:
    letter = table["glyphs"][key]
    if letter in MARKS:
        return min(table["advance"].get(key, 1.0), MARKS[letter])
    return table["advance"].get(key, TIMES.get(letter, 0.5))


PER_ROW, CELL, EM = 24, 64, 40


def key_of(stream) -> str:
    """The identity of a drawing: its operators without the d1 line (advance and box)."""
    data = stream.get_object().get_data().replace(b"\r", b"\n")
    head, _, rest = data.partition(b"d1\n")
    return hashlib.sha1(rest if rest else data).hexdigest()[:16]


def type3_fonts(reader):
    """Every Type 3 font of the pages' resources, once."""
    seen = set()
    for page in reader.pages:
        for ref in ((page.get("/Resources") or {}).get_object().get("/Font") or {}).values():
            font = ref.get_object()
            if font.get("/Subtype") == "/Type3" and id(font) not in seen:
                seen.add(id(font))
                yield font


def codes(font) -> dict[int, str]:
    """{code: glyph name} of the font's /Differences."""
    out, code = {}, 0
    for item in font["/Encoding"].get_object()["/Differences"]:
        if isinstance(item, str):
            out[code] = item
            code += 1
        else:
            code = int(item)
    return out


def readable(raw: bytes, table: dict) -> tuple[bytes, dict[str, str]]:
    """The file with a /ToUnicode map in each Type 3 font to one private code point per drawing, and {code point: key}."""
    digest = hashlib.sha256(raw).hexdigest()
    if digest not in table["files"].values():
        raise SystemExit(f"the glyph table was not made for this file (SHA-256 {digest})")
    private = {key: chr(0xE000 + i) for i, key in enumerate(sorted(table["glyphs"]))}
    writer = pypdf.PdfWriter(clone_from=io.BytesIO(raw))
    missing = set()
    for font in type3_fonts(writer):
        procs = font["/CharProcs"].get_object()
        rows = []
        for code, name in codes(font).items():
            if name not in procs:
                continue
            key = key_of(procs[name])
            if key not in private:
                missing.add(key)
                continue
            rows.append(f"<{code:02x}> <{ord(private[key]):04x}>")
        cmap = ["/CIDInit /ProcSet findresource begin", "12 dict begin", "begincmap",
                "/CMapName /Type3 def", "/CMapType 2 def", "1 begincodespacerange", "<00> <ff>", "endcodespacerange"]
        for i in range(0, len(rows), 100):
            part = rows[i:i + 100]
            cmap += [f"{len(part)} beginbfchar", *part, "endbfchar"]
        cmap += ["endcmap", "end", "end"]
        stream = DecodedStreamObject()
        stream.set_data("\n".join(cmap).encode())
        font[NameObject("/ToUnicode")] = writer._add_object(stream)
    if missing:
        raise SystemExit(f"{len(missing)} drawings are not in the glyph table: {sorted(missing)[:10]}")
    out = io.BytesIO()
    writer.write(out)
    return out.getvalue(), {point: key for key, point in private.items()}


def page_pieces(raw: bytes, table: dict):
    """(bottom, top, [(piece, key)]) of each page; the pieces still carry private code points."""
    data, key_at = readable(raw, table)
    reader = pypdf.PdfReader(io.BytesIO(data))
    interpreter = pdf_text.PageReader(reader)
    for page in reader.pages:
        pieces = [(p, key_at.get(p.text)) for p in interpreter.page(page)]
        yield float(page.mediabox.bottom), float(page.mediabox.top), pieces


def measure(raws, table: dict) -> dict[str, float]:
    """The advance of each drawing in em, from the distances to the next glyph."""
    steps = defaultdict(Counter)
    for raw in raws:
        for _, _, pieces in page_pieces(raw, table):
            for (a, key), (b, _) in zip(pieces, pieces[1:]):
                if key and abs(a.y - b.y) < 0.1 * a.size and 0 < b.x0 - a.x0 < 1.2 * a.size:
                    steps[key][round((b.x0 - a.x0) / a.size, 2)] += 1
    return {key: count.most_common(1)[0][0] for key, count in steps.items() if sum(count.values()) >= 8}


def page_lines(raw: bytes, table: dict, gap: float = 0.125):
    """As pdf_text.page_lines, for a file of Type 3 fonts."""
    pages = []
    for bottom, top, pieces in page_pieces(raw, table):
        kept = []
        for piece, key in pieces:
            if key is not None:
                if table["glyphs"][key] == " ":
                    continue
                piece.text = table["glyphs"][key]
                piece.x1 = piece.x0 + advance(table, key) * piece.size
            kept.append(piece)
        pages.append((bottom, top, pdf_text.to_lines(kept, gap)))
    return pages


def shapes(paths) -> list[tuple[str, object, object]]:
    """(key, glyph stream, reader) of each distinct drawing, the ones used in most fonts first."""
    found, count = {}, Counter()
    for path in paths:
        reader = pypdf.PdfReader(str(path))
        for font in type3_fonts(reader):
            for stream in font["/CharProcs"].get_object().values():
                key = key_of(stream)
                count[key] += 1
                found.setdefault(key, (stream.get_object(), reader))
    return [(key, *found[key]) for key, _ in sorted(count.items(), key=lambda kv: (-kv[1], kv[0]))]


def sheet(paths, out: Path, order: Path, first: int, number: int) -> None:
    class Drawing:   # what render_outlines.edges reads of a page
        def __init__(self, stream):
            self.stream = stream

        def get(self, _key):
            return None

        def get_contents(self):
            return self.stream

    listed = shapes(paths)
    order.write_text(json.dumps([key for key, _, _ in listed], indent=0) + "\n", encoding="utf8")
    listed = listed[first:first + number]
    width, height = PER_ROW * CELL, (len(listed) + PER_ROW - 1) // PER_ROW * CELL
    pixels = [bytearray(b"\xff" * width) for _ in range(height)]
    for i, (_, stream, reader) in enumerate(listed):
        left, base = i % PER_ROW * CELL + 12, i // PER_ROW * CELL + CELL - 18
        for x in range(left - 12, left + CELL - 12):
            pixels[base][x] = 200
        advance = float(stream.get_data().split()[0])
        for x in (left, left + int(advance * EM)):
            for y in range(base - 34, base + 14):
                if 0 <= x < width:
                    pixels[y][x] = 215
        for x in range(i % PER_ROW * CELL, (i % PER_ROW + 1) * CELL):
            pixels[i // PER_ROW * CELL][x] = 120
        for y in range(i // PER_ROW * CELL, (i // PER_ROW + 1) * CELL):
            pixels[y][i % PER_ROW * CELL] = 120
        edges = render_outlines.edges(Drawing(ContentStream(stream, reader)), reader, EM, 0.0)
        for row in range(-CELL + 18, 18):
            crossings = sorted((x0 + (row + .5 - y0) * (x1 - x0) / (y1 - y0), 1 if y1 > y0 else -1)
                               for x0, y0, x1, y1 in edges if min(y0, y1) <= row + .5 < max(y0, y1))
            winding, start = 0, 0.0
            for x, direction in crossings:
                before, winding = winding, winding + direction
                if before == 0:
                    start = x
                elif winding == 0:
                    for k in range(round(start), max(round(x), round(start) + 1)):
                        if 0 <= base + row < height and 0 <= left + k < width:
                            pixels[base + row][left + k] = 0
    out.write_bytes(render_outlines.png(width, height, b"".join(b"\x00" + bytes(r) for r in pixels)))
    print(f"{len(listed)} shapes drawn")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("files", nargs="+", type=Path)
    parser.add_argument("--sheet", type=Path)
    parser.add_argument("--order", type=Path)
    parser.add_argument("--first", type=int, default=0)
    parser.add_argument("--number", type=int, default=10000)
    parser.add_argument("--table", type=Path)
    parser.add_argument("--measure", action="store_true", help="write the advance of each drawing into the table")
    args = parser.parse_args()
    if args.sheet:
        sheet(args.files, args.sheet, args.order, args.first, args.number)
        return 0
    table = json.loads(args.table.read_text(encoding="utf8"))
    if args.measure:
        table["advance"] = dict(sorted(measure([path.read_bytes() for path in args.files], table).items()))
        args.table.write_text(json.dumps(table, ensure_ascii=False, indent=1) + "\n", encoding="utf8")
        return 0
    for path in args.files:
        for _, _, lines in page_lines(path.read_bytes(), table):
            print(*(line.text for line in lines), sep="\n")
    return 0


if __name__ == "__main__":
    sys.exit(main())
