"""Tests for the text checks (MH-259). Run: python3 -m unittest discover -s scripts/lint"""
import sys
import unittest
from datetime import date
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import text  # noqa: E402
from gen_lean import text_theorem  # noqa: E402


def found(s):
    return [(d.day, d.month, d.year, s[d.start:d.end].rstrip(" .")) for d in text.dates(s)]


class DatesTest(unittest.TestCase):
    def test_month_names_latin_croatian_cyrillic(self):
        self.assertEqual(found("do 31. aprila 2019. godine"), [(31, 4, 2019, "31. aprila 2019")])
        self.assertEqual(found("do 30. veljače"), [(30, 2, None, "30. veljače")])
        self.assertEqual(found("до 31. априла 2019. године"), [(31, 4, 2019, "31. априла 2019")])
        self.assertEqual(found("zaključno sa 30. septembrom 2022"), [(30, 9, 2022, "30. septembrom 2022")])
        self.assertEqual(found("1. jula tekuće godine; 15. avgusta"), [(1, 7, None, "1. jula"), (15, 8, None, "15. avgusta")])

    def test_digits_need_a_year_or_godine(self):
        self.assertEqual(found("prestaju da važe 30.06.2016. godine"), [(30, 6, 2016, "30.06.2016")])
        self.assertEqual(found("do 31. 8. tekuće godine"), [(31, 8, None, "31. 8")])
        self.assertEqual(found("iz člana 31. 4. ovog zakona"), [])
        self.assertEqual(found("čl. 163.-165. ovog zakona"), [])

    def test_not_a_month(self):
        self.assertEqual(found("u roku od 30 dana od dana majskog roka"), [])

    def test_impossible(self):
        self.assertFalse(text.exists(31, 4, None))
        self.assertFalse(text.exists(30, 2, None))
        self.assertTrue(text.exists(29, 2, None))
        self.assertFalse(text.exists(29, 2, 2019))
        self.assertTrue(text.exists(29, 2, 2020))
        self.assertFalse(text.exists(29, 2, 1900))
        self.assertFalse(text.exists(1, 13, 2020))


class DeadlineTest(unittest.TestCase):
    def due(self, s):
        return [(d.due, s[d.start:d.end].rstrip(" .")) for d in text.deadlines(s)]

    def test_strong_words_only(self):
        self.assertEqual(self.due("najkasnije do 31. decembra 2019. godine"),
                         [(date(2019, 12, 31), "najkasnije do 31. decembra 2019")])
        self.assertEqual(self.due("diplome izdate do 6. aprila 1992. godine"), [])
        self.assertEqual(self.due("najkasnije do 31. januara tekuće godine"), [])

    def test_month_and_year_read_as_their_last_day(self):
        self.assertEqual(self.due("obavezne su, najkasnije do juna 2004. godine, stvoriti"),
                         [(date(2004, 6, 30), "najkasnije do juna 2004")])
        self.assertEqual(self.due("najkasnije do kraja 2019. godine"), [(date(2019, 12, 31), "najkasnije do kraja 2019. godine")])

    def test_period_ends_are_deadlines_the_parser_finds(self):
        """Each PERIOD_ENDS entry names a quote the deadline parser reads in that article of the corpus (MH-393)."""
        import json  # noqa: PLC0415
        root = Path(__file__).resolve().parents[2] / "corpus"
        for rel, article, quote in text.PERIOD_ENDS:
            entries = [json.loads(line) for line in (root / rel / "articles.jsonl").read_text(encoding="utf8").splitlines()]
            paras = next(e["paragraphs"] for e in entries if e["article"] == article)
            quotes = [text.strip_end(p, d.start, d.end) for p in paras for d in text.deadlines(p)]
            self.assertIn(quote, quotes)

    def test_publication(self):
        self.assertEqual(text.publication({"gazette": "Službene novine Federacije BiH 31/23 (28. 4. 2023)"}),
                         ("31/23", date(2023, 4, 28), "meta.json gazette"))
        self.assertIsNone(text.publication({"gazette": "Službeni glasnik BiH 18/03"}))
        self.assertIsNone(text.publication({"gazette": "Službeni glasnik 21/24 (prečišćeni tekst) (1. 7. 2024)"}))
        self.assertEqual(text.publication({"gazette": "x", "published": {"issue": "18/03", "date": "2003-07-01"}})[1],
                         date(2003, 7, 1))


class RepeatTest(unittest.TestCase):
    def words(self, s):
        return [r.word for r in text.repeats(s)[0]]

    def test_typo(self):
        self.assertEqual(self.words("u roku od godinu dana dana stupanja"), ["dana"])
        self.assertEqual(self.words("Rok je je osam dana."), ["je"])
        self.assertEqual(self.words("у року од годину дана дана ступања"), ["дана"])

    def test_legitimate(self):
        self.assertEqual(self.words("na usmeno traženje podnosioca, da da potvrdu"), [])
        self.assertEqual(self.words("obrazovanja I i II stepena"), [])
        self.assertEqual(self.words("o radu i\ni) način obračuna"), [])
        self.assertEqual(self.words("4. Odluke\nOdluke Ustavnog suda"), [])
        self.assertEqual(self.words("Mjesto: 5 5 dana"), [])
        self.assertEqual(self.words("ne primi razliku u PDV-u u roku"), [])   # the end of a hyphenated word (MH-73)
        self.assertEqual(self.words("jedan - u u roku"), ["u"])
        self.assertEqual(self.words("Први циклус | 6 | ꟾ ꟾ и ꟾ | 240"), [])   # Roman II in a table of levels (MH-3003)

    def test_generated_theorem_cuts_the_paragraph(self):
        para = "Rok je je osam dana."
        r = text.repeats(para)[0][0]

        class Act:
            entries = [{"article": "čl. 1", "paragraphs": [para]}]
        e = {"id": "LINT-00001", "category": "repeated_word", "act": "x", "article": "čl. 1", "quote": "je je",
             "word": r.word, "paragraph": 1, "offset": r.start, "evidence": "", "certainty": "probable",
             "lean": "M.lint_00001"}
        t = text_theorem(e, {"x": Act})
        self.assertIn('before := "Rok "', t)
        self.assertIn('after := " osam dana."', t)

    def test_generated_theorem_of_a_long_paragraph_is_about_its_line(self):
        para = "Izrazi:\n1) " + "a" * 9000 + ";\n2) rok je je osam dana;\n3) put."
        r = text.repeats(para)[0][0]

        class Act:
            entries = [{"article": "čl. 9", "paragraphs": [para]}]
        e = {"id": "LINT-00001", "category": "repeated_word", "act": "x", "article": "čl. 9", "quote": "je je",
             "word": r.word, "paragraph": 1, "offset": r.start, "evidence": "", "certainty": "probable",
             "lean": "M.lint_00001"}
        t = text_theorem(e, {"x": Act})
        self.assertIn('paragraph := "2) rok je je osam dana;"', t)
        self.assertIn('before := "2) rok "', t)
        self.assertIn('after := " osam dana;"', t)


if __name__ == "__main__":
    unittest.main()
