"""Tests for election_law.py: dotted article headings, chapter titles, the encode/split/decode round trip."""
import contextlib
import io
import unittest

import election_law as E
from fetch_act import split_articles

LINES = [
    "POGLAVLJE 9",
    "PARLAMENTARNA SKUPŠTINA BOSNE I HERCEGOVINE",
    "Potpoglavlje A",
    "PREDSTAVNIČKI DOM PARLAMENTARNE SKUPŠTINE BOSNE I",
    "HERCEGOVINE",
    "Član 9.1",
    "(1) Predstavnički dom sastoji se od 42 člana.",
    "(2) Bira se:",
    "a) 28 iz Federacije;",
    "b) 14 iz Republike Srpske.",
    "Član 9.2a",
    "Tekst.",
    "Potpoglavlje B",
    "DOM NARODA PARLAMENTARNE SKUPŠTINE BOSNE I HERCEGOVINE",
    "Član 9.12",
    "Dom naroda sastoji se od 15 delegata.",
    "POGLAVLJE 10 PARLAMENT FEDERACIJE BOSNE I HERCEGOVINE",
    "Član 10.8A",
    "Tekst.",
]


class ElectionLaw(unittest.TestCase):
    def test_heading_ids(self):
        self.assertEqual(E.heading_id("Član 1.5"), "1.5")
        self.assertEqual(E.heading_id("Član 1.2.b"), "1.2b")
        self.assertEqual(E.heading_id("Član 17. 1"), "17.1")
        self.assertEqual(E.heading_id("Član 3.18."), "3.18")
        self.assertEqual(E.heading_id("Član 1.8а"), "1.8a")   # Cyrillic а
        self.assertEqual(E.heading_id("Član 10.8A"), "10.8a")
        self.assertIsNone(E.heading_id("Član 7.la"))         # corrected in correct(), not guessed here
        self.assertIsNone(E.heading_id("(1) Član 1.5 se primjenjuje"))

    def test_split(self):
        lines, parts = E.take_titles(list(LINES))
        self.assertNotIn("Potpoglavlje A", lines)
        with contextlib.redirect_stderr(io.StringIO()):
            articles = E.decode(split_articles(E.encode(lines), allow_irregular=True))
        self.assertEqual([a["article"] for a in articles], ["čl. 9.1", "čl. 9.2a", "čl. 9.12", "čl. 10.8a"])
        self.assertEqual(parts[0], "POGLAVLJE 9 - PARLAMENTARNA SKUPŠTINA BOSNE I HERCEGOVINE / Potpoglavlje A - "
                                   "PREDSTAVNIČKI DOM PARLAMENTARNE SKUPŠTINE BOSNE I HERCEGOVINE")
        self.assertTrue(parts[2].endswith("Potpoglavlje B - DOM NARODA PARLAMENTARNE SKUPŠTINE BOSNE I HERCEGOVINE"))
        self.assertEqual(parts[3], "POGLAVLJE 10 PARLAMENT FEDERACIJE BOSNE I HERCEGOVINE")
        self.assertEqual(articles[0]["paragraphs"],
                         ["(1) Predstavnički dom sastoji se od 42 člana.", "(2) Bira se:\na) 28 iz Federacije;\nb) 14 iz Republike Srpske."])
        self.assertEqual(E.sequence(articles), ["čl. 9.3–9.11", "chapter 10 starts at čl. 10.8a"])

    def test_sequence_gaps_and_order(self):
        arts = [{"article": a} for a in ("čl. 4.7", "čl. 4.9", "čl. 4.9a", "čl. 20.8")]
        self.assertEqual(E.sequence(arts), ["čl. 4.8", "chapter 20 starts at čl. 20.8"])
        with self.assertRaises(SystemExit):
            E.sequence([{"article": "čl. 1.5"}, {"article": "čl. 1.4"}])


if __name__ == "__main__":
    unittest.main()
