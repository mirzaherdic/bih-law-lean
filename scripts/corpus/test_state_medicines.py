"""Tests for state_medicines.py: line joining and letter-spaced words (MH-636)."""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import state_medicines as sm  # noqa: E402


class JoinTest(unittest.TestCase):
    def test_spaced_hyphen_is_line_end_hyphenation(self):
        self.assertEqual(sm.join("univerzitetskog obrazo -", "vanja"), "univerzitetskog obrazovanja")

    def test_attached_hyphen_is_a_compound(self):
        self.assertEqual(sm.join("(farmaceutsko-", "hemijsko-biološki)"), "(farmaceutsko-hemijsko-biološki)")

    def test_plain_line_break_is_a_space(self):
        self.assertEqual(sm.join("Agencija je", "dužna"), "Agencija je dužna")


class ReferenceTest(unittest.TestCase):
    def test_label_after_a_reference_is_cited(self):
        for line in ("predviđenu stavom", "iz člana 79. tač. a), b),", "u skladu s tačkom"):
            self.assertTrue(sm.REFERENCE_END.search(line), line)

    def test_item_end_is_not_a_reference(self):
        self.assertIsNone(sm.REFERENCE_END.search("b) uvoznika;"))

    def test_labels(self):
        for line in ("(2) Agencija", "a) imaju", "aaa) Neočekivana", "3) ako su"):
            self.assertTrue(sm.LABEL.match(line), line)


class SpacedTest(unittest.TestCase):
    def test_letter_spaced_words_are_joined(self):
        lines, notes = sm.correct(["far ma ceu tski inspektor", "tok si ko lo škom", "vi tro", "al ter na tive",
                                   "ca rina", "dava nje", "kaz nit", "lit er a ture", "med i cine", "min i mum",
                                   "pe riod", "prin cipe", "trans port", "Pro gram", "medicin skog", "od nosno",
                                   "stu pa", "hemij sko", "mikro biološki", "far ma ko lo ško",
                                   "Of fi cial Med i cine Con trol Lab o ra tories"])
        self.assertEqual(lines[:2], ["farmaceutski inspektor", "toksikološkom"])
        self.assertIn("'far ma ceu t' (1×)", notes[0])


if __name__ == "__main__":
    unittest.main()
