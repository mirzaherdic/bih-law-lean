"""Offline tests for pdf_text.syllable_space (MH-405) and the cache of page_lines: python3 -m unittest discover -s scripts/corpus"""
import io
import os
import tempfile
import unittest
from pathlib import Path
from unittest import mock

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


def pdf(text: str, font: bool = True) -> bytes:
    """A one-page PDF that draws `text`; without `font` the page names a font it does not have for a second line."""
    from pypdf.generic import DecodedStreamObject, DictionaryObject, NameObject
    writer = pdf_text.pypdf.PdfWriter()
    page = writer.add_blank_page(300, 300)
    helvetica = DictionaryObject({NameObject("/Type"): NameObject("/Font"), NameObject("/Subtype"): NameObject("/Type1"),
                                  NameObject("/BaseFont"): NameObject("/Helvetica")})
    page[NameObject("/Resources")] = DictionaryObject({NameObject("/Font"): DictionaryObject({NameObject("/F1"): helvetica})})
    stream = DecodedStreamObject()
    second = "" if font else " /F2 9 Tf (lost) Tj"
    stream.set_data(f"BT /F1 9 Tf 20 200 Td ({text}) Tj{second} ET".encode())
    page[NameObject("/Contents")] = writer._add_object(stream)
    out = io.BytesIO()
    writer.write(out)
    return out.getvalue()


class Cache(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.folder = Path(folder.name) / "cache"
        patch = mock.patch.dict(os.environ, {"PDF_TEXT_CACHE": str(self.folder)})
        patch.start()
        self.addCleanup(patch.stop)

    def entries(self):
        return sorted(self.folder.glob("*"))

    def test_second_reading_comes_from_the_cache_and_is_equal(self):
        raw = pdf("Clan 1")
        first = pdf_text.page_lines(raw)
        self.assertEqual(len(self.entries()), 1)
        with mock.patch.object(pdf_text.PageReader, "page", side_effect=AssertionError("read again")):
            second = pdf_text.page_lines(raw)
            self.assertEqual(second, first)
            second[0][2][0].text = "changed by the caller"
            self.assertEqual(pdf_text.page_lines(raw), first)

    def test_other_bytes_and_other_options_are_other_entries(self):
        self.assertEqual(pdf_text.page_lines(pdf("Clan 1"))[0][2][0].text, "Clan 1")
        self.assertEqual(pdf_text.page_lines(pdf("Clan 2"))[0][2][0].text, "Clan 2")
        pdf_text.page_lines(pdf("Clan 1"), space_gap=0.08)
        pdf_text.page_lines(pdf("Clan 1"), skip_white=True)
        pdf_text.page_lines(pdf("Clan 1"), syllable_spaces=True)
        self.assertEqual(len(self.entries()), 5)

    def test_replaced_function_neither_reads_nor_writes(self):
        raw = pdf("Clan 1")
        with mock.patch.object(pdf_text, "clean", str.upper):
            self.assertEqual(pdf_text.page_lines(raw)[0][2][0].text, "CLAN 1")
        self.assertEqual(self.entries(), [])
        pdf_text.page_lines(raw)
        with mock.patch.object(pdf_text, "clean", str.upper):
            self.assertEqual(pdf_text.page_lines(raw)[0][2][0].text, "CLAN 1")

    def test_outline_is_not_cached(self):
        pdf_text.page_lines(pdf("Clan 1"), outline=lambda subpaths, size: None)
        self.assertEqual(self.entries(), [])

    def test_a_result_with_a_warning_is_not_cached(self):
        with mock.patch("sys.stderr", io.StringIO()) as err:
            pdf_text.page_lines(pdf("Clan 1", font=False))
        self.assertIn("/F2", err.getvalue())
        self.assertEqual(self.entries(), [])

    def test_damaged_entry_is_read_again(self):
        raw = pdf("Clan 1")
        first = pdf_text.page_lines(raw)
        for damage in (b"", b"no gzip", self.entries()[0].read_bytes()[:-12]):
            self.entries()[0].write_bytes(damage)
            self.assertEqual(pdf_text.page_lines(raw), first)

    def test_unusable_folder_and_off(self):
        self.folder.write_text("a file, not a folder")
        self.assertEqual(pdf_text.page_lines(pdf("Clan 1"))[0][2][0].text, "Clan 1")
        with mock.patch.dict(os.environ, {"PDF_TEXT_CACHE": "off"}):
            self.assertIsNone(pdf_text.cache_path(b""))

    def test_old_entries_are_deleted(self):
        pdf_text.page_lines(pdf("Clan 1"))
        os.utime(self.entries()[0], (0, 0))
        pdf_text.page_lines(pdf("Clan 2"))
        self.assertEqual(len(self.entries()), 1)


if __name__ == "__main__":
    unittest.main()
