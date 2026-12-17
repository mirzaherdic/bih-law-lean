#!/usr/bin/env python3
"""Tests of rs_medical_devices_list.py (MH-456) on fictional glyphs (no network, no PDF)."""
import sys
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import pdf_text  # noqa: E402
import rs_medical_devices_list as rml  # noqa: E402


def glyphs(*lines, size=6.0, x=100.0):
    """One Piece per character, each line 6 points below the last, as a cell of the List sets them."""
    pieces = []
    for n, text in enumerate(lines):
        left = x
        for c in text:
            pieces.append(pdf_text.Piece(left, left + 3.0, 500.0 - 6.0 * n, size, "TimesNewRomanPSMT", c))
            left += 3.0
    return pieces


class CellTextTest(unittest.TestCase):
    def test_syllable_break_is_undone(self):
        self.assertEqual(rml.cell_text(glyphs("Доктор сто-", "матологије,")), "Доктор стоматологије,")

    def test_lines_are_joined_by_a_space(self):
        self.assertEqual(rml.cell_text(glyphs("Специјалиста", "ортодонт")), "Специјалиста ортодонт")

    def test_hyphen_before_a_capital_stays(self):
        self.assertEqual(rml.cell_text(glyphs("ДА -", "Доктор")), "ДА - Доктор")

    def test_listed_compound_keeps_its_hyphen(self):
        before = dict(rml.COMPOUNDS)
        try:
            self.assertEqual(rml.cell_text(glyphs("кољено-", "титан,")), "кољено-титан,")
        finally:
            rml.COMPOUNDS.update(before)

    def test_slash_after_a_word_takes_no_space(self):
        self.assertEqual(rml.cell_text(glyphs("Акрилат/", "метал.")), "Акрилат/метал.")
        self.assertEqual(rml.cell_text(glyphs("средства /", "количина")), "средства / количина")


class HeadingTest(unittest.TestCase):
    def test_titles_as_printed(self):
        for title in ("5. ДЕНТАЛНА МЕДИЦИНСКА СРЕДСТВА", "5.1. Покретне зубне протезе", "1.3.2.1.1.Ортозе за врат",
                      "1.4.1 Ортопедске ципеле за одрасле"):
            self.assertTrue(rml.HEADING.match(title), title)

    def test_notes_are_no_titles(self):
        for note in ("Прво одобравање навлаке за батаљак …", "* У одређеним медицински индикованим случајевима …"):
            self.assertFalse(rml.HEADING.match(note), note)


if __name__ == "__main__":
    unittest.main()
