#!/usr/bin/env python3
"""Tests of rs_rehabilitation_annexes_49_23.py and the outline_text.py options it uses (MH-473), on fictional glyphs
(no network, no PDF)."""
import sys
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import outline_text as ot  # noqa: E402
import rs_rehabilitation_annexes_49_23 as ra  # noqa: E402

TABLE = {"A": {"char": "а", "xheight": True}, "I": {"char": "и"}, "N": {"char": "н"}, "E": {"char": "е", "xheight": True}}


def glyph(key, x0, x1, top=4.0, base=100.0):
    return {"kind": "o", "key": key, "x0": x0, "x1": x1, "y0": base, "y1": base + top}


def word(keys, x, top=4.0):
    """Glyphs 3 pt wide, 0.3 pt apart; returns (glyphs, the x after the last)."""
    out = []
    for k in keys:
        out.append(glyph(k, x, x + 3.0, top))
        x += 3.3
    return out, x - 0.3


class OneLetterWords(unittest.TestCase):
    def line(self):
        # 'нане и нане,' with no text space at all (the comma is text, so the line has a text layer), the one-letter
        # word 2.5 pt from each neighbour
        a, x = word("NANE", 0.0)
        b, x = word("I", x + 2.5)
        c, x = word("NANE", x + 2.5)
        comma = {"kind": "t", "ch": ",", "x0": x + 0.1, "x1": x + 1.5, "y0": 100.0, "y1": 105.0, "size": 8.0,
                 "base": 100.0}
        return a + b + c + [comma]

    def test_off_by_default(self):
        self.assertEqual(ot.line_text(self.line(), TABLE, []), "нанеинане,")

    def test_both_gaps_are_spaces(self):
        flags = []
        self.assertEqual(ot.line_text(self.line(), TABLE, flags, one_letter_words=True), "нане и нане,")
        self.assertEqual(len(flags), 2)

    def test_letter_spaced_word_stays_closed(self):
        # three wide gaps in a row: a letter-spaced word, not one-letter words
        glyphs, x = [], 0.0
        for k in "NANE":
            glyphs.append(glyph(k, x, x + 3.0))
            x += 5.5
        glyphs.append({"kind": "t", "ch": ",", "x0": x - 2.4, "x1": x - 1.0, "y0": 100.0, "y1": 105.0, "size": 8.0,
                       "base": 100.0})
        self.assertEqual(ot.line_text(glyphs, TABLE, [], one_letter_words=True), "нане,")


class FallbackXheight(unittest.TestCase):
    def test_capitals_without_an_x_height_letter(self):
        # 'НИ' with no 'а' or 'е': height 5.6 against a measured x-height of 4 is capital, 4 is small
        line = [glyph("N", 0, 3, 5.6), glyph("I", 3.3, 6.3, 5.6)]
        flags = []
        self.assertEqual(ot.line_text(line, TABLE, flags, 4.0), "НИ")
        line = [glyph("N", 0, 3, 4.0), glyph("I", 3.3, 6.3, 4.0)]
        self.assertEqual(ot.line_text(line, TABLE, flags, 4.0), "ни")
        self.assertEqual(flags, [])


class JoinLines(unittest.TestCase):
    def setUp(self):
        ra.JOINS.clear()
        for c in ra.COMPOUNDS:
            ra.COMPOUNDS[c] = 0

    def test_syllable_break_undone(self):
        self.assertEqual(ra.join_lines(["рехаби-", "литације"]), "рехабилитације")
        self.assertEqual(ra.JOINS, [("рехаби-", "литације", False)])

    def test_compound_kept(self):
        self.assertEqual(ra.join_lines(["Комисије стручно-", "медицинских"]), "Комисије стручно-медицинских")
        self.assertEqual(ra.COMPOUNDS[("стручно-", "медицинск")], 1)

    def test_lines_joined_by_a_space_and_after_a_slash(self):
        self.assertEqual(ra.join_lines(["болничког лијечења /", "постављања"]), "болничког лијечења / постављања")
        self.assertEqual(ra.join_lines(["лабораторија/", "имуносерологија"]), "лабораторија/имуносерологија")


class Middle(unittest.TestCase):
    def test_text_glyph_middle_from_its_baseline(self):
        d = {"kind": "t", "ch": "D", "x0": 10.0, "x1": 14.0, "y0": 100.0, "y1": 105.0, "size": 8.0, "base": 100.0}
        self.assertEqual(ra.middle(d), (12.0, 102.4))


if __name__ == "__main__":
    unittest.main()
