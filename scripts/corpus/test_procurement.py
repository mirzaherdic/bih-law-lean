"""Offline tests for the concession laws built by procurement.py (MH-306, MH-310): the RS Zakon o koncesijama and the Brčko
Zakon o koncesijama u Brčko distriktu BiH, as built."""
import json
import unittest
from pathlib import Path

CORPUS = Path(__file__).resolve().parents[2] / "corpus"


def articles(path: str) -> dict:
    lines = (CORPUS / path / "articles.jsonl").read_text(encoding="utf8").splitlines()
    return {a["article"]: a for a in map(json.loads, lines)}


class RsConcessions(unittest.TestCase):
    def setUp(self):
        self.by_id = articles("rs/zakon-o-koncesijama")

    def test_gazette_wording_of_the_base(self):
        a = self.by_id
        self.assertEqual(len(a), 88)
        self.assertEqual(a["čl. 1"]["part"], "I - OSNOVNE ODREDBE")
        self.assertTrue(a["čl. 61"]["part"].endswith("UGOVORA O KONCESIJI I RJEŠAVANjE SPOROVA"))   # wrapped title joined
        self.assertIn("3) aerodroma;", a["čl. 6"]["paragraphs"][0])                 # ';' as in the gazette
        self.assertIn("poziva se pisanim putem", a["čl. 25"]["paragraphs"][5])      # word order of the gazette
        self.assertTrue(a["čl. 61"]["paragraphs"][0].startswith("(1) "))            # number restored from the gazette

    def test_amendments(self):
        a = self.by_id
        items = a["čl. 6"]["paragraphs"][0].split("\n")
        self.assertEqual(items[-1][:3], "p) ")                                       # 16/18 čl. 1
        self.assertIn("j) prostori i objekti građevinskog", a["čl. 6"]["paragraphs"][0])   # 70/20 čl. 2
        self.assertEqual(a["čl. 29"]["section"], "1. Koncesione naknade i garancije")      # 16/18 čl. 2
        self.assertEqual(a["čl. 30e"]["section"].split(" / ")[1], "1.3 Koncesione naknade u oblasti saobraćaja i veza")
        order = list(a)
        self.assertEqual(order[order.index("čl. 30m") + 1], "čl. 30nj")             # 111/21 čl. 1: after čl. 30m
        self.assertIn("od 1.1 do 1.6", a["čl. 30n"]["paragraphs"][0])                # 111/21 čl. 2
        self.assertEqual(a["čl. 32"]["section"], "2. Raspodjela koncesione naknade")
        self.assertEqual([p[:3] for p in a["čl. 32"]["paragraphs"]], [f"({n})" for n in range(1, 9)])
        self.assertTrue(a["čl. 32"]["paragraphs"][5].endswith("jedinice lokalne samouprave"))  # 70/20 čl. 10 tač. 3)
        self.assertEqual(len(a["čl. 25"]["paragraphs"]), 8)                          # 70/20 čl. 5
        self.assertEqual(len(a["čl. 12"]["paragraphs"]), 8)                          # 70/20 čl. 3
        self.assertEqual(len(a["čl. 67"]["paragraphs"]), 5)                          # 70/20 čl. 12, 111/21 čl. 3

    def test_gazette_wording_of_70_20_and_111_21(self):
        # MH-310: the gazette pages of 70/20 and 111/21 are followed where the adopted texts differ
        a = self.by_id
        self.assertIn("(u daljem tekstu: koncedent)", a["čl. 12"]["paragraphs"][7])
        self.assertIn("prostornoplanske", a["čl. 12"]["paragraphs"][2])
        self.assertIn("aneks ugovora o koncesiji u slučaju:", a["čl. 26"]["paragraphs"][1])
        self.assertIn("koncesija, koncedent licu", a["čl. 37"]["paragraphs"][0])
        self.assertIn("imovinskopravne odnose", a["čl. 37"]["paragraphs"][2])
        self.assertIn("sa fotonaponskim ćelijama na objektima", a["čl. 6"]["paragraphs"][0])
        self.assertIn("koncendent", a["čl. 5"]["paragraphs"][0])                     # the law of 2013 is unchanged
        self.assertTrue(a["čl. 30nj"]["paragraphs"][1].endswith("koncesione djelatnosti"))   # 'djelatnosti”.'
        self.assertTrue(a["čl. 67"]["paragraphs"][4].endswith("tih postupaka"))


class BrckoConcessions(unittest.TestCase):
    def test_act(self):
        a = articles("brcko/zakon-o-koncesijama-u-brcko-distriktu-bosne-i-hercegovine")
        self.assertEqual(len(a), 66)
        self.assertEqual(a["čl. 1"]["heading"], "(Predmet zakona)")
        self.assertEqual(a["čl. 3"]["part"], "DIO DRUGI - KONCESIJE / POGLAVLJE I. NAČIN STICANJA I VRSTE KONCESIJA")
        self.assertIn("41/06, 19/07 i 02/08", a["čl. 66"]["paragraphs"][1])
        meta = json.loads((CORPUS / "brcko/zakon-o-koncesijama-u-brcko-distriktu-bosne-i-hercegovine/meta.json")
                          .read_text(encoding="utf8"))
        self.assertFalse(meta["consolidated"])


if __name__ == "__main__":
    unittest.main()
