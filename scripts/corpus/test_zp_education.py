"""Offline tests for zp_education.py (Županija Posavska education laws, MH-157): paragraph joining by layout and the
hand-set paragraph fixes. The acts in corpus/ are checked if they are there (built from the gazette issues)."""
import json
import unittest
from pathlib import Path

import pdf_text
import zp_education as Z

ROOT = Path(__file__).resolve().parents[2]
EDGE = {False: 283, True: 555}


def line(text, x1=282.6, x0=42.6, size=11.0):
    return pdf_text.Line(x0=x0, x1=x1, y=0.0, size=size, font_start="F", font_end="F", text=text)


class Joining(unittest.TestCase):
    def test_justified_line_continues_and_ragged_line_ends(self):
        # čl. 55: 'o njegovu radu.' reaches the right edge, so the next sentence is the same paragraph
        self.assertTrue(Z.joins(line("tijeku nastave i druga zapaţanja o njegovu radu.", 282.6),
                                line("Učenicima I. do VI. razreda"), EDGE))
        # a line that stops short ends its paragraph, whatever its punctuation
        self.assertFalse(Z.joins(line("osposobiti učenika za život.", 167.5), line("Škola je dužna"), EDGE))
        self.assertFalse(Z.joins(line("j) uključivanje u proces europskih integracija,", 240.0),
                                 line("Ciljevi i zadaće osnovnog školstva"), EDGE))
        # within EDGE of the edge only: 280.0 is a paragraph's last line (čl. 70)
        self.assertFalse(Z.joins(line("uvjete iz članka 67. ovog Zakona.", 280.0), line("Stupanj i vrstu"), EDGE))

    def test_item_like_continuations(self):
        self.assertTrue(Z.joins(line("utvrđuje se kao: odličan (5), vrlo dobar"), line("(4), dobar (3)"), EDGE))
        self.assertTrue(Z.joins(line("Školska godina počinje 01. rujna, a završava"), line("31. kolovoza sljedeće"), EDGE))
        # a list item after a lead-in that ends in a colon, even a justified one, starts its own line
        self.assertFalse(Z.joins(line("Ciljevi osnovnog školstva su:"), line("a) omogućavanje pristupa"), EDGE))

    def test_titles_and_headings_are_never_joined(self):
        self.assertFalse(Z.joins(line("Članak 5."), line("Nadzor nad provođenjem"), EDGE))
        self.assertFalse(Z.joins(line("(Predmet zakona)", 150.0), line("Ovim Zakonom"), EDGE, unpunctuated=True))
        # 1/10: an unpunctuated short line goes on in the next one, unless that is a numbered paragraph
        self.assertTrue(Z.joins(line("koja obavlja rad na području", 274.0), line("Županije suprotno"), EDGE,
                                unpunctuated=True))
        self.assertFalse(Z.joins(line("uređuju se općim aktom visokoškolske ustanove", 250.0), line("(5) Visokoškolska"),
                                 EDGE, unpunctuated=True))

    def test_splits(self):
        lines = ["5. ako bez odluke nadležnog organa prekine nastavu", "(članak 23. ovog Zakona)", "6. ako upiše"]
        self.assertEqual(Z.apply_splits(list(lines), [{"join": "(članak 23. ovog Zakona)", "reason": "x"}]),
                         ["5. ako bez odluke nadležnog organa prekine nastavu (članak 23. ovog Zakona)", "6. ako upiše"])
        self.assertEqual(Z.apply_splits(["a. B c."], [{"at": "B c.", "reason": "x"}]), ["a.", "B c."])
        self.assertEqual(Z.apply_splits(["(1 ) Status"], [{"respace": "(1 ) Status", "new": "(1) Status", "reason": "x"}]),
                         ["(1) Status"])
        with self.assertRaises(SystemExit):
            Z.apply_splits(["(1 ) Status"], [{"respace": "(1 ) Status", "new": "(2) Status", "reason": "x"}])

    def test_wrong_code_points(self):
        self.assertEqual("Ĉlanak utvrĊuje utvrĎenih ŢUPANIJA ţ ".translate(str.maketrans(*Z.WRONG)),
                         "Članak utvrđuje utvrđenih ŽUPANIJA ž –")


class Corpus(unittest.TestCase):
    def test_acts(self):
        expected = {"zakon-o-osnovnom-skolstvu": 100, "zakon-o-srednjem-skolstvu": 103, "zakon-o-visokom-obrazovanju": 163}
        for slug, count in expected.items():
            folder = ROOT / "corpus" / Z.JURISDICTION / slug
            articles = [json.loads(x) for x in (folder / "articles.jsonl").read_text(encoding="utf8").splitlines()]
            self.assertEqual(len(articles), count, slug)
            text = json.dumps(articles, ensure_ascii=False)
            for wrong in "ĉĈţŢĊĎ":
                self.assertNotIn(wrong, text, slug)
            meta = json.loads((folder / "meta.json").read_text(encoding="utf8"))
            self.assertEqual(set(meta["source_files"]), {Z.ACTS[slug]["issue"]} | {a["number"] for a in Z.ACTS[slug]["amendments"]})
        primary = {a["article"]: a for a in map(json.loads, (ROOT / "corpus" / Z.JURISDICTION / "zakon-o-osnovnom-skolstvu"
                                                              / "articles.jsonl").read_text(encoding="utf8").splitlines())}
        # 14/22 čl. 4: čl. 95 deleted, 96-98 renumbered 95-97
        self.assertNotIn("čl. 98", primary)
        self.assertTrue(primary["čl. 97"]["paragraphs"][0].startswith("Prečišćeni tekst Zakona o osnovnom školstvu"))
        # 11/22 čl. 1 and 7/23 čl. 6: čl. 55 has the certificate paragraphs and the addendum
        self.assertEqual(len(primary["čl. 55"]["paragraphs"]), 3)


if __name__ == "__main__":
    unittest.main()
