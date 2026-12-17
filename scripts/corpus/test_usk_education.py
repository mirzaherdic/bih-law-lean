#!/usr/bin/env python3
"""Tests of usk_education.py (MH-148, MH-422, MH-428) and of pdf_text's skip_white option, on fixtures (no network)."""
import sys
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import pdf_text  # noqa: E402
import usk_education as usk  # noqa: E402
from test_fetch_act import build_pdf, f1, text  # noqa: E402


class SkipWhiteTest(unittest.TestCase):
    """The gazette pads indents with full stops filled in white: '.....samouprave', '(1).Na'."""

    PAGE = [text(72, 700, "F1", 12, f1("p) potrebe i interes Kantona")),
            "q BT /F1 12 Tf 1 0 0 1 72 686 Tm 1 g 1 G (.....) Tj ET Q",
            text(102, 686, "F1", 12, f1("samouprave,")),
            text(72, 672, "F1", 12, f1("(1)")),
            "q BT /F1 12 Tf 1 0 0 1 90 672 Tm 1 1 1 rg (.) Tj ET Q",
            text(96, 672, "F1", 12, f1("Na pitanja")),
            "q BT /F1 12 Tf 3 Tr 1 0 0 1 72 658 Tm (skriveno) Tj ET Q",
            text(72, 644, "F1", 12, f1("vidljivo"))]

    def lines(self, skip_white):
        pages = pdf_text.page_lines(build_pdf([self.PAGE]), skip_white=skip_white)
        return [line.text for _, _, lines in pages for line in lines]

    def test_white_and_invisible_glyphs_dropped(self):
        self.assertEqual(self.lines(True), ["p) potrebe i interes Kantona", "samouprave,", "(1) Na pitanja", "vidljivo"])

    def test_default_keeps_them(self):
        got = self.lines(False)
        self.assertIn(".....", got[1])
        self.assertIn("skriveno", " ".join(got))


class RecipeTest(unittest.TestCase):
    def test_hyphen_at_line_end_is_kept(self):
        hyphens = []
        self.assertEqual(usk.join("jedinstvenog sistema Unsko-", "sanskog kantona", hyphens),
                         "jedinstvenog sistema Unsko-sanskog kantona")
        self.assertEqual(hyphens, [("Unsko", "sanskog")])
        self.assertEqual(usk.join("u daljnjem", "tekstu", hyphens), "u daljnjem tekstu")

    def test_broken_lines(self):
        self.assertTrue(usk.broken("predstavlja djelatnost od", "posebnog javnog interesa"))
        self.assertTrue(usk.broken("Unsko-sanskog kantona (u daljnjem tekstu:", "Skupština), u skladu sa"))
        self.assertTrue(usk.broken("Službeni list RBiH“, broj:", "6/92)."))
        self.assertTrue(usk.broken("(1) Brojčane ocjene su: odličan (5), vrlo dobar", "(4), dobar (3), dovoljan (2)"))
        self.assertTrue(usk.broken("može postupiti u skladu sa stavom", "(6) ovog člana, a po nalogu ministra."))
        self.assertTrue(usk.broken("u skladu sa zakonom (član 65.,", "70. i 73. ovog propisa),"))
        self.assertTrue(usk.broken("s teškoćama u razvoju", "(CRIP),"))
        self.assertTrue(usk.broken("na račun Budžeta", "Unsko-sanskog kantona, za potrebe"))
        # list items, paragraphs, headings and titles start lines of their own
        self.assertFalse(usk.broken("jedinica lokalne samouprave,", "q) kaznene odredbe,"))
        self.assertFalse(usk.broken("ne omogući vršenje nadzora,", "bb) školski odbor"))
        self.assertFalse(usk.broken("koji doprinose unapređenju;", "aaa) „studijska godina“ je"))
        self.assertFalse(usk.broken("tekst prvog stava.", "(2) Drugi stav."))
        self.assertFalse(usk.broken("tekst bez tačke", "(2) Drugi stav."))
        self.assertFalse(usk.broken("Član 2.", "(Upotreba ženskog ili muškog roda)"))
        self.assertFalse(usk.broken("donosi nastavničko vijeće.", "POGLAVLJE XV. ORGANIZIRANJE"))
        self.assertFalse(usk.broken("POGLAVLJE XV. ORGANIZIRANJE", "UČENIKA l RODITELJA"))

    def test_rejoin_drops_masthead(self):
        lines, dropped, joined = usk.rejoin(["Terminološko korištenje.", "Godina XXVII – Broj 19", "POGLAVLJE II. VRSTE",
                                             "(1) Osnovna škola je ustanova u kojoj se", "obavlja obrazovanje."], [])
        self.assertEqual(dropped, ["Godina XXVII – Broj 19"])
        self.assertEqual(lines, ["Terminološko korištenje.", "POGLAVLJE II. VRSTE",
                                 "(1) Osnovna škola je ustanova u kojoj se obavlja obrazovanje."])
        self.assertEqual(len(joined), 1)

    def test_move_titles(self):
        articles = [
            {"article": "čl. 1", "part": "POGLAVLJE XIV. STRUČNI ORGANI", "paragraphs": [
                "Bliže odredbe donosi vijeće.\nPOGLAVLJE XV. ORGANIZIRANJE\nUČENIKA l RODITELJA"]},
            {"article": "čl. 2", "part": "POGLAVLJE XIV. STRUČNI ORGANI", "paragraphs": ["(1) Vijeće učenika."]},
            {"article": "čl. 3", "part": "POGLAVLJE XVI. SINDIKAT", "paragraphs": ["Sindikat."]},
        ]
        moved = usk.move_titles(articles)
        self.assertEqual(articles[0]["paragraphs"], ["Bliže odredbe donosi vijeće."])
        self.assertEqual(articles[1]["part"], "POGLAVLJE XV. ORGANIZIRANJE UČENIKA l RODITELJA")
        self.assertEqual(articles[2]["part"], "POGLAVLJE XVI. SINDIKAT")
        self.assertEqual(len(moved), 1)

    def test_inserted_text_is_checked(self):
        edit = {"op": "replace", "by": "20/24 čl. 1", "article": "čl. 138", "old": "stručne spreme ima VII stepen",
                "new": "stručne spreme ima VI ili VII stepen"}
        self.assertEqual(usk.inserted(edit), ["VI ili"])
        usk.check_inserted([edit], {"20/24": "iza riječi „ima“ dodaje se tekst koji glasi: „VI ili“."})
        with self.assertRaises(SystemExit):
            usk.check_inserted([edit], {"20/24": "iza riječi „ima“ dodaje se tekst „V ili“."})

    def test_repeated_hyphen_kept_once(self):
        hyphens = []
        self.assertEqual(usk.join("na prijedlog nastavno-", "-naučnog vijeća", hyphens), "na prijedlog nastavno-naučnog vijeća")
        self.assertIn(("REPEATED nastavno", "naučnog"), hyphens)

    def test_parenthesis_lines_rejoined(self):
        self.assertTrue(usk.broken("s ciljem unapređenja kompetencija", "(odnosno znanja, vještina i stavova)"))
        self.assertTrue(usk.broken("e) Programe odgojno-obrazovnog rada", "(član 26. Zakona)"))
        self.assertTrue(usk.broken("na jeziku nacionalnih manjina (član 8.", "Zakona)"))
        self.assertTrue(usk.broken("donosi ministar, a programe iz tačaka", "b) i d) donosi predškolska ustanova"))
        self.assertTrue(usk.broken("traje od 1. septembra do", "31. decembra, a drugo"))
        self.assertTrue(usk.broken("u slučajevima iz st. (13), (14) i", "(15) člana 62. ovog Zakona,"))
        self.assertTrue(usk.broken("koje imenuje Vlada Unsko", "- sanskog kantona na prijedlog"))
        self.assertFalse(usk.broken("koji traje do", "1. Opće odredbe"))
        self.assertFalse(usk.broken("Član 2.", "(Upotreba ženskog ili muškog roda)"))
        self.assertFalse(usk.broken("Član 43a.", "(Okončanje postupka)"))

    def test_unpunctuated_items_are_not_titles(self):
        lines = ["Član 1.", "(Sadržaj Zakona)", "Ovim Zakonom uređuju se, a naročito:", "a) Osnivač i Statut",
                 "b) Djelatnost", "c) Nadzor", "Član 2.", "(Osnivač)", "(1) Osnivač je Skupština."]
        articles = usk.unmask(usk.split_articles(usk.mask(lines)))
        self.assertEqual(articles[0]["paragraphs"],
                         ["Ovim Zakonom uređuju se, a naročito:\na) Osnivač i Statut\nb) Djelatnost\nc) Nadzor"])
        self.assertNotIn("section", articles[1])

    def test_wrong_code_points_translated_before_joining(self):
        def line(y, t):
            return pdf_text.Line(72, 300, y, 12, "F1", "F1", t)
        pages = [(0, 800, [line(700, "Ĉlan 1."), line(686, "(Predmet)"), line(672, "Zakon ureĎuje cjeloţivotno uĉenje")]),
                 (0, 800, [line(700, "i provoĊenje.")])]
        lines, _ = usk.joined_lines(pages, usk.WRONG_CODE_POINTS)
        self.assertEqual(lines, ["Član 1.", "(Predmet)", "Zakon uređuje cjeloživotno učenje i provođenje."])

    def test_issue_4_21_masthead_upper_z_and_continuations(self):
        """4/21 (MH-428): a masthead with a hyphen, 'Ţ' for 'Ž', and a listed line that continues a full-width line."""
        def line(y, t):
            return pdf_text.Line(72, 300, y, 12, "F1", "F1", t)
        pages = [(0, 800, [line(700, "DIO DRUGI. PODRŠKA NAUĈNOISTRAŢIVAĈKOJ"), line(686, "(7) Ţalba ne odlaţe izvršenje.")])]
        lines, _ = usk.joined_lines(pages, usk.WRONG_CODE_POINTS_4_21)
        self.assertEqual(lines, ["DIO DRUGI. PODRŠKA NAUČNOISTRAŽIVAČKOJ", "(7) Žalba ne odlaže izvršenje."])
        merged, dropped, _ = usk.rejoin(["(1) Ovim zakonom se uređuje.", "Godina XXV - Broj 4", "Član 2.",
                                         "U postupku organ može provjeriti vjerodostojnost.", "Provjeru može izvršiti direktno.",
                                         "Ukoliko su zahtjevana sredstva, plaća ih podnosilac."], [], ("Provjeru može",))
        self.assertEqual(dropped, ["Godina XXV - Broj 4"])
        self.assertEqual(merged, ["(1) Ovim zakonom se uređuje.", "Član 2.",
                                  "U postupku organ može provjeriti vjerodostojnost. Provjeru može izvršiti direktno.",
                                  "Ukoliko su zahtjevana sredstva, plaća ih podnosilac."])

    def test_edit_list_of_university_law(self):
        import json
        edits = json.loads((HERE / "amendments" /
                            "canton-unsko-sanski-zakon-o-univerzitetu-u-bihacu.json").read_text(encoding="utf8"))
        known = {a["number"] for a in usk.ACTS["zakon-o-univerzitetu-u-bihacu"]["amendments"]}
        self.assertEqual({e["by"].split()[0] for e in edits}, known)
        new = next(e for e in edits if e["op"] == "insert_article")
        self.assertTrue(usk.inserted(new)[0].startswith("(Rok za usaglašavanje"))

    def test_edit_list_names_existing_amendments(self):
        import json
        edits = json.loads((HERE / "amendments" /
                            "canton-unsko-sanski-zakon-o-osnovnom-odgoju-i-obrazovanju.json").read_text(encoding="utf8"))
        known = {a["number"] for a in usk.ACTS["zakon-o-osnovnom-odgoju-i-obrazovanju"]["amendments"]}
        self.assertEqual({e["by"].split()[0] for e in edits}, known)


if __name__ == "__main__":
    unittest.main()
