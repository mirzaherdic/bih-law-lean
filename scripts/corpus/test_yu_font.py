"""Offline tests for yu_font.py: python3 -m unittest discover -s scripts/corpus"""
import unittest

import fetch_act
import yu_font
from pdf_text import Line, Piece


def line(x0: float, x1: float, text: str, y: float = 0.0) -> Line:
    return Line(x0, x1, y, 9.0, "F", "F", text)


class Overprint(unittest.TestCase):
    def test_bold_drawn_four_times_is_read_once(self):
        # čl. 1 of the UIO copy of the Zakon o Upravi za indirektno oporezivanje (MH-1512): passes a quarter point apart.
        def word(dx: float, dy: float) -> list[Piece]:
            return [Piece(100 + 5 * i + dx, 105 + 5 * i + dx, 500 + dy, 10.0, "F", c) for i, c in enumerate("ZAKOON")]
        pieces = word(0, 0) + word(-0.25, -0.25) + word(0, -0.25) + word(-0.25, 0)
        self.assertEqual("".join(p.text for p in yu_font.drop_overprint(pieces)), "ZAKOON")

    def test_same_letter_elsewhere_stays(self):
        pieces = [Piece(100, 103, 500, 10.0, "F", "l"), Piece(102.8, 105.8, 500, 10.0, "F", "l"),
                  Piece(100, 103, 488.9, 10.0, "F", "l")]
        self.assertEqual(len(yu_font.drop_overprint(pieces)), 3)


class Decode(unittest.TestCase):
    def test_letters(self):
        self.assertEqual(yu_font.decode("Slu`beni glasnik, ~lan, re{ewe, ku}a, |ak, qudi, buxet"),
                         "Službeni glasnik, član, rešenje, kuća, đak, ljudi, budžet")

    def test_capitals(self):
        self.assertEqual(yu_font.decode("^lan 1. @alba [ef ]uprija \\or|e"), "Član 1. Žalba Šef Ćuprija Đorđe")

    def test_digraph_capitals(self):
        # Nj/Lj at the start of a word in small letters, NJ/LJ inside words in capitals.
        self.assertEqual(yu_font.decode("Wegov Qubqana"), "Njegov Ljubljana")
        self.assertEqual(yu_font.decode("O PROGLA[EWU ZAKONA"), "O PROGLAŠENJU ZAKONA")
        self.assertEqual(yu_font.decode("BAWA LUKA, QUDI"), "BANJA LUKA, LJUDI")
        self.assertEqual(yu_font.decode("STRANKA I WENO ZASTUPAWE"), "STRANKA I NJENO ZASTUPANJE")

    def test_roman_numerals_stay(self):
        self.assertEqual(yu_font.decode("Glava XIX"), "Glava XIX")

    def test_decoded_heading_matches_article_pattern(self):
        self.assertTrue(fetch_act.ARTICLE.match(yu_font.decode("^lan 22.")))

    def test_cyrillic_font(self):
        # The YU Cyrillic font ("CirTimes") draws Cyrillic letters on the same keys (MH-402).
        self.assertEqual(yu_font.decode_cyrillic("Slu`beni glasnik ^lan zemqi{ne kwige |ak ku}a buxet"),
                         "Службени гласник Члан земљишне књиге ђак кућа буџет")
        self.assertEqual(yu_font.decode_cyrillic("@ALBA [EF ]UPRIJA \\URO QUDI WIVA"), "ЖАЛБА ШЕФ ЋУПРИЈА ЂУРО ЉУДИ ЊИВА")
        self.assertEqual(yu_font.decode_cyrillic("67/03, (u daqem tekstu: RS)."), "67/03, (у даљем тексту: РС).")

    def test_counts(self):
        self.assertEqual(yu_font.decode_counts("re{ewe {"), {"{": 2, "w": 1})


class Paragraphs(unittest.TestCase):
    """Two columns (left edge 58, right edge 284; left edge 298, right edge 524), first-line indent 14."""

    def page(self):
        return [
            line(156.0, 186.0, "Član 1."),                                         # centred heading
            line(72.0, 284.0, "Prvi stav počinje uvučeno i završava rečenicu."),     # paragraph start
            line(58.0, 284.0, "Druga rečenica istog stava počinje na rubu i ide"),   # continues
            line(58.0, 150.0, "dalje."),
            line(72.0, 284.0, "Drugi stav."),
            line(69.0, 273.0, "c) Dostavljanje državnim organima, preduzećima i"),  # centred two-line title
            line(122.0, 210.0, "drugim pravnim licima"),
            line(394.0, 428.0, "Član 2."),
            line(312.0, 524.0, "Tekst u desnom stupcu koji se na-"),
            line(298.0, 524.0, "stavlja u sledeći red."),
            line(298.0, 524.0, "I još jedan red pune širine u desnom stupcu."),
            line(298.0, 524.0, "I još jedan red pune širine u desnom stupcu, opet."),
        ]

    def test_indent_starts_paragraph_and_sentence_end_does_not(self):
        out = yu_font.paragraphs([self.page()], fetch_act.ARTICLE)
        texts = [t for t, _ in out]
        self.assertEqual(texts[1], "Prvi stav počinje uvučeno i završava rečenicu. Druga rečenica istog stava "
                                   "počinje na rubu i ide dalje.")
        self.assertEqual(texts[2], "Drugi stav.")

    def test_centred_title_lines_join(self):
        out = yu_font.paragraphs([self.page()], fetch_act.ARTICLE)
        self.assertIn(("c) Dostavljanje državnim organima, preduzećima i drugim pravnim licima", True), out)

    def test_headings_and_hyphenation(self):
        out = yu_font.paragraphs([self.page()], fetch_act.ARTICLE)
        self.assertEqual(out[0], ("Član 1.", True))
        self.assertIn(("Član 2.", True), out)
        self.assertTrue(out[-1][0].startswith("Tekst u desnom stupcu koji se nastavlja u sledeći red. I još"))

    def test_paragraph_continues_on_next_page(self):
        first = [line(72.0, 284.0, "Stav koji prelazi"), line(58.0, 284.0, "na sledeću stranu i"),
                 line(58.0, 284.0, "ovde se ne završava")]
        second = [line(58.0, 284.0, "nego tek ovde."), line(72.0, 284.0, "Novi stav."),
                  line(58.0, 284.0, "Nastavak novog stava.")]
        texts = [t for t, _ in yu_font.paragraphs([first, second], fetch_act.ARTICLE)]
        self.assertEqual(texts, ["Stav koji prelazi na sledeću stranu i ovde se ne završava nego tek ovde.",
                                 "Novi stav. Nastavak novog stava."])


if __name__ == "__main__":
    unittest.main()


class FontVerdict(unittest.TestCase):
    """yu_fonts.verdict: which script a YU font shows, from its name and glyph widths (MH-407)."""

    LATIN = dict(zip("abcdefghijklmnopqrstuvwxyz", [438, 500, 438, 500, 438, 328, 500, 500, 274, 274, 500, 274, 774, 500,
                                                    500, 500, 500, 328, 383, 274, 500, 500, 719, 500, 500, 438]))
    # "Times-C" (Službeni glasnik BiH 8/03, the Serbian edition): a Cyrillic face on ASCII keys, no "CirTimes" in its name.
    TIMES_C = dict(zip("abcdefghijklmnopqrstuvwxyz", [440, 489, 489, 440, 440, 685, 391, 440, 489, 245, 489, 489, 588, 489,
                                                      489, 489, 685, 489, 391, 440, 440, 440, 685, 489, 0, 391]))

    def test_cirtimes_by_name(self):
        import yu_fonts
        self.assertEqual(yu_fonts.verdict("CirTimes_New_Roman,Bold", self.LATIN, "Slu`beni"), "cyrillic-yu")
        self.assertEqual(yu_fonts.verdict("CirTimes.New.Roman", self.LATIN, "Slu`beni"), "cyrillic-yu")

    def test_cyrillic_by_widths(self):
        import yu_fonts
        self.assertEqual(yu_fonts.verdict("Times-C", self.TIMES_C, "Na osnovu ~lana"), "cyrillic-yu")

    def test_placeholder_widths_are_not_cyrillic(self):
        # A form-field font with one width for every glyph it lacks (CHelv, 750) is not a Cyrillic face.
        import yu_fonts
        widths = {c: 750 for c in "abcdefghijklmnopqrstuvwxyz"} | {"r": 556}
        self.assertEqual(yu_fonts.verdict("CHelv", widths, "SLU@BENI GLASNIK"), "latin-yu")

    def test_latin_yu_and_plain(self):
        import yu_fonts
        self.assertEqual(yu_fonts.verdict("CC-TimesRoman", self.LATIN, "Na osnovu ~lana 12."), "latin-yu")
        self.assertEqual(yu_fonts.verdict("TimesNewRomanPSMT", self.LATIN, "Na osnovu člana 12. [1]"), "plain")
        # Unicode Cyrillic text with a bracket after a letter is not YU-encoded.
        self.assertEqual(yu_fonts.verdict("TimesNewRomanPSMT", self.LATIN, "члана 12[1] закона"), "plain")
