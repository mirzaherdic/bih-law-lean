#!/usr/bin/env python3
"""Renders the JBIG2 image of a scanned PDF page to a PNG, so that a person or a model can read and transcribe a page
with no text layer.

  jbig2.py FILE.pdf PAGE OUT.png [--crop X0,Y0,X1,Y1] [--scale N] [--rotate 0|90|180|270]

The gazette archive of Zeničko-dobojski kanton (zdk.ba) posts the issues and registers of 1997–2005 as scans, each page
one /JBIG2Decode image, and the runner has no Pillow, poppler, jbig2dec or OCR (MH-746). Those images use one kind of
segment beside the page information: an immediate lossless generic region (type 38), arithmetic coding, template 0, no
typical prediction. This decodes that (ITU-T T.88: the MQ arithmetic decoder of Annex E, the generic region
of 6.2 with its adaptive pixels) and, since MH-1464, the symbol dictionaries (6.5, type 0) and text regions (6.4, types
4, 6 and 7) of Acrobat's 'Paper Capture' scans, arithmetic coding without refinement (the Federal Geodetic
Administration's copy of the law on the survey and cadastre of real property 22/84). It refuses anything else: Huffman
coding, refinement, halftone, MMR, other templates. A generic region of unknown length (7.2.7; the scans of the Tax
Administration of RS, MH-2323) ends at its marker FF AC, and its height is the row count after it. A generic region is coded pixel by pixel, so no character is
substituted for another; a text region draws every like-looking character with one shared bitmap, so a character can
stand for another: check doubtful letters and digits against a second text. PAGE counts from 0. An image stored
inverted (/Decode [1 0]) is turned back. The image is turned as the page's /Rotate asks unless --rotate gives another
clockwise turn; --crop is in pixels of the turned image (origin top left), and --scale enlarges it by a whole number
with linear interpolation, in grey. It does not recognise text.

Python 3 standard library plus the vendored pypdf wheel (requirements.txt).
"""
import argparse
import struct
import sys
import zlib
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import pdf_text  # noqa: E402,F401  (puts the vendored pypdf on sys.path and checks its version)
import pypdf  # noqa: E402

# T.88 Table E.1: Qe, NMPS, NLPS, SWITCH
QE = [(0x5601, 1, 1, 1), (0x3401, 2, 6, 0), (0x1801, 3, 9, 0), (0x0AC1, 4, 12, 0), (0x0521, 5, 29, 0),
      (0x0221, 38, 33, 0), (0x5601, 7, 6, 1), (0x5401, 8, 14, 0), (0x4801, 9, 14, 0), (0x3801, 10, 14, 0),
      (0x3001, 11, 17, 0), (0x2401, 12, 18, 0), (0x1C01, 13, 20, 0), (0x1601, 29, 21, 0), (0x5601, 15, 14, 1),
      (0x5401, 16, 14, 0), (0x5101, 17, 15, 0), (0x4801, 18, 16, 0), (0x3801, 19, 17, 0), (0x3401, 20, 18, 0),
      (0x3001, 21, 19, 0), (0x2801, 22, 19, 0), (0x2401, 23, 20, 0), (0x2201, 24, 21, 0), (0x1C01, 25, 22, 0),
      (0x1801, 26, 23, 0), (0x1601, 27, 24, 0), (0x1401, 28, 25, 0), (0x1201, 29, 26, 0), (0x1101, 30, 27, 0),
      (0x0AC1, 31, 28, 0), (0x09C1, 32, 29, 0), (0x08A1, 33, 30, 0), (0x0521, 34, 31, 0), (0x0441, 35, 32, 0),
      (0x02A1, 36, 33, 0), (0x0221, 37, 34, 0), (0x0141, 38, 35, 0), (0x0111, 39, 36, 0), (0x0085, 40, 37, 0),
      (0x0049, 41, 38, 0), (0x0025, 42, 39, 0), (0x0015, 43, 40, 0), (0x0009, 44, 41, 0), (0x0005, 45, 42, 0),
      (0x0001, 45, 43, 0), (0x5601, 46, 46, 0)]

# T.88 Figure 3 (template 0): the fixed pixels of the context as (dx, dy), bit 0 first; None stands for adaptive pixel
# A1, A2, A3, A4 in that order of appearance below.
FIXED = [(-1, 0), (-2, 0), (-3, 0), (-4, 0), "A1", (2, -1), (1, -1), (0, -1), (-1, -1), (-2, -1), "A2", "A3",
         (1, -2), (0, -2), (-1, -2), "A4"]


class Arithmetic:
    """The MQ decoder (T.88 Annex E.3)."""

    def __init__(self, data: bytes):
        self.data = data
        self.at = 0
        self.c = self.byte(0) << 16
        self.ct = 0
        self.fill()
        self.c <<= 7
        self.ct -= 7
        self.a = 0x8000

    def byte(self, i: int) -> int:
        return self.data[i] if i < len(self.data) else 0xFF

    def fill(self) -> None:
        if self.byte(self.at) == 0xFF:
            if self.byte(self.at + 1) > 0x8F:
                self.c += 0xFF00
                self.ct = 8
            else:
                self.at += 1
                self.c += self.byte(self.at) << 9
                self.ct = 7
        else:
            self.at += 1
            self.c += self.byte(self.at) << 8
            self.ct = 8

    def bit(self, index: list, mps: list, context: int) -> int:
        qe, nmps, nlps, switch = QE[index[context]]
        self.a -= qe
        if (self.c >> 16) & 0xFFFF < qe:
            lps = self.a >= qe
            self.a = qe
        else:
            self.c -= qe << 16
            if self.a & 0x8000:
                return mps[context]
            lps = self.a < qe
        value = mps[context]
        if lps:
            value ^= 1
            if switch:
                mps[context] ^= 1
            index[context] = nlps
        else:
            index[context] = nmps
        while True:
            if self.ct == 0:
                self.fill()
            self.a <<= 1
            self.c = (self.c << 1) & 0xFFFFFFFF
            self.ct -= 1
            if self.a & 0x8000:
                return value


class Integers:
    """The arithmetic integer decoders (T.88 Annex A), one set of contexts per procedure name, and the symbol id's."""

    # (bits of the value, offset) by the length of the prefix 0, 10, 110, …
    RANGES = [(2, 0), (4, 4), (6, 20), (8, 84), (12, 340), (32, 4436)]

    def __init__(self, decoder: Arithmetic):
        self.decoder = decoder
        self.contexts = {}

    def read(self, name: str) -> int | None:
        """The next integer of the procedure, None for the out-of-band value."""
        index, mps = self.contexts.setdefault(name, ([0] * 512, [0] * 512))
        previous = 1

        def bit() -> int:
            nonlocal previous
            value = self.decoder.bit(index, mps, previous)
            previous = previous << 1 | value if previous < 256 else ((previous << 1 | value) & 511) | 256
            return value

        sign, prefix = bit(), 0
        while prefix < 5 and bit():
            prefix += 1
        length, value = self.RANGES[prefix][0], 0
        for _ in range(length):
            value = value << 1 | bit()
        value += self.RANGES[prefix][1]
        if sign:
            return -value if value else None
        return value

    def symbol(self, length: int) -> int:
        index, mps = self.contexts.setdefault("IAID", ([0] * (1 << length + 1), [0] * (1 << length + 1)))
        previous = 1
        for _ in range(length):
            previous = previous << 1 | self.decoder.bit(index, mps, previous)
        return previous - (1 << length)


def symbol_dictionary(body: bytes) -> list:
    """The bitmaps a symbol dictionary segment exports (6.5), one that builds on no other dictionary."""
    flags = struct.unpack(">H", body[:2])[0]
    if flags:
        raise ValueError(f"symbol dictionary flags {flags:#x} not supported")
    pairs = struct.unpack(">8b", body[2:10])
    exported, new = struct.unpack(">II", body[10:18])
    decoder = Arithmetic(body[18:])
    integers, contexts = Integers(decoder), ([0] * 65536, [0] * 65536)
    symbols, height = [], 0
    while len(symbols) < new:
        height += integers.read("IADH")
        width = 0
        while (step := integers.read("IADW")) is not None:
            width += step
            symbols.append(generic_region(b"", width, height, list(zip(pairs[::2], pairs[1::2])), decoder, contexts))
    out, at, keep = [], 0, False
    while at < len(symbols):
        run = integers.read("IAEX")
        out += symbols[at:at + run] if keep else []
        at, keep = at + run, not keep
    if len(out) != exported or len(symbols) != new:
        raise ValueError(f"symbol dictionary: {len(out)} symbols exported, {exported} expected")
    return out


def text_region(body: bytes, symbols: list, page: list) -> None:
    """Draws a text region (6.4) on the page: strips of one row, symbols placed by their top left corner."""
    width, height, left, top, operator, flags, count = struct.unpack(">IIIIBHI", body[:23])
    if flags != 0x10 or operator & 7 not in (0, 2):
        raise ValueError(f"text region flags {flags:#x}, operator {operator} not supported")
    integers = Integers(Arithmetic(body[23:]))
    length = (len(symbols) - 1).bit_length()
    region = [bytearray(width) for _ in range(height)]
    row, first, drawn = -integers.read("IADT"), 0, 0
    while drawn < count:
        row += integers.read("IADT")
        first += integers.read("IAFS")
        at = first
        while True:
            symbol = symbols[integers.symbol(length)]
            for dy, line in enumerate(symbol):
                for dx, value in enumerate(line):
                    if value and 0 <= row + dy < height and 0 <= at + dx < width:
                        region[row + dy][at + dx] = 1
            drawn += 1
            step = integers.read("IADS")
            if step is None:
                break
            at += (len(symbol[0]) if symbol else 0) - 1 + step
    combine(page, region, left, top, operator)


def combine(page: list, region: list, left: int, top: int, operator: int) -> None:
    """Puts a region on the page: OR, or XOR when the operator is 2."""
    for y, row in enumerate(region[:max(0, len(page) - top)]):
        line = page[top + y]
        for x, value in enumerate(row[:max(0, len(line) - left)]):
            line[left + x] = line[left + x] ^ value if operator & 7 else line[left + x] | value


def generic_region(data: bytes, width: int, height: int, adaptive: list, decoder=None,
                   contexts=None) -> list[bytearray]:
    """The bitmap of a template 0 generic region, one byte (0 or 1, 1 is black) per pixel. A symbol of a dictionary is
    read from the dictionary's own `decoder` and `contexts`."""
    pixels = [adaptive[int(p[1]) - 1] if isinstance(p, str) else p for p in FIXED]
    if any(dy > 0 or dy < -2 or (dy == 0 and dx >= 0) or abs(dx) > 8 for dx, dy in pixels):
        raise ValueError(f"adaptive pixels not supported: {adaptive}")
    decoder = decoder or Arithmetic(data)
    index, mps = contexts or ([0] * 65536, [0] * 65536)
    pad = 8
    blank = bytearray(width + 2 * pad)
    rows = [blank, blank]
    taps = [(1 << n, dx, -dy) for n, (dx, dy) in enumerate(pixels)]
    bit = decoder.bit
    for _ in range(height):
        row = bytearray(width + 2 * pad)
        lines = (row, rows[-1], rows[-2])
        reads = [(weight, dx, lines[up]) for weight, dx, up in taps]
        for x in range(pad, width + pad):
            context = 0
            for weight, dx, line in reads:
                if line[x + dx]:
                    context |= weight
            if bit(index, mps, context):
                row[x] = 1
        rows.append(row)
    return [r[pad:-pad] for r in rows[2:]]


def segments(data: bytes):
    """(type, data) of each segment of a PDF's embedded JBIG2 stream (T.88 7.2: no file header)."""
    at = 0
    while at < len(data):
        number, flags = struct.unpack(">IB", data[at:at + 5])
        at += 5
        count = data[at] >> 5
        if count == 7:
            count = struct.unpack(">I", data[at:at + 4])[0] & 0x1FFFFFFF
            at += 4 + (count + 8) // 8
        else:
            at += 1
        at += count * (1 if number <= 256 else 2 if number <= 65536 else 4)
        at += 4 if flags & 0x40 else 1
        length = struct.unpack(">I", data[at:at + 4])[0]
        at += 4
        if length == 0xFFFFFFFF:   # 7.2.7: allowed for an immediate generic region alone, which ends FF AC and a row count
            end = data.find(b"\xff\xac", at + 26)
            if flags & 63 != 38 or end < 0:
                raise ValueError("a segment of unknown length is supported only for an arithmetic-coded generic region")
            rows = data[end + 2:end + 6]
            yield 38, data[at:at + 4] + rows + data[at + 8:end + 2]
            at = end + 6
            continue
        yield flags & 63, data[at:at + length]
        at += length


def decode(data: bytes) -> list[bytearray]:
    """The page bitmap of an embedded JBIG2 stream made of generic regions and text regions."""
    page, symbols = None, []
    for kind, body in segments(data):
        if kind == 48:
            width, height = struct.unpack(">II", body[:8])
            if height == 0xFFFFFFFF or body[16] & 4:
                raise ValueError("striped or black pages are not supported")
            page = [bytearray(width) for _ in range(height)]
        elif kind in (36, 38, 39):
            width, height, left, top, operator = struct.unpack(">IIIIB", body[:17])
            if page is None or body[17] & 0x0F or operator & 7 not in (0, 2):
                raise ValueError(f"generic region flags {body[17]:#x}, operator {operator} not supported")
            pairs = struct.unpack(">8b", body[18:26])
            region = generic_region(body[26:], width, height, list(zip(pairs[::2], pairs[1::2])))
            combine(page, region, left, top, operator)
        elif kind == 0:
            if symbols:
                raise ValueError("more than one symbol dictionary is not supported")
            symbols = symbol_dictionary(body)
        elif kind in (4, 6, 7) and page is not None and symbols:
            text_region(body, symbols, page)
        elif kind not in (49, 50, 51):
            raise ValueError(f"JBIG2 segment type {kind} is not supported")
    if page is None:
        raise ValueError("no page information segment")
    return page


def turn(rows: list, degrees: int) -> list:
    """The bitmap turned clockwise."""
    for _ in range(degrees // 90 % 4):
        rows = [bytearray(column) for column in zip(*rows[::-1])]
    return rows


def page_bitmap(path, number: int, degrees: int | None = None) -> list[bytearray]:
    page = pypdf.PdfReader(str(path)).pages[number]
    images = [x.get_object() for x in page["/Resources"]["/XObject"].values()]
    images = [x for x in images if "/JBIG2Decode" in str(x.get("/Filter"))]
    if len(images) != 1:
        raise ValueError(f"page {number}: {len(images)} JBIG2 images, expected 1")
    parameters = images[0].get("/DecodeParms")
    parameters = parameters.get_object() if parameters is not None else {}
    shared = parameters.get("/JBIG2Globals") if hasattr(parameters, "get") else None
    shared = shared.get_object() if shared is not None else None
    prefix = shared.get_data() if hasattr(shared, "get_data") else b""
    rows = decode(prefix + images[0]._data)
    if [int(v) for v in images[0].get("/Decode", (0, 1))] == [1, 0]:
        rows = [bytearray(1 - v for v in row) for row in rows]
    return turn(rows, page.get("/Rotate", 0) if degrees is None else degrees)


def grey(rows: list, scale: int) -> list[bytes]:
    """Grey rows (0 black), enlarged by linear interpolation."""
    plain = [bytes(0 if v else 255 for v in row) for row in rows]
    if scale == 1:
        return plain
    wide = []
    for row in plain:
        after = row[1:] + row[-1:]
        out = bytearray()
        for a, b in zip(row, after):
            out += bytes((a * (scale - k) + b * k) // scale for k in range(scale)) if a != b else bytes([a]) * scale
        wide.append(bytes(out))
    result = []
    for a, b in zip(wide, wide[1:] + wide[-1:]):
        for k in range(scale):
            result.append(a if a == b or not k else bytes((p * (scale - k) + q * k) // scale for p, q in zip(a, b)))
    return result


def png(rows: list[bytes]) -> bytes:
    def chunk(name: bytes, body: bytes) -> bytes:
        return struct.pack(">I", len(body)) + name + body + struct.pack(">I", zlib.crc32(name + body))
    header = struct.pack(">IIBBBBB", len(rows[0]), len(rows), 8, 0, 0, 0, 0)
    return (b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", header)
            + chunk(b"IDAT", zlib.compress(b"".join(b"\0" + r for r in rows), 6)) + chunk(b"IEND", b""))


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("pdf")
    parser.add_argument("page", type=int)
    parser.add_argument("out")
    parser.add_argument("--crop", help="X0,Y0,X1,Y1 in pixels of the turned image")
    parser.add_argument("--scale", type=int, default=1)
    parser.add_argument("--rotate", type=int, choices=(0, 90, 180, 270))
    args = parser.parse_args()
    rows = page_bitmap(args.pdf, args.page, args.rotate)
    print(f"page {args.page}: {len(rows[0])} x {len(rows)} pixels")
    if args.crop:
        x0, y0, x1, y1 = (int(v) for v in args.crop.split(","))
        rows = [row[x0:x1] for row in rows[y0:y1]]
    Path(args.out).write_bytes(png(grey(rows, args.scale)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
