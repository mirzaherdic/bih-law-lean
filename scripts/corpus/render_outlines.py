#!/usr/bin/env python3
"""Renders a PDF page whose text is drawn as filled vector outlines (no text layer) to a greyscale PNG.

  render_outlines.py FILE.pdf PAGE OUT.png [--scale 3] [--crop X0,Y0,X1,Y1] [--text]

Some gazette pages posted by cantonal bodies carry no text: the printer converted the glyphs to curves
(Službene novine Kantona Sarajevo 1/18 on kuip.ks.gov.ba, MH-226). pdf_text.py finds nothing to read there
and there are no images to OCR. This draws the page's filled paths (m, l, c, v, y, re, h; fill operators
f, F, f*, B, b; white fills skipped) with the non-zero winding rule, so that a person or a model can read the rendering and
transcribe it. It does not recognise text. PAGE counts from 0; --crop is in PDF points (origin bottom left),
--scale in pixels per point. Strokes, images and clipping are ignored.

--text also draws the page's text from the outlines of its embedded TrueType fonts (Type0, Identity-H, FontFile2 with
an Identity CIDToGIDMap). PDFs printed with 'Microsoft: Print To PDF' draw the Cyrillic letters as outlines but keep
Latin letters, digits and punctuation as text (the Fund's copies of Službeni glasnik Republike Srpske 44/23, 48/23 and
72/23, MH-416); without --text those are blank gaps. It draws Type 3 fonts too, whose glyphs are paths under codes with no
letters (pages of Službene novine FBiH on mz.ks.gov.ba that pdf_text.py reads as '/1□//', MH-3095). Other fonts are skipped.

Python 3 standard library plus the vendored pypdf wheel (requirements.txt).
"""
import argparse
import struct
import sys
import zlib
from collections import defaultdict
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import pdf_text  # noqa: E402,F401  (puts the vendored pypdf on sys.path and checks its version)
import pypdf  # noqa: E402
from pypdf.generic import ContentStream  # noqa: E402

FILLS = {b"f", b"F", b"f*", b"B", b"B*", b"b", b"b*"}
CURVE_STEPS = 6


def mult(m, n):
    a, b, c, d, e, f = m
    A, B, C, D, E, F = n
    return (a * A + b * C, a * B + b * D, c * A + d * C, c * B + d * D, e * A + f * C + E, e * B + f * D + F)


class TrueType:
    """The glyph outlines and advance widths of an embedded TrueType font (glyf, loca, head, hhea, hmtx)."""

    def __init__(self, data: bytes):
        self.data = data
        count = struct.unpack(">H", data[4:6])[0]
        self.tables = {}
        for i in range(count):
            tag, _, offset, length = struct.unpack(">4sIII", data[12 + 16 * i:28 + 16 * i])
            self.tables[tag.decode("latin-1")] = (offset, length)
        head = self.tables["head"][0]
        self.upem = struct.unpack(">H", data[head + 18:head + 20])[0]
        long_loca = struct.unpack(">h", data[head + 50:head + 52])[0] == 1
        loca, length = self.tables["loca"]
        if long_loca:
            self.loca = struct.unpack(f">{length // 4}I", data[loca:loca + length // 4 * 4])
        else:
            self.loca = [2 * v for v in struct.unpack(f">{length // 2}H", data[loca:loca + length // 2 * 2])]

    def contours(self, gid: int, depth: int = 0) -> list[list[tuple[float, float, bool]]]:
        """The glyph's contours, each a list of (x, y, on_curve) in font units."""
        if gid + 1 >= len(self.loca) or self.loca[gid] == self.loca[gid + 1] or depth > 4:
            return []
        d = self.data
        at = self.tables["glyf"][0] + self.loca[gid]
        n = struct.unpack(">h", d[at:at + 2])[0]
        at += 10
        if n < 0:   # a compound glyph: its components, moved (scaling ignored, rare in text fonts)
            out = []
            while True:
                flags, component = struct.unpack(">HH", d[at:at + 4])
                at += 4
                if flags & 1:
                    dx, dy = struct.unpack(">hh", d[at:at + 4])
                    at += 4
                else:
                    dx, dy = struct.unpack(">bb", d[at:at + 2])
                    at += 2
                at += 2 if flags & 8 else 4 if flags & 0x40 else 8 if flags & 0x80 else 0
                out += [[(x + dx, y + dy, on) for x, y, on in c] for c in self.contours(component, depth + 1)]
                if not flags & 0x20:
                    return out
        ends = struct.unpack(f">{n}H", d[at:at + 2 * n])
        at += 2 * n
        at += 2 + struct.unpack(">H", d[at:at + 2])[0]
        total = ends[-1] + 1 if ends else 0
        flags = []
        while len(flags) < total:
            f = d[at]
            at += 1
            repeat = 0
            if f & 8:
                repeat = d[at]
                at += 1
            flags += [f] * (repeat + 1)
        coords = []
        for short, same in ((2, 16), (4, 32)):
            value, values = 0, []
            for f in flags:
                if f & short:
                    delta = d[at]
                    at += 1
                    value += delta if f & same else -delta
                elif not f & same:
                    value += struct.unpack(">h", d[at:at + 2])[0]
                    at += 2
                values.append(value)
            coords.append(values)
        points = [(x, y, bool(f & 1)) for x, y, f in zip(coords[0], coords[1], flags)]
        out, start = [], 0
        for end in ends:
            out.append(points[start:end + 1])
            start = end + 1
        return out

    def polygons(self, gid: int) -> list[list[tuple[float, float]]]:
        """The glyph's contours flattened to polygons (quadratic B-splines, implied on-curve points between two
        off-curve points), in font units."""
        out = []
        for contour in self.contours(gid):
            if len(contour) < 2:
                continue
            pts = []
            for i, (x, y, on) in enumerate(contour):   # insert the implied on-curve points
                nx, ny, non = contour[(i + 1) % len(contour)]
                pts.append((x, y, on))
                if not on and not non:
                    pts.append(((x + nx) / 2, (y + ny) / 2, True))
            first = next((i for i, p in enumerate(pts) if p[2]), None)
            if first is None:
                continue
            pts = pts[first:] + pts[:first]
            poly, i = [(pts[0][0], pts[0][1])], 1
            while i <= len(pts):
                x, y, on = pts[i % len(pts)]
                if on:
                    poly.append((x, y))
                    i += 1
                    continue
                x0, y0 = poly[-1]
                x2, y2, _ = pts[(i + 1) % len(pts)]
                for k in range(1, CURVE_STEPS + 1):
                    t = k / CURVE_STEPS
                    u = 1 - t
                    poly.append((u * u * x0 + 2 * u * t * x + t * t * x2, u * u * y0 + 2 * u * t * y + t * t * y2))
                i += 2
            out.append(poly)
        return out


class Type3:
    """A Type 3 font: each glyph is a content stream of its own (CharProcs), drawn like a page."""

    def __init__(self, font, reader):
        self.matrix = tuple(float(v) for v in font["/FontMatrix"])
        self.first, self.widths = int(font["/FirstChar"]), [float(v) for v in font["/Widths"]]
        self.glyphs, code = {}, 0
        for item in font["/Encoding"]["/Differences"]:
            if isinstance(item, int):
                code = int(item)
            else:
                if item in font["/CharProcs"]:
                    self.glyphs[code] = Glyph(ContentStream(font["/CharProcs"][item].get_object(), reader))
                code += 1

    def width(self, code: int) -> float:
        i = code - self.first
        return self.widths[i] * self.matrix[0] if 0 <= i < len(self.widths) else 0.0


class Glyph:
    """The part of a page object that edges() reads, for the content stream of a glyph."""

    def __init__(self, stream):
        self.stream = stream

    def get(self, _key):
        return None

    def get_contents(self):
        return self.stream


def text_font(font, reader) -> "tuple[TrueType, dict, float] | Type3 | None":
    """A font that --text can draw: a Type 3 font, or an embedded TrueType one as (outlines, widths by CID in 1/1000 em,
    default width)."""
    font = font.get_object()
    if font.get("/Subtype") == "/Type3":
        return Type3(font, reader)
    if font.get("/Subtype") != "/Type0" or font.get("/Encoding") != "/Identity-H":
        return None
    cid = font["/DescendantFonts"][0].get_object()
    descriptor = cid["/FontDescriptor"].get_object()
    if "/FontFile2" not in descriptor or cid.get("/CIDToGIDMap", "/Identity") != "/Identity":
        return None
    widths, w = {}, list(cid.get("/W", []))
    i = 0
    while i < len(w):   # [c [w1 w2 …]] or [c_first c_last w]
        first = int(w[i])
        if isinstance(w[i + 1], list):
            for k, v in enumerate(w[i + 1]):
                widths[first + k] = float(v)
            i += 2
        else:
            for c in range(first, int(w[i + 1]) + 1):
                widths[c] = float(w[i + 2])
            i += 3
    return TrueType(descriptor["/FontFile2"].get_object().get_data()), widths, float(cid.get("/DW", 1000))


def edges(page, reader, scale: float, height: float, text: bool = False,
          ctm=(1.0, 0.0, 0.0, 1.0, 0.0, 0.0)) -> list[tuple[float, float, float, float]]:
    """Edges (x0, y0, x1, y1) in pixels (y down) of every filled path on the page, and with text=True of the glyphs
    of its embedded TrueType and Type 3 fonts."""
    stack, out = [], []
    fonts = {}
    resources = page.get("/Resources")
    for name, font in (resources.get_object().get("/Font", {}) if resources else {}).items():
        fonts[name] = text_font(font, reader) if text else None
    tm = tlm = (1.0, 0.0, 0.0, 1.0, 0.0, 0.0)
    font, size, leading, char_space, word_space, hscale, rise = None, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0
    light = False
    subpaths: list[list[tuple[float, float]]] = []
    current: list[tuple[float, float]] = []
    last = (0.0, 0.0)

    def device(x, y):
        a, b, c, d, e, f = ctm
        return ((a * x + c * y + e) * scale, height - (b * x + d * y + f) * scale)

    def show(string: bytes):
        nonlocal tm
        if isinstance(font, Type3):
            for code in string:
                if code in font.glyphs:
                    m = mult(font.matrix, mult((size * hscale, 0, 0, size, 0, rise), mult(tm, ctm)))
                    out.extend(edges(font.glyphs[code], reader, scale, height, ctm=m))
                space = word_space if code == 32 else 0.0
                tm = mult((1, 0, 0, 1, (font.width(code) * size + char_space + space) * hscale, 0), tm)
            return
        for k in range(0, len(string) - 1, 2):
            gid = string[k] << 8 | string[k + 1]
            if font:
                tt, widths, default = font
                m = mult((size * hscale / tt.upem, 0, 0, size / tt.upem, 0, rise), mult(tm, ctm))
                for poly in tt.polygons(gid):
                    pts = [((m[0] * x + m[2] * y + m[4]) * scale, height - (m[1] * x + m[3] * y + m[5]) * scale)
                           for x, y in poly]
                    for i in range(len(pts)):
                        (x0, y0), (x1, y1) = pts[i], pts[(i + 1) % len(pts)]
                        if y0 != y1:
                            out.append((x0, y0, x1, y1))
                advance = font[1].get(gid, font[2]) / 1000
            else:
                advance = 0.5
            space = word_space if gid == 32 else 0.0
            tm = mult((1, 0, 0, 1, (advance * size + char_space + space) * hscale, 0), tm)

    for operands, op in ContentStream(page.get_contents(), reader).operations:
        nums = [float(v) for v in operands if isinstance(v, (int, float))]
        if op == b"BT":
            tm = tlm = (1.0, 0.0, 0.0, 1.0, 0.0, 0.0)
        elif op == b"Tf":
            font, size = fonts.get(operands[0]), float(operands[1])
        elif op == b"TL":
            leading = nums[0]
        elif op == b"Tc":
            char_space = nums[0]
        elif op == b"Tw":
            word_space = nums[0]
        elif op == b"Tz":
            hscale = nums[0] / 100
        elif op == b"Ts":
            rise = nums[0]
        elif op == b"Tm":
            tm = tlm = tuple(nums)
        elif op in (b"Td", b"TD"):
            if op == b"TD":
                leading = -nums[1]
            tm = tlm = mult((1, 0, 0, 1, nums[0], nums[1]), tlm)
        elif op == b"T*":
            tm = tlm = mult((1, 0, 0, 1, 0, -leading), tlm)
        elif op in (b"Tj", b"'", b'"'):
            if op != b"Tj":
                tm = tlm = mult((1, 0, 0, 1, 0, -leading), tlm)
            if text:
                show(bytes(operands[-1].original_bytes if hasattr(operands[-1], "original_bytes") else operands[-1]))
        elif op == b"TJ":
            for item in operands[0]:
                if isinstance(item, (int, float)):
                    tm = mult((1, 0, 0, 1, -float(item) / 1000 * size * hscale, 0), tm)
                elif text:
                    show(bytes(item.original_bytes if hasattr(item, "original_bytes") else item))
        elif op == b"q":
            stack.append((ctm, light))
        elif op == b"Q":
            ctm, light = stack.pop() if stack else (ctm, light)
        elif op in (b"g", b"rg", b"k", b"sc", b"scn") and nums:
            # a white or near-white fill (the page background of a printed web page or scan, 106/23) is not drawn
            light = (1 - nums[3]) * min(1 - c for c in nums[:3]) > 0.9 if op == b"k" and len(nums) == 4 \
                else min(nums) > 0.9
        elif op == b"cm":
            ctm = mult(tuple(nums), ctm)
        elif op == b"m":
            if current:
                subpaths.append(current)
            current, last = [device(*nums[:2])], tuple(nums[:2])
        elif op == b"l":
            current.append(device(*nums[:2]))
            last = tuple(nums[:2])
        elif op in (b"c", b"v", b"y"):
            if op == b"c":
                p1, p2, p3 = nums[0:2], nums[2:4], nums[4:6]
            elif op == b"v":
                p1, p2, p3 = last, nums[0:2], nums[2:4]
            else:
                p1, p2, p3 = nums[0:2], nums[2:4], nums[2:4]
            p0 = last
            for k in range(1, CURVE_STEPS + 1):
                t = k / CURVE_STEPS
                u = 1 - t
                x = u ** 3 * p0[0] + 3 * u * u * t * p1[0] + 3 * u * t * t * p2[0] + t ** 3 * p3[0]
                y = u ** 3 * p0[1] + 3 * u * u * t * p1[1] + 3 * u * t * t * p2[1] + t ** 3 * p3[1]
                current.append(device(x, y))
            last = tuple(p3)
        elif op == b"h":
            if current:
                subpaths.append(current)
            current = []
        elif op == b"re":
            x, y, w, h = nums
            subpaths.append([device(x, y), device(x + w, y), device(x + w, y + h), device(x, y + h)])
        elif op in FILLS or op in (b"n", b"S", b"s"):
            if op in FILLS and not light:
                for poly in subpaths + ([current] if current else []):
                    for i in range(len(poly)):
                        (x0, y0), (x1, y1) = poly[i], poly[(i + 1) % len(poly)]
                        if y0 != y1:
                            out.append((x0, y0, x1, y1))
            subpaths, current = [], []
    return out


def render(path: Path, page_number: int, scale: float, crop=None, text: bool = False) -> tuple[int, int, bytes]:
    reader = pypdf.PdfReader(str(path))
    page = reader.pages[page_number]
    width, height = float(page.mediabox.width) * scale, float(page.mediabox.height) * scale
    x_lo, y_lo, x_hi, y_hi = 0, 0, int(width), int(height)
    if crop:
        x_lo, x_hi = int(crop[0] * scale), int(crop[2] * scale)
        y_lo, y_hi = int(height - crop[3] * scale), int(height - crop[1] * scale)
    rows_of = defaultdict(list)
    for e in edges(page, reader, scale, height, text):
        for row in range(max(int(min(e[1], e[3])), y_lo), min(int(max(e[1], e[3])) + 1, y_hi)):
            rows_of[row].append(e)
    rows = []
    for row in range(y_lo, y_hi):
        pixels = bytearray(b"\xff" * (x_hi - x_lo))
        for sub in (0.25, 0.75):   # two samples per pixel row, each darkens by half
            y = row + sub
            crossings = sorted((x0 + (y - y0) * (x1 - x0) / (y1 - y0), 1 if y1 > y0 else -1)
                               for x0, y0, x1, y1 in rows_of.get(row, ()) if min(y0, y1) <= y < max(y0, y1))
            winding, start = 0, 0.0
            for x, direction in crossings:
                before, winding = winding, winding + direction
                if before == 0 and winding != 0:
                    start = x
                elif before != 0 and winding == 0:
                    for k in range(max(int(start) - x_lo, 0), min(int(x) + 1 - x_lo, len(pixels))):
                        pixels[k] = max(0, pixels[k] - 128)
        rows.append(bytes(pixels))
    return x_hi - x_lo, len(rows), b"".join(b"\x00" + r for r in rows)


def png(width: int, height: int, data: bytes) -> bytes:
    def chunk(kind, body):
        return struct.pack(">I", len(body)) + kind + body + struct.pack(">I", zlib.crc32(kind + body) & 0xFFFFFFFF)
    return (b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", width, height, 8, 0, 0, 0, 0))
            + chunk(b"IDAT", zlib.compress(data, 9)) + chunk(b"IEND", b""))


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("file", type=Path)
    parser.add_argument("page", type=int)
    parser.add_argument("out", type=Path)
    parser.add_argument("--scale", type=float, default=3.0)
    parser.add_argument("--crop", help="X0,Y0,X1,Y1 in PDF points")
    parser.add_argument("--text", action="store_true", help="also draw text set in embedded TrueType and Type 3 fonts")
    args = parser.parse_args()
    crop = [float(v) for v in args.crop.split(",")] if args.crop else None
    width, height, data = render(args.file, args.page, args.scale, crop, args.text)
    args.out.write_bytes(png(width, height, data))
    print(f"{args.out}: {width}×{height}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
