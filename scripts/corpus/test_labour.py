"""Offline tests for the labour law recipe's line corrections (labour.py, MH-67)."""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fetch_act  # noqa: E402
import labour  # noqa: E402


class LabourTest(unittest.TestCase):
    def test_join_continuations(self):
        lines, joined = labour.join_continuations(
            ["1. Žena ima pravo na odsustvo od", "dvanaest mjeseci.", "a) po sili zakona:", "a. smrću radnika;"])
        self.assertEqual(lines, ["1. Žena ima pravo na odsustvo od dvanaest mjeseci.", "a) po sili zakona:",
                                 "a. smrću radnika;"])
        self.assertEqual(len(joined), 1)

    def test_split_titles(self):
        lines, split = labour.split_titles(["Član 23", "(Obaveza obavještavanja) Poslodavac je dužan.",
                                            "(1) Tekst (ostaje) ovako."])
        self.assertEqual(lines, ["Član 23", "(Obaveza obavještavanja)", "Poslodavac je dužan.",
                                 "(1) Tekst (ostaje) ovako."])
        self.assertEqual(split, ["Član 23 (Obaveza obavještavanja)"])

    def test_state_headings(self):
        lines, fixed = labour.state_headings(["Član 53.a", "Član 53.c Zaposleniku prestaje radni odnos.",
                                              "c) Zabrana diskriminacije Član 86.a", "Član 54.",
                                              "u skladu s članom 12. ovog zakona"])
        self.assertEqual(lines, ["Član 53a.", "Član 53c.", "Zaposleniku prestaje radni odnos.",
                                 "c) Zabrana diskriminacije", "Član 86a.", "Član 54.",
                                 "u skladu s članom 12. ovog zakona"])
        self.assertEqual(len(fixed), 3)

    def test_take_sections(self):
        lines = ["I - OSNOVNE ODREDBE", "Član 1.", "1. Tekst.", "III - PRAVA ZAPOSLENIKA",
                 "1. Zaključivanje ugovora o radu", "a) Sadržaj ugovora o radu", "Član 2.", "1. Ugovor sadrži:",
                 "a) naziv;", "2. Radno vrijeme", "Član 3.", "Tekst.",
                 "12. Disciplinska odgovornost d)Povrede službene dužnosti", "Član 4.", "1. Tekst."]
        out, structure = labour.take_sections(lines)
        self.assertEqual(out, ["Član 1.", "1. Tekst.", "Član 2.", "1. Ugovor sadrži:", "a) naziv;", "Član 3.",
                               "Tekst.", "Član 4.", "1. Tekst."])
        self.assertEqual(structure, [
            ("I - OSNOVNE ODREDBE", ""),
            ("III - PRAVA ZAPOSLENIKA", "1. Zaključivanje ugovora o radu / a) Sadržaj ugovora o radu"),
            ("III - PRAVA ZAPOSLENIKA", "2. Radno vrijeme"),
            ("III - PRAVA ZAPOSLENIKA", "12. Disciplinska odgovornost / d) Povrede službene dužnosti")])

    def test_single_asterisk_tail_is_cut(self):
        lines = ["Član 1.", "Tekst.", "Član 2.", "Ovaj zakon stupa na snagu.", "*", "“Službeni glasnik BiH“ broj 7/05",
                 "Član 2.", "Stupa na snagu."]
        articles = fetch_act.split_articles(lines)
        self.assertEqual([a["article"] for a in articles], ["čl. 1", "čl. 2"])


if __name__ == "__main__":
    unittest.main()
