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


class CrossCheck(unittest.TestCase):
    """cross_check (MH-455): the transcription against a machine reading of the outlines, word by word."""
    TEXT = ("# header\n=== str. 39 ===\nНа основу члана 39. доноси\nПРАВИЛНИК\nЧлан 1.\nОвим [[правилником]] се\n"
            "+CONT+ прописује поступак.\nБрој: 02/1\nВ.д. предсједника\n")

    def run_check(self, machine, accepted=()):
        with tempfile.TemporaryDirectory() as d:
            path = Path(d) / "t.txt"
            path.write_text(self.TEXT, encoding="utf8")
            return ct.cross_check(path, machine, "На основу", "Број: 02/1", list(accepted))

    def test_lines(self):
        with tempfile.TemporaryDirectory() as d:
            path = Path(d) / "t.txt"
            path.write_text(self.TEXT, encoding="utf8")
            self.assertEqual(ct.transcription_lines(path)[3], "Овим правилником се прописује поступак.")

    def test_agree_outside_the_act_ignored(self):
        machine = ["Фонд", "На основу члана 39. доноси", "ПРАВИЛНИК", "Члан 1.", "Овим правилником се прописује",
                   "поступак.", "Број: 02/1 В.д. предсједника Управног одбора"]
        self.assertEqual(self.run_check(machine), ([], 15))

    def test_difference_found(self):
        machine = ["На основу члана 39. доноси ПРАВИЛНИК Члан 1. Овим правилииком се прописује поступак. Број: 02/1"]
        problems, _ = self.run_check(machine)
        self.assertEqual(len(problems), 1)
        self.assertIn("[правилииком]", problems[0])

    def test_accepted_difference(self):
        machine = ["На основу члана 39. доноси П РАВИЛНИК Члан 1. Овим правилником се прописује поступак. Број: 02/1"]
        self.assertEqual(self.run_check(machine, [("П РАВИЛНИК", "ПРАВИЛНИК", "letter-spaced title")])[0], [])
        self.assertTrue(self.run_check(machine)[0])

    def test_stale_accepted_difference(self):
        machine = ["На основу члана 39. доноси ПРАВИЛНИК Члан 1. Овим правилником се прописује поступак. Број: 02/1"]
        problems, _ = self.run_check(machine, [("П РАВИЛНИК", "ПРАВИЛНИК", "letter-spaced title")])
        self.assertEqual(len(problems), 1)
        self.assertIn("does not occur", problems[0])

    def test_missing_end(self):
        with self.assertRaises(ValueError):
            self.run_check(["На основу члана 39."])


if __name__ == "__main__":
    unittest.main()
