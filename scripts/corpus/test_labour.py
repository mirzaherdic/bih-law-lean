"""Offline tests for the labour law recipe's line corrections (labour.py, MH-67) and the RS act (MH-256)."""
import json
import re
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import amend  # noqa: E402
import fetch_act  # noqa: E402
import labour  # noqa: E402
import rs_education  # noqa: E402

ROOT = Path(__file__).resolve().parents[2]
RS_ACT = ROOT / "corpus" / "rs" / "zakon-o-radu"
RS_EDITS = Path(__file__).resolve().parent / "amendments" / "rs-zakon-o-radu.json"


class LabourTest(unittest.TestCase):
    def test_join_continuations(self):
        lines, joined = labour.join_continuations(
            ["1. Žena ima pravo na odsustvo od", "dvanaest mjeseci.", "a) po sili zakona:", "a. smrću radnika;"])
        self.assertEqual(lines, ["1. Žena ima pravo na odsustvo od dvanaest mjeseci.", "a) po sili zakona:",
                                 "a. smrću radnika;"])
        self.assertEqual(len(joined), 1)

    def test_split_titles(self):
        lines, split = labour.split_titles(["Član 23", "(Obaveza obavještavanja) Poslodavac je dužan.",
                                            "(1) Tekst (ostaje) ovako."])
        self.assertEqual(lines, ["Član 23", "(Obaveza obavještavanja)", "Poslodavac je dužan.",
                                 "(1) Tekst (ostaje) ovako."])
        self.assertEqual(split, ["Član 23 (Obaveza obavještavanja)"])

    def test_state_headings(self):
        lines, fixed = labour.state_headings(["Član 53.a", "Član 53.c Zaposleniku prestaje radni odnos.",
                                              "c) Zabrana diskriminacije Član 86.a", "Član 54.",
                                              "u skladu s članom 12. ovog zakona"])
        self.assertEqual(lines, ["Član 53a.", "Član 53c.", "Zaposleniku prestaje radni odnos.",
                                 "c) Zabrana diskriminacije", "Član 86a.", "Član 54.",
                                 "u skladu s članom 12. ovog zakona"])
        self.assertEqual(len(fixed), 3)

    def test_take_sections(self):
        lines = ["I - OSNOVNE ODREDBE", "Član 1.", "1. Tekst.", "III - PRAVA ZAPOSLENIKA",
                 "1. Zaključivanje ugovora o radu", "a) Sadržaj ugovora o radu", "Član 2.", "1. Ugovor sadrži:",
                 "a) naziv;", "2. Radno vrijeme", "Član 3.", "Tekst.",
                 "12. Disciplinska odgovornost d)Povrede službene dužnosti", "Član 4.", "1. Tekst."]
        out, structure = labour.take_sections(lines)
        self.assertEqual(out, ["Član 1.", "1. Tekst.", "Član 2.", "1. Ugovor sadrži:", "a) naziv;", "Član 3.",
                               "Tekst.", "Član 4.", "1. Tekst."])
        self.assertEqual(structure, [
            ("I - OSNOVNE ODREDBE", ""),
            ("III - PRAVA ZAPOSLENIKA", "1. Zaključivanje ugovora o radu / a) Sadržaj ugovora o radu"),
            ("III - PRAVA ZAPOSLENIKA", "2. Radno vrijeme"),
            ("III - PRAVA ZAPOSLENIKA", "12. Disciplinska odgovornost / d) Povrede službene dužnosti")])

    def test_single_asterisk_tail_is_cut(self):
        lines = ["Član 1.", "Tekst.", "Član 2.", "Ovaj zakon stupa na snagu.", "*", "“Službeni glasnik BiH“ broj 7/05",
                 "Član 2.", "Stupa na snagu."]
        articles = fetch_act.split_articles(lines)
        self.assertEqual([a["article"] for a in articles], ["čl. 1", "čl. 2"])


class RsZakonORaduTest(unittest.TestCase):
    """The committed RS Zakon o radu (1/16 with 66/18, 91/21, 119/21, 112/23, 39/24, 28/26, 59/26; MH-256)."""

    @classmethod
    def setUpClass(cls):
        cls.articles = [json.loads(line) for line in (RS_ACT / "articles.jsonl").read_text(encoding="utf8").splitlines()]
        cls.by_id = {a["article"]: a for a in cls.articles}
        cls.meta = json.loads((RS_ACT / "meta.json").read_text(encoding="utf8"))

    def test_meta(self):
        self.assertFalse(self.meta["consolidated"])
        self.assertEqual(self.meta["articles"], 283)
        self.assertEqual(self.meta["articles"], fetch_act.count_articles(self.articles))
        self.assertIn("59/26", self.meta["gazette"])

    def test_sequence_and_paragraph_numbers(self):
        self.assertEqual(fetch_act.check_sequence(self.articles), [])
        self.assertEqual([a["article"] for a in self.articles[-10:-2]],
                         ["čl. 271", "čl. 271a", "čl. 271b", "čl. 271v", "čl. 271g", "čl. 271d", "čl. 271đ", "čl. 271e"])
        for a in self.articles:
            numbers = [int(m.group(1)) for p in a["paragraphs"] for m in [re.match(r"\((\d+)\)", p)] if m]
            if a["article"] != "čl. 172":   # numbers its third paragraph "(2)" again, as in the gazette
                self.assertEqual(numbers, list(range(1, len(numbers) + 1)), a["article"])

    def test_sections_and_subtitles(self):
        self.assertEqual(self.by_id["čl. 12"]["section"], "4. Osnovna prava i obaveze / 1) Prava radnika")
        self.assertEqual(self.by_id["čl. 179"]["section"],
                         "2. Otkaz ugovora o radu od strane poslodavca / 2.1. Razlozi za otkaz ugovora o radu")   # gazette, MH-361
        self.assertEqual(self.by_id["čl. 242"]["section"], "4. Pregovaranje i zaključivanje kolektivnih ugovora")
        self.assertEqual(self.by_id["čl. 126a"]["section"], "2. Osnovna plata")
        for a in self.articles:
            for p in a["paragraphs"]:
                self.assertNotRegex(p, r"\n(\d+\.)+\d*\.? [A-ZČĆŽŠĐ][^.;:,]*$", a["article"])

    def test_amendments_and_decisions(self):
        self.assertEqual(self.by_id["čl. 122"]["paragraphs"], ["(brisano)"])
        self.assertIn("18 mjeseci", self.by_id["čl. 112"]["paragraphs"][0])
        self.assertTrue(self.by_id["čl. 49"]["paragraphs"][0].startswith("Ako posebnim zakonom nije drugačije"))
        st3 = self.by_id["čl. 179"]["paragraphs"][2]
        self.assertNotIn("radnju izvršenja krivičnog djela", st3)   # U-66/20
        self.assertIn("\n4) zbog dolaska na rad", st3)
        self.assertIn("\n6) ako radnik koji radi", st3)
        self.assertTrue(self.by_id["čl. 152"]["paragraphs"][1].endswith("uz pravo na regresni zahtjev."))   # U-53/25
        self.assertNotIn("organa koji je pokrenuo", self.by_id["čl. 153"]["paragraphs"][0])
        self.assertIn("\n32) ukoliko ne postupi", self.by_id["čl. 264"]["paragraphs"][0])
        self.assertIn("neto prosječne mjesečne plate radnika isplaćene", self.by_id["čl. 194"]["paragraphs"][1])

    def test_edits_are_well_formed(self):
        edits = json.loads(RS_EDITS.read_text(encoding="utf8"))
        acts = {"66/18", "91/21", "119/21", "112/23", "39/24", "28/26", "59/26"}
        self.assertEqual({e["by"].split()[0] for e in edits}, acts)
        for e in edits:
            self.assertIn(e["op"], {"replace", "replace_paragraph", "insert_paragraph", "replace_article",
                                    "insert_article"})
        self.assertEqual(len(labour.RS["corrections"]), len(labour.RS_GAZETTE_1_16) + len(labour.RS_STRICT_1_16))
        self.assertTrue(labour.RS["strict"])   # compared with case and punctuation (MH-361)

    def test_inserted_text_is_in_the_act(self):
        # replaced by 119/21 čl. 2, 5 and 15 (čl. 121, čl. 123 and čl. 194 st. 2)
        superseded = {"66/18 čl. 1", "66/18 čl. 2", "66/18 čl. 3"}
        text = rs_education.squeeze(" ".join(p for a in self.articles for p in a["paragraphs"]))
        for e in json.loads(RS_EDITS.read_text(encoding="utf8")):
            if e["by"] in superseded:
                continue
            for added in rs_education.added_text(e):
                if len(re.sub(r"\W", "", added)) >= 4 and added != "(brisano)":
                    self.assertIn(rs_education.squeeze(added), text, e["by"])


class NumberedSubtitleTest(unittest.TestCase):
    def test_numbered_subtitle_with_a_space_in_its_number(self):
        lines = ["Član 1.", "Prvi.", "2. Provoz", "2. 1. Vanjski provoz - opće odredbe", "Član 2.", "Drugi."]
        articles = fetch_act.split_articles(lines, numbered_subtitles=True)
        self.assertEqual(articles[0]["paragraphs"], ["Prvi."])
        self.assertEqual(articles[1]["section"], "2. Provoz / 2. 1. Vanjski provoz - opće odredbe")

    def test_numbered_and_decimal_subtitles(self):
        lines = ["GLAVA I", "OSNOVNE ODREDBE", "4. Osnovna prava i obaveze", "1) Prava radnika", "Član 1.",
                 "Radnik ima pravo na:", "1) platu,", "2) Odmor", "Član 2.", "Tekst.", "2) Obaveze radnika", "Član 3.",
                 "Tekst.", "2. Otkaz ugovora o radu od strane poslodavca", "2.1 Razlozi za otkaz ugovora o radu",
                 "Član 4.", "Tekst.", "2.2. Postupak u slučaju otkaza", "Član 5.", "Tekst."]
        articles = fetch_act.split_articles(lines, numbered_subtitles=True)
        self.assertEqual([a.get("section") for a in articles], [
            "4. Osnovna prava i obaveze / 1) Prava radnika", "4. Osnovna prava i obaveze / 1) Prava radnika",
            "4. Osnovna prava i obaveze / 2) Obaveze radnika",
            "2. Otkaz ugovora o radu od strane poslodavca / 2.1 Razlozi za otkaz ugovora o radu",
            "2. Otkaz ugovora o radu od strane poslodavca / 2.2. Postupak u slučaju otkaza"])
        self.assertEqual(articles[0]["paragraphs"], ["Radnik ima pravo na:\n1) platu,\n2) Odmor"])
        plain = fetch_act.split_articles(lines)   # off by default: "1) Prava radnika" stays text
        self.assertEqual(plain[1]["paragraphs"], ["Tekst.\n2) Obaveze radnika"])

    def test_brisano_is_not_looked_up(self):
        edit = {"op": "replace_article", "by": "119/21 čl. 4", "article": "čl. 122", "paragraphs": ["(brisano)"]}
        self.assertEqual(rs_education.check_insertions([edit], {"119/21": ["Član 122. briše se."]}), [])


if __name__ == "__main__":
    unittest.main()
