"""Tests for font_cmap.glyph_text (MH-308): a TrueType cmap (format 4) inverted to {glyph id: text}."""
import struct
import unittest

import font_cmap


def font_with_cmap(segments: list[tuple[int, int, int]]) -> bytes:
    """A minimal sfnt holding only a 'cmap' table: one (3, 1) format-4 subtable of (start, end, delta) segments."""
    segments = segments + [(0xFFFF, 0xFFFF, 1)]
    n = len(segments)
    body = struct.pack(f">{n}H", *[e for _, e, _ in segments]) + b"\0\0"
    body += struct.pack(f">{n}H", *[s for s, _, _ in segments])
    body += struct.pack(f">{n}h", *[d for _, _, d in segments])
    body += struct.pack(f">{n}H", *([0] * n))
    sub = struct.pack(">HHHHHHH", 4, 14 + len(body), 0, 2 * n, 0, 0, 0) + body
    cmap = struct.pack(">HH", 0, 1) + struct.pack(">HHI", 3, 1, 12) + sub
    header = struct.pack(">IHHHH", 0x00010000, 1, 16, 0, 0)
    record = struct.pack(">4sIII", b"cmap", 0, 12 + 16, len(cmap))
    return header + record + cmap


class GlyphText(unittest.TestCase):
    def test_calibri_letters(self):
        # As in the Commission's PDFs: 'њ' (U+045A) is glyph 0x327, 'о' (U+043E) 0x328, 'п' (U+043F) 0x32A.
        data = font_with_cmap([(0x043E, 0x043E, 0x328 - 0x043E), (0x043F, 0x043F, 0x32A - 0x043F),
                               (0x045A, 0x045A, 0x327 - 0x045A)])
        self.assertEqual(font_cmap.glyph_text(data), {0x327: "њ", 0x328: "о", 0x32A: "п"})

    def test_glyph_of_two_code_points_left_out(self):
        # Calibri maps one glyph to both U+002D and U+00AD: its text is not taken from the cmap.
        data = font_with_cmap([(0x002D, 0x002D, 0x372 - 0x002D), (0x00AD, 0x00AD, 0x372 - 0x00AD),
                               (0x0030, 0x0031, 0x3EC - 0x0030)])
        self.assertEqual(font_cmap.glyph_text(data), {0x3EC: "0", 0x3ED: "1"})

    def test_no_cmap(self):
        header = struct.pack(">IHHHH", 0x00010000, 0, 16, 0, 0)
        self.assertEqual(font_cmap.glyph_text(header), {})


if __name__ == "__main__":
    unittest.main()
