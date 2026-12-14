"""Offline tests for ks_spatial.py and the layout options it uses: python3 -m unittest discover -s scripts/corpus"""
import unittest

import ks_spatial
import pdf_text
from pdf_text import Line, Piece


def glyphs(word_gap: float, size: float = 9.0) -> list[Piece]:
    """'ab cd' drawn as four touching glyphs with a gap of word_gap em between the words, no space glyph."""
    pieces, x = [], 0.0
    for i, c in enumerate("abcd"):
        if i == 2:
            x += word_gap * size
        pieces.append(Piece(x, x + 4.0, 100.0, size, "F", c))
        x += 4.0
    return pieces


def line(text: str, y: float) -> Line:
    return Line(0.0, 200.0, y, 9.0, "F", "F", text)


class SpaceGap(unittest.TestCase):
    def test_default_misses_tight_word_gap(self):
        self.assertEqual(pdf_text.to_lines(glyphs(0.15))[0].text, "abcd")

    def test_lower_threshold_reads_it(self):
        self.assertEqual(pdf_text.to_lines(glyphs(0.15), ks_spatial.SPACE_GAP)[0].text, "ab cd")

    def test_touching_glyphs_stay_one_word(self):
        self.assertEqual(pdf_text.to_lines(glyphs(0.0), ks_spatial.SPACE_GAP)[0].text, "abcd")


class Items(unittest.TestCase):
    PAGE = [line("z) Naselje je nastanjen dio naseljenog mjesta.", 700.0),
            line("aa) Naseljeno mjesto je teritorijalna jedinica", 691.0),
            line("koja obuhvata jedno ili više naselja.", 682.0)]

    def test_default_joins_double_letter_item(self):
        self.assertEqual(len(pdf_text.paragraphs([list(self.PAGE)])), 1)

    def test_item_pattern_keeps_it_apart(self):
        self.assertEqual(pdf_text.paragraphs([list(self.PAGE)], ks_spatial.PROTECT, ks_spatial.ITEM),
                         ["z) Naselje je nastanjen dio naseljenog mjesta.",
                          "aa) Naseljeno mjesto je teritorijalna jedinica koja obuhvata jedno ili više naselja."])


class Recipe(unittest.TestCase):
    def test_title_over_two_lines_is_split_off(self):
        self.assertEqual(ks_spatial.split_title("(Odobrenje za rekonstrukciju (i sl.) građevine) Investitor je dužan …"),
                         ("(Odobrenje za rekonstrukciju (i sl.) građevine)", "Investitor je dužan …"))

    def test_numbered_paragraph_is_not_a_title(self):
        self.assertIsNone(ks_spatial.split_title("(1) Investitor je dužan …"))
        self.assertIsNone(ks_spatial.split_title("(Predmet Zakona)"))

    def test_yu_letters_only(self):
        self.assertEqual("Slu`bene, web, ~lan, ure|enje".translate(ks_spatial.YU_TABLE), "Službene, web, član, uređenje")


if __name__ == "__main__":
    unittest.main()
