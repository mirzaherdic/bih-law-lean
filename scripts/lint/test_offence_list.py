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

    def test_offences_on_the_line_of_the_introduction(self):
        self.assertEqual(hits("c) krivičnih djela: Ubistvo (član 166.), Silovanje (član 203.),"), [])

    def test_penal_provision_is_still_read_as_this_act(self):
        self.assertEqual(hits("Novčanom kaznom kaznit će se organ ako:\na) ne izda rješenje (član 210. stav 1.);"), ["čl. 210"])

    def test_own_article_beside_the_words_criminal_offence(self):
        self.assertEqual(hits("Ako je krivično djelo učinjeno, sud odlučuje (član 210.)."), ["čl. 210"])

    def test_list_of_another_laws_provisions(self):
        self.assertEqual(hits("Na ček se primjenjuju sljedeće odredbe Zakona o mjenici (\"Službene novine\", broj 32/00):\n"
                              "1) o razlikama o svoti (član 8.)\n2) o protestu (čl. 71. do 78. i član 79. stav 2.),"), [])

    def test_list_of_this_laws_provisions(self):
        self.assertEqual(hits("Na vlastitu mjenicu primjenjuju se odredbe ovog zakona:\n- o plaćanju (čl. 42.),"), ["čl. 42"])


if __name__ == "__main__":
    unittest.main()
