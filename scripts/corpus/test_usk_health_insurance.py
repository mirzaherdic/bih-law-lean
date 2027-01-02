#!/usr/bin/env python3
"""Tests of usk_health_insurance.py (MH-3402) and of the joined item numbers in usk_education.py."""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import usk_education as usk  # noqa: E402
import usk_health_insurance as health  # noqa: E402


class Lines(unittest.TestCase):
    def test_number_joined_to_the_signature_before_it(self):
        lines = ["Broj: 1", "16. maja 2022. godine Bihać ▐▐ 760.", "ODLUKA", "760. Odluka 4"]
        self.assertEqual(usk.at_number(lines, "760."), 1)
        self.assertEqual(usk.at_number(lines + ["760."], "760."), 4)   # a line of its own is taken first

    def test_cut_from_a_joined_number(self):
        lines = ["ODLUKA", "Bihać 760.", "ODLUKA", "Član 1.", "Tekst.", "Broj: 2"]
        self.assertEqual(usk.cut(lines, {"title": "x", "number": "760.", "start": "ODLUKA"}), ["ODLUKA", "Član 1.", "Tekst."])

    def test_fix_found_once_or_refused(self):
        self.assertEqual(health.fixed(["a b", "c"], (("a b", "a\nb"),)), ["a", "b", "c"])
        with self.assertRaises(SystemExit):
            health.fixed(["a", "a"], (("a", "b"),))

    def test_points(self):
        self.assertEqual(health.split_points(["ODLUKU", "I Najviši iznos.", "II", "O izvršenju."]), [
            {"article": "čl. I", "paragraphs": ["Najviši iznos."]}, {"article": "čl. II", "paragraphs": ["O izvršenju."]}])

    def test_divided_word_and_bullet(self):
        articles = health.split(["Član 1.", "Zdrav-stvena zaštita obuhvata:", "\uf0b7 pregled;"], list_item=r"^•",
                                divided=("Zdrav-stvena",), symbols=True)
        self.assertEqual(articles, [{"article": "čl. 1", "paragraphs": ["Zdravstvena zaštita obuhvata:\n• pregled;"]}])

    def test_row_carried_over_a_page_end(self):
        rows = [["1.", "", "Endoproteze za kuk"], ["", "", "nastavak teksta"], ["2.", "9", "Čarape", "5,00"]]
        self.assertEqual(health.written(rows, ("nastavak",)),
                         ["1. | | Endoproteze za kuk nastavak teksta", "2. | 9 | Čarape | 5,00"])


if __name__ == "__main__":
    unittest.main()
