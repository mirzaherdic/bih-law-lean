"""Tests for the tooling MH-129 changed: NFC in the inserted-text check, and PDF amending acts of register acts."""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402


class SqueezeTest(unittest.TestCase):
    def test_decomposed_letter_matches_composed(self):
        # the FBiH 6/26 page writes "člana" as "c" + combining caron
        self.assertEqual(labour_bylaws.squeeze("iz člana 124."), labour_bylaws.squeeze("iz člana 124."))

    def test_other_letters_still_differ(self):
        self.assertNotEqual(labour_bylaws.squeeze("člana"), labour_bylaws.squeeze("clana"))


class RegisterReaderTest(unittest.TestCase):
    def test_html_page_read_as_register(self):
        read = procurement.reader({"reader": "fbih_register"})
        page = "<html><body><p>Član 1.</p><p>U članu 44. stav (5)</p></body></html>".encode("windows-1250")
        self.assertIn("Član 1.", read(page))


if __name__ == "__main__":
    unittest.main()
