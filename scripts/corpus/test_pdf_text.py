"""Offline tests for pdf_text.syllable_space (MH-405): python3 -m unittest discover -s scripts/corpus"""
import unittest

import pdf_text
from pdf_text import Piece

SIZE = 9.0


def text(pieces: list[Piece], syllables: bool) -> str:
    if syllables:
        pieces = [p for i, p in enumerate(pieces) if not pdf_text.syllable_space(pieces, i)]
    return pdf_text.to_lines(pieces)[0].text


class SyllableSpaces(unittest.TestCase):
    def test_zero_width_space_abutted_is_a_syllable_break(self):
        # 'са' + zero-width space + 'мо': the next glyph starts where the space is
        pieces = [Piece(0, 4, 100, SIZE, "F", "с"), Piece(4, 8, 100, SIZE, "F", "а"), Piece(8, 8, 100, SIZE, "F", " "),
                  Piece(8, 13, 100, SIZE, "F", "м"), Piece(13, 17, 100, SIZE, "F", "о")]
        self.assertEqual(text(pieces, False), "са мо")
        self.assertEqual(text(pieces, True), "само")

    def test_zero_width_space_followed_by_a_gap_is_a_word_space(self):
        # 'ник' + zero-width space + a quarter em + 'са'
        pieces = [Piece(0, 4, 100, SIZE, "F", "к"), Piece(4, 4, 100, SIZE, "F", " "),
                  Piece(4 + 0.27 * SIZE, 8 + 0.27 * SIZE, 100, SIZE, "F", "с")]
        self.assertEqual(text(pieces, True), "к с")

    def test_space_stepped_back_over_is_a_syllable_break(self):
        # 'лич' + a space 2.2 wide + 'на' drawn from the space's start
        pieces = [Piece(0, 4.5, 100, SIZE, "F", "ч"), Piece(4.5, 6.7, 100, SIZE, "F", " "),
                  Piece(4.5, 9.3, 100, SIZE, "F", "н"), Piece(9.3, 13.3, 100, SIZE, "F", "а")]
        self.assertEqual(text(pieces, True), "чна")

    def test_space_with_the_next_glyph_after_it_is_a_word_space(self):
        pieces = [Piece(0, 4.8, 100, SIZE, "F", "и"), Piece(4.8, 7.0, 100, SIZE, "F", " "),
                  Piece(7.0, 11.8, 100, SIZE, "F", "н")]
        self.assertEqual(text(pieces, True), "и н")

    def test_last_piece_is_kept(self):
        pieces = [Piece(0, 4, 100, SIZE, "F", "а"), Piece(4, 4, 100, SIZE, "F", " ")]
        self.assertFalse(pdf_text.syllable_space(pieces, 1))


if __name__ == "__main__":
    unittest.main()
