"""Tests for company.py (MH-79). Run: python3 -m unittest discover -s scripts/corpus"""
import unittest

from company import fold_subsections, restore_labels
from fetch_act import split_articles

LINES = [
    "GLAVA 3: DIONIČKO DRUŠTVO",
    "ODJELJAK 5: ORGANI DIONIČKOG DRUŠTVA",
    "PODODJELJAK 4: SKUPŠTINA",
    "1. NADLEŽNOST I OVLAŠTENJA SKUPŠTINE",
    "Nadležnost skupštine",
    "Član 222",
    "(1) Skupština odlučuje o:",
    "1. izmjenama statuta,",
    "2. izboru nadzornog odbora.",
    "2. SAZIVANJE SKUPŠTINE",
    "Sazivanje",
    "Član 224",
    "Skupštinu saziva uprava.",
    "ODJELJAK 7: AMANDMANI NA STATUT DRUŠTVA I SMANJENJE ILI POVEĆANJE",
    "DIONIČKOG KAPITALA",
    "PODODJELJAK 1: AMANDMANI NA STATUT DRUŠTVA",
    "Član 246",
    "Statut se mijenja odlukom skupštine.",
    "GLAVA 4: DRUŠTVO SA OGRANIČENOM ODGOVORNOŠĆU",
    "ODJELJAK 1: OSNIVANJE DRUŠTVA",
    "Član 339",
    "Društvo osniva jedan ili više osnivača.",
]


class FoldSubsections(unittest.TestCase):
    def test_parts(self):
        articles = split_articles(fold_subsections(LINES), allow_irregular=True, title_above=True)
        parts = {a["article"]: a["part"] for a in articles}
        self.assertEqual(parts["čl. 222"], "GLAVA 3: DIONIČKO DRUŠTVO / ODJELJAK 5: ORGANI DIONIČKOG DRUŠTVA / "
                                           "PODODJELJAK 4: SKUPŠTINA / 1. NADLEŽNOST I OVLAŠTENJA SKUPŠTINE")
        self.assertEqual(parts["čl. 224"], "GLAVA 3: DIONIČKO DRUŠTVO / ODJELJAK 5: ORGANI DIONIČKOG DRUŠTVA / "
                                           "PODODJELJAK 4: SKUPŠTINA / 2. SAZIVANJE SKUPŠTINE")
        self.assertEqual(parts["čl. 246"], "GLAVA 3: DIONIČKO DRUŠTVO / ODJELJAK 7: AMANDMANI NA STATUT DRUŠTVA I "
                                           "SMANJENJE ILI POVEĆANJE DIONIČKOG KAPITALA / PODODJELJAK 1: AMANDMANI NA "
                                           "STATUT DRUŠTVA")
        self.assertEqual(parts["čl. 339"], "GLAVA 4: DRUŠTVO SA OGRANIČENOM ODGOVORNOŠĆU / ODJELJAK 1: OSNIVANJE DRUŠTVA")
        first = next(a for a in articles if a["article"] == "čl. 222")
        self.assertEqual(first["paragraphs"], ["(1) Skupština odlučuje o:\n1. izmjenama statuta,\n2. izboru nadzornog "
                                               "odbora."])

    def test_list_items_are_not_titles(self):
        # numbered items inside an article stay items; only capitalised numbered lines under a PODODJELJAK are titles
        self.assertEqual(fold_subsections(["Član 1", "1. izmjenama statuta,"]), ["Član 1", "1. izmjenama statuta,"])


TEXT = [
    "POGLAVLJE I. (OPĆE ODREDBE)",
    "Član 1.",
    "(Oblici društva)",
    "Društvo može biti organizirano u jednom od sljedećih oblika:",
    "društvo sa neograničenom solidarnom odgovornošću;",
    "komanditno društvo.",
    "Odredbe ovog zakona odnose se na sva društva.",
    "Član 2.",
    "(Valjanost poslova)",
    "Poslovi su valjani.",
    "Dio osnovnog kapitala može biti uplaćen.",
]
LABELLED = [
    "DIO PRVI - (ZAJEDNIČKE ODREDBE) POGLAVLJE I. (OPĆE ODREDBE)",
    "Član 1.",
    "(Oblici društva)",
    "(1) Društvo može biti organizirano u jednom od sljedećih oblika:",
    "a) društvo sa neograničenom solidarnom odgovornošću; b) komanditno društvo.",
    "(2)Odredbe ovog zakona odnose se na sva društva.",
    "Član 2. (Valjanost poslova)",
    "(1) Poslovi su valjani. (2) Dio osnovnog kapitala može biti uplaćen.",
]


class RestoreLabels(unittest.TestCase):
    def test_labels_carried_over(self):
        lines, notes = restore_labels(TEXT, LABELLED, [])
        self.assertEqual(lines[3:7], ["(1) Društvo može biti organizirano u jednom od sljedećih oblika:",
                                      "a) društvo sa neograničenom solidarnom odgovornošću;", "b) komanditno društvo.",
                                      "(2) Odredbe ovog zakona odnose se na sva društva."])
        # "Dio …" is text, not a division title
        self.assertEqual(lines[9:], ["(1) Poslovi su valjani.", "(2) Dio osnovnog kapitala može biti uplaćen."])
        self.assertIn("4 paragraph numbers and 2 point labels", notes[0])

    def test_unexpected_wording_difference_stops(self):
        changed = LABELLED[:-1] + ["(1) Poslovi su valjani. (2) Dio osnovnog kapitala moze biti uplacen."]
        with self.assertRaises(SystemExit):
            restore_labels(TEXT, changed, [])
        restore_labels(TEXT, changed, ["čl. 2"])

    def test_line_count_mismatch_stops(self):
        with self.assertRaises(SystemExit):
            restore_labels(TEXT[:-1], LABELLED, [])


if __name__ == "__main__":
    unittest.main()


class RsRegistrationTest(unittest.TestCase):
    """The RS Zakon o registraciji poslovnih subjekata (MH-302): the decoder of its gazette page, the text fixes made
    before the labels are restored, and the act as built."""

    def test_shifted_cyrillic(self):
        from shifted_cyrillic import decode
        self.assertEqual(decode("ɇɚ ɨɫɧɨɜɭ ɱɥɚɧɚ 80."), "На основу члана 80.")
        self.assertEqual(decode("ɛɪɨʁ ɨɞɥɢɤɨɜɚʃɢɦɚ ɩɨʂɭ ɞɨɫɬɢɝɧɭʄɚ ɍɪɟɻɭʁɭ ȾɈȾȳȿɅɂ ɈȾɅɂɄɈȼȺȵȺ"),
                         "број одликовањима пољу достигнућа Уређују ДОДЈЕЛИ ОДЛИКОВАЊА")
        self.assertEqual(decode("Mɢɥɨɪɚɞ (051) e-mail"), "Mилорад (051) e-mail")
        with self.assertRaises(ValueError):
            decode("ʅ")   # a code point of the block not yet seen in a source (џ?) is not guessed

    def test_text_fixes(self):
        from rs_education import apply_text_fixes
        lines = ["Član 1.", "Ovim zakonom se uređuje.", "Član 2.", "Podaci se unose, u slučaju spajanja.", "Član 3.", "u slučaju"]
        done = apply_text_fixes(lines, [("čl. 2", "unose, u slučaju", "unose u slučaju")], "test")
        self.assertEqual(lines[3], "Podaci se unose u slučaju spajanja.")
        self.assertEqual(done, [{"op": "replace", "article": "čl. 2", "old": "unose, u slučaju", "new": "unose u slučaju"}])
        with self.assertRaises(SystemExit):   # the words must be in the article named
            apply_text_fixes(lines, [("čl. 1", "u slučaju", "x")], "test")

    def test_act(self):
        import json
        from pathlib import Path
        folder = Path(__file__).resolve().parents[2] / "corpus" / "rs" / "zakon-o-registraciji-poslovnih-subjekata-u-republici-srpskoj"
        by_id = {a["article"]: a for a in map(json.loads, (folder / "articles.jsonl").read_text(encoding="utf8").splitlines())}
        self.assertEqual(len(by_id), 104)
        self.assertEqual(by_id["čl. 13"]["paragraphs"][1], "(2) Ako su ispunjeni uslovi iz stava 1. ovog člana, nadležni "
                         "registarski sud donosi rješenje kojim odobrava registraciju i upis u Registar.")   # 15/16 čl. 3
        self.assertTrue(by_id["čl. 13"]["paragraphs"][2].startswith("(3) Ako nisu ispunjeni uslovi za registraciju, "))
        self.assertEqual(by_id["čl. 6"]["section"], "1. Pokretanje postupka")
        self.assertEqual(by_id["čl. 6"]["paragraphs"][9][:4], "(10)")                # 84/19 čl. 3 renumbering
        self.assertEqual(by_id["čl. 8"]["paragraphs"][2][:3], "(3)")                 # 1/26 čl. 2
        self.assertEqual(by_id["čl. 12"]["paragraphs"][8][:3], "(9)")                # 1/26 čl. 4
        self.assertEqual(by_id["čl. 50"]["paragraphs"], ["(brisano)"])               # 15/16 čl. 23
        self.assertEqual(by_id["čl. 22"]["paragraphs"][0].split("\n")[-1], "nj) mejl-adresa privrednog društva.")
        self.assertIn("u ‘Službenom glasniku Republike Srpske’ objavljuje", by_id["čl. 14"]["paragraphs"][4])  # gazette 15/16
        self.assertIn("vratiti je nadležnom", by_id["čl. 18"]["paragraphs"][3])       # gazette 67/13
        self.assertEqual(by_id["čl. 2"]["part"], "I - OSNOVNE ODREDBE")
        self.assertEqual(len(by_id["čl. 32"]["paragraphs"]), 5)                     # 1/26 čl. 9
