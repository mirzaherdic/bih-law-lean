"""Offline tests for Word list numbering and titles above articles (fetch_act.py), the checks of rs_education.py
and the RS acts it builds: Zakon o visokom obrazovanju (MH-240), Zakon o osnovnom vaspitanju i obrazovanju (MH-241),
Zakon o srednjem obrazovanju i vaspitanju (MH-242, amendments applied in MH-249), Zakon o predškolskom vaspitanju i
obrazovanju (MH-423)."""
import io
import json
import re
import unittest
import zipfile
from pathlib import Path

import amend
import fetch_act
import rs_education

ROOT = Path(__file__).resolve().parents[2]
ACT = ROOT / "corpus" / "rs" / "zakon-o-visokom-obrazovanju"
EDITS = Path(__file__).resolve().parent / "amendments" / "rs-zakon-o-visokom-obrazovanju.json"
PRIMARY = ROOT / "corpus" / "rs" / "zakon-o-osnovnom-vaspitanju-i-obrazovanju"
PRIMARY_EDITS = Path(__file__).resolve().parent / "amendments" / "rs-zakon-o-osnovnom-vaspitanju-i-obrazovanju.json"
SECONDARY = ROOT / "corpus" / "rs" / "zakon-o-srednjem-obrazovanju-i-vaspitanju"
PRESCHOOL = ROOT / "corpus" / "rs" / "zakon-o-predskolskom-vaspitanju-i-obrazovanju"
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

    def test_last_list_item_without_full_stop_is_not_a_title(self):
        # FBiH Zakon o radu čl. 98 (MH-277): item c ends without a full stop, then čl. 99's title.
        lines = ["Član 1.", "Razlozi su:", "a. prvi;", "c. treći bez tačke", "Naslov drugog člana", "Član 2.",
                 "(1) Tekst."]
        articles = fetch_act.split_articles(lines, title_above=True)
        self.assertEqual(articles[0]["paragraphs"], ["Razlozi su:\na. prvi;\nc. treći bez tačke"])
        self.assertEqual(articles[1]["heading"], "Naslov drugog člana")


    def test_numbered_subtitle_is_not_part_of_the_title_above(self):
        # RS Zakon o obaveznom zdravstvenom osiguranju (MH-341): "2.1. …" under "2. …", then the article's title.
        lines = ["GLAVA III", "PRAVA", "2. Pravo na naknade", "2.1. Utvrđivanje spriječenosti", "Razlozi spriječenosti",
                 "Član 1.", "Tekst."]
        articles = fetch_act.split_articles(lines, title_above=True, numbered_subtitles=True)
        self.assertEqual(articles[0]["section"], "2. Pravo na naknade / 2.1. Utvrđivanje spriječenosti")
        self.assertEqual(articles[0]["heading"], "Razlozi spriječenosti")

    def test_shifted_cyrillic_tshe(self):
        import shifted_cyrillic
        self.assertEqual(shifted_cyrillic.decode("ɂɋɉɅȺȶȿɇɂɏ"), "ИСПЛАЋЕНИХ")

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

    def test_transcribed_act_is_not_looked_up(self):
        edits = [{"op": "insert_paragraph", "by": "35/20 čl. 3", "text": "(4) Izuzetno od stava 1. ovog člana, škola može."},
                 {"op": "replace_article", "by": "92/20 čl. 5", "paragraphs": ["(1) Izvođenje dualnog sistema."]}]
        self.assertEqual(rs_education.check_insertions(edits, {"92/20": ["„(1) Izvođenje dualnog sistema.“"]},
                                                       frozenset({"35/20"})), [])
        self.assertEqual(len(rs_education.check_insertions(edits[1:], {"92/20": ["(1) Drugi tekst."]})), 1)

    def test_inflected_replacement_is_not_looked_up(self):
        # RS Zakon o porezu na dobit, 1/17 čl. 12: 'nerezident' "u odgovarajućem padežu" (MH-289)
        edit = {"op": "replace", "by": "1/17 čl. 12", "article": "*", "old": "stranim pravnim licem", "new": "nerezidentom"}
        source = {"1/17": ["riječi: „strano pravno lice“ zamjenjuju se riječju: „nerezident“ u odgovarajućem padežu"]}
        self.assertEqual(len(rs_education.check_insertions([edit], source)), 1)
        self.assertEqual(rs_education.check_insertions([dict(edit, inflected=True)], source), [])

    def test_law_differences(self):
        self.assertEqual(rs_education.law_differences("Javni poziv se objavljuje u decembru.",
                                                      "Јавни позив се објављује у децембру."), [])
        self.assertEqual(len(rs_education.law_differences("Javni poziv se objavljuje u decembru.",
                                                          "Јавни позив објављује се у децембру.")), 2)

    def test_strict_law_differences(self):
        # MH-372: an amending law compared with its gazette page keeping case and . , ; : ( ) /
        adopted = "U članu 5. riječi: „Agencija za bankarstvo“ zamjenjuju se riječju: „Agencija“."
        page = "У члану 5. ријечи: „Агенција за банкарство” замјењују се ријечју: „Агенција”."
        self.assertEqual(rs_education.law_differences(adopted, page, strict=True), [])
        self.assertEqual(rs_education.law_differences(adopted, page.replace("„Агенција”.", "„агенција”;")), [])
        left = rs_education.law_differences(adopted, page.replace("„Агенција”.", "„агенција”;"), strict=True)
        self.assertEqual(len(left), 1)
        self.assertIn("Agencija . | gazette: agencija ;", left[0])
        # a word the PDF splits at a line end, and a title in capitals ('Lj' from 'Љ'), are no difference
        self.assertEqual(rs_education.law_differences("ZAKON O LJUDSKIM PRAVIMA naučno-nastavni",
                                                      "ЗАКОН О ЉУДСКИМ ПРАВИМА научнонаставни", strict=True), [])

    def test_strict_insertion_lookup_sees_case(self):
        # MH-372: with 'strict', an inserted text must be in the gazette page with its case too
        edit = {"op": "replace", "by": "54/19 čl. 1", "old": "u skladu sa zakonom", "new": "u skladu sa Zakonom o Agenciji"}
        sources = {"54/19": ["riječi: „u skladu sa Zakonom o Agenciji“", "ријечи: „у складу са законом о Агенцији”"]}
        self.assertEqual(rs_education.check_insertions([edit], sources), [])   # case folded
        left = rs_education.check_insertions([edit], sources, strict={"54/19": sources["54/19"][1]})
        self.assertEqual(len(left), 1)
        self.assertIn("only with another case", left[0])
        sources["54/19"][1] = "ријечи: „у складу са Законом о Агенцији”"
        self.assertEqual(rs_education.check_insertions([edit], sources, strict={"54/19": sources["54/19"][1]}), [])
        # a strict page that prints the law only in part: a text it does not hold is not reported again
        self.assertEqual(rs_education.check_insertions([edit], sources, strict={"54/19": "ријечи: друго"}), [])

    def test_case_squeeze(self):
        self.assertEqual(rs_education.case_squeeze("„Agencija za ban-\nkarstvo“ ZAKONOM"), "Agencijazabankarstvozakonom")
        self.assertEqual(rs_education.case_squeeze("ЉУДСКА Љиљана"), "ljudskaLjiljana")

    def test_gazette_differences_ignore_line_end_splits(self):
        articles = [{"article": "čl. 1", "heading": "Naslov", "paragraphs": ["(1) Naučno-nastavna zvanja."]}]
        self.assertEqual(rs_education.differences(articles, "Zakon", "Закон Наслов Члан 1. (1) Научнонаставна зва ња."), [])
        self.assertEqual(len(rs_education.differences(articles, "Zakon", "Закон Наслов Члан 1. (1) Наставна звања.")), 1)

    def test_strict_differences_see_case_and_punctuation(self):
        articles = [{"article": "čl. 1", "part": "GLAVA I - LJUDSKA PRAVA", "heading": "Naslov",
                     "paragraphs": ["(1) Centar i Komisija, naučno-nastavna zvanja."]}]
        same = "ЗАКОН ГЛАВА I ЉУДСКА ПРАВА Наслов Члан 1. (1) Центар и Комисија, научнонаставна зва ња."
        self.assertEqual(rs_education.differences(articles, "Zakon", same, strict=True), [])
        self.assertEqual(rs_education.differences(articles, "Zakon", same.replace("Комисија,", "комисија;")), [])
        left = rs_education.differences(articles, "Zakon", same.replace("Комисија,", "комисија;"), strict=True)
        self.assertEqual(len(left), 1)
        self.assertTrue(left[0].startswith("čl. 1: Komisija , ") and "gazette: komisija ; " in left[0], left)

    def test_spaced_differences(self):
        # a gazette text layer that spaces words into syllables (RS 6/12, MH-391) is compared article by article,
        # letter by letter
        articles = [{"article": "čl. 1", "paragraphs": ["(1) Ovim zakonom uređuju se poslovi."]},
                    {"article": "čl. 2", "paragraphs": ["Zakon stupa na snagu, osmog dana."]}]
        same = "ЗА КОН Члан 1. (1) Овим за ко ном уре ђу ју се по сло ви. Члан 2. За кон сту па на сна гу, осмог да на."
        self.assertEqual(rs_education.differences(articles, "Zakon", same, spaced=True), [])
        self.assertEqual(rs_education.differences(articles, "Zakon", same, strict=True, spaced=True), [])
        left = rs_education.differences(articles, "Zakon", same.replace("сту па", "сту пи"), spaced=True)
        self.assertEqual(len(left), 1)
        self.assertTrue(left[0].startswith("čl. 2: …") and left[0].endswith("[a] | gazette: [i]"), left)
        self.assertEqual(rs_education.differences(articles, "Zakon", same.replace("сна гу,", "сна гу"), spaced=True), [])
        self.assertEqual(len(rs_education.differences(articles, "Zakon", same.replace("сна гу,", "сна гу"), strict=True,
                                                      spaced=True)), 1)

    def test_added_names_the_inserted_words(self):
        # words inserted before text that starts like them: the difference of old and new would take ' u' along (MH-391)
        edit = {"op": "replace", "by": "90/23 čl. 8", "old": "obilježavanja u oblasti",
                "new": "obilježavanja u inženjersko-tehničkim oblastima u oblasti"}
        self.assertEqual(rs_education.added_text(edit), ["inženjersko-tehničkim oblastima u"])
        edit["added"] = "u inženjersko-tehničkim oblastima"
        self.assertEqual(rs_education.added_text(edit), ["u inženjersko-tehničkim oblastima"])
        source = {"90/23": ["dodaju se riječi: „u inženjersko-tehničkim oblastima“."]}
        self.assertEqual(rs_education.check_insertions([edit], source), [])

    def test_strict_reads_the_fi_ligature(self):
        # the PDF's 'ﬁ' split at a line end ('Qualiﬁ cations', RS 67/20 čl. 14, MH-361) is no difference
        articles = [{"article": "čl. 1", "paragraphs": ["European Qualifications Framework."]}]
        self.assertEqual(rs_education.differences(articles, "Zakon", "ЗАКОН Члан 1. European Qualiﬁ cations Framework.",
                                                  strict=True), [])

    def test_gazette_corrections(self):
        # (article, paragraph number or title field, adopted text, gazette) as amend.py edits (MH-361)
        edits = rs_education.gazette_corrections([("čl. 1", 2, "a, b", "a b"), ("čl. 3", "heading", "x", "X")])
        self.assertEqual(edits, [{"op": "replace", "article": "čl. 1", "paragraph": 2, "old": "a, b", "new": "a b"},
                                 {"op": "replace", "article": "čl. 3", "field": "heading", "old": "x", "new": "X"}])
        articles = [{"article": "čl. 1", "paragraphs": ["(1) x", "(2) a, b"]},
                    {"article": "čl. 3", "heading": "x", "paragraphs": ["x"]}]
        amend.apply(articles, edits)
        self.assertEqual((articles[0]["paragraphs"][1], articles[1]["heading"], articles[1]["paragraphs"]),
                         ("(2) a b", "X", ["x"]))


class GazetteTextTest(unittest.TestCase):
    def test_transcription(self):
        # a scan without a text layer is read from its transcription; the scan itself is kept in raw/ (MH-310)
        act = {"slug": "x", "gazette_pages": {"1/21": {"file": "SG.pdf", "transcription": "Указ\nЗАКОН\nЧлан 1.\nТекст.\nБрој: 1",
                                                       "start": "ЗАКОН", "end": "Број: 1"}}}
        fetched = []
        original = rs_education.fetch
        rs_education.fetch = lambda act, source, offline: fetched.append(source["file"]) or b""
        try:
            self.assertEqual(rs_education.gazette_text(act, "1/21", True), "ЗАКОН\nЧлан 1.\nТекст.\n")
        finally:
            rs_education.fetch = original
        self.assertEqual(fetched, ["SG.pdf"])


    def test_layer_fixes_add_whitespace_only(self):
        # words the text layer runs together are spaced again, the item's line break put back (RS 100/25, MH-423)
        page = {"file": "SG.pdf", "transcription": "ЗАКОН\nЧлан 1.\n1) један, 2)другидио\nБрој: 1", "start": "ЗАКОН",
                "end": "Број: 1", "layer_fixes": [("1) један, 2)другидио", "1) један,\n2) други дио")]}
        original = rs_education.fetch
        rs_education.fetch = lambda act, source, offline: b""
        try:
            act = {"slug": "x", "gazette_pages": {"1/21": page}}
            self.assertEqual(rs_education.gazette_text(act, "1/21", True), "ЗАКОН\nЧлан 1.\n1) један,\n2) други дио\n")
            page["layer_fixes"] = [("2)другидио", "2) други део")]   # a changed letter is refused
            with self.assertRaises(SystemExit):
                rs_education.gazette_text(act, "1/21", True)
        finally:
            rs_education.fetch = original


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

    # RS Zakon o bankama Republike Srpske (MH-318): a short article title also printed as a list item further on, indents,
    # and a comma the gazette does not print.
    BANKS = "\n".join(["Члан 33.", "Капитал банке обухвата:", "1) регулаторни капитал,", "2) оснивачки капитал.",
                       "Оснивачки капитал", "Члан 34.", "(1) Банка, директно или индиректно, има:",
                       "- учешће у правном лицу,", "- учешће у групи.", "(2) Друго."])
    BANK_LINES = ["Član 33.", "Kapital banke obuhvata:", "regulatorni kapital,", "osnivački kapital.", "Osnivački kapital",
                  "Član 34.", "Banka, direktno ili indirektno, ima:", "učešće u pravnom licu,", "učešće u grupi.", "Drugo."]

    def test_titles_dashes_and_commas(self):
        out, restored = rs_education.restore_labels(self.BANK_LINES, self.BANKS, skip_titles=True, dashes=True, loose=True)
        self.assertEqual(out, ["Član 33.", "Kapital banke obuhvata:", "1) regulatorni kapital,", "2) osnivački kapital.",
                               "Osnivački kapital", "Član 34.", "(1) Banka, direktno ili indirektno, ima:",
                               "- učešće u pravnom licu,", "- učešće u grupi.", "(2) Drugo."])
        self.assertEqual(restored, 6)

    def test_short_title_matched_without_skip_titles(self):
        out, _ = rs_education.restore_labels(["Član 33.", "Osnivački kapital", "Član 34."],
                                             "Члан 33.\n2) оснивачки капитал\nЧлан 34.")
        self.assertEqual(out[1], "2) Osnivački kapital")
        out, _ = rs_education.restore_labels(["Član 33.", "Osnivački kapital", "Član 34."],
                                             "Члан 33.\n2) оснивачки капитал\nЧлан 34.", skip_titles=True)
        self.assertEqual(out[1], "Osnivački kapital")

    def test_title_below_is_not_numbered(self):
        # RS Zakon o premjeru i katastru nepokretnosti (MH-403): the title under "Član 10." starts like the second
        # paragraph, and without title_below it would take that paragraph's number
        gazette = ("Član 10.\nKontrola tehničke dokumentacije\n(1) Uprava kao investitor imenuje lice.\n"
                   "(2) Kontrola tehničke dokumentacije obuhvata naročito: usklađenost.")
        lines = ["Član 10.", "Kontrola tehničke dokumentacije", "Uprava kao investitor imenuje lice.",
                 "Kontrola tehničke dokumentacije obuhvata naročito: usklađenost."]
        out, _ = rs_education.restore_labels(lines, gazette)
        self.assertEqual(out[1], "(2) Kontrola tehničke dokumentacije")
        out, restored = rs_education.restore_labels(lines, gazette, title_below=True)
        self.assertEqual(out, ["Član 10.", "Kontrola tehničke dokumentacije", "(1) Uprava kao investitor imenuje lice.",
                               "(2) Kontrola tehničke dokumentacije obuhvata naročito: usklađenost."])
        self.assertEqual(restored, 2)


class CyrillicTest(unittest.TestCase):
    """An act the gazette prints in Cyrillic and the Assembly adopted in Latin (MH-413)."""

    def test_digraphs_and_capitals(self):
        self.assertEqual(rs_education.cyrillic("Njegova ovlašćenja, LJUDI i DŽEP; džep"), "Његова овлашћења, ЉУДИ и ЏЕП; џеп")

    def test_part_keeps_roman_numeral(self):
        self.assertEqual(rs_education.cyrillic_part("XII PRELAZNE I ZAVRŠNE ODREDBE"), "XII - ПРЕЛАЗНЕ И ЗАВРШНЕ ОДРЕДБЕ")

    def test_letters_without_cyrillic(self):
        with self.assertRaises(SystemExit):
            rs_education.cyrillic("WGS84")

    def test_latin_words_kept(self):
        keep = frozenset({"clausula", "intabulandi"})
        self.assertEqual(rs_education.cyrillic("na stjecaoca (clausula intabulandi). Njegova", keep),
                         "на стјецаоца (clausula intabulandi). Његова")

    def test_lookalikes(self):
        text, found = rs_education.lookalikes("којe служи, рјешавањa питања, Volksbank а.д.")
        self.assertEqual(text, "које служи, рјешавања питања, Volksbank а.д.")
        self.assertEqual(found, ["којe", "рјешавањa"])

    def test_letter_mismatches(self):
        latin = [{"article": "čl. 1", "part": "X GEODETSKE RADNJE", "heading": "Ovlašćenja", "paragraphs": ["(1) Uprava."]}]
        cyr = rs_education.cyrillic_articles(latin)
        self.assertEqual(cyr[0]["part"], "X - ГЕОДЕТСКЕ РАДЊЕ")
        self.assertEqual(rs_education.letter_mismatches(cyr, latin), [])
        cyr[0]["paragraphs"] = ["(1) Управе."]
        self.assertEqual(len(rs_education.letter_mismatches(cyr, latin)), 1)

    def test_tokens_keep_letters_and_quotes(self):
        self.assertEqual(rs_education.cyrillic_tokens("Član 2. у “Службеном”"), ["Члан", "2", ".", "у", "“", "Службеном", "”"])
        gazette = "ЗАКОН\nО ПРЕМЈЕРУ\nI - ОСНОВНЕ ОДРЕДБЕ\nЧлан 1.\nПредмет\n(1) Њива."
        arts = [{"article": "čl. 1", "part": "I - ОСНОВНЕ ОДРЕДБЕ", "heading": "Предмет", "paragraphs": ["(1) Њива."]}]
        self.assertEqual(rs_education.cyrillic_differences(arts, "Закон о премјеру", gazette, title_below=True), [])
        arts[0]["paragraphs"] = ["(1) Нјива."]
        self.assertEqual(len(rs_education.cyrillic_differences(arts, "Закон о премјеру", gazette, title_below=True)), 1)

    def test_cadastre_act_is_cyrillic(self):
        folder = ROOT / "corpus" / "rs" / "zakon-o-premjeru-i-katastru-nepokretnosti"
        meta = json.loads((folder / "meta.json").read_text(encoding="utf8"))
        self.assertEqual(meta["title"], "Закон о премјеру и катастру непокретности")
        text = " ".join(" ".join(a["paragraphs"] + [a.get("heading", ""), a.get("part", "")])
                        for a in map(json.loads, (folder / "articles.jsonl").read_text(encoding="utf8").splitlines()))
        letters = set(re.findall(r"[A-Za-zčćžšđČĆŽŠĐ]+", text))   # Latin: only the Roman numerals of the part titles
        self.assertLessEqual(letters, {"I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI", "XII"})
        edits = json.loads((Path(__file__).resolve().parent / "amendments"
                            / "rs-zakon-o-premjeru-i-katastru-nepokretnosti.json").read_text(encoding="utf8"))
        self.assertIn("Концесији и дугорочном закупу", json.dumps(edits, ensure_ascii=False))

    def test_property_act_is_cyrillic(self):
        folder = ROOT / "corpus" / "rs" / "zakon-o-stvarnim-pravima"
        meta = json.loads((folder / "meta.json").read_text(encoding="utf8"))
        self.assertEqual(meta["title"], "Закон о стварним правима")
        text = " ".join(" ".join(a["paragraphs"] + [a.get(k, "") for k in ("heading", "section", "part")])
                        for a in map(json.loads, (folder / "articles.jsonl").read_text(encoding="utf8").splitlines()))
        letters = set(re.findall(r"[A-Za-zčćžšđČĆŽŠĐ]+", text))   # Latin: part numerals and 'clausula intabulandi' (MH-412)
        self.assertLessEqual(letters, {"I", "II", "III", "IV", "V", "clausula", "clausule", "intabulandi"})
        self.assertNotIn("„", text)   # the gazette's quotation marks “…”


class DivisionTest(unittest.TestCase):
    def test_cyrillic_j_in_capitals(self):
        self.assertTrue(fetch_act.is_division("OSNIVANјE I PRESTANAK RADA BANKE"))
        self.assertTrue(fetch_act.is_division("UPRAVLjANјE BANKOM"))
        self.assertFalse(fetch_act.is_division("Osnivanje banke"))

    def test_shifted_cyrillic_letters(self):
        import shifted_cyrillic  # noqa: PLC0415
        self.assertEqual(shifted_cyrillic.decode("ɍɉɊȺȼȴȺȵȿ ɊɍɄɈȼɈȭȿȵȿ"), "УПРАВЉАЊЕ РУКОВОЂЕЊЕ")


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


class PreschoolActTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.articles = [json.loads(line) for line in (PRESCHOOL / "articles.jsonl").read_text(encoding="utf8").splitlines()]
        cls.by_id = {a["article"]: a for a in cls.articles}
        cls.meta = json.loads((PRESCHOOL / "meta.json").read_text(encoding="utf8"))

    def test_meta(self):
        self.assertFalse(self.meta["consolidated"])
        self.assertEqual(self.meta["gazette"], "Službeni glasnik Republike Srpske 100/25, 59/26")
        self.assertEqual(self.meta["articles"], 118)
        self.assertEqual(len(self.articles), 118)
        self.assertEqual(self.meta["published"]["date"], "2025-11-18")
        self.assertTrue(all(a.get("part", "").startswith("GLAVA ") for a in self.articles))
        self.assertIn("142 paragraph and item numbers taken from the gazette page", self.meta["notes"][-1])

    def test_numbers_restored_without_gaps(self):
        for a in self.articles:
            numbers = [int(m[1]) for p in a["paragraphs"] for m in [re.match(r"^\((\d+)\) ", p)] if m]
            if numbers:
                self.assertEqual(numbers, list(range(1, len(a["paragraphs"]) + 1)), a["article"])
            else:
                self.assertEqual(len(a["paragraphs"]), 1, a["article"])
            for p in a["paragraphs"]:
                lines = p.split("\n")
                items = [int(m[1]) for line in lines for m in [re.match(r"^(\d+)\) ", line)] if m]
                self.assertEqual(items, list(range(1, len(items) + 1)), a["article"])
                for line in lines[1:]:   # every further line of a paragraph is a numbered item (sub-items "1.": čl. 44)
                    self.assertRegex(line, r"^(\d+\)|\d+\.) ", a["article"])
        # numbers the .doc keeps as Word list numbering: čl. 3 (all five paragraphs), čl. 33 st. 10, čl. 111 t. 1-24
        self.assertEqual([p[:3] for p in self.by_id["čl. 3"]["paragraphs"]], ["(1)", "(2)", "(3)", "(4)", "(5)"])
        self.assertTrue(self.by_id["čl. 33"]["paragraphs"][9].startswith("(10) Izuzetno, ustanova"))
        self.assertTrue(self.by_id["čl. 111"]["paragraphs"][0].split("\n")[-1].startswith("24) "))

    def test_gazette_wording_and_amendments(self):
        self.assertIn("i djeteta sa smetnjama u razvoju", self.by_id["čl. 42"]["paragraphs"][0])
        self.assertIn("poštujući pri tome princip", self.by_id["čl. 40"]["paragraphs"][2])
        for article, i in (("čl. 65", 2), ("čl. 66", 0), ("čl. 67", 1), ("čl. 69", 0)):
            self.assertIn("šest mjeseci", self.by_id[article]["paragraphs"][i], article)
            self.assertNotIn("godinu dana", self.by_id[article]["paragraphs"][i], article)
        ids = [a["article"] for a in self.articles]
        for new, after in (("čl. 112a", "čl. 112"), ("čl. 114a", "čl. 114")):
            self.assertEqual(ids.index(new), ids.index(after) + 1)
        self.assertEqual(len(self.by_id["čl. 114a"]["paragraphs"]), 2)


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
    """41/18 with 35/20 (decree with force of law, transcribed from its gazette page), 92/20, 55/23 and 59/26 (MH-249)."""
    @classmethod
    def setUpClass(cls):
        cls.articles = [json.loads(line) for line in (SECONDARY / "articles.jsonl").read_text(encoding="utf8").splitlines()]
        cls.by_id = {}
        for a in cls.articles:
            cls.by_id.setdefault(a["article"], a)   # the first of the two "čl. 173a"
        cls.ids = [a["article"] for a in cls.articles]
        cls.meta = json.loads((SECONDARY / "meta.json").read_text(encoding="utf8"))
        cls.edits = json.loads((Path(__file__).resolve().parent / "amendments" / f"rs-{SECONDARY.name}.json")
                               .read_text(encoding="utf8"))

    def test_meta(self):
        self.assertFalse(self.meta["consolidated"])
        self.assertEqual(self.meta["gazette"], "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26")
        self.assertEqual(self.meta["articles"], 193)
        self.assertEqual(len(self.articles), 193)
        self.assertTrue(all(a.get("part", "").startswith("GLAVA ") for a in self.articles))
        act = next(a for a in rs_education.ACTS if a["slug"] == SECONDARY.name)
        self.assertEqual([a["act"] for a in act["amendments"]], ["35/20", "92/20", "55/23", "59/26"])
        self.assertEqual(len(self.edits), 276)
        self.assertEqual([e["by"].split()[0] for e in self.edits],
                         sorted((e["by"].split()[0] for e in self.edits), key=["35/20", "92/20", "55/23", "59/26"].index))

    def test_inserted_articles_and_the_two_173a(self):
        added = [i for i in self.ids if not i[-1].isdigit()]
        self.assertEqual(added, ["čl. 46a", "čl. 61a", "čl. 94a", "čl. 102a", "čl. 102b", "čl. 119a", "čl. 171a",
                                 "čl. 173a", "čl. 173a", "čl. 173b", "čl. 173v", "čl. 173g", "čl. 174a", "čl. 176a"])
        first, second = (a for a in self.articles if a["article"] == "čl. 173a")
        self.assertEqual(self.ids.index("čl. 173a"), self.ids.index("čl. 173") + 1)
        self.assertTrue(first["paragraphs"][0].startswith("U roku do 30 dana"))          # 59/26 čl. 5
        self.assertTrue(second["paragraphs"][0].startswith("Ministar će u roku od šest"))  # 92/20 čl. 26, 55/23 čl. 48
        self.assertIn("(član 105. stav 6),", second["paragraphs"][0])
        self.assertEqual(fetch_act.check_sequence(self.articles), [])

    def test_numbers_run_without_gaps(self):
        for a in self.articles:
            numbers = [int(m[1]) for p in a["paragraphs"] for m in [re.match(r"^\((\d+)\) ", p)] if m]
            if numbers:
                self.assertEqual(numbers, list(range(1, len(a["paragraphs"]) + 1)), a["article"])
            for p in a["paragraphs"]:
                items = [int(m[1]) for line in p.split("\n") for m in [re.match(r"^(\d+)\) ", line)] if m]
                self.assertEqual(items, list(range(1, len(items) + 1)), a["article"])

    def test_decree_35_20(self):
        items = self.by_id["čl. 4"]["paragraphs"][0].split("\n")
        self.assertTrue(items[4].startswith("4) nastava na daljinu je oblik nastave"))
        self.assertTrue(items[12].startswith("12) karijerno vođenje"))              # 55/23 čl. 1
        self.assertTrue(items[-1].startswith("26) ferijalna praksa"))
        self.assertTrue(self.by_id["čl. 48"]["paragraphs"][6].startswith("(7) U slučaju proglašenja vanredne situacije"))
        self.assertEqual(len(self.by_id["čl. 57"]["paragraphs"]), 7)
        self.assertEqual([p[:3] for p in self.by_id["čl. 66"]["paragraphs"]], ["(1)", "(2)", "(3)", "(4)"])
        self.assertTrue(self.by_id["čl. 66"]["paragraphs"][1].startswith("(2) Upis učenika u Srednju školu"))
        self.assertEqual(len(self.by_id["čl. 80"]["paragraphs"]), 12)
        self.assertIn("razlog polaganja ispita uz saglasnost ministra,\n6)", self.by_id["čl. 80"]["paragraphs"][1])
        self.assertIn("(član 74. stav 3).", self.by_id["čl. 174a"]["paragraphs"][0])

    def test_later_laws(self):
        st = self.by_id["čl. 112"]["paragraphs"]
        self.assertEqual(len(st), 17)
        self.assertIn("u iznosu od 30% do 60% najniže plate nakon oporezivanja", st[6])   # 59/26 čl. 3, see notes
        self.assertIn("u iznosu od 20% najniže", st[8])
        self.assertIn("za predsjednika Komisije 5%, a za člana Komisije 3% najniže neto plate", st[9])
        self.assertEqual(self.by_id["čl. 111"]["paragraphs"][1], "(2) Pripravnički staž traje šest mjeseci.")
        self.assertEqual(len(self.by_id["čl. 45"]["paragraphs"]), 14)
        self.assertEqual(self.by_id["čl. 173"]["paragraphs"][0].split("\n")[-1],
                         "27) normativima i standardima za finansiranje srednjih škola (član 158. stav 7).")
        text = json.dumps(self.articles, ensure_ascii=False)
        for gazette in ("javnog konkursa koji raspisuje MUP", "društveno koristan rad", "iz djelokruga svog rada",
                        "partnerstvo i saradnju s ciljem sprovođenja", "(3) Javni poziv objavljuje se u novembru"):
            self.assertIn(gazette, text)


class ExcerptSequenceTest(unittest.TestCase):
    """rs_education.excerpt_sequence (MH-584): an excerpt numbers each kept chapter without a gap from its first article."""

    @staticmethod
    def arts(*ids):
        return [{"article": f"čl. {i}", "paragraphs": ["…"]} for i in ids]

    def test_gaps_between_chapters_are_allowed(self):
        self.assertEqual(rs_education.excerpt_sequence(self.arts(123, 124, 125, 165, 166, 166, "166a"),
                                                       {"čl. 123", "čl. 165"}),
                         ["čl. 166 follows čl. 166"])
        self.assertEqual(rs_education.excerpt_sequence(self.arts(123, 124, "124a", 165, 166), {"čl. 123", "čl. 165"}), [])

    def test_gap_inside_a_chapter_is_reported(self):
        self.assertEqual(rs_education.excerpt_sequence(self.arts(165, 166, 168), {"čl. 165"}), ["čl. 168 follows čl. 166"])


if __name__ == "__main__":
    unittest.main()
