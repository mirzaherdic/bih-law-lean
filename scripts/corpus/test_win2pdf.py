"""Offline tests for win2pdf.py and the outline hook of pdf_text.py: python3 -m unittest discover -s scripts/corpus"""
import unittest

import pdf_text
import win2pdf
from pdf_text import Piece


def box(n: int, x0: float, y0: float, x1: float, y1: float) -> list[tuple[float, float]]:
    """A closed subpath of n points inside the box (only the point count and the extent matter)."""
    corners = [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]
    return [corners[i % 4] for i in range(n)]


SIZE = 10.0
C_BASE = box(21, 0, 0, 5, 5.4)            # lower-case c, x-height 0.54 em
CARON = box(8, 1, 6.4, 4, 7.3)            # above it


class Outline(unittest.TestCase):
    def test_letters_by_point_counts(self):
        self.assertEqual(win2pdf.outline([CARON, C_BASE], SIZE), "č")
        self.assertEqual(win2pdf.outline([box(5, 2, 6.4, 4, 7.3), C_BASE], SIZE), "ć")
        self.assertEqual(win2pdf.outline([CARON, box(35, 0, 0, 4.4, 5.4)], SIZE), "š")
        self.assertEqual(win2pdf.outline([box(10, 1, 1, 3, 5), box(23, 0, 0, 5.5, 7.3)], SIZE), "đ")

    def test_bold_letters_of_14_03(self):
        # MH-320: the bold š, ž, Ć of the Brčko Zakon o sprečavanju pranja novca 14/03.
        self.assertEqual(win2pdf.outline([CARON, box(28, 0, 0, 4.8, 5.4)], SIZE), "š")
        self.assertEqual(win2pdf.outline([CARON, box(15, 0, 0, 4.7, 5.4)], SIZE), "ž")
        self.assertEqual(win2pdf.outline([box(5, 2, 8.6, 4, 9.4), box(20, 0, 0, 6.3, 7.4)], SIZE), "Ć")

    def test_times_of_14_03(self):
        # MH-2332: the Times of the Brčko Zakon o zaštiti od klevete 14/03.
        self.assertEqual(win2pdf.outline([CARON, box(22, 0, 0, 4, 4.7)], SIZE), "č")
        self.assertEqual(win2pdf.outline([box(5, 2, 6.4, 4, 7.3), box(22, 0, 0, 4, 4.7)], SIZE), "ć")
        self.assertEqual(win2pdf.outline([CARON, box(34, 0, 0, 3.5, 4.7)], SIZE), "š")
        self.assertEqual(win2pdf.outline([CARON, box(19, 0, 0, 4, 4.5)], SIZE), "ž")
        self.assertEqual(win2pdf.outline([box(11, 1, 1, 3, 4), box(33, 0, 0, 5, 6.8)], SIZE), "đ")

    def test_headings_of_5_01(self):
        # MH-3141: the headings of the Brčko Zakon o platnim transakcijama 5/01; Ž and bold ž share (8, 18).
        self.assertEqual(win2pdf.outline([box(5, 2, 8.0, 4, 9.0), box(27, 0, 0, 6.3, 6.8)], SIZE), "Ć")
        self.assertEqual(win2pdf.outline([box(8, 1, 8.0, 4, 9.0), box(41, 0, 0, 4.4, 6.8)], SIZE), "Š")
        self.assertEqual(win2pdf.outline([box(8, 1, 8.0, 4, 9.1), box(18, 0, 0, 6.3, 6.8)], SIZE), "Ž")
        self.assertEqual(win2pdf.outline([CARON, box(18, 0, 0, 4.1, 4.7)], SIZE), "ž")
        self.assertEqual(win2pdf.outline([box(10, 1, 1, 3, 4), box(30, 0, 0, 5, 6.8)], SIZE), "đ")

    def test_short_capital_is_lower_case(self):
        # The bold č has the point counts of the regular Č (8, 20) but the height of a lower-case letter.
        self.assertEqual(win2pdf.outline([CARON, box(20, 0, 0, 4.9, 5.4)], SIZE), "č")
        self.assertEqual(win2pdf.outline([box(8, 2, 8.8, 5, 9.4), box(20, 0, 0, 7, 7.4)], SIZE), "Č")

    def test_courier_of_11_01(self):
        # MH-392: the Courier of the Brčko Zakon o registru zemljišta 11/01. Caron and acute accent both have 14 points;
        # a caron is a V (lowest point in the middle), an acute a stroke whose lowest point is at the left.
        caron = [(1, 6.6), (2.5, 5.6), (4, 6.6)] + [(2.5, 5.6)] * 11
        acute = [(1, 5.6), (4, 6.6)] + [(1, 5.6)] * 12
        c_base = box(30, 0, 0, 4.5, 4.6)
        self.assertEqual(win2pdf.outline([caron, c_base], SIZE), "č")
        self.assertEqual(win2pdf.outline([acute, c_base], SIZE), "ć")
        self.assertEqual(win2pdf.outline([caron, box(46, 0, 0, 4, 4.6)], SIZE), "š")
        self.assertEqual(win2pdf.outline([caron, box(21, 0, 0, 4, 4.6)], SIZE), "ž")
        self.assertEqual(win2pdf.outline([acute, box(46, 0, 0, 4, 4.6)], SIZE), win2pdf.UNKNOWN)   # no "ś"
        # capitals by height (at least 0.72 em): the Č of "Član" is 0.83 em tall
        cap_caron = [(1, 8.3), (2.5, 7.3), (4, 8.3)] + [(2.5, 7.3)] * 10
        self.assertEqual(win2pdf.outline([cap_caron, box(38, 0, 0, 5, 6.6)], SIZE), "Č")
        self.assertEqual(win2pdf.outline([box(10, 1, 0.5, 3, 3), box(42, 0, 0, 5, 6.3)], SIZE), "đ")

    def test_en_dash(self):
        self.assertEqual(win2pdf.outline([box(7, 0, 2.5, 5.5, 3.2)], SIZE), "–")
        self.assertEqual(win2pdf.outline([box(7, 0, 2.5, 10, 3.2)], SIZE), win2pdf.UNKNOWN)

    def test_diacritic_must_be_above(self):
        self.assertEqual(win2pdf.outline([box(8, 1, 0, 4, 1), C_BASE], SIZE), win2pdf.UNKNOWN)

    def test_unknown_path(self):
        self.assertEqual(win2pdf.outline([box(17, 0, 0, 7, 7)], SIZE), win2pdf.UNKNOWN)

    def test_quotation_marks(self):
        # Opening “: flat bottom, tail rising to the right; closing ”: square top, tail down to a point at the left.
        opening = [(1, 0), (3, 0), (3, 1), (2.5, 2.4), (2, 2.2), (1.5, 1.5), (1, 1), (1, 0.5), (1, 0.2), (1, 0)]
        closing = [(1.2, 2.4), (3, 2.4), (3, 1.5), (2.5, 0.6), (0.8, 0), (1.4, 0.7), (1.8, 1.2), (1.2, 1.4), (1.2, 2), (1.2, 2.4)]
        shift = [(x + 3, y) for x, y in opening]
        self.assertEqual(win2pdf.outline([opening, shift], SIZE), ("“", 0.45))
        self.assertEqual(win2pdf.outline([closing, [(x + 3, y) for x, y in closing]], SIZE), ("”", 0.45))
        self.assertEqual(win2pdf.outline([closing], SIZE), ("’", 0.45))


class Hook(unittest.TestCase):
    def reader(self):
        reader = pdf_text.PageReader(None, win2pdf.outline)
        reader.pieces = [Piece(0, 5, 100, SIZE, "Helvetica", "B"), Piece(5, 8, 100, SIZE, "Helvetica", "r")]
        return reader

    def test_letter_joins_the_line(self):
        reader = self.reader()
        reader.outline_piece([[(x + 8, y + 100) for x, y in CARON], [(x + 8, y + 100) for x, y in C_BASE]], [])
        reader.pieces.append(Piece(13, 18, 100, SIZE, "Helvetica", "k"))
        self.assertEqual(pdf_text.to_lines(reader.pieces)[0].text, "Brčk")

    def test_line_start_letter_takes_its_own_baseline(self):
        # A capital drawn at the start of the next line (88): placed there, not on the line of the last glyph.
        reader = self.reader()
        cap = [box(8, 2, 8.8, 5, 9.6), box(20, 0, 0, 7, 7.4)]
        reader.outline_piece([[(x, y + 88) for x, y in sub] for sub in cap], [])
        reader.pieces.append(Piece(7, 10, 88, SIZE, "Helvetica", "l"))
        self.assertEqual([line.text for line in pdf_text.to_lines(reader.pieces)], ["Br", "Čl"])

    def test_without_outline_paths_are_ignored(self):
        reader = pdf_text.PageReader(None)
        self.assertIsNone(reader.outline)


if __name__ == "__main__":
    unittest.main()
