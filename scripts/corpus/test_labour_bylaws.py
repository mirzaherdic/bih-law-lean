"""Tests of labour_bylaws.points_as_articles (MH-395: an RS instruction divided into points, not articles) and
roman_points_as_articles with split_articles(list_item=…) (MH-400: an FBiH decision divided into points I.–XX.)."""
import re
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


class RomanPointsAsArticles(unittest.TestCase):
    LINES = ["Na temelju članka 35. stavak 2. Zakona, Parlament donio je", "ODLUKU", "TEMELJNE ODREDBE", "I.",
             "Ovom se Odlukom utvrđuje opseg prava.", "Prava iz stavka 1. ove točke osiguravaju se svima.", "II.",
             "Osnovnim paketom osigurava se:", "1. preventivni programi:", "a. Program oralnog zdravlja,",
             "2. Preventivni programi za odrasle:", "4.1. hematološki laboratorij.", "Obim usluga iz st. 1. utvrđuje se."]
    ITEM = re.compile(r"^(\d{1,2}\.(\d{1,2}\.)?|[a-g]\.)\s")

    def test_points_become_entries(self):
        out = lb.roman_points_as_articles(self.LINES, "Članak")
        self.assertEqual((out[3], out[6]), ("Članak I.", "Članak II."))
        articles = split_articles(out, preamble_start="Na temelju članka 35.", line_paragraphs=True,
                                  list_item=self.ITEM)
        self.assertEqual([a["article"] for a in articles], ["preambula", "čl. I", "čl. II"])
        self.assertEqual(len(articles[1]["paragraphs"]), 2)
        self.assertEqual(articles[2]["paragraphs"], [
            "Osnovnim paketom osigurava se:\n1. preventivni programi:\na. Program oralnog zdravlja,\n"
            "2. Preventivni programi za odrasle:\n4.1. hematološki laboratorij.", "Obim usluga iz st. 1. utvrđuje se."])

    def test_without_list_item_capital_items_start_paragraphs(self):
        out = lb.roman_points_as_articles(self.LINES, "Članak")
        articles = split_articles(out, preamble_start="Na temelju članka 35.", line_paragraphs=True)
        self.assertEqual(len(articles[2]["paragraphs"]), 5)

    def test_only_whole_line_numerals(self):
        self.assertEqual(lb.roman_points_as_articles(["iz točke I. ove Odluke", "XI ove Odluke", "IV ."], "Članak"),
                         ["iz točke I. ove Odluke", "XI ove Odluke", "IV ."])

    def test_arabic(self):
        out = lb.roman_points_as_articles(["NAREDBU", "I.", "Tekst.", "XIV.", "Cijena.", "XVII."], "Članak", arabic=True)
        self.assertEqual(out, ["NAREDBU", "Članak 1.", "Tekst.", "Članak 14.", "Cijena.", "Članak 17."])
        self.assertEqual([lb.roman(n) for n in ("IV", "IX", "XVII", "XL")], [4, 9, 17, 40])


if __name__ == "__main__":
    unittest.main()
