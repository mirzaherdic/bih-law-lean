import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import amend  # noqa: E402
import gazette_diff  # noqa: E402

ARTICLES = [
    {"article": "čl. 3.13", "paragraphs": [
        "(1) Centralni birački spisak je javan.",
        "(2) Svaki državljanin BiH ima pravo ostvariti uvid u izvod. Zahtjev se podnosi u pisanoj formi organu iz stava (4) ovog člana."]},
    {"article": "čl. 3.14", "paragraphs": ["Birači koji nisu upisani, а imaju pravo glasa."]},
]
ACT = [
    "Član 31.",
    "U članu 3.13 stav (2) mijenja se i glasi:",
    '"(2) Svaki državljanin BiH ima pravo izvršiti uvid u izvod. Zahtjev se podnosi u pisanom obliku organu iz stava (4) ovog člana."',
    "Član 32.",
    'U članu 3.14 riječi: "pravo glasa" zamjenjuju se riječima: "pravo da glasaju".',
    "Član 33.",
    "Član 3.15 mijenja se i glasi:",
    '"Birači koji nisu upisani, a imaju pravo glasa".',   # Latin "a" for the corpus's Cyrillic "а"; full stop outside
]


class GazetteDiffTest(unittest.TestCase):
    def test_proposes_word_edits_that_apply(self):
        edits, unmatched = gazette_diff.propose(gazette_diff.Corpus(ARTICLES), ACT, "24/24")
        self.assertEqual([(e["old"], e["new"]) for e in edits],
                         [("pravo ostvariti uvid", "pravo izvršiti uvid"), ("u pisanoj formi organu", "u pisanom obliku organu")])
        self.assertEqual(edits[0]["by"], "24/24 čl. 31 (čl. 3.13 st. 2)")
        articles = [dict(a, paragraphs=list(a["paragraphs"])) for a in ARTICLES]
        amend.apply(articles, edits)
        self.assertEqual(articles[0]["paragraphs"][1], ACT[2].strip('"'))

    def test_cited_articles(self):
        self.assertEqual(gazette_diff.CITED.findall("U članu 4.19 u stavu (3) i u članu 9.2a. riječi"),
                         [("4", "19", ""), ("9", "2", "a")])

    def test_html_lines(self):
        page = ("<html><p>Službeni glasnik BiH, broj 24/24</p><p>Član 1.</p>U članu 1.11 riječi<br />"
                '"Svi u diplomatsko\x1f konzularnim predstavništvima"<br />Pretplatnici imaju</html>')
        self.assertEqual(gazette_diff.html_lines(page)[1:],
                         ["Član 1.", "U članu 1.11 riječi", '"Svi u diplomatsko-konzularnim predstavništvima"'])


if __name__ == "__main__":
    unittest.main()
