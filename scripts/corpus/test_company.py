"""Tests for company.py (MH-79). Run: python3 -m unittest discover -s scripts/corpus"""
import unittest

from company import fold_subsections, restore_labels
from fetch_act import split_articles

LINES = [
    "GLAVA 3: DIONIČKO DRUŠTVO",
    "ODJELJAK 5: ORGANI DIONIČKOG DRUŠTVA",
    "PODODJELJAK 4: SKUPŠTINA",
    "1. NADLEŽNOST I OVLAŠTENJA SKUPŠTINE",
    "Nadležnost skupštine",
    "Član 222",
    "(1) Skupština odlučuje o:",
    "1. izmjenama statuta,",
    "2. izboru nadzornog odbora.",
    "2. SAZIVANJE SKUPŠTINE",
    "Sazivanje",
    "Član 224",
    "Skupštinu saziva uprava.",
    "ODJELJAK 7: AMANDMANI NA STATUT DRUŠTVA I SMANJENJE ILI POVEĆANJE",
    "DIONIČKOG KAPITALA",
    "PODODJELJAK 1: AMANDMANI NA STATUT DRUŠTVA",
    "Član 246",
    "Statut se mijenja odlukom skupštine.",
    "GLAVA 4: DRUŠTVO SA OGRANIČENOM ODGOVORNOŠĆU",
    "ODJELJAK 1: OSNIVANJE DRUŠTVA",
    "Član 339",
    "Društvo osniva jedan ili više osnivača.",
]


class FoldSubsections(unittest.TestCase):
    def test_parts(self):
        articles = split_articles(fold_subsections(LINES), allow_irregular=True, title_above=True)
        parts = {a["article"]: a["part"] for a in articles}
        self.assertEqual(parts["čl. 222"], "GLAVA 3: DIONIČKO DRUŠTVO / ODJELJAK 5: ORGANI DIONIČKOG DRUŠTVA / "
                                           "PODODJELJAK 4: SKUPŠTINA / 1. NADLEŽNOST I OVLAŠTENJA SKUPŠTINE")
        self.assertEqual(parts["čl. 224"], "GLAVA 3: DIONIČKO DRUŠTVO / ODJELJAK 5: ORGANI DIONIČKOG DRUŠTVA / "
                                           "PODODJELJAK 4: SKUPŠTINA / 2. SAZIVANJE SKUPŠTINE")
        self.assertEqual(parts["čl. 246"], "GLAVA 3: DIONIČKO DRUŠTVO / ODJELJAK 7: AMANDMANI NA STATUT DRUŠTVA I "
                                           "SMANJENJE ILI POVEĆANJE DIONIČKOG KAPITALA / PODODJELJAK 1: AMANDMANI NA "
                                           "STATUT DRUŠTVA")
        self.assertEqual(parts["čl. 339"], "GLAVA 4: DRUŠTVO SA OGRANIČENOM ODGOVORNOŠĆU / ODJELJAK 1: OSNIVANJE DRUŠTVA")
        first = next(a for a in articles if a["article"] == "čl. 222")
        self.assertEqual(first["paragraphs"], ["(1) Skupština odlučuje o:\n1. izmjenama statuta,\n2. izboru nadzornog "
                                               "odbora."])

    def test_list_items_are_not_titles(self):
        # numbered items inside an article stay items; only capitalised numbered lines under a PODODJELJAK are titles
        self.assertEqual(fold_subsections(["Član 1", "1. izmjenama statuta,"]), ["Član 1", "1. izmjenama statuta,"])


TEXT = [
    "POGLAVLJE I. (OPĆE ODREDBE)",
    "Član 1.",
    "(Oblici društva)",
    "Društvo može biti organizirano u jednom od sljedećih oblika:",
    "društvo sa neograničenom solidarnom odgovornošću;",
    "komanditno društvo.",
    "Odredbe ovog zakona odnose se na sva društva.",
    "Član 2.",
    "(Valjanost poslova)",
    "Poslovi su valjani.",
    "Dio osnovnog kapitala može biti uplaćen.",
]
LABELLED = [
    "DIO PRVI - (ZAJEDNIČKE ODREDBE) POGLAVLJE I. (OPĆE ODREDBE)",
    "Član 1.",
    "(Oblici društva)",
    "(1) Društvo može biti organizirano u jednom od sljedećih oblika:",
    "a) društvo sa neograničenom solidarnom odgovornošću; b) komanditno društvo.",
    "(2)Odredbe ovog zakona odnose se na sva društva.",
    "Član 2. (Valjanost poslova)",
    "(1) Poslovi su valjani. (2) Dio osnovnog kapitala može biti uplaćen.",
]


class RestoreLabels(unittest.TestCase):
    def test_labels_carried_over(self):
        lines, notes = restore_labels(TEXT, LABELLED, [])
        self.assertEqual(lines[3:7], ["(1) Društvo može biti organizirano u jednom od sljedećih oblika:",
                                      "a) društvo sa neograničenom solidarnom odgovornošću;", "b) komanditno društvo.",
                                      "(2) Odredbe ovog zakona odnose se na sva društva."])
        # "Dio …" is text, not a division title
        self.assertEqual(lines[9:], ["(1) Poslovi su valjani.", "(2) Dio osnovnog kapitala može biti uplaćen."])
        self.assertIn("4 paragraph numbers and 2 point labels", notes[0])

    def test_unexpected_wording_difference_stops(self):
        changed = LABELLED[:-1] + ["(1) Poslovi su valjani. (2) Dio osnovnog kapitala moze biti uplacen."]
        with self.assertRaises(SystemExit):
            restore_labels(TEXT, changed, [])
        restore_labels(TEXT, changed, ["čl. 2"])

    def test_line_count_mismatch_stops(self):
        with self.assertRaises(SystemExit):
            restore_labels(TEXT[:-1], LABELLED, [])


if __name__ == "__main__":
    unittest.main()
