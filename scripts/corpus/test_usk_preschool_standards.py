#!/usr/bin/env python3
"""Tests of usk_preschool_standards.py (MH-435) on fixtures (no network)."""
import sys
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import pdf_text  # noqa: E402
import usk_preschool_standards as ups  # noqa: E402


def line(text, x1=300.0, font="TimesNewRomanPSMT"):
    return pdf_text.Line(x0=70.8, x1=x1, y=0.0, size=12.0, font_start=font, font_end=font, text=text)


class JoinTest(unittest.TestCase):
    def test_a_full_line_continues(self):
        self.assertTrue(ups.continues(line("(1) Predškolski odgoj i obrazovanje, u skladu sa", 564.1),
                                      line("čini izraz kompletne brige društva")))
        self.assertTrue(ups.continues(line("Pedagoškim standardima za predškolski odgoj i", 566.3),
                                      line("Didaktičkih sredstava utvrđuju se")))

    def test_short_line_ends_unless_lower_case_follows(self):
        self.assertFalse(ups.continues(line("njega, zdravstvena zaštita i ishrana su od značaja za razvoj djeteta.", 562.0 - 20),
                                       line("Pedagoškim standardima za predškolski")))
        self.assertTrue(ups.continues(line("Mješovita grupa jaslički", 220.8), line("i vrtićki uzrast")))
        self.assertFalse(ups.continues(line("-planiranje izleta i posjeta institucijama 1", 520.0), line("ostali poslovi")))

    def test_units_start_lines(self):
        full = 563.0
        for text in ["(2) Predškolski odgoj", "a) sistemskom uređenju", "a. Sistemsko praćenje", "- prostori dječjega vrtića",
                     "− slabovidnost", "• za 4-satni program 1 obrok", "1. JASLICE", "1 Pedagog 1 na svakih", "1* 2* 1",
                     "*** u zavisnosti od programa", "POGLAVLJE II."]:
            self.assertFalse(ups.continues(line("tekst koji ide do desne margine", full), line(text)), text)
        self.assertFalse(ups.continues(line("demokratske principe i praksu.", full),
                                       line("o Princip demokratičnosti", font="CourierNewPSMT")))
        self.assertTrue(ups.continues(line("utvrđeni su Okvirnim zakonom", full), line("o predškolskom odgoju")))
        self.assertTrue(ups.continues(line("više puta u sedmici u razdoblju od", full), line("1. oktobra do 30. juna")))
        self.assertTrue(ups.continues(line("stepenom stručne spreme sa preko", full), line("25 godina radnog iskustva")))


class SplitTest(unittest.TestCase):
    LINES = ["PEDAGOŠKE STANDARDE I NORMATIVE"] + [x for n, roman in enumerate(ups.ROMAN, 1) for x in (
        [f"POGLAVLJE {roman}.", "STRUČNI SARADNICI (POMOĆNIK U ODGOJNO-", "OBRAZOVNOM PROCESU)", "(1) Prvi stav:",
         "a) stavka", "(2) Drugi stav."] if n == 11 else [f"POGLAVLJE {roman}.", "NASLOV", "(1) Tekst."])] + [
        "ZAVRŠNE ODREDBE", "(1) Stupaju na snagu danom donošenja."]

    def test_chapters_become_roman_entries(self):
        entries = ups.split(self.LINES)
        self.assertEqual([e["article"] for e in entries], [f"čl. {r}" for r in ups.ROMAN] + ["Završne odredbe"])
        xi = entries[10]
        self.assertEqual(xi["heading"], "STRUČNI SARADNICI (POMOĆNIK U ODGOJNO-OBRAZOVNOM PROCESU)")
        self.assertEqual(xi["paragraphs"], ["(1) Prvi stav:\na) stavka", "(2) Drugi stav."])
        self.assertNotIn("heading", entries[-1])

    def test_paragraph_gap_is_refused(self):
        lines = [x if x != "(2) Drugi stav." else "(3) Drugi stav." for x in self.LINES]
        with self.assertRaises(SystemExit):
            ups.split(lines)


class InsertedTest(unittest.TestCase):
    def test_punctuation_only_change_and_list_label_left_out(self):
        self.assertEqual(ups.inserted({"op": "replace", "old": "akušerskog usmjerenja.", "new": "akušerskog usmjerenja,"}), [])
        self.assertEqual(ups.inserted({"op": "replace", "old": "o) pozornica.",
                                       "new": "o) pozornica.\np) te druga opća sredstva"}), ["te druga opća sredstva"])
        self.assertEqual(ups.inserted({"op": "insert_paragraph", "text": "(15) Stručni saradnici"}), ["Stručni saradnici"])


if __name__ == "__main__":
    unittest.main()
