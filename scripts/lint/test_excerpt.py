"""Tests of the linter on an excerpt (meta.json 'excerpt', MH-584: RS Krivični zakonik, only some chapters ingested): a
reference to an article of a chapter left out is not reported, one to an article the code does not have is."""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import run  # noqa: E402
from refs import Parser, act_nouns  # noqa: E402

META = {"title": "Krivični zakonik Republike Srpske", "jurisdiction": "rs", "rank": "law",
        "excerpt": {"chapters": ["POSEBNI DIO / GLAVA XXV - …"], "left_out": [[1, 314], [331, 416]]}}


def act(text: str):
    entries = [{"article": "čl. 315", "paragraphs": ["(1) Službeno lice koje …"]},
               {"article": "čl. 316", "paragraphs": [text]}]
    return run.Act.from_data("rs/krivicni-zakonik-republike-srpske", META, entries, None)


def hits(text: str) -> list[tuple]:
    a = act(text)
    return [(h["category"], h["target"]) for h in run.Linter([a]).lint_act(a)
            if h["category"] in ("broken_internal_ref", "ref_to_deleted")]


class ExcerptTest(unittest.TestCase):
    def test_code_cites_itself_as_zakonik(self):
        chains = Parser(["čl. 77"], act_nouns(META["title"])).chains("pod uslovima propisanim u članu 77. ovog zakonika.")
        self.assertEqual([c.anchor for c in chains], ["act"])

    def test_article_left_out_is_not_reported(self):
        self.assertEqual(hits("Za krivična djela iz člana 315. i člana 77. ovog zakonika, sud izriče mjeru."), [])

    def test_lettered_article_after_a_left_out_one_is_not_reported(self):
        self.assertEqual(hits("Za djelo iz člana 156a. ovog zakonika."), [])

    def test_article_beyond_the_code_is_reported(self):
        self.assertEqual(hits("Za djelo iz člana 500. ovog zakonika."), [("broken_internal_ref", "čl. 500")])

    def test_left_out(self):
        a = act("…")
        self.assertTrue(run.left_out(a, "čl. 77"))
        self.assertTrue(run.left_out(a, "čl. 156a"))
        self.assertFalse(run.left_out(a, "čl. 316"))
        self.assertFalse(run.left_out(a, "čl. 500"))


if __name__ == "__main__":
    unittest.main()
