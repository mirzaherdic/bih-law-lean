"""Tests of scripts/bulk/reading_leads.py (MH-532) on a fictional act and its fictional amendment: the lead lists of the
reading techniques (domain clause, transitional provisions, a time limit in inserted text, an exclusive 'i', a reference
whose paragraph an amendment moved). Leads only: nothing here is a finding."""
import json
import shutil
import sys
import tempfile
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import reading_leads as L  # noqa: E402

ACT = "fixture/zakon-o-registru"
ARTICLES = [
    {"article": "čl. 1", "heading": "Predmet", "paragraphs": ["Ovim zakonom uređuje se upis u registar i brisanje iz registra."]},
    {"article": "čl. 2", "heading": "Upis", "paragraphs": [
        "(1) Zahtjev za upis podnosi podnosilac.",
        "(2) Zahtjev se podnosi elektronski.",
        "(3) Organ odlučuje o zahtjevu u roku od 15 dana.",
        "(4) Protiv rješenja iz stava 3. ovog člana dozvoljena je žalba."]},
    {"article": "čl. 3", "heading": "Takse", "paragraphs": [
        "Taksu ne plaća udruženje koje je fizičko i pravno lice."]},
    {"article": "čl. 4", "heading": "Usklađivanje", "part": "PRELAZNE I ZAVRŠNE ODREDBE", "paragraphs": [
        "Organ je dužan uskladiti registar u roku od 60 dana od dana stupanja na snagu ovog zakona."]},
    {"article": "čl. 5", "part": "PRELAZNE I ZAVRŠNE ODREDBE", "paragraphs": [
        "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja."]},
]
EDITS = [
    {"op": "insert_paragraph", "by": "9/20 čl. 1", "article": "čl. 2", "after": 1, "text": "(2) Zahtjev se podnosi elektronski."},
    {"op": "insert_article", "by": "9/20 čl. 2", "after": "čl. 3", "article": {
        "article": "čl. 4", "paragraphs": ["Organ je dužan uskladiti registar u roku od 60 dana od dana stupanja na snagu ovog zakona."]}},
]


class ReadingLeadsTest(unittest.TestCase):
    def setUp(self):
        self.root = Path(tempfile.mkdtemp())
        d = self.root / "corpus" / ACT
        d.mkdir(parents=True)
        (d / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in ARTICLES), encoding="utf8")
        (d / "norms.jsonl").write_text("", encoding="utf8")
        (d / "meta.json").write_text(json.dumps({"title": "Zakon o registru", "jurisdiction": "fixture"}), encoding="utf8")
        am = self.root / "scripts/corpus/amendments"
        am.mkdir(parents=True)
        (am / "fixture-zakon-o-registru.json").write_text(json.dumps(EDITS, ensure_ascii=False), encoding="utf8")

    def tearDown(self):
        shutil.rmtree(self.root)

    def test_leads(self):
        r = L.leads(ACT, self.root)
        self.assertEqual([x["article"] for x in r["domain"]], ["čl. 1"])
        self.assertEqual({x["article"] for x in r["temporal"]}, {"čl. 4", "čl. 5"})
        ev = r["event_deadlines"]
        self.assertEqual(len(ev), 1)
        self.assertEqual(ev[0]["article"], "čl. 4")
        self.assertTrue(ev[0]["amended"], "a time limit in text an amending act wrote is marked")
        self.assertEqual(ev[0]["amended_by"], ["9/20"])
        self.assertEqual([x["article"] for x in r["exclusive_and"]], ["čl. 3"])
        # čl. 2 st. 4 (base text) cites st. 3, and 9/20 inserted a paragraph after st. 1: the cited paragraph moved
        self.assertEqual([(x["article"], x["target"]) for x in r["amended_refs"]], [("čl. 2", "čl. 2")])

    def test_cyrillic_is_read(self):
        self.assertEqual(L.lat("Овим законом се уређује"), "Ovim zakonom se uređuje")


if __name__ == "__main__":
    unittest.main()
