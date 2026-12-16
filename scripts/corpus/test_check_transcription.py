#!/usr/bin/env python3
"""Tests for check_transcription.py (MH-416): the alignment of a transcription with a PDF's text layer."""
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import check_transcription as ct  # noqa: E402

S = ct.SOFT


class Compare(unittest.TestCase):
    def test_equal(self):
        self.assertIsNone(ct.compare("39.4.(“”)", "39.4.(“”)"))

    def test_line_end_hyphen_dropped_or_kept(self):
        self.assertIsNone(ct.compare(f"(5){S}--.", "(5)--."))      # a hyphenated word joined, two real hyphens
        self.assertIsNone(ct.compare(f"e{S}beba", "e-beba"))       # 'e-' at a line end, a hyphen the word has
        self.assertIsNone(ct.compare(f"1.{S}", "1."))

    def test_difference_found(self):
        self.assertEqual(ct.compare("1.(2)", "1.(3)"), (3, 3))
        self.assertIsNotNone(ct.compare("12", "1"))
        self.assertIsNotNone(ct.compare("1", "1-"))                # a hyphen the PDF does not have

    def test_transcription_text(self):
        with tempfile.TemporaryDirectory() as d:
            path = Path(d) / "t.txt"
            path.write_text("# header 1.\n=== str. 20 ===\nЧлан 1.\n+CONT+ став [[2]]. овог · члана\n", encoding="utf8")
            self.assertEqual(ct.transcription_text(path), "1.2.·")
            self.assertEqual(ct.transcription_text(path, drawn="·"), "1.2.")


if __name__ == "__main__":
    unittest.main()
