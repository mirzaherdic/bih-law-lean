"""Tests of the linter on a citation that stands only in the draft an act's text was taken from (meta.json 'draft_refs',
MH-867: ŽZH police pay law): the recorded citation is not reported, any other broken one is."""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import run  # noqa: E402

META = {"title": "Zakon o plaćama", "jurisdiction": "canton-zapadnohercegovacki", "rank": "law",
        "draft_refs": [{"article": "čl. 2", "quote": "članka 2. stavka (2) ovoga Zakona", "note": "…"}]}


def hits(first: str, second: str) -> list[tuple]:
    entries = [{"article": "čl. 1", "paragraphs": [first]}, {"article": "čl. 2", "paragraphs": [second]}]
    a = run.Act.from_data("canton-zapadnohercegovacki/zakon-o-placama", META, entries, None)
    return [(h["article"], h["target"]) for h in run.Linter([a]).lint_act(a) if h["category"] == "broken_internal_ref"]


class DraftRefTest(unittest.TestCase):
    def test_recorded_citation_is_not_reported(self):
        self.assertEqual(hits("Tekst.", "Izuzev primjene članka 2. stavka (2) ovoga Zakona."), [])

    def test_same_citation_in_another_article_is_reported(self):
        self.assertEqual(hits("Izuzev primjene članka 2. stavka (2) ovoga Zakona.", "Tekst."), [("čl. 1", "čl. 2 st. 2")])

    def test_other_citation_in_the_article_is_reported(self):
        self.assertEqual(hits("Tekst.", "Izuzev primjene članka 2. stavka (3) ovoga Zakona."), [("čl. 2", "čl. 2 st. 3")])


if __name__ == "__main__":
    unittest.main()
