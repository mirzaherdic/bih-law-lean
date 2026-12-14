"""Tests for the cross-reference parser (MH-258). Run: python3 -m unittest discover -s scripts/lint"""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from refs import Parser, act_nouns  # noqa: E402

IDS = [f"čl. {n}" for n in range(1, 300)]


def parse(text, ids=IDS, title="Zakon o upravnom postupku"):
    return [(c.anchor, [{k: g.items for k, g in s.items()} for s in c.subs], text[c.start:c.end])
            for c in Parser(ids, act_nouns(title)).chains(text)]


class ParserTest(unittest.TestCase):
    def test_article_and_paragraph_with_act_anchor(self):
        self.assertEqual(parse("u skladu sa članom 12. stav 2. ovog zakona."),
                         [("act", [{"art": ["12"], "par": ["2"]}], "članom 12. stav 2. ovog zakona")])

    def test_paragraph_of_this_article(self):
        self.assertEqual(parse("iz st. (1), (2) i (4) ovog člana")[0][:2], ("article", [{"par": ["1", "2", "4"]}]))

    def test_range_and_list(self):
        self.assertEqual(parse("čl. 150., 151. i 154. do 156. ovog zakona")[0][1], [{"art": ["150", "151", "154", "156"]}])

    def test_several_chains_share_the_anchor(self):
        self.assertEqual(parse("člana 289. stava 2., člana 290. stava 2. i člana 291. stava 2. ovog zakona")[0][1],
                         [{"art": ["289"], "par": ["2"]}, {"art": ["290"], "par": ["2"]}, {"art": ["291"], "par": ["2"]}])

    def test_lower_level_repeated_keeps_article(self):
        self.assertEqual(parse("članom 179. stav 1. tačka 2) i stav 2. ovog zakona")[0][1],
                         [{"art": ["179"], "par": ["1"], "pt": ["2"]}, {"art": ["179"], "par": ["2"]}])

    def test_cyrillic(self):
        self.assertEqual(parse("из става 1. овог члана", title="Правилник о радној књижици")[0][:2],
                         ("article", [{"par": ["1"]}]))
        self.assertEqual(parse("члана 4. ст. 1. и 2. овог правилника", title="Правилник о радној књижици")[0][:2],
                         ("act", [{"art": ["4"], "par": ["1", "2"]}]))

    def test_other_act_is_not_this_act(self):
        self.assertEqual(parse("člana 103. stav 2. Zakona o radu")[0][0], None)
        self.assertEqual(parse("člana 5. ovog pravilnika")[0][0], "other")

    def test_parenthesis_in_penal_provision(self):
        self.assertEqual(parse("ne izda rješenje (član 210. stav 1.);")[0][:2], ("paren", [{"art": ["210"], "par": ["1"]}]))

    def test_list_item_after_reference_is_not_a_number(self):
        self.assertEqual(parse("(član 74. stav 3.),\n51. uskrati radniku")[0][1], [{"art": ["74"], "par": ["3"]}])

    def test_quoted_text_is_skipped(self):
        self.assertEqual(parse("u članu 5. riječi „člana 7. ovog zakona“ zamjenjuju se"), [(None, [{"art": ["5"]}], "članu 5.")])

    def test_letter_suffix_and_chapter_numbering(self):
        self.assertEqual(parse("člana 17a ovog zakona")[0][1], [{"art": ["17a"]}])
        self.assertEqual(parse("članu 1.8, stav (6) ovog zakona", ids=["čl. 1.8"], title="Izborni zakon Bosne i Hercegovine")[0][1],
                         [{"art": ["1.8"], "par": ["6"]}])

    def test_brcko_statute_form(self):
        self.assertEqual(parse("članova 46(3) i 47(1) ovog statuta", title="Statut Brčko distrikta")[0][:2],
                         ("act", [{"art": ["46"], "par": ["3"]}, {"art": ["47"], "par": ["1"]}]))


if __name__ == "__main__":
    unittest.main()
