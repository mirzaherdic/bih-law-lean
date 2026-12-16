"""Tests of labour_bylaws.points_as_articles (MH-395: an RS instruction divided into points, not articles)."""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws as lb  # noqa: E402
from fetch_act import split_articles  # noqa: E402


class PointsAsArticles(unittest.TestCase):
    def test_points_become_entries(self):
        lines = ["На основу члана 87. став 6. Закона, директор доноси", "УПУТСТВО", "О САДРЖАЈУ ДОКУМЕНТАЦИЈЕ",
                 "1. Овим упутством прописује се садржај документације.",
                 "2. Уз захтјев из тачке 1. овог упутства доставља се:", "1) обрачун,", "2) извјештај."]
        out = lb.points_as_articles(lines, "Члан")
        self.assertEqual(out[3:5], ["Члан 1.", "Овим упутством прописује се садржај документације."])
        articles = split_articles(out, preamble_start="На основу члана 87.")
        self.assertEqual([a["article"] for a in articles], ["preambula", "čl. 1", "čl. 2"])
        self.assertEqual(articles[2]["paragraphs"], ["Уз захтјев из тачке 1. овог упутства доставља се:\n1) обрачун,\n"
                                                     "2) извјештај."])

    def test_list_items_untouched(self):
        self.assertEqual(lb.points_as_articles(["1) обрачун,", "a) b"], "Члан"), ["1) обрачун,", "a) b"])


if __name__ == "__main__":
    unittest.main()
