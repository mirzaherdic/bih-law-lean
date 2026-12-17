#!/usr/bin/env python3
"""Tests of rs_rehabilitation_annexes.py (MH-467) on fictional glyphs and lines (no network, no PDF)."""
import sys
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import pdf_text  # noqa: E402
import rs_rehabilitation_annexes as ra  # noqa: E402


def glyphs(*lines, size=8.0, x=100.0, gap=0.0):
    """One Piece per character, each line 8 points below the last; a space in the text is a gap of `gap` points
    (no glyph), as the justified cells of the List set word spaces."""
    pieces = []
    for n, text in enumerate(lines):
        left = x
        for c in text:
            if c == " ":
                left += gap
                continue
            pieces.append(pdf_text.Piece(left, left + 4.0, 500.0 - 8.0 * n, size, "TimesNewRomanPSMT", c))
            left += 4.0
    return pieces


class CellTextTest(unittest.TestCase):
    def test_syllable_break_is_undone(self):
        self.assertEqual(ra.cell_text(glyphs("рехаби-", "литације", gap=1.8)), "рехабилитације")

    def test_tight_word_space_is_a_space(self):
        # 1.2 pt at 8 pt is 0.15 of the size: a word space in a tight justified line (pdf_text's 0.2 misses it)
        self.assertEqual(ra.cell_text(glyphs("налаз доктора", gap=1.2)), "налаз доктора")

    def test_glyphs_close_together_are_one_word(self):
        self.assertEqual(ra.cell_text(glyphs("налаз", gap=0.0)), "налаз")

    def test_hyphen_before_a_capital_stays(self):
        self.assertEqual(ra.cell_text(glyphs("НЕ -", "ДА", gap=1.8)), "НЕ - ДА")


class TitleTest(unittest.TestCase):
    def test_letter_spacing_is_removed(self):
        self.assertEqual(ra.unspace("1.1. Т У М О Р И"), "1.1. ТУМОРИ")
        self.assertEqual(ra.unspace("П Р И Ј Е Д Л О Г"), "ПРИЈЕДЛОГ")

    def test_ordinary_words_stay(self):
        self.assertEqual(ra.unspace("1.2. БОЛЕСТИ И ПОВРЕДЕ НЕРВНОГ СИСТЕМА"), "1.2. БОЛЕСТИ И ПОВРЕДЕ НЕРВНОГ СИСТЕМА")

    def test_titles_match(self):
        self.assertTrue(ra.TITLE.match("1. НЕУРОЛОШКА ОБОЉЕЊА"))
        self.assertTrue(ra.TITLE.match("1.1. ТУМОРИ"))
        self.assertFalse(ra.TITLE.match("G20"))


class FormTest(unittest.TestCase):
    def test_heading_and_wrapped_labels(self):
        heading, body = ra.heading_and_body([
            "П Р И Ј Е Д Л О Г", "ЗА ОБЕЗБЈЕЂИВАЊЕ МЕДИЦИНСКЕ РЕХАБИЛИТАЦИЈЕ",
            "Презиме и име осигураног лица: ____;",
            "Специјализована здравствена установа у Репу-", "блици Српској код којег се предлаже:",
            "Доктор медицине специјалиста", "________ М. П.", "или", "2. Специјализована здравствена установа"])
        self.assertEqual(heading, "ПРИЈЕДЛОГ ЗА ОБЕЗБЈЕЂИВАЊЕ МЕДИЦИНСКЕ РЕХАБИЛИТАЦИЈЕ")
        self.assertEqual(body, [
            "Презиме и име осигураног лица: ____;",
            "Специјализована здравствена установа у Републици Српској код којег се предлаже:",
            "Доктор медицине специјалиста", "________ М. П.", "или", "2. Специјализована здравствена установа"])

    def test_wrapped_line_after_a_word(self):
        _, body = ra.heading_and_body(["ПРИЈЕДЛОГ", "Специјализована здравствена установа", "која спроводи рехабилитацију"])
        self.assertEqual(body, ["Специјализована здравствена установа која спроводи рехабилитацију"])


class HeaderTest(unittest.TestCase):
    def test_header_lines_have_eleven_cells(self):
        self.assertEqual([len(line) for line in ra.HEADER], [ra.COLUMNS] * 3)


if __name__ == "__main__":
    unittest.main()
