#!/usr/bin/env python3
"""Text of PDFs whose /ToUnicode tables are wrong, read through the embedded fonts' own cmap tables.

  font_cmap.py FILE.pdf [--raw] [--diff]   print the lines (as pdf_text.py); --diff lists the codes whose text changes

The Komisija za koncesije Republike Srpske posts its rulebooks as PDFs written by Word with Calibri and Cambria
embedded as CID fonts (Identity-H, glyph ids as codes). Their /ToUnicode tables were written as ranges that assume
consecutive glyph ids, but Calibri has glyphs between some Cyrillic letters, so the tables put 'п' on the glyphs of
both 'о' and 'п' and 'о' on the glyph of 'њ' (corpus/sources/rs.md, MH-307). The embedded TrueType fonts still carry
their 'cmap' table, the font's own map from Unicode to glyph id, which agrees with the glyphs drawn: in Calibri
glyph 0x327 is 'њ', 0x328 'о', 0x32A 'п'. This module takes each glyph's text from that table (inverted) and keeps
the /ToUnicode text for glyphs the table does not map (none is guessed). A glyph that the cmap maps to several code
points (Calibri maps one glyph to U+002D and U+00AD) keeps its /ToUnicode text.

Only CID fonts with an embedded TrueType font (FontFile2) and the Identity CIDToGIDMap are corrected; other fonts are
read as pdf_text.py reads them. The layout steps (lines, running headers, joining) are pdf_text.py's.
"""
import io
import struct
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import pdf_text  # noqa: E402  (puts the vendored pypdf first on sys.path)
import pypdf  # noqa: E402


def tables(data: bytes) -> dict:
    count = struct.unpack(">H", data[4:6])[0]
    out = {}
    for i in range(count):
        tag, _, offset, length = struct.unpack(">4sIII", data[12 + 16 * i:28 + 16 * i])
        out[tag.decode("latin-1")] = (offset, length)
    return out


def glyph_text(data: bytes) -> dict[int, str]:
    """{glyph id: text} from the font's Windows Unicode cmap (format 4); glyphs mapped from several code points left out."""
    found = tables(data)
    if "cmap" not in found:
        return {}
    offset, length = found["cmap"]
    table = data[offset:offset + length]
    _, count = struct.unpack(">HH", table[:4])
    sub = None
    for i in range(count):
        platform, encoding, start = struct.unpack(">HHI", table[4 + 8 * i:12 + 8 * i])
        if (platform, encoding) in ((3, 1), (0, 3)) and struct.unpack(">H", table[start:start + 2])[0] == 4:
            sub = start
            if platform == 3:
                break
    if sub is None:
        return {}
    segx2 = struct.unpack(">H", table[sub + 6:sub + 8])[0]
    n = segx2 // 2
    ends = struct.unpack(f">{n}H", table[sub + 14:sub + 14 + segx2])
    starts = struct.unpack(f">{n}H", table[sub + 16 + segx2:sub + 16 + 2 * segx2])
    deltas = struct.unpack(f">{n}h", table[sub + 16 + 2 * segx2:sub + 16 + 3 * segx2])
    range_at = sub + 16 + 3 * segx2
    ranges = struct.unpack(f">{n}H", table[range_at:range_at + segx2])
    codes: dict[int, list[int]] = {}
    for i in range(n):
        for code in range(starts[i], ends[i] + 1):
            if code == 0xFFFF:
                continue
            if ranges[i] == 0:
                glyph = (code + deltas[i]) & 0xFFFF
            else:
                at = range_at + 2 * i + ranges[i] + 2 * (code - starts[i])
                glyph = struct.unpack(">H", table[at:at + 2])[0]
                glyph = (glyph + deltas[i]) & 0xFFFF if glyph else 0
            if glyph:
                codes.setdefault(glyph, []).append(code)
    return {g: chr(c[0]) for g, c in codes.items() if len(c) == 1}


class Reader(pdf_text.PageReader):
    def __init__(self, reader, changes: dict):
        super().__init__(reader)
        self.changes = changes   # {(font, old text, new text): count of glyphs}, filled as fonts are loaded

    def font(self, resources, name):
        fonts = (resources.get("/Font") or pypdf.generic.DictionaryObject()).get_object()
        ref = fonts.raw_get(name) if name in fonts else None
        key = (ref.idnum, ref.generation) if hasattr(ref, "idnum") else id(ref)
        fresh = key not in self.fonts
        result = super().font(resources, name)
        if not fresh or result is None:
            return result
        dictionary = ref.get_object()
        if dictionary.get("/Subtype") != "/Type0":
            return result
        descendant = dictionary["/DescendantFonts"][0].get_object()
        if descendant.get("/CIDToGIDMap", "/Identity") != "/Identity":
            return result
        file = descendant["/FontDescriptor"].get_object().get("/FontFile2")
        if file is None:
            return result
        identity, font = result
        for glyph, text in glyph_text(file.get_object().get_data()).items():
            code = chr(glyph)
            old = font.character_map.get(code)
            if old is not None and old != text:
                self.changes[(identity, old, text)] = self.changes.get((identity, old, text), 0) + 1
            font.character_map[code] = text
        return result


def page_lines(raw: bytes, changes: dict | None = None):
    reader = pypdf.PdfReader(io.BytesIO(raw))
    interpreter = Reader(reader, {} if changes is None else changes)
    pages = []
    for page in reader.pages:
        box = page.mediabox
        pages.append((float(box.bottom), float(box.top), pdf_text.to_lines(interpreter.page(page))))
    if not any(lines for _, _, lines in pages):
        raise SystemExit("the PDF has no text layer (scanned?); OCR is out of scope")
    return pages


def pdf_lines(raw: bytes, protect=None, changes: dict | None = None) -> list[str]:
    pages = page_lines(raw, changes)
    return pdf_text.paragraphs(pdf_text.drop_footnotes(pdf_text.drop_running(pages, protect)), protect)


def main() -> int:
    import argparse
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("file")
    parser.add_argument("--raw", action="store_true", help="lines per page as laid out, nothing dropped or joined")
    parser.add_argument("--diff", action="store_true", help="list the glyph texts the fonts' cmap tables change")
    args = parser.parse_args()
    raw = Path(args.file).read_bytes()
    changes: dict = {}
    if args.raw:
        for number, (_, _, lines) in enumerate(page_lines(raw, changes), 1):
            print(f"--- page {number}")
            for line in lines:
                print(f"{line.y:7.1f} {line.font_start:>12} {line.text}")
    else:
        from fetch_act import ARTICLE  # noqa: PLC0415
        for line in pdf_lines(raw, ARTICLE, changes):
            print(line)
    if args.diff:
        for (identity, old, new), count in sorted(changes.items()):
            print(f"{identity}: {old!r} -> {new!r} ({count} glyph(s))", file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())
