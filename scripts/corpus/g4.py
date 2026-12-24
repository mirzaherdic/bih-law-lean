#!/usr/bin/env python3
"""Renders the CCITT Group 4 (fax) images of a scanned PDF page to a PNG, so that a person or a model can read and
transcribe a page with no text layer.

  g4.py FILE.pdf PAGE OUT.png [--crop X0,Y0,X1,Y1] [--place]

rgurs.org posts the RS Zakon o održavanju premjera i katastra zemljišta 19/96 as a fax scan: each page is drawn from
13 image strips 1504 pixels wide (/CCITTFaxDecode, /K -1), and the runner has no Pillow, poppler or OCR (MH-409). This
decodes the strips (ITU-T T.6, two-dimensional coding; the white and black run-length code tables of T.4) and stacks
them in the order the page's content stream draws them, top to bottom. PAGE counts from 0; --crop is in image pixels
(origin top left). It does not recognise text. Only what the pages read so far use is supported: /K -1, or
/K 0 (T.4 one-dimensional coding: the student organisation law of Sarajevo Canton, MH-874), without /EncodedByteAlign,
the image placed full width, one strip under the other.

--place (MH-524) draws each CCITT image where the page's content stream puts it (its 'cm' matrix, unrotated) on a
canvas of the whole page, at the resolution of the page's largest CCITT image, instead of stacking the strips. The
Ministry of Health of Sarajevo Canton posts Službene novine FBiH 5/20 as a mixed raster scan (Konica Minolta, MFP
Locker): each page is a JPEG background, one CCITT image mask with most of the text (about 2000 x 2700 pixels) and a
few smaller masks for pieces printed in another shade (a 56-pixel-wide strip, a running header 2008 x 56) placed
over it. The masks are painted black where they paint. The scanner's segmentation leaves some light marks (list
dashes) in the JPEG background, so a baseline JPEG drawn on the page (/DCTDecode, after /FlateDecode if given) is
decoded too (jpeg_gray.py, luminance only) and its pixels darker than --dark (default 224 of 255) are painted black;
the background's faint shadow of the text (lighter) is not. The canvas is also chosen automatically when a page's
CCITT images differ in width.

Python 3 standard library plus the vendored pypdf wheel (requirements.txt).
"""
import argparse
import re
import struct
import sys
import zlib
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import jpeg_gray  # noqa: E402
import pdf_text  # noqa: E402,F401  (puts the vendored pypdf on sys.path and checks its version)
import pypdf  # noqa: E402


WT = """0 00110101|1 000111|2 0111|3 1000|4 1011|5 1100|6 1110|7 1111|8 10011|9 10100|10 00111|11 01000|12 001000|13 000011|14 110100|15 110101|16 101010|17 101011|18 0100111|19 0001100|20 0001000|21 0010111|22 0000011|23 0000100|24 0101000|25 0101011|26 0010011|27 0100100|28 0011000|29 00000010|30 00000011|31 00011010|32 00011011|33 00010010|34 00010011|35 00010100|36 00010101|37 00010110|38 00010111|39 00101000|40 00101001|41 00101010|42 00101011|43 00101100|44 00101101|45 00000100|46 00000101|47 00001010|48 00001011|49 01010010|50 01010011|51 01010100|52 01010101|53 00100100|54 00100101|55 01011000|56 01011001|57 01011010|58 01011011|59 01001010|60 01001011|61 00110010|62 00110011|63 00110100"""
WM = """64 11011|128 10010|192 010111|256 0110111|320 00110110|384 00110111|448 01100100|512 01100101|576 01101000|640 01100111|704 011001100|768 011001101|832 011010010|896 011010011|960 011010100|1024 011010101|1088 011010110|1152 011010111|1216 011011000|1280 011011001|1344 011011010|1408 011011011|1472 010011000|1536 010011001|1600 010011010|1664 011000|1728 010011011"""
BT = """0 0000110111|1 010|2 11|3 10|4 011|5 0011|6 0010|7 00011|8 000101|9 000100|10 0000100|11 0000101|12 0000111|13 00000100|14 00000111|15 000011000|16 0000010111|17 0000011000|18 0000001000|19 00001100111|20 00001101000|21 00001101100|22 00000110111|23 00000101000|24 00000010111|25 00000011000|26 000011001010|27 000011001011|28 000011001100|29 000011001101|30 000001101000|31 000001101001|32 000001101010|33 000001101011|34 000011010010|35 000011010011|36 000011010100|37 000011010101|38 000011010110|39 000011010111|40 000001101100|41 000001101101|42 000011011010|43 000011011011|44 000001010100|45 000001010101|46 000001010110|47 000001010111|48 000001100100|49 000001100101|50 000001010010|51 000001010011|52 000000100100|53 000000110111|54 000000111000|55 000000100111|56 000000101000|57 000001011000|58 000001011001|59 000000101011|60 000000101100|61 000001011010|62 000001100110|63 000001100111"""
BM = """64 0000001111|128 000011001000|192 000011001001|256 000001011011|320 000000110011|384 000000110100|448 000000110101|512 0000001101100|576 0000001101101|640 0000001001010|704 0000001001011|768 0000001001100|832 0000001001101|896 0000001110010|960 0000001110011|1024 0000001110100|1088 0000001110101|1152 0000001110110|1216 0000001110111|1280 0000001010010|1344 0000001010011|1408 0000001010100|1472 0000001010101|1536 0000001011010|1600 0000001011011|1664 0000001100100|1728 0000001100101"""
EM = """1792 00000001000|1856 00000001100|1920 00000001101|1984 000000010010|2048 000000010011|2112 000000010100|2176 000000010101|2240 000000010110|2304 000000010111|2368 000000011100|2432 000000011101|2496 000000011110|2560 000000011111"""


def table(*specs):
    out = {}
    for spec in specs:
        for item in spec.split("|"):
            n, code = item.split()
            out[code] = int(n)
    return out


WHITE = table(WT, WM, EM)
BLACK = table(BT, BM, EM)
MODES = {"0001": "P", "001": "H", "1": 0, "011": 1, "000011": 2, "0000011": 3, "010": -1, "000010": -2, "0000010": -3}


class Bits:
    def __init__(self, data: bytes):
        self.s = "".join(f"{b:08b}" for b in data)
        self.i = 0

    def code(self, tab):
        start = self.i
        while self.i - start < 14:
            self.i += 1
            c = self.s[start:self.i]
            if c in tab:
                return tab[c]
        raise ValueError(f"bad code at bit {start}: {self.s[start:start + 16]}")


def run(bits, tab):
    total = 0
    while True:
        n = bits.code(tab)
        total += n
        if n < 64:
            return total


def decode(data: bytes, width: int, height: int) -> list[list[int]]:
    """Rows of changing elements (positions where the colour changes, starting white→black)."""
    bits = Bits(data)
    ref = [width, width]
    rows = []
    for _ in range(height):
        cur = []
        a0, color = -1, 0
        while a0 < width:
            i = 0
            while i < len(ref) and not (ref[i] > a0 and i % 2 == color):
                i += 1
            b1 = ref[i] if i < len(ref) else width
            b2 = ref[i + 1] if i + 1 < len(ref) else width
            mode = bits.code(MODES)
            if mode == "P":
                a0 = b2
            elif mode == "H":
                start = max(a0, 0)
                r1 = run(bits, WHITE if color == 0 else BLACK)
                r2 = run(bits, BLACK if color == 0 else WHITE)
                a1 = min(start + r1, width)
                a2 = min(a1 + r2, width)
                cur += [a1, a2]
                a0 = a2
            else:
                a1 = min(max(b1 + mode, 0), width)
                cur.append(a1)
                a0 = a1
                color ^= 1
        rows.append(cur)
        ref = cur + [width, width]
    return rows


def decode_1d(data: bytes, width: int, height: int) -> list[list[int]]:
    """Rows of changing elements of Group 3 one-dimensional coding (/K 0, T.4): white and black runs in turn, starting
    white, to the full width; an end-of-line code (eleven or more 0 bits and a 1) before a row is passed over."""
    bits = Bits(data)
    rows = []
    for _ in range(height):
        one = bits.s.find("1", bits.i)
        if one - bits.i >= 11:
            bits.i = one + 1
        cur, at, color = [], 0, 0
        while at < width:
            at += run(bits, WHITE if color == 0 else BLACK)
            cur.append(min(at, width))
            color ^= 1
        rows.append(cur)
    return rows


def is_ccitt(image) -> bool:
    """Whether /CCITTFaxDecode is the image's only filter, given by name or as a list of one (46/22 on mrsri.ks.gov.ba, MH-1520)."""
    filters = image.get("/Filter")
    return image.get("/Subtype") == "/Image" and (filters == "/CCITTFaxDecode" or list(filters or ()) == ["/CCITTFaxDecode"])


def image_rows(image, name: str) -> list[bytearray]:
    """A CCITT image as rows of 0/1: /K -1 (T.6) or /K 0 (T.4, one-dimensional), without /EncodedByteAlign."""
    parms, width, height = image["/DecodeParms"], image["/Width"], image["/Height"]
    if isinstance(parms, list):
        parms = parms[0]
    k = parms.get("/K", 0)
    if k not in (-1, 0) or parms.get("/EncodedByteAlign"):
        raise SystemExit(f"{name}: only /K -1 and /K 0 without /EncodedByteAlign are supported")
    return pixels((decode if k == -1 else decode_1d)(image._data, width, height), width)


def pixels(rows: list[list[int]], width: int) -> list[bytearray]:
    """Rows of 0/1 from the changing elements (1 = black: the colour a line changes to first)."""
    out = []
    for cur in rows:
        line = bytearray(width)
        for k in range(0, len(cur) - 1, 2):
            for x in range(cur[k], min(cur[k + 1], width)):
                line[x] = 1
        if len(cur) % 2 == 1:
            for x in range(cur[-1], width):
                line[x] = 1
        out.append(line)
    return out


def page_rows(reader, index: int) -> list[bytearray]:
    """The page's strips decoded and stacked in drawing order; 1 is a black pixel."""
    page = reader.pages[index]
    xobjects = page["/Resources"].get_object()["/XObject"].get_object()
    rows: list[bytearray] = []
    for name in re.findall(rb"/(\w+) Do", page.get_contents().get_data()):
        image = xobjects["/" + name.decode()].get_object()
        if not is_ccitt(image):
            continue
        rows += image_rows(image, name.decode())
    return rows


def ctm_draws(content: bytes) -> list[tuple[str, tuple[float, ...]]]:
    """(XObject name, CTM) for each 'Do' of the content stream, following q / Q / cm."""
    out = []
    ctm = (1.0, 0.0, 0.0, 1.0, 0.0, 0.0)
    stack = []
    operands: list[bytes] = []
    for tok in re.findall(rb"/[^\s/\[\]()<>]+|[^\s/\[\]()<>]+", content):
        if tok == b"q":
            stack.append(ctm)
        elif tok == b"Q":
            ctm = stack.pop() if stack else ctm
        elif tok == b"cm":
            a, b, c, d, e, f = (float(v) for v in operands[-6:])
            A, B, C, D, E, F = ctm
            ctm = (a * A + b * C, a * B + b * D, c * A + d * C, c * B + d * D, e * A + f * C + E, e * B + f * D + F)
        elif tok == b"Do":
            out.append((operands[-1].decode().lstrip("/"), ctm))
        if tok.startswith(b"/") or re.fullmatch(rb"[-+]?[\d.]+", tok):
            operands.append(tok)
        else:
            operands = []
    return out


def jpeg_rows(image, dark: int) -> list[bytearray]:
    """A /DCTDecode image (optionally under /FlateDecode) as rows of 0/1: 1 where its luminance is below dark."""
    filters = image.get("/Filter")
    filters = [filters] if isinstance(filters, str) else list(filters)
    data = image._data
    for f in filters[:-1]:
        if f != "/FlateDecode":
            raise SystemExit(f"unsupported filter before /DCTDecode: {f}")
        data = zlib.decompress(data)
    _, _, rows = jpeg_gray.gray(data)
    return [bytearray(1 if v < dark else 0 for v in row) for row in rows]


def page_canvas(reader, index: int, dark: int = 224) -> list[bytearray]:
    """The page's CCITT images drawn where the content stream places them, on a canvas of the whole page at the
    resolution (pixels per point) of the largest of them, with the dark pixels of its baseline JPEG images (below
    dark; 0 leaves them out); 1 is a black pixel."""
    page = reader.pages[index]
    xobjects = page["/Resources"].get_object()["/XObject"].get_object()
    placed = []
    backgrounds = []
    for name, (a, b, c, d, e, f) in ctm_draws(page.get_contents().get_data()):
        image = xobjects["/" + name].get_object()
        filters = image.get("/Filter")
        if (image.get("/Subtype") == "/Image" and dark and filters is not None
                and (filters == "/DCTDecode" or (not isinstance(filters, str) and filters[-1] == "/DCTDecode"))):
            if b or c or a <= 0 or d <= 0:
                raise SystemExit(f"{name}: only unrotated images are supported")
            backgrounds.append((image, (a, d, e, f)))
            continue
        if not is_ccitt(image):
            continue
        if b or c or a <= 0 or d <= 0:
            raise SystemExit(f"{name}: only unrotated images are supported")
        values = [float(v) for v in image.get("/Decode", [0, 1])]
        placed.append((image, (a, d, e, f), values == [1.0, 0.0]))
    if not placed:
        return []
    scale = max(im["/Width"] / a for im, (a, _, _, _), _ in placed)   # pixels per point
    box = page.mediabox
    width, height = round(float(box.width) * scale), round(float(box.height) * scale)
    canvas = [bytearray(width) for _ in range(height)]
    layers = [(image, box_, image_rows(image, "image"), inv)
              for image, box_, inv in placed]
    layers += [(image, box_, jpeg_rows(image, dark), False) for image, box_ in backgrounds]
    for image, (a, d, e, f), rows, inverted in layers:
        w, h = image["/Width"], image["/Height"]
        x0, y0 = round((e - float(box.left)) * scale), round((float(box.top) - f - d) * scale)
        tw, th = max(1, round(a * scale)), max(1, round(d * scale))
        for ty in range(th):
            y = y0 + ty
            if not 0 <= y < height:
                continue
            src = rows[min(h - 1, ty * h // th)]
            line = canvas[y]
            for tx in range(tw):
                x = x0 + tx
                if 0 <= x < width and src[min(w - 1, tx * w // tw)] != inverted:
                    line[x] = 1
    return canvas


def needs_canvas(reader, index: int) -> bool:
    """True when the page's CCITT images are not strips of one width."""
    xobjects = reader.pages[index]["/Resources"].get_object()["/XObject"].get_object()
    widths = {xobjects[k].get_object()["/Width"] for k in xobjects
              if is_ccitt(xobjects[k].get_object())}
    return len(widths) > 1


def write_png(path: Path, rows: list[bytearray]) -> None:
    height, width = len(rows), len(rows[0])
    raw = bytearray()
    for row in rows:
        raw += b"\x00" + bytes(0 if p else 255 for p in row)

    def chunk(kind: bytes, data: bytes) -> bytes:
        return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data) & 0xFFFFFFFF)

    path.write_bytes(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", width, height, 8, 0, 0, 0, 0))
                     + chunk(b"IDAT", zlib.compress(bytes(raw), 9)) + chunk(b"IEND", b""))


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("pdf", type=Path)
    parser.add_argument("page", type=int)
    parser.add_argument("out", type=Path)
    parser.add_argument("--crop", help="X0,Y0,X1,Y1 in image pixels")
    parser.add_argument("--place", action="store_true", help="draw the images where the page places them")
    parser.add_argument("--dark", type=int, default=224,
                        help="with --place, paint JPEG pixels darker than this (0-255; 0: no JPEG)")
    args = parser.parse_args()
    reader = pypdf.PdfReader(str(args.pdf))
    if args.place or needs_canvas(reader, args.page):
        rows = page_canvas(reader, args.page, args.dark)
    else:
        rows = page_rows(reader, args.page)
    if not rows:
        raise SystemExit("no CCITT images on that page")
    if args.crop:
        x0, y0, x1, y1 = (int(v) for v in args.crop.split(","))
        rows = [row[x0:x1] for row in rows[y0:y1]]
    write_png(args.out, rows)
    print(f"{args.out}: {len(rows[0])} x {len(rows)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
