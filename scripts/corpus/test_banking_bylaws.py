"""Tests for banking_bylaws.py's hooks (MH-118): section titles, merged titles, broken lines."""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import banking_bylaws as bb  # noqa: E402


class AgencyFixTest(unittest.TestCase):
    def test_sections_nest_and_reset_with_the_chapter(self):
        act = {"slug": "t", "sections": True, "_sections": {
            "čl. 2": ["1. Дозвола за рад банке", "1.1. Издавање дозволе"],
            "čl. 3": ["1.1.1. Изјаве о оснивачком капиталу"],
            "čl. 4": ["1.2. Одбијање захтјева"],
        }}
        articles = [{"article": f"čl. {n}", "part": "ГЛАВА II", "paragraphs": ["(1) …"]} for n in (2, 3, 4)]
        articles.append({"article": "čl. 5", "part": "ГЛАВА III", "paragraphs": ["…"]})
        bb.agency_fix(act, articles)
        self.assertEqual(articles[0]["section"], "1. Дозвола за рад банке / 1.1. Издавање дозволе")
        self.assertEqual(articles[1]["section"],
                         "1. Дозвола за рад банке / 1.1. Издавање дозволе / 1.1.1. Изјаве о оснивачком капиталу")
        self.assertEqual(articles[2]["section"], "1. Дозвола за рад банке / 1.2. Одбијање захтјева")
        self.assertNotIn("section", articles[3])

    def test_merged_title_and_broken_lines(self):
        act = {"slug": "t", "merged_titles": {"čl. 1": "Predmet odluke"}}
        articles = [
            {"article": "čl. 1", "paragraphs": ["Predmet odluke Ovom odlukom se uređuje …"]},
            {"article": "čl. 2", "paragraphs": ["(1) Uslovi iz člana 59.\nZakona.\na) prvi;\n- crtica"]},
        ]
        notes = bb.agency_fix(act, articles)
        self.assertEqual(articles[0]["heading"], "Predmet odluke")
        self.assertEqual(articles[0]["paragraphs"], ["Ovom odlukom se uređuje …"])
        self.assertEqual(articles[1]["paragraphs"], ["(1) Uslovi iz člana 59. Zakona.\na) prvi;\n- crtica"])
        self.assertTrue(any("joined with a space (1×)" in n for n in notes))


class SectionLineTest(unittest.TestCase):
    def test_section_line_shape(self):
        self.assertTrue(bb.SECTION.match("6.1.2. Документација која се прилаже"))
        self.assertTrue(bb.SECTION.match("14. Сагласност за именовање спољног ревизора банке"))
        self.assertFalse(bb.SECTION.match("1) писани извјештај"))


if __name__ == "__main__":
    unittest.main()
