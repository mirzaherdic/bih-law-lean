#!/usr/bin/env python3
"""Tests of fbih_specialisations_annexes.py and fbih_specialisations_annex_norms.py (MH-1177), without the downloaded pages."""
import json
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fbih_specialisations_annex_norms as norms  # noqa: E402
import fbih_specialisations_annexes as annexes  # noqa: E402

ACT = norms.folder(norms.SLUG)


def read(name: str) -> list[dict]:
    return [json.loads(x) for x in (ACT / name).read_text(encoding="utf8").splitlines()]


class Annexes(unittest.TestCase):
    def test_head(self):
        self.assertEqual(annexes.head("Naziv specijalizacije Infektologija Naziv koji se stiče polaganjem specijalističkog ispita Specijalista infektologije "
                                      "Trajanje specijalizacije Program specijalizacije 60 mjeseci (5 godina) Oblast Trajanje (mjeseci)"),
                         ["Naziv specijalizacije Infektologija", "Naziv koji se stiče polaganjem specijalističkog ispita Specijalista infektologije",
                          "Trajanje specijalizacije 60 mjeseci (5 godina)"])
        with self.assertRaises(SystemExit):
            annexes.head("Naziv specijalizacije Infektologija Program specijalizacije")

    def test_months(self):
        for text, expected in (("36 mjeseci", 36), ("3 godine i 6 mjeseci (42 mjeseca)", 42), ("Tri godine (36 mjeseci)", 36),
                               ("26 mjeseci (2 godine i 2 mjeseca)", 26), ("(program 2): 1,5 godina (18 mjeseci)", 18)):
            self.assertEqual(norms.months("Trajanje specijalizacije " + text), expected)
        with self.assertRaises(SystemExit):
            norms.months("Trajanje specijalizacije 60 mjeseci (4 godine)")

    def test_base(self):
        self.assertEqual(norms.base("Uvjeti za specijalizaciju završena osnovna specijalizacija - opća hirurgija - ortopedija"),
                         "a completed specialisation in one of: general surgery; orthopaedics")
        with self.assertRaises(SystemExit):
            norms.base("Uvjeti za specijalizaciju završena osnovna specijalizacija - nepoznata")

    def test_corpus(self):
        """Every branch has its row, and every duration printed in a row its norm."""
        entries = {a["article"]: a["paragraphs"] for a in read("articles.jsonl") if a["article"].startswith("Prilog")}
        rows = {name: [p for p in ps if " | " in p] for name, ps in entries.items()}
        added = len(annexes.RADIOLOGY_53) + len(annexes.RADIOLOGY_84)
        self.assertEqual({k: len(v) for k, v in rows.items()},
                         {"Prilog 1": sum(annexes.COUNTS[f"PRILOG 1.{n}."] for n in range(1, 5)), "Prilog 2": annexes.COUNTS["PRILOG 2."] + added,
                          "Prilog 3": annexes.COUNTS["PRILOG 3."]})
        written = read("norms.jsonl")
        for name, found in rows.items():
            printed = sum(bool(norms.DURATION.match(part)) for r in found for part in r.split(" | "))
            self.assertEqual(sum(n["article"] == name for n in written), printed, name)


if __name__ == "__main__":
    unittest.main()
