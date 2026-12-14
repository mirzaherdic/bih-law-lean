"""Offline tests for Word list numbering and titles above articles (fetch_act.py), the checks of rs_education.py
and the RS acts it builds: Zakon o visokom obrazovanju (MH-240), Zakon o osnovnom vaspitanju i obrazovanju (MH-241),
Zakon o srednjem obrazovanju i vaspitanju (MH-242, original text only)."""
import io
import json
import re
import unittest
import zipfile
from pathlib import Path

import fetch_act
import rs_education

ROOT = Path(__file__).resolve().parents[2]
ACT = ROOT / "corpus" / "rs" / "zakon-o-visokom-obrazovanju"
EDITS = Path(__file__).resolve().parent / "amendments" / "rs-zakon-o-visokom-obrazovanju.json"
PRIMARY = ROOT / "corpus" / "rs" / "zakon-o-osnovnom-vaspitanju-i-obrazovanju"
PRIMARY_EDITS = Path(__file__).resolve().parent / "amendments" / "rs-zakon-o-osnovnom-vaspitanju-i-obrazovanju.json"
SECONDARY = ROOT / "corpus" / "rs" / "zakon-o-srednjem-obrazovanju-i-vaspitanju"
W = "http://schemas.openxmlformats.org/wordprocessingml/2006/main"

NUMBERING = f"""<w:numbering xmlns:w="{W}">
<w:abstractNum w:abstractNumId="0">
 <w:lvl w:ilvl="0"><w:start w:val="1"/><w:numFmt w:val="decimal"/><w:lvlText w:val="(%1)"/></w:lvl>
</w:abstractNum>
<w:abstractNum w:abstractNumId="1">
 <w:lvl w:ilvl="0"><w:start w:val="1"/><w:numFmt w:val="decimal"/><w:lvlText w:val="%1)"/></w:lvl>
 <w:lvl w:ilvl="1"><w:start w:val="1"/><w:numFmt w:val="decimal"/><w:lvlText w:val="%2."/></w:lvl>
 <w:lvl w:ilvl="2"><w:start w:val="1"/><w:numFmt w:val="lowerLetter"/><w:lvlText w:val="%3)"/></w:lvl>
</w:abstractNum>
<w:num w:numId="1"><w:abstractNumId w:val="0"/></w:num>
<w:num w:numId="2"><w:abstractNumId w:val="0"/><w:lvlOverride w:ilvl="0"><w:startOverride w:val="1"/></w:lvlOverride></w:num>
<w:num w:numId="3"><w:abstractNumId w:val="1"/></w:num>
</w:numbering>"""


def paragraph(text: str, num: int | None = None, level: int = 0) -> str:
    props = (f'<w:pPr><w:numPr><w:ilvl w:val="{level}"/><w:numId w:val="{num}"/></w:numPr></w:pPr>'
             if num is not None else "")
    return f"<w:p>{props}<w:r><w:t>{text}</w:t></w:r></w:p>"


def docx(paragraphs: list[str]) -> bytes:
    buffer = io.BytesIO()
    with zipfile.ZipFile(buffer, "w") as z:
        z.writestr("word/document.xml",
                   f'<w:document xmlns:w="{W}"><w:body>{"".join(paragraphs)}</w:body></w:document>')
        z.writestr("word/numbering.xml", NUMBERING)
    return buffer.getvalue()


SAMPLE = docx([
    paragraph("ZAKON"), paragraph("GLAVA I"), paragraph("OSNOVNE ODREDBE"),
    paragraph("Predmet zakona"), paragraph("Član 1."),
    paragraph("Prvi stav.", 1), paragraph("Drugi stav:", 1),
    paragraph("prva tačka,", 3), paragraph("podtačka,", 3, 1), paragraph("druga podtačka,", 3, 1),
    paragraph("slovo.", 3, 2), paragraph("druga tačka.", 3),
    paragraph("Naslov u"), paragraph("dva reda"), paragraph("Član 2."),
    paragraph("Opet prvi stav.", 2), paragraph("Drugi stav.", 2), paragraph("Bez broja.", 0),
])


class WordNumberingTest(unittest.TestCase):
    def test_labels(self):
        lines = fetch_act.lines_of(SAMPLE, "a.docx", "", word_numbering=True)
        self.assertEqual(lines[5:12], ["(1) Prvi stav.", "(2) Drugi stav:", "1) prva tačka,", "1. podtačka,",
                                       "2. druga podtačka,", "a) slovo.", "2) druga tačka."])
        # numId 2 restarts the shared abstract list at 1; numId 0 means no number
        self.assertEqual(lines[15:], ["(1) Opet prvi stav.", "(2) Drugi stav.", "Bez broja."])

    def test_off_by_default(self):
        self.assertEqual(fetch_act.lines_of(SAMPLE, "a.docx", "")[5], "Prvi stav.")

    def test_number_text(self):
        self.assertEqual([fetch_act.number_text(n, f) for n, f in
                          [(4, "decimal"), (2, "lowerLetter"), (27, "lowerLetter"), (14, "lowerRoman"), (3, "upperRoman")]],
                         ["4", "b", "aa", "xiv", "III"])


class TitlesAboveTest(unittest.TestCase):
    def test_split(self):
        lines = fetch_act.lines_of(SAMPLE, "a.docx", "", word_numbering=True)
        articles = fetch_act.split_articles(lines, title_above=True)
        self.assertEqual([(a["article"], a["heading"], a["part"]) for a in articles],
                         [("čl. 1", "Predmet zakona", "GLAVA I - OSNOVNE ODREDBE"),
                          ("čl. 2", "Naslov u dva reda", "GLAVA I - OSNOVNE ODREDBE")])
        self.assertEqual(articles[0]["paragraphs"][1].split("\n")[-1], "2) druga tačka.")
        self.assertEqual(articles[1]["paragraphs"], ["(1) Opet prvi stav.", "(2) Drugi stav.\nBez broja."])

    def test_text_ending_a_sentence_is_not_a_title(self):
        lines = ["Član 1.", "Tekst bez naslova iza.", "Član 2.", "Tekst."]
        articles = fetch_act.split_articles(lines, title_above=True)
        self.assertNotIn("heading", articles[1])
        self.assertEqual(articles[0]["paragraphs"], ["Tekst bez naslova iza."])


class ChecksTest(unittest.TestCase):
    def test_look_alike_ects(self):
        # Cyrillic Е, С, Т mixed with a Latin S, as the 67/20 gazette prints the abbreviation
        self.assertEqual(rs_education.words("60 ЕСТS бодова"), ["60", "ects", "bodova"])

    def test_added_text(self):
        self.assertEqual(rs_education.added_text({"op": "replace", "old": "6), 14)", "new": "6), 7), 8), 14)"}),
                         ["7), 8)"])
        self.assertEqual(rs_education.added_text({"op": "replace", "old": "disertacije do",
                                                  "new": "disertacije, te članovi komisija do"}),
                         ["te članovi komisija"])

    def test_insertion_must_be_in_both_texts(self):
        edit = {"op": "insert_paragraph", "by": "107/24 čl. 4", "text": "(3) Mreža se donosi za četiri godine."}
        ok = {"107/24": ["„(3) Mreža se donosi za četiri godine.“", "“(3) Мрежа се доноси за четири године.”"]}
        self.assertEqual(rs_education.check_insertions([edit], ok), [])
        bad = {"107/24": [ok["107/24"][0], "Мрежа се доноси за двије године."]}
        self.assertEqual(len(rs_education.check_insertions([edit], bad)), 1)

    def test_gazette_differences_ignore_line_end_splits(self):
        articles = [{"article": "čl. 1", "heading": "Naslov", "paragraphs": ["(1) Naučno-nastavna zvanja."]}]
        self.assertEqual(rs_education.differences(articles, "Zakon", "Закон Наслов Члан 1. (1) Научнонаставна зва ња."), [])
        self.assertEqual(len(rs_education.differences(articles, "Zakon", "Закон Наслов Члан 1. (1) Наставна звања.")), 1)


class RestoreLabelsTest(unittest.TestCase):
    GAZETTE = "\n".join(["Члан 1.", "(1) Школа има:", "1) библиотеку,", "2) зборницу.",
                         "(2) Школа води евиденцију на начин прописан овим законом.", "Члан 2.", "Текст без броја."])

    def test_numbers_put_back(self):
        lines = ["Član 1.", "(1) Škola ima:", "biblioteku,", "zbornicu.",
                 "Škola vodi evidenciju na način propisan ovim zakonom.", "Član 2.", "Tekst bez broja."]
        out, restored = rs_education.restore_labels(lines, self.GAZETTE)
        self.assertEqual(out, ["Član 1.", "(1) Škola ima:", "1) biblioteku,", "2) zbornicu.",
                               "(2) Škola vodi evidenciju na način propisan ovim zakonom.", "Član 2.", "Tekst bez broja."])
        self.assertEqual(restored, 3)

    def test_own_number_must_agree(self):
        with self.assertRaises(SystemExit):
            rs_education.restore_labels(["Član 1.", "(1) Škola ima:", "2) biblioteku,"], self.GAZETTE)


class PrimaryActTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.articles = [json.loads(line) for line in (PRIMARY / "articles.jsonl").read_text(encoding="utf8").splitlines()]
        cls.by_id = {a["article"]: a for a in cls.articles}
        cls.meta = json.loads((PRIMARY / "meta.json").read_text(encoding="utf8"))

    def test_meta(self):
        self.assertFalse(self.meta["consolidated"])
        self.assertEqual(self.meta["gazette"], "Službeni glasnik Republike Srpske 81/22, 59/26")
        self.assertEqual(self.meta["articles"], 210)
        self.assertEqual(len(self.articles), 210)
        self.assertTrue(all(a.get("part", "").startswith("GLAVA ") for a in self.articles))

    def test_numbers_restored_without_gaps(self):
        for a in self.articles:
            numbers = [int(m[1]) for p in a["paragraphs"] for m in [re.match(r"^\((\d+)\) ", p)] if m]
            if numbers:
                self.assertEqual(numbers, list(range(1, len(a["paragraphs"]) + 1)), a["article"])
            for p in a["paragraphs"]:
                lines = p.split("\n")
                items = [int(m[1]) for line in lines for m in [re.match(r"^(\d+)\) ", line)] if m]
                self.assertEqual(items, list(range(1, len(items) + 1)), a["article"])
                for line in lines[1:]:   # every further line of a paragraph is a numbered item
                    self.assertRegex(line, r"^(\d+\)|\d+\.) ", a["article"])
        self.assertTrue(self.by_id["čl. 3"]["paragraphs"][0].split("\n")[-1].startswith("32) "))

    def test_amendments_applied(self):
        self.assertEqual(self.by_id["čl. 122"]["paragraphs"][1], "(2) Pripravnički staž traje šest mjeseci.")
        self.assertIn("najmanje šest mjeseci u struci", self.by_id["čl. 114"]["paragraphs"][4])
        st7, st10, st11 = (self.by_id["čl. 123"]["paragraphs"][i] for i in (6, 9, 10))
        self.assertIn("u iznosu od 30% do 60% najniže neto plate", st7)
        self.assertIn("u iznosu od 20% najniže", st10)
        self.assertIn("za predsjednika Komisije 5%, a za člana Komisije 3%", st11)
        for new, after in (("čl. 198a", "čl. 198"), ("čl. 201a", "čl. 201"), ("čl. 205a", "čl. 205")):
            ids = [a["article"] for a in self.articles]
            self.assertEqual(ids.index(new), ids.index(after) + 1)
        self.assertEqual(len(json.loads(PRIMARY_EDITS.read_text(encoding="utf8"))), 10)


class ActTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.articles = [json.loads(line) for line in (ACT / "articles.jsonl").read_text(encoding="utf8").splitlines()]
        cls.by_id = {a["article"]: a for a in cls.articles}
        cls.meta = json.loads((ACT / "meta.json").read_text(encoding="utf8"))

    def test_meta(self):
        self.assertFalse(self.meta["consolidated"])
        self.assertEqual(self.meta["gazette"], "Službeni glasnik Republike Srpske 67/20, 107/24")
        self.assertEqual(self.meta["articles"], 152)
        self.assertEqual(len(self.articles), 152)

    def test_every_article_has_a_title_and_a_chapter(self):
        for a in self.articles:
            self.assertTrue(a.get("heading"), a["article"])
            self.assertTrue(a.get("part", "").startswith("GLAVA "), a["article"])

    def test_numbers_run_without_gaps(self):
        for a in self.articles:
            numbers = [int(m[1]) for p in a["paragraphs"] for m in [re.match(r"^\((\d+)\) ", p)] if m]
            if numbers:
                self.assertEqual(numbers, list(range(1, len(a["paragraphs"]) + 1)), a["article"])
            for p in a["paragraphs"]:
                items = [int(m[1]) for line in p.split("\n") for m in [re.match(r"^(\d+)\) ", line)] if m]
                self.assertEqual(items, list(range(1, len(items) + 1)), a["article"])

    def test_amendments_applied(self):
        self.assertIn("Ministarstvo za naučnotehnološki razvoj i visoko obrazovanje (u daljem tekstu: Ministarstvo)",
                      self.by_id["čl. 9"]["paragraphs"][1])
        self.assertEqual(len(self.by_id["čl. 75"]["paragraphs"]), 6)
        self.assertTrue(self.by_id["čl. 75"]["paragraphs"][0].endswith("najmanje 45 ECTS bodova."))
        self.assertEqual([p[:4] for p in self.by_id["čl. 103"]["paragraphs"]], [f"({n}) " for n in range(1, 7)])
        self.assertIn("st. 4. i 5. ovog člana", self.by_id["čl. 103"]["paragraphs"][5])
        self.assertEqual(len(self.by_id["čl. 40"]["paragraphs"]), 3)
        self.assertEqual(len(EDITS.read_text(encoding="utf8").split('"op"')) - 1, 77)

    def test_gazette_wording(self):
        text = json.dumps(self.articles, ensure_ascii=False)
        for gone in ("ESTS", "slobody", "korištenje", "iskorištavanja", "ovlašten,", "u cilju"):
            self.assertNotIn(gone, text)


class SecondaryActTest(unittest.TestCase):
    """41/18 as published: 35/20, 92/20, 55/23 and 59/26 are not applied (35/20 could not be read)."""
    @classmethod
    def setUpClass(cls):
        cls.articles = [json.loads(line) for line in (SECONDARY / "articles.jsonl").read_text(encoding="utf8").splitlines()]
        cls.by_id = {a["article"]: a for a in cls.articles}
        cls.meta = json.loads((SECONDARY / "meta.json").read_text(encoding="utf8"))

    def test_meta_says_no_amendment_is_applied(self):
        self.assertFalse(self.meta["consolidated"])
        self.assertIn("41/18 (original; 35/20, 92/20, 55/23 and 59/26 not applied)", self.meta["gazette"])
        self.assertTrue(self.meta["notes"][0].startswith("Not the law in force"))
        self.assertEqual(self.meta["articles"], 179)
        self.assertEqual([a["article"] for a in self.articles], [f"čl. {n}" for n in range(1, 180)])
        self.assertTrue(all(a.get("part", "").startswith("GLAVA ") for a in self.articles))
        act = next(a for a in rs_education.ACTS if a["slug"] == SECONDARY.name)
        self.assertEqual(act["amendments"], [])

    def test_numbers_run_without_gaps(self):
        for a in self.articles:
            numbers = [int(m[1]) for p in a["paragraphs"] for m in [re.match(r"^\((\d+)\) ", p)] if m]
            if numbers:
                self.assertEqual(numbers, list(range(1, len(a["paragraphs"]) + 1)), a["article"])
            for p in a["paragraphs"]:
                items = [int(m[1]) for line in p.split("\n") for m in [re.match(r"^(\d+)\) ", line)] if m]
                self.assertEqual(items, list(range(1, len(items) + 1)), a["article"])

    def test_original_wording(self):
        # the provisions the later amending laws change still read as in 41/18
        self.assertTrue(self.by_id["čl. 4"]["paragraphs"][0].split("\n")[-1].startswith("24) standardi osiguranja"))
        self.assertEqual(len(self.by_id["čl. 57"]["paragraphs"]), 5)
        self.assertEqual(len(self.by_id["čl. 66"]["paragraphs"]), 1)
        self.assertEqual(len(self.by_id["čl. 112"]["paragraphs"]), 12)


if __name__ == "__main__":
    unittest.main()
