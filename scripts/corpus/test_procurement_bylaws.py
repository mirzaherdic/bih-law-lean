"""Offline tests for the procurement bylaws built by procurement_bylaws.py (MH-111), as built."""
import json
import unittest
from pathlib import Path

CORPUS = Path(__file__).resolve().parents[2] / "corpus" / "state"


def articles(slug: str) -> dict:
    lines = (CORPUS / slug / "articles.jsonl").read_text(encoding="utf8").splitlines()
    return {a["article"]: a for a in map(json.loads, lines)}


class TenderInstruction(unittest.TestCase):
    """The one act read from the issue PDF: divisions, broken lines and the lost hyphen."""

    def setUp(self):
        self.a = articles("uputstvo-za-pripremu-modela-tenderske-dokumentacije-i-ponuda")

    def test_structure(self):
        a = self.a
        self.assertEqual(len(a), 23)                                         # preamble + 22 articles
        self.assertEqual(len(a["preambula"]["paragraphs"]), 1)               # enacting sentence joined
        self.assertEqual(a["čl. 1"]["part"], "I. GLAVA - Opšte odredbe")
        self.assertEqual(a["čl. 22"]["part"], "V. GLAVA - Prelazne i završne odredbe")
        self.assertEqual(a["čl. 16"]["section"], "Postupak prijema ponuda")
        self.assertEqual(a["čl. 10"]["heading"], "(Alternativna ponuda)")
        self.assertTrue(a["čl. 1"]["paragraphs"][-1].endswith("2015. godine."))   # no division title left in the text
        self.assertEqual([p[:3] for p in a["čl. 3"]["paragraphs"]], ["(1)", "(2)", "(4)", "(5)", "(6)", "(7)"])

    def test_lines(self):
        items = self.a["čl. 9"]["paragraphs"][1].split("\n")
        self.assertIn("c) izjavu o ispunjenosti uslova iz člana 45. Stav (1) tač. a) do d) Zakona,", items)
        self.assertIn("adresa e-pošte", self.a["čl. 9"]["paragraphs"][3])


class Amended(unittest.TestCase):
    def test_commission(self):
        a = articles("pravilnik-o-uspostavljanju-i-radu-komisije-za-nabavke")
        self.assertEqual(a["čl. 1"]["part"], "OPĆE ODREDBE")
        p = a["čl. 4"]["paragraphs"]
        self.assertEqual([x[:3] for x in p], ["(1)", "(2)", "(3)", "(4)"])           # 49/23
        self.assertIn("250.000,00 KM", p[1])
        self.assertTrue(a["čl. 4"]["heading"].startswith("(Imenovanje članova komisije, učešće"))

    def test_training(self):
        a = articles("pravilnik-o-obuci-sluzbenika-za-javne-nabavke")
        self.assertEqual(len(a["čl. 4"]["paragraphs"]), 2)                              # 31/23 čl. 1
        self.assertEqual(len(a["čl. 5"]["paragraphs"]), 4)                              # 31/23 čl. 2: st. 5 deleted
        self.assertIn("TMIS", a["čl. 8"]["paragraphs"][2])
        self.assertTrue(a["čl. 7"]["paragraphs"][1].endswith("putem vebinara"))
        self.assertNotIn("section", a["čl. 14"])                                        # the list of čl. 13 kept
        self.assertEqual(a["čl. 13"]["paragraphs"][0].count("\n"), 3)


class SectorInstruction(unittest.TestCase):
    def test_no_title_as_division(self):
        a = articles("uputstvo-o-uslovima-i-nacinu-na-koji-sektorski-ugovorni-organ-dodjeljuje-ugovore-povezanom-preduzecu")
        self.assertNotIn("part", a["čl. 1"])


class PartTwo(unittest.TestCase):
    """MH-307: the remaining bylaws of the procurement law and the state register of concession contracts."""

    def test_vocabulary_left_out(self):
        a = articles("odluka-o-koristenju-jedinstvenog-rjecnika-javnih-nabavki")
        self.assertEqual(list(a), ["preambula", "čl. 1", "čl. 2", "čl. 3", "čl. 4"])
        self.assertNotIn("CODE", a["čl. 4"]["paragraphs"][-1])
        self.assertEqual(a["čl. 2"]["paragraphs"][1].count("\n"), 4)                 # points a) to d)

    def test_contracting_authorities(self):
        a = articles("pravilnik-sa-popisom-ugovornih-organa-po-kategorijama-koji-su-obavezni-primjenjivati-zakon-o-"
                     "javnim-nabavkama")
        self.assertEqual(len(a), 8)
        items = a["čl. 1"]["paragraphs"][0].split("\n")
        self.assertIn("Za tačku c) ovog stava utvrđuju se slijedeće kategorije:", items)
        self.assertEqual(items[-1], "13) Zdravstvo.")

    def test_statement_decisions(self):
        for slug in ("odluka-o-obliku-izjave-o-ispunjenosti-uslova-iz-clana-50-stav-1-zakona-o-javnim-nabavkama",
                     "odluka-o-obliku-izjave-o-ispunjenju-uslova-iz-clana-51-stav-1-zakona-o-javnim-nabavkama"):
            a = articles(slug)
            self.assertEqual(len(a), 9)
            self.assertNotIn("part", a["čl. 1"])
            self.assertEqual(a["čl. 8"]["heading"], "(Stupanje na snagu)")

    def test_concession_register(self):
        a = articles("pravilnik-o-registru-ugovora-o-koncesijama")
        self.assertEqual(a["čl. 1"]["part"], "DIO PRVI – UVODNE NAPOMENE")
        self.assertEqual(a["čl. 8"]["part"], "DIO DRUGI- ORGANIZACIJA I VOĐENJE REGISTRA / GLAVA II - DOSTUPNOST PODATAKA")
        self.assertEqual(len(a["čl. 8"]["paragraphs"]), 5)


if __name__ == "__main__":
    unittest.main()
