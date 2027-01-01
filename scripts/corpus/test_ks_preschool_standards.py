#!/usr/bin/env python3
"""Tests of ks_preschool_standards.py (MH-3180) on fixtures (no network)."""
import sys
import unittest
from collections import Counter
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import ks_preschool_standards as kps  # noqa: E402
import pdf_text  # noqa: E402


def line(x0, text):
    return pdf_text.Line(x0=x0, x1=x0 + 200, y=0.0, size=10.0, font_start="T", font_end="T", text=text)


class ArticlesTest(unittest.TestCase):
    LINES = [line(59.5, "II - OPĆA POLAZIŠTA"), line(60, "STANDARDA"), line(160, "Član 1."), line(90, "(Naslov u dva"), line(120, "reda)"),
             line(60.4, "(1) Programi iz stava"), line(73.7, "(1) ovog člana:"), line(73.7, "a) odgojno-"), line(87.8, "obrazovni jedinstve-"),
             line(87.8, "nog rada"), line(87.8, "3) treća"), line(333, "(4) četvrta . . . . 2 sata"), line(305.6, "(2) Drugi stav."),
             line(319, "UKUPNO: . . 40 sati")]

    def test_labels_count_only_in_their_column(self):
        articles, kept = kps.articles_of(self.LINES)
        self.assertEqual(articles, [{"article": "čl. 1", "part": "II - OPĆA POLAZIŠTA STANDARDA", "heading": "(Naslov u dva reda)", "paragraphs": [
            "(1) Programi iz stava (1) ovog člana:\na) odgojno-obrazovni jedinstvenog rada\n3) treća\n(4) četvrta .... 2 sata",
            "(2) Drugi stav.\nUKUPNO: .. 40 sati"]}])
        self.assertEqual(kept, Counter({"odgojno": 1}))
        kps.check_characters(self.LINES, articles)

    def test_a_lost_character_stops_the_run(self):
        articles, _ = kps.articles_of(self.LINES)
        articles[0]["paragraphs"][1] = "(2) Drugi stav.\nUKUPNO: .. 4 sati"
        with self.assertRaises(SystemExit):
            kps.check_characters(self.LINES, articles)


if __name__ == "__main__":
    unittest.main()
