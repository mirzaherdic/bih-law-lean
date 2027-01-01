"""Tests of the linter on a list of criminal offences (MH-1289): "Ubistvo (član 166.)" cites the criminal code, not the
act that lists it; a parenthesis in a penal provision still cites this act. The same for a list of another law's provisions
(MH-1964)."""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import run  # noqa: E402

META = {"title": "Zakon o krivičnom postupku", "jurisdiction": "fbih", "rank": "law"}


def hits(text: str) -> list[str]:
    entries = [{"article": "čl. 1", "paragraphs": [text]}, {"article": "čl. 2", "paragraphs": ["Tekst."]}]
    a = run.Act.from_data("fbih/zakon-o-krivicnom-postupku", META, entries, None)
    return [h["target"] for h in run.Linter([a]).lint_act(a) if h["category"] == "broken_internal_ref"]


class OffenceListTest(unittest.TestCase):
    def test_offences_named_by_title(self):
        self.assertEqual(hits("za krivična djela:\na) Ubistvo (član 166.), Izazivanje rasne, vjerske mržnje (član 163a.), Otmica "
                              "(član 180. st. 2. i 3.)."), [])

    def test_offences_in_small_letters_of_the_code_the_introduction_names(self):
        items = "a) silovanje (član 203.),\nb) trgovina ljudima (član 210a.)."
        self.assertEqual(hits("Upisuju se lica osuđena za krivična djela iz Glave XIX (Krivična djela protiv morala) Krivičnog zakona "
                              "Federacije, a to su:\n" + items), [])
        self.assertEqual(hits("Upisuju se lica osuđena za krivična djela, a to su:\n" + items), ["čl. 203", "čl. 210a"])

    def test_offences_on_the_line_of_the_introduction(self):
        self.assertEqual(hits("c) krivičnih djela: Ubistvo (član 166.), Silovanje (član 203.),"), [])

    def test_offences_separated_by_semicolons(self):
        self.assertEqual(hits("d) krivičnih djela: Otmica (član 177); Prinuda na spolni odnos (203), Primanje dara i drugih oblika "
                              "koristi (član 374); Davanje poklona (član 376a);"), [])

    def test_penal_provision_is_still_read_as_this_act(self):
        self.assertEqual(hits("Novčanom kaznom kaznit će se organ ako:\na) ne izda rješenje (član 210. stav 1.);"), ["čl. 210"])

    def test_own_article_beside_the_words_criminal_offence(self):
        self.assertEqual(hits("Ako je krivično djelo učinjeno, sud odlučuje (član 210.)."), ["čl. 210"])

    def test_criminal_code_named_after_the_parenthesis(self):
        self.assertEqual(hits("Obustavljaju se postupci prema Glavi XX, Krivična djela protiv časti (čl. od 213. do 220.) Krivičnog "
                              "zakona Federacije."), [])
        self.assertEqual(hits("Obustavljaju se postupci (čl. od 213. do 220.) i izvršenje kazni."), ["čl. 213", "čl. 220"])

    def test_list_of_offences_the_code_prescribes(self):
        for text in ("Pomilovanje se ne daje za krivična djela propisana Krivičnim zakonikom Republike Srpske (u daljem tekstu: Krivični zakonik), i "
                     "to: obljuba sa djetetom (član 172), navođenje na prostituciju (član 180).",
                     "(1) Upisuju se lica osuđena za krivična djela propisana Krivičnim zakonikom Republike Srpske (\"Službeni glasnik\", broj 64/17), i "
                     "to:\n1) trgovina djecom (član 146),\n2) obljuba (član 172).",
                     "Лица која су починила кривична дјела прописана Кривичним законом Републике Српске: против привреде (члан 257. до члана 292а.)."):
            self.assertEqual(hits(text), [])

    def test_the_code_named_without_a_list(self):
        self.assertEqual(hits("Za krivična djela propisana Krivičnim zakonikom sud odlučuje (član 210.)."), ["čl. 210"])
        self.assertEqual(hits("Za krivična djela propisana Krivičnim zakonikom, i to: obljuba (član 172), odlučuje sud iz člana 210. ovog zakona."),
                         ["čl. 210"])

    def test_one_item_printed_with_two_parentheses(self):
        text = "Nema odgovornosti:\na) za mišljenje;\nb) po zakonu;\n(c) ako je razumno. Sud cijeni razloge iz tačke %s) stava 1. ovog člana."
        self.assertEqual(hits(text % "c"), [])
        self.assertEqual(hits(text % "d"), ["čl. 1 st. 1 tač. d"])
        items = run.items_of("Lista:\na) jedno:\n(a) prvo\n(b) drugo\nb) dva")   # sub-items stay sub-items
        self.assertEqual((items.labels, items.nested), (["a", "b"], True))

    def test_list_of_another_laws_provisions(self):
        self.assertEqual(hits("Na ček se primjenjuju sljedeće odredbe Zakona o mjenici (\"Službene novine\", broj 32/00):\n"
                              "1) o razlikama o svoti (član 8.)\n2) o protestu (čl. 71. do 78. i član 79. stav 2.),"), [])

    def test_list_of_another_laws_provisions_in_ekavian(self):
        self.assertEqual(hits("На чек се примењују следеће одредбе Закона о меници:\n1) о разликама у износу (члан 8.);\n"
                              "2) о протесту (чл. 71. до 78. и члан 79. став 2.)."), [])

    def test_list_of_this_laws_provisions(self):
        self.assertEqual(hits("Na vlastitu mjenicu primjenjuju se odredbe ovog zakona:\n- o plaćanju (čl. 42.),"), ["čl. 42"])
        self.assertEqual(hits("Примењују се одредбе овог закона о трасираној меници:\n- о плаћању (чл. 42.),"), ["čl. 42"])

    def test_list_of_offences_the_criminal_code_prescribes(self):
        text = "(1) Zakon se primjenjuje na krivična djela propisana %s:\n1) protiv života:\n1. teško ubistvo (član 125. stav 2),"
        self.assertEqual(hits(text % "Krivičnim zakonikom Republike Srpske (u daljem tekstu: Krivični zakonik)"), [])
        self.assertEqual(hits(text % "ovim zakonom i Krivičnim zakonikom"), ["čl. 125"])
        self.assertEqual(hits("Krivična djela propisana Krivičnim zakonikom goni tužilac (član 125)."), ["čl. 125"])


if __name__ == "__main__":
    unittest.main()
