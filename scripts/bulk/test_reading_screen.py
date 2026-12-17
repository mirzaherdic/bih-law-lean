"""Tests of scripts/bulk/reading_screen.py (MH-533): the leads it lists on fictional text."""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import reading_screen as S  # noqa: E402


class ReadingScreen(unittest.TestCase):
    def test_latin_transliteration(self):
        self.assertEqual(S.lat("Овај закон ступа на снагу"), "Ovaj zakon stupa na snagu")
        self.assertEqual(S.lat("љубав њива џеп"), "ljubav njiva džep")

    def test_patterns(self):
        self.assertTrue(S.DOMAIN.search("Ovim zakonom uređuje se upis prava"))
        self.assertTrue(S.TRANS_TEXT.search("Danom stupanja na snagu ovog zakona prestaje da važi Zakon o upravi"))
        t = "Ministar će u roku od šest mjeseci od dana stupanja na snagu ovog zakona donijeti pravilnik."
        self.assertTrue(S.TIME_LIMIT.search(t) and S.FROM_EVENT.search(t))
        self.assertFalse(S.FROM_EVENT.search("u roku od 15 dana od dana prijema rješenja"))
        self.assertTrue(S.REF.search("ako ispunjava neki od uvjeta iz stava 4. ovog člana"))

    def test_art_no(self):
        self.assertEqual(S.art_no("čl. 116a"), "116a")
        self.assertEqual(S.art_no("čl. 20.16d"), "20.16d")


if __name__ == "__main__":
    unittest.main()
