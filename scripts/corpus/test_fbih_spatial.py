"""Offline tests for the FBiH Zakon o prostornom planiranju i korištenju zemljišta na nivou FBiH (MH-501): the reader
options for gazette PDFs that procurement.reader learned, and the act as built by fbih_spatial.py."""
import json
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import procurement  # noqa: E402

ACT = Path(__file__).resolve().parents[2] / "corpus" / "fbih" / (
    "zakon-o-prostornom-planiranju-i-koristenju-zemljista-na-nivou-federacije-bosne-i-hercegovine")


class Reader(unittest.TestCase):
    def test_dash_hyphens_and_compounds(self):
        read = procurement.reader({"dash_hyphens": True, "compounds": [("urbanističkotehničk", "urbanističko-tehničk")]})
        lines = read("<p>planskih dokume– nata sa urbanističkotehničkim uvjetima – i dalje</p>".encode("utf8"))
        self.assertEqual(lines, ["planskih dokumenata sa urbanističko-tehničkim uvjetima – i dalje"])

    def test_plain_reader_unchanged(self):
        lines = procurement.reader({})("<p>dokume– nata</p>".encode("utf8"))
        self.assertEqual(lines, ["dokume– nata"])


class Act(unittest.TestCase):
    def setUp(self):
        self.articles = {a["article"]: a for a in map(json.loads, (ACT / "articles.jsonl").read_text("utf8").splitlines())}

    def test_amendments_applied(self):
        a = self.articles
        self.assertEqual(a["čl. 46b"]["paragraphs"], ["(brisano)"])
        self.assertEqual(a["čl. 114"]["paragraphs"], ["(brisano)"])
        self.assertTrue(a["čl. 46a"]["paragraphs"][4].startswith("(5) Ministarstvo izdaje lokacijsku informaciju"))
        self.assertIn("u roku od 15 dana", a["čl. 45"]["paragraphs"][0])
        self.assertEqual(a["čl. 81c"]["part"], "VIa. PROVOĐENJE POSTUPKA IZDAVANJA E-DOZVOLA")
        self.assertNotIn("section", a["čl. 81c"])
        self.assertIn("urbanističko-tehničkim uvjetima", a["čl. 39"]["paragraphs"][0])
        self.assertIn("hortikulture i pejzažne arhitekture, koji", a["čl. 30"]["paragraphs"][0])

    def test_items_kept_in_their_paragraph(self):
        a = self.articles
        self.assertEqual(len(a["čl. 32"]["paragraphs"]), 1)
        self.assertEqual(len(a["čl. 109"]["paragraphs"]), 2)
        self.assertIn("\n11) ne raščisti", a["čl. 109"]["paragraphs"][0])


if __name__ == "__main__":
    unittest.main()
