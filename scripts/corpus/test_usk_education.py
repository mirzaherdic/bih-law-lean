#!/usr/bin/env python3
"""Tests of usk_education.py (MH-148, MH-422, MH-428, MH-444) and of pdf_text's skip_white option, on fixtures (no network)."""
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

    def test_cut_drops_listed_masthead_lines_once(self):
        """12/17 (MH-150): the first page's title block is read inside čl. 3 st. (2); only the listed lines go."""
        act = {"title": "T", "number": "460.", "start": "ZAKON", "drop": ["BIHAĆ", "Izdanje na bosanskom jeziku"]}
        lines = ["459.", "460.", "Na osnovu …", "ZAKON", "Član 3.", "(2) … zakonskim i podzakonskim propisima.",
                 "BIHAĆ", "Izdanje na bosanskom jeziku", "Član 4.", "BIHAĆ", "Broj: 01-02-1-550/17"]
        self.assertEqual(usk.cut(lines, act), ["ZAKON", "Član 3.", "(2) … zakonskim i podzakonskim propisima.",
                                               "Član 4.", "BIHAĆ"])
        with self.assertRaises(SystemExit):
            usk.cut(lines, {**act, "drop": ["SLUŽBENI GLASNIK"]})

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

    def test_inserted_words_named_by_the_edit(self):
        # the hospital rulebook's 24/20 čl. 1: "briše se tačka i dodaju se riječi „ i kabinet za ESWL.“" (MH-477)
        edit = {"op": "replace", "by": "24/20 čl. 1", "article": "čl. 38", "old": "kabinet za cistoskopiju.",
                "new": "kabinet za cistoskopiju i kabinet za ESWL.", "words": "i kabinet za ESWL."}
        self.assertEqual(usk.inserted(edit), ["i kabinet za ESWL."])
        usk.check_inserted([edit], {"24/20": "briše se tačka i dodaju se riječi „ i kabinet za ESWL.“"})
        with self.assertRaises(SystemExit):   # the words must end the new text
            usk.inserted(dict(edit, words="i kabinet za EEG."))

    def test_rejoin_breaks_and_continues(self):
        # the hospital rulebook 21/17 (MH-477): a lead-in after an item without punctuation starts a line; the second
        # line of a title in brackets that starts with a dash goes on the title's line
        lines = ["24) Specijalističke ambulante", "Odjel interne medicine organiziran je u 6 odsjeka, i to:",
                 "(Površina i specifičan prostor hematološko", "– biohemijskog laboratorija)"]
        merged, _, joined = usk.rejoin(list(lines), [])
        self.assertEqual(merged[0], "24) Specijalističke ambulante Odjel interne medicine organiziran je u 6 odsjeka, i to:")
        merged, _, joined = usk.rejoin(list(lines), [], ("– biohemijskog laboratorija)",), ("Odjel interne medicine",))
        self.assertEqual(merged, ["24) Specijalističke ambulante", "Odjel interne medicine organiziran je u 6 odsjeka, i to:",
                                  "(Površina i specifičan prostor hematološko – biohemijskog laboratorija)"])
        self.assertEqual(len(joined), 1)

    def test_hospital_rulebook_edit_list(self):
        import json
        import usk_health
        slug = "pravilnik-o-uvjetima-za-rad-kantonalne-bolnice"
        edits = json.loads((HERE / "amendments" / f"canton-unsko-sanski-{slug}.json").read_text(encoding="utf8"))
        self.assertEqual({e["by"].split()[0] for e in edits}, {a["number"] for a in usk_health.ACTS[slug]["amendments"]})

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


class StandardsTest(unittest.TestCase):
    """The Government's pedagogical standards (MH-444): tables, numbered items, a sentence under a chapter title."""

    @staticmethod
    def line(x0, x1, y, text):
        return pdf_text.Line(x0, x1, y, 10.0, "F1", "F1", text)

    def test_column_order_places_a_late_table(self):
        L = self.line
        # 2/23 page 9: the table of item (10) sits in the left column and the rest of item (11) at the top of the
        # right column; the stream draws both after all the text of the page.
        lines = [L(97, 501, 796, "header"), L(57, 134, 308, "(10) Geografija"), L(57, 283, 153, "(11) Filozofija,"),
                 L(315, 418, 614, "(12) Likovna kultura"), L(315, 398, 485, "(13) Informatika"),
                 L(321, 465, 459, "prostor, kabinet"), L(321, 465, 347, "umreženi računari"),
                 L(479, 534, 347, "minimalno"), L(321, 414, 332, "prosječne aktualne"), L(487, 526, 332, "12 kom"),
                 L(62, 207, 282, "globusi, karte"), L(62, 146, 183, "stručna literatura"),
                 L(321, 500, 774, "- kabineti po potrebi"), L(321, 489, 644, "stručna literatura za svaki predmet"),
                 L(321, 517, 588, "radni prostor sa namještajem")]
        self.assertEqual([x.text for x in usk.column_order(lines)], [
            "header", "(10) Geografija", "globusi, karte", "stručna literatura", "(11) Filozofija,",
            "- kabineti po potrebi", "stručna literatura za svaki predmet", "(12) Likovna kultura",
            "radni prostor sa namještajem", "(13) Informatika", "prostor, kabinet", "umreženi računari",
            "minimalno", "prosječne aktualne", "12 kom"])
        pages = [(0, 842, lines), (0, 842, list(lines))]
        self.assertIs(usk.reordered(pages, (1,))[1][2][1], lines[1])
        self.assertEqual(usk.reordered(pages, (1,))[0][2][2].text, "globusi, karte")

    def test_bare_numbers_kept_as_table_cells(self):
        L = self.line
        page = [L(70, 528, 796, "26. jula 2024. SLUŽBENI GLASNIK US KANTONA Broj 20 - Strana 12"),
                L(66, 136, 770, "CD - PLAYER"), L(66, 235, 757, "- za svako odjeljenje razredne nastave"),
                L(471, 480, 757, "1"), L(66, 300, 400, "Multimedijalni projektor 2")]
        pages = [(0, 842, [L(70, 528, 796, f"26. jula 2024. SLUŽBENI GLASNIK US KANTONA Broj 20 - Strana {n}"),
                           L(66, 300, 400, "tekst")]) for n in (10, 11)] + [(0, 842, page)]
        self.assertNotIn("1", usk.joined_lines(pages)[0])
        self.assertIn("1", usk.joined_lines(pages, keep_numbers=True)[0])

    def test_numbered_items_and_totals_are_not_titles(self):
        lines = ["Član 1.", "(Hemija)", "(1) Oprema:", "h) ZAŠTITNA OPREMA",
                 "1. Protivpožarna oprema komplet 1", "3. Sredstva za uklanjanje otrova (dekontaminacija) komplet 1",
                 "UKUPNO: 40", "Član 2.", "(Biologija)", "(1) Prostor."]
        articles = usk.unmask(usk.split_articles(usk.mask(lines, numbered=True)))
        self.assertTrue(articles[0]["paragraphs"][0].endswith("komplet 1\nUKUPNO: 40"))
        self.assertNotIn("section", articles[1])
        self.assertNotIn("part", articles[1])

    def test_sentence_under_chapter_title_is_an_entry(self):
        articles = [
            {"article": "čl. 7", "part": "POGLAVLJE III. BROJ UČENIKA", "paragraphs": [
                "(1) Tekst.\nPOGLAVLJE IV. BROJ I STRUKTURA\nODJELJENJU / GRUPI\nBroj nastavnika utvrđuje se kako slijedi:"]},
            {"article": "čl. 8", "part": "POGLAVLJE III. BROJ UČENIKA", "paragraphs": ["(1) Nastavnik je stručna osoba."]},
        ]
        usk.move_titles(articles)
        self.assertEqual([a["article"] for a in articles], ["čl. 7", "Poglavlje IV", "čl. 8"])
        self.assertEqual(articles[1]["paragraphs"], ["Broj nastavnika utvrđuje se kako slijedi:"])
        self.assertEqual(articles[2]["part"], "POGLAVLJE IV. BROJ I STRUKTURA ODJELJENJU / GRUPI")

    def test_table_rows_numbered_like_paragraphs(self):
        articles = [{"article": "čl. 30", "paragraphs": [
            "(4) SENZORNI KABINET\n4. Rad 4", "(5) Saradnja s uposlenicima 2",
            "(6) Vođenje dokumentacije 2\nUKUPNO 40\n(5) PSIHOSOCIJALNI KABINET\na) Psiholog"]}]
        rows = usk.table_rows(articles, ("(5) Saradnja s uposlenicima 2", "(6) Vođenje dokumentacije 2"))
        self.assertEqual(articles[0]["paragraphs"], [
            "(4) SENZORNI KABINET\n4. Rad 4\n(5) Saradnja s uposlenicima 2\n(6) Vođenje dokumentacije 2\nUKUPNO 40",
            "(5) PSIHOSOCIJALNI KABINET\na) Psiholog"])
        self.assertEqual(len(rows), 2)

    def test_banded_order_reads_bands_and_late_captions(self):
        L = self.line
        # 28/24 page 29: a band of two columns, then a table across the page whose caption the stream draws last,
        # then two columns again; page 31: the right column drawn before the left one.
        lines = [L(64, 534, 815, "header"), L(39, 292, 763, "Na osnovu"), L(305, 557, 773, "o izmjenama"),
                 L(304, 558, 715, "(1) U Pedagoškim"), L(42, 447, 572, "Hardversko"), L(510, 519, 565, "8"),
                 L(42, 357, 559, "poslova uspostave"), L(225, 522, 214, "UKUPNO: 40"), L(305, 559, 176, "direktor škole"),
                 L(39, 292, 176, "d) Škola može"), L(39, 323, 635, "„c) Poslovi")]
        bands = [(800, 650, "cols"), (650, 200, "full"), (200, 0, "cols")]
        self.assertEqual([x.text for x in usk.banded_order(lines, bands)], [
            "header", "Na osnovu", "o izmjenama", "(1) U Pedagoškim", "„c) Poslovi", "Hardversko", "8",
            "poslova uspostave", "UKUPNO: 40", "d) Škola može", "direktor škole"])
        pages = [(0, 842, lines)]
        self.assertEqual(usk.reordered(pages, (), {1: bands})[0][2][4].text, "„c) Poslovi")

    def test_reline_and_row_numbers(self):
        articles = [{"article": "čl. 14", "paragraphs": [
            "(1) Utvrđuje se:\nNastavni predmet Broj sati 1.\nBosanski jezik 18 2.\nStrani jezik 19"]},
                    {"article": "čl. 18", "paragraphs": ["(1) OPIS dr.\n5,0 pripreme 5,0"]}]
        self.assertEqual(usk.row_numbers(articles, (("čl. 14", 1),)), ["čl. 14 st. 1 (2 numbers)"])
        self.assertEqual(articles[0]["paragraphs"][0],
                         "(1) Utvrđuje se:\nNastavni predmet Broj sati\n1. Bosanski jezik 18\n2. Strani jezik 19")
        usk.reline(articles, (("čl. 18", 1, "dr.\n5,0 pripreme", "dr. 5,0 pripreme"),))
        self.assertEqual(articles[1]["paragraphs"][0], "(1) OPIS dr. 5,0 pripreme 5,0")
        with self.assertRaises(SystemExit):   # more than whitespace
            usk.reline(articles, (("čl. 18", 1, "dr. 5,0", "dr. 6,0"),))

    def test_edit_list_of_secondary_standards(self):
        import json
        slug = "pedagoski-standardi-i-normativi-za-srednje-obrazovanje"
        edits = json.loads((HERE / "amendments" / f"canton-unsko-sanski-{slug}.json").read_text(encoding="utf8"))
        known = {a["number"] for a in usk.ACTS[slug]["amendments"]}
        self.assertEqual({e["by"].split()[0] for e in edits}, known)


if __name__ == "__main__":
    unittest.main()
