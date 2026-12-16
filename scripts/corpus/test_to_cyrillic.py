import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from to_cyrillic import to_cyrillic, word  # noqa: E402


class ToCyrillic(unittest.TestCase):
    def test_letters_and_digraphs(self):
        self.assertEqual(to_cyrillic("Ljubav, njihove džamije i čl. 12."), "Љубав, њихове џамије и чл. 12.")

    def test_capitals(self):
        self.assertEqual(to_cyrillic("PRAVO GRAĐENJA"), "ПРАВО ГРАЂЕЊА")
        self.assertEqual(to_cyrillic("IV PRAVO GRAĐENjA"), "ИВ ПРАВО ГРАЂЕЊА")   # Roman numerals are the caller's

    def test_exceptions_and_keep(self):
        self.assertEqual(to_cyrillic("nadživjeti", {"nadživjeti": "надживјети"}), "надживјети")
        self.assertEqual(to_cyrillic("(clausula intabulandi).", keep=frozenset({"clausula", "intabulandi"})),
                         "(clausula intabulandi).")

    def test_cyrillic_and_digits_unchanged(self):
        self.assertEqual(to_cyrillic("Закон 124/08"), "Закон 124/08")

    def test_foreign_letter(self):
        with self.assertRaises(ValueError):
            word("Wien")


if __name__ == "__main__":
    unittest.main()
