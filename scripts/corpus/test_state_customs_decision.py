"""Offline tests for the excerpt of the customs implementing decision (state_customs_decision.py, MH-2236)."""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import state_customs_decision as scd  # noqa: E402


class CustomsDecisionTest(unittest.TestCase):
    def test_titles(self):
        lines = ["DIO PRVI - OPĆE ODREDBE", "GLAVA I - POSTUPCI", "Odjeljak A. Opće odredbe", "Pododjeljak 1. Prijava", "1.1. Skladištenje", "1.1.1. Nepotpuna",
                 "Član 1.", "(Naslov)", "Tekst.", "1.2. Obrada", "Član. 2.", "(Naslov)", "Tekst.", "Odjeljek B. Osiguranje", "Član 3.", "(Naslov)", "Tekst.",
                 "DIO DRUGI - KRAJ", "Član 4.", "(Naslov)", "Tekst."]
        out, titles = scd.take_titles(lines)
        self.assertEqual(out[:6], ["Član 1.", "(Naslov)", "Tekst.", "Član 2.", "(Naslov)", "Tekst."])
        self.assertEqual(titles["čl. 1"], {"part": "DIO PRVI - OPĆE ODREDBE / GLAVA I - POSTUPCI / Odjeljak A. Opće odredbe",
                                           "section": "Pododjeljak 1. Prijava / 1.1. Skladištenje / 1.1.1. Nepotpuna"})
        self.assertEqual(titles["čl. 2"]["section"], "Pododjeljak 1. Prijava / 1.2. Obrada")
        self.assertEqual(titles["čl. 3"], {"part": "DIO PRVI - OPĆE ODREDBE / GLAVA I - POSTUPCI / Odjeljek B. Osiguranje", "section": ""})
        self.assertEqual(titles["čl. 4"], {"part": "DIO DRUGI - KRAJ", "section": ""})
        self.assertEqual(scd.chapter(titles["čl. 3"]["part"]), "DIO PRVI - OPĆE ODREDBE / GLAVA I - POSTUPCI")

    def test_title_inside_an_article(self):
        with self.assertRaises(SystemExit):
            scd.take_titles(["Član 1.", "1.1. Nije naslov", "Tekst."])


if __name__ == "__main__":
    unittest.main()
