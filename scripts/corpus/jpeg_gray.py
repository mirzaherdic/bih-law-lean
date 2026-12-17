#!/usr/bin/env python3
"""Decodes the luminance (Y) of a baseline JPEG, so that g4.py can draw the background of a mixed raster scan (MH-524).

The Ministry of Health of Sarajevo Canton's scan of Službene novine FBiH 5/20 (Konica Minolta MRC) puts most of the
text in CCITT masks, but the scanner's segmentation leaves some light marks (list dashes) in the page's JPEG
background (baseline, 4:2:0, quality 30). The runner has no Pillow or libjpeg, so this decodes what such a file uses:
baseline sequential DCT (SOF0), 8-bit samples, Huffman tables, any sampling factors, restart markers. Only Y is
reconstructed (the chroma blocks are decoded and dropped). Not progressive or arithmetic-coded JPEG.

  gray(data) -> (width, height, rows): rows of 0..255 luminance values.

Python 3 standard library.
"""
import math
import struct

ZIGZAG = [0, 1, 8, 16, 9, 2, 3, 10, 17, 24, 32, 25, 18, 11, 4, 5, 12, 19, 26, 33, 40, 48, 41, 34, 27, 20, 13, 6, 7,
          14, 21, 28, 35, 42, 49, 56, 57, 50, 43, 36, 29, 22, 15, 23, 30, 37, 44, 51, 58, 59, 52, 45, 38, 31, 39, 46,
          53, 60, 61, 54, 47, 55, 62, 63]
COS = [[(math.sqrt(0.5) if u == 0 else 1.0) * math.cos((2 * x + 1) * u * math.pi / 16) / 2 for u in range(8)]
       for x in range(8)]


def huffman(lengths: bytes, values: bytes) -> dict[tuple[int, int], int]:
    """(code length, code) -> value, from a DHT segment's counts and symbols."""
    table, code, k = {}, 0, 0
    for length in range(1, 17):
        for _ in range(lengths[length - 1]):
            table[(length, code)] = values[k]
            code += 1
            k += 1
        code <<= 1
    return table


class Reader:
    """Bits of the entropy-coded segment, with the 0xFF00 stuffing removed; stops at a marker."""

    def __init__(self, data: bytes, pos: int):
        self.data, self.pos, self.acc, self.n = data, pos, 0, 0

    def bit(self) -> int:
        if self.n == 0:
            b = self.data[self.pos] if self.pos < len(self.data) else 0
            if b == 0xFF:
                nxt = self.data[self.pos + 1] if self.pos + 1 < len(self.data) else 0
                if nxt == 0:
                    self.pos += 2
                else:      # a marker: feed ones (the decoder should not need them)
                    b = 0xFF
            else:
                self.pos += 1
            self.acc, self.n = b, 8
        self.n -= 1
        return (self.acc >> self.n) & 1

    def bits(self, count: int) -> int:
        v = 0
        for _ in range(count):
            v = (v << 1) | self.bit()
        return v

    def decode(self, table: dict[tuple[int, int], int]) -> int:
        code = 0
        for length in range(1, 17):
            code = (code << 1) | self.bit()
            if (length, code) in table:
                return table[(length, code)]
        raise ValueError("bad Huffman code")

    def restart(self) -> None:
        """Skips to the byte after the next RSTn marker."""
        self.n = 0
        while self.pos + 1 < len(self.data) and not (self.data[self.pos] == 0xFF
                                                      and 0xD0 <= self.data[self.pos + 1] <= 0xD7):
            self.pos += 1
        self.pos += 2


def extend(v: int, size: int) -> int:
    return v - (1 << size) + 1 if size and v < (1 << (size - 1)) else v


def idct(coef: list[int]) -> list[float]:
    """8 x 8 inverse DCT (separable), level-shifted; a block with only its DC term is flat."""
    if not any(coef[1:]):
        return [coef[0] / 8 + 128] * 64
    tmp = [0.0] * 64
    for y in range(8):
        row = coef[y * 8:y * 8 + 8]
        for x in range(8):
            c = COS[x]
            tmp[y * 8 + x] = sum(c[u] * row[u] for u in range(8) if row[u])
    out = [0.0] * 64
    for x in range(8):
        col = [tmp[v * 8 + x] for v in range(8)]
        for y in range(8):
            c = COS[y]
            out[y * 8 + x] = sum(c[v] * col[v] for v in range(8) if col[v]) + 128
    return out


def gray(data: bytes) -> tuple[int, int, list[bytearray]]:
    if data[:2] != b"\xff\xd8":
        raise ValueError("not a JPEG")
    pos = 2
    quant: dict[int, list[int]] = {}
    tables: dict[tuple[int, int], dict] = {}
    restart_interval = 0
    frame = None
    while True:
        while data[pos] != 0xFF:
            pos += 1
        marker = data[pos + 1]
        pos += 2
        if marker in (0xD8, 0x01) or 0xD0 <= marker <= 0xD7:
            continue
        length = struct.unpack(">H", data[pos:pos + 2])[0]
        seg = data[pos + 2:pos + length]
        if marker == 0xDB:
            i = 0
            while i < len(seg):
                precision, ident = seg[i] >> 4, seg[i] & 15
                if precision:
                    quant[ident] = list(struct.unpack(">64H", seg[i + 1:i + 129]))
                    i += 129
                else:
                    quant[ident] = list(seg[i + 1:i + 65])
                    i += 65
        elif marker == 0xC4:
            i = 0
            while i < len(seg):
                kind, ident = seg[i] >> 4, seg[i] & 15
                lengths = seg[i + 1:i + 17]
                total = sum(lengths)
                tables[(kind, ident)] = huffman(lengths, seg[i + 17:i + 17 + total])
                i += 17 + total
        elif marker == 0xDD:
            restart_interval = struct.unpack(">H", seg[:2])[0]
        elif marker == 0xC0 or marker == 0xC1:
            height, width = struct.unpack(">HH", seg[1:5])
            comps = [(seg[6 + 3 * k], seg[7 + 3 * k] >> 4, seg[7 + 3 * k] & 15, seg[8 + 3 * k]) for k in range(seg[5])]
            frame = (width, height, comps)
        elif 0xC2 <= marker <= 0xCF and marker not in (0xC4, 0xC8, 0xCC):
            raise ValueError(f"unsupported JPEG process (SOF{marker - 0xC0})")
        elif marker == 0xDA:
            pos += length
            break
        elif marker == 0xD9:
            raise ValueError("no scan")
        pos += length
    if frame is None:
        raise ValueError("no frame header")
    width, height, comps = frame
    scan = [(seg[1 + 2 * k], seg[2 + 2 * k] >> 4, seg[2 + 2 * k] & 15) for k in range(seg[0])]
    hmax, vmax = max(c[1] for c in comps), max(c[2] for c in comps)
    mcux, mcuy = -(-width // (8 * hmax)), -(-height // (8 * vmax))
    by_id = {c[0]: c for c in comps}
    luma_id = comps[0][0]
    _, h0, v0, _ = by_id[luma_id]
    bw = mcux * h0 * 8
    plane = [bytearray(bw) for _ in range(mcuy * v0 * 8)]
    reader = Reader(data, pos)
    pred = {c[0]: 0 for c in comps}
    count = 0
    for my in range(mcuy):
        for mx in range(mcux):
            if restart_interval and count and count % restart_interval == 0:
                reader.restart()
                pred = {c[0]: 0 for c in comps}
            count += 1
            for ident, dc_id, ac_id in scan:
                _, h, v, q = by_id[ident]
                for by in range(v):
                    for bx in range(h):
                        coef = [0] * 64
                        size = reader.decode(tables[(0, dc_id)])
                        pred[ident] += extend(reader.bits(size), size)
                        coef[0] = pred[ident] * quant[q][0]
                        k = 1
                        while k < 64:
                            rs = reader.decode(tables[(1, ac_id)])
                            r, s = rs >> 4, rs & 15
                            if s == 0:
                                if r != 15:
                                    break
                                k += 16
                                continue
                            k += r
                            coef[ZIGZAG[k]] = extend(reader.bits(s), s) * quant[q][k]
                            k += 1
                        if ident != luma_id:
                            continue
                        block = idct(coef)
                        x0, y0 = (mx * h + bx) * 8, (my * v + by) * 8
                        for y in range(8):
                            line = plane[y0 + y]
                            for x in range(8):
                                line[x0 + x] = min(255, max(0, round(block[y * 8 + x])))
    return width, height, [row[:width] for row in plane[:height]]
