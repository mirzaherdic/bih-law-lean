"""Tests for tax_bylaws.py's reading of a transcribed scan (MH-317)."""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws as lb  # noqa: E402
import tax_bylaws  # noqa: E402


class TranscriptionTest(unittest.TestCase):
    def test_transcription_replaces_the_pdf_text(self):
        # a scan without a text layer is read from its transcription; the scan itself is still fetched (kept in raw/)
        act = {"jurisdiction": "rs", "slug": "x", "url": "https://example.org/scan.pdf",
               "transcription": "Указ\nНа основу члана 1.\nПРАВИЛНИК\nЧлан 1.\nТекст.\nБрој: 1\nМинистар",
               "start": "На основу члана 1.", "end": "Број: 1"}
        fetched = []
        original = lb.source
        lb.source = lambda act, offline: fetched.append(act["url"]) or b"%PDF-scan"
        try:
            lines, notes = tax_bylaws.prepare_lines(act, True)
        finally:
            lb.source = original
        self.assertEqual(lines, ["На основу члана 1.", "ПРАВИЛНИК", "Члан 1.", "Текст."])
        self.assertEqual(notes, [])
        self.assertEqual(fetched, ["https://example.org/scan.pdf"])

    def test_returns_rulebook_is_17_24(self):
        # the rulebook on tax returns and the tax card is read from 17/24, which repeals 26/16 (čl. 3)
        act = tax_bylaws.RS_RETURNS_ACT
        self.assertIn("17/24", act["gazette"])
        self.assertIn("бр. 26/16, 77/18, 43/20, 92/21, 18/22, 19/22 и 23/23", act["transcription"])
        self.assertTrue(act["transcription"].startswith(act["start"]))
        self.assertTrue(act["transcription"].endswith(act["end"]))


if __name__ == "__main__":
    unittest.main()
