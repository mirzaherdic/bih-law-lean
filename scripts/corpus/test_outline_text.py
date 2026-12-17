"""Tests of outline_text.py, the reader of glyphs drawn as outlines (MH-414)."""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import outline_text as ot  # noqa: E402

TABLE = {"A": {"char": "а", "xheight": True}, "K": {"char": "к"}, "B": {"char": "б", "fixed_case": True}}


def glyph(key, x0, x1, top, base=100.0):
    return {"kind": "o", "key": key, "x0": x0, "x1": x1, "y0": base, "y1": base + top}


def space(x, base=100.0):
    return {"kind": "t", "ch": " ", "x0": x, "x1": x + 2.25, "y0": base, "y1": base + 6, "size": 9.0, "base": base}


class Keys(unittest.TestCase):
    def test_shape_key(self):
        path = ("0.0 0.0 m", "1.0 2.0 l", "0.5 3.0 0.5 3.0 3.2 4.6 c", "h")
        self.assertEqual(ot.shape_key(path), "mlch|3|5")


class LineText(unittest.TestCase):
    def test_case_from_height(self):
        # 'а' sets the x-height (4); 'к' of height 4 is small, of height 5.8 a capital; 'б' keeps its case
        line = [glyph("K", 0, 4, 5.8), glyph("A", 4.5, 8, 4), glyph("K", 8.5, 12, 4), glyph("B", 12.5, 16, 6)]
        flags = []
        self.assertEqual(ot.line_text(line, TABLE, flags), "Какб")
        self.assertEqual(flags, [])

    def test_spaces_checked_against_gaps(self):
        # a text space between touching glyphs is dropped; a lone 2.4 pt gap with no space is a word space
        line = [glyph("A", 0, 4, 4), space(4.1), glyph("K", 4.3, 8, 4), glyph("A", 10.4, 14, 4), space(14.5),
                glyph("K", 17, 21, 4)]
        flags = []
        self.assertEqual(ot.line_text(line, TABLE, flags), "ак а к")
        self.assertEqual(len(flags), 2)

    def test_letter_spaced_word_kept(self):
        # every gap wide: a letter-spaced word, no spaces added
        line = [glyph("A", 0, 4, 4), glyph("K", 6.4, 10, 4), glyph("A", 12.4, 16, 4)]
        self.assertEqual(ot.line_text(line, TABLE, []), "ака")

    def test_unknown_shape(self):
        self.assertEqual(ot.line_text([glyph("A", 0, 4, 4), glyph("Z", 4.5, 8, 4)], TABLE, []), "а" + ot.UNKNOWN)

    def test_textless_line_spaces_from_gaps(self):
        # no text layer (106/23, MH-461): a gap over 1.55 pt is a word space, so the one-letter word 'а' stands alone;
        # a 1.2 pt gap before 'ј' is a space too (its hook reaches under the letter before), a 0.4 pt one is not
        table = dict(TABLE, J={"char": "ј", "fixed_case": True})
        line = [glyph("K", 0, 4, 4), glyph("A", 4.5, 8, 4), glyph("A", 10, 14, 4), glyph("K", 16, 20, 4),
                glyph("A", 20.5, 24, 4), glyph("J", 25.2, 27, 4), glyph("A", 27.4, 31, 4)]
        self.assertEqual(ot.line_text(line, table, []), "ка а ка ја")

    def test_textless_letter_spaced_run_closed_up(self):
        # 'П РА В И Л Н И К': one- and two-letter words holding three one-letter words are one letter-spaced word
        line = [glyph("K", 0, 4, 4), glyph("A", 6.4, 10, 4), glyph("K", 10.5, 14, 4), glyph("A", 16.4, 20, 4),
                glyph("K", 22.4, 26, 4), glyph("A", 28.4, 32, 4)]
        flags = []
        self.assertEqual(ot.line_text(line, TABLE, flags), "какака")
        self.assertEqual(flags, ["letter-spaced word closed up: 'какака'"])

    def test_turned_shape(self):
        # '(' and ')' share a key: the path's start in its box tells them apart
        row = {"char": "(", "start": {"axis": "x", "low": ")", "high": "("}}
        self.assertEqual((ot.turned(row, (1.0, 0.98)), ot.turned(row, (0.0, 0.03))), ("(", ")"))


class Lines(unittest.TestCase):
    def test_small_glyphs_join_their_line(self):
        # a comma (1.5 pt high, below the baseline) in a line of digits 6 pt high joins that line, not a line of its own
        line = [glyph("D", 0, 4, 6), glyph("C", 4.2, 5, 1.5, base=98.8), glyph("D", 7, 11, 6)]
        lower = [glyph("A", 0, 4, 4, base=89.0)]
        self.assertEqual([[d["key"] for d in group] for group in ot.group_lines(line + lower)], [["D", "C", "D"], ["A"]])


class Paragraphs(unittest.TestCase):
    def test_joins_and_breaks(self):
        lines = [("Члан 1.", 60.0, 40.0), ("(1) Под медицинским вјештачењем у инва-", 50.0, 40.0),
                 ("лидском осигурању подразумијева се.", 40.0, 40.0), ("(2) Други став почиње", 40.0, 40.0),
                 ("уз лијеву ивицу.", 40.0, 40.0), ("Број: 04/1-012", 40.0, 40.0), ("анатомско-", 50.0, 40.0),
                 ("Физиолошких", 40.0, 40.0)]
        self.assertEqual(ot.paragraphs(lines), [
            "Члан 1.", "(1) Под медицинским вјештачењем у инвалидском осигурању подразумијева се.",
            "(2) Други став почиње уз лијеву ивицу.", "Број: 04/1-012", "анатомско- Физиолошких"])


if __name__ == "__main__":
    unittest.main()
