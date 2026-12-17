"""Tests for the Lean module names of scripts/lint/gen_lean.py (MH-447). Run: python3 -m unittest discover -s scripts/lint"""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import gen_lean  # noqa: E402

REHAB = "rs/pravilnik-o-uslovima-i-postupku-za-obezbjedjivanje-medicinske-rehabilitacije"


class ModuleNameTest(unittest.TestCase):
    def test_short_and_long_names(self):
        self.assertEqual(gen_lean.module_name("rs/zakon-o-radu"), "RsZakonORadu")
        self.assertEqual(len(gen_lean.module_name("rs/" + "dugo-" * 30)), 60)

    def test_acts_that_cut_alike_are_told_apart(self):
        old, new = gen_lean.module_name(REHAB), gen_lean.module_name(REHAB + "-49-23")
        self.assertEqual(old, gen_lean.camel(REHAB)[:60])   # the first in sorted order keeps the plain cut
        self.assertNotEqual(old, new)
        self.assertEqual(len(new), 60)
        self.assertEqual(new[:52], old[:52])

    def test_no_collision_among_corpus_acts(self):
        names = [gen_lean.module_name(r) for r in gen_lean.corpus_acts()]
        self.assertEqual(len(names), len(set(names)))


if __name__ == "__main__":
    unittest.main()
