#!/usr/bin/env python3
"""Renders a PDF page whose text is drawn as filled vector outlines (no text layer) to a greyscale PNG.

  render_outlines.py FILE.pdf PAGE OUT.png [--scale 3] [--crop X0,Y0,X1,Y1]

Some gazette pages posted by cantonal bodies carry no text: the printer converted the glyphs to curves
(Službene novine Kantona Sarajevo 1/18 on kuip.ks.gov.ba, MH-226). pdf_text.py finds nothing to read there
and there are no images to OCR. This draws the page's filled paths (m, l, c, v, y, re, h; fill operators
f, F, f*, B, b) with the non-zero winding rule, so that a person or a model can read the rendering and
transcribe it. It does not recognise text. PAGE counts from 0; --crop is in PDF points (origin bottom left),
--scale in pixels per point. Strokes, images, text and clipping are ignored.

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


def edges(page, reader, scale: float, height: float) -> list[tuple[float, float, float, float]]:
    """Edges (x0, y0, x1, y1) in pixels (y down) of every filled path on the page."""
    ctm, stack, out = (1.0, 0.0, 0.0, 1.0, 0.0, 0.0), [], []
    subpaths: list[list[tuple[float, float]]] = []
    current: list[tuple[float, float]] = []
    last = (0.0, 0.0)

    def device(x, y):
        a, b, c, d, e, f = ctm
        return ((a * x + c * y + e) * scale, height - (b * x + d * y + f) * scale)

    for operands, op in ContentStream(page.get_contents(), reader).operations:
        nums = [float(v) for v in operands if isinstance(v, (int, float))]
        if op == b"q":
            stack.append(ctm)
        elif op == b"Q":
            ctm = stack.pop() if stack else ctm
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
            if op in FILLS:
                for poly in subpaths + ([current] if current else []):
                    for i in range(len(poly)):
                        (x0, y0), (x1, y1) = poly[i], poly[(i + 1) % len(poly)]
                        if y0 != y1:
                            out.append((x0, y0, x1, y1))
            subpaths, current = [], []
    return out


def render(path: Path, page_number: int, scale: float, crop=None) -> tuple[int, int, bytes]:
    reader = pypdf.PdfReader(str(path))
    page = reader.pages[page_number]
    width, height = float(page.mediabox.width) * scale, float(page.mediabox.height) * scale
    x_lo, y_lo, x_hi, y_hi = 0, 0, int(width), int(height)
    if crop:
        x_lo, x_hi = int(crop[0] * scale), int(crop[2] * scale)
        y_lo, y_hi = int(height - crop[3] * scale), int(height - crop[1] * scale)
    rows_of = defaultdict(list)
    for e in edges(page, reader, scale, height):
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
    args = parser.parse_args()
    crop = [float(v) for v in args.crop.split(",")] if args.crop else None
    width, height, data = render(args.file, args.page, args.scale, crop)
    args.out.write_bytes(png(width, height, data))
    print(f"{args.out}: {width}×{height}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
