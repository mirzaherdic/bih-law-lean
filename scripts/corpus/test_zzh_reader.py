"""Tests for zzh_reader.py (MH-211): word spaces from glyph gaps and printed lines into logical lines."""
import re
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import zzh_reader as zr  # noqa: E402


def glyphs(spec: str, table: dict) -> list[dict]:
    """Glyphs from 'a[0.2]b[2.5]c': each character, then the gap after it in points (the last has none)."""
    out, x = [], 0.0
    for ch, gap in re.findall(r"(.)(?:\[(-?[\d.]+)\])?", spec):
        key = f"k{ch}"
        table.setdefault(key, {"key": key, "char": ch, "fixed_case": True})
        out.append({"kind": "o", "key": key, "x0": x, "x1": x + 3.0, "y0": 0.0, "y1": 4.5, "start": (0.0, 0.0)})
        x += 3.0 + (float(gap) if gap else 0.0)
    return out


def line(text: str, x0: float = 0.0, bold: bool = False) -> dict:
    return {"text": text, "bold": bold, "page": 1, "column": 0, "x0": x0, "x1": x0 + 200, "y": 0.0, "left": 0.0}


class Spaces(unittest.TestCase):
    def read(self, spec):
        table: dict = {}
        return zr.line_text(glyphs(spec, table), table)[0]

    def test_compressed_line(self):
        # median gap 0.0: word spaces from 1.2 ('učenike u Županiji', 20/17 p. 2)
        self.assertEqual(self.read("u[0.0]č[0.0]e[0.0]n[0.0]i[0.0]k[0.0]e[1.3]u[1.2]Ž[0.0]u[0.0]p[0.0]a[0.0]n[0.0]i"), "učenike u Župani")

    def test_letter_spaced_line(self):
        # median gap 0.84: gaps inside words up to 1.2 stay closed, word spaces of about 5 open
        self.assertEqual(self.read("o[1.0]s[0.7]n[0.7]o[0.8]v[0.6]n[0.8]o[1.2]š[0.8]k[0.7]o[5.8]o[1.1]d[0.7]g[1.0]o[0.6]j[0.9]a"),
                         "osnovnoško odgoja")

    def test_digits_of_one_number(self):
        # two digits of one number stand up to the median plus 1.52 apart; a word space before them opens
        self.assertEqual(self.read("a[0.4]b[0.4]c[0.4]d[0.4]e[0.4]f[0.4]g[3.0]1[1.7]0[0.4]2"), "abcdefg 102")

    def test_threshold(self):
        self.assertEqual(zr.threshold(None), 1.85)
        self.assertAlmostEqual(zr.threshold(0.0), zr.MEDIAN_MARGIN)
        self.assertAlmostEqual(zr.threshold(0.84), 0.84 + zr.MEDIAN_MARGIN)


class TextLines(unittest.TestCase):
    """Lines a copy keeps as text beside the traced ones (17/15, MH-795)."""
    def text(self, s):
        return [{"kind": "t", "ch": c, "x0": 5.0 * i, "x1": 5.0 * i + 3, "y0": 0.0, "y1": 4.5} for i, c in enumerate(s)]

    def test_own_spaces_only(self):
        self.assertEqual(zr.line_text(self.text("na  daljinu "), {}), ("na daljinu", False))

    def test_capitals_are_a_title(self):
        self.assertEqual(zr.line_text(self.text("I. OPĆE ODREDBE"), {}), ("I. OPĆE ODREDBE", True))


class RunOn(unittest.TestCase):
    def test_joins_once(self):
        import zzh_education_other as other
        self.assertEqual(other.run_on(["a) ako ne", "- članak 12.", "b) x"], [("ako ne", "- članak 12.")]),
                         ["a) ako ne - članak 12.", "b) x"])
        with self.assertRaises(SystemExit):
            other.run_on(["a"], [("a", "- b")])

    def test_scanned_articles(self):
        import zzh_education_other as other
        got = other.scanned_articles(["I. OPĆE ODREDBE", "1. Osnivanje dječjeg vrtića", "Članak 6.", "Vrtić mogu osnovati:",
                                      "1. općine,", "2. osobe.", "Drugi stavak."])
        self.assertEqual(got, [{"article": "čl. 6", "part": "I. OPĆE ODREDBE", "section": "1. Osnivanje dječjeg vrtića",
                                "paragraphs": ["Vrtić mogu osnovati:\n1. općine,\n2. osobe.", "Drugi stavak."]}])


class LogicalLines(unittest.TestCase):
    def test_paragraphs_items_and_titles(self):
        lines = [line("Članak 77.", 80, True), line("(Zasnivanje radnog odnosa)", 40, True),
                 line("(4) Radni odnos zasnovan na način propisan stavkom", 14),
                 line("(3) ovog članka može se zasnovati pod sljedećim uvjetima:", 0),
                 line("a) na određeno vrijeme, kada obavljanje poslova ne", 14),
                 line("trpi odgodu", 28),
                 line("b) s osobom iz stavka (5) ovog članka.", 14)]
        out = zr.logical_lines(lines)
        self.assertEqual(out[:2], ["Članak 77.", "(Zasnivanje radnog odnosa)"])
        self.assertTrue(out[2].startswith("(4) Radni odnos") and "\n(3) ovog članka" in out[2])
        self.assertEqual(out[3], "a) na određeno vrijeme, kada obavljanje poslova ne\ntrpi odgodu")
        self.assertEqual(out[4], "b) s osobom iz stavka (5) ovog članka.")

    def test_wrapped_article_number_is_not_an_item(self):
        out = zr.logical_lines([line("c) ako izvodi nastavu suprotno članku", 0), line("38. ovog Zakona;", 0)])
        self.assertEqual(len(out), 1)

    def test_two_line_title(self):
        out = zr.logical_lines([line("POGLAVLJE II.", 60, True), line("CILJEVI I NAČELA ODGOJA", 30, True),
                                line("I OBRAZOVANJA U OSNOVNOJ ŠKOLI", 5, True)])
        self.assertEqual(out, ["POGLAVLJE II.", "CILJEVI I NAČELA ODGOJA\nI OBRAZOVANJA U OSNOVNOJ ŠKOLI"])


if __name__ == "__main__":
    unittest.main()
