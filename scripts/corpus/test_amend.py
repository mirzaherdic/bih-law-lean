"""Offline tests for amend.py and the RS Zakon o opštem upravnom postupku built with it (rs_zoup.py)."""
import copy
import json
import unittest
from pathlib import Path

import amend
import rs_zoup

ROOT = Path(__file__).resolve().parents[2]
ACT = ROOT / "corpus" / "rs" / "zakon-o-opstem-upravnom-postupku"

BASE = [
    {"article": "čl. 1", "part": "PRVI DEO", "heading": "Važenje zakona",
     "paragraphs": ["Po ovom zakonu postupaju državni organi.", "Postupaju i preduzeća, kao i državni organi."]},
    {"article": "čl. 2", "part": "PRVI DEO", "section": "1. Nadležnost / c) Dostavljanje državnim organima",
     "paragraphs": ["Mesna nadležnost se određuje:\n1) prvo;\n2) drugo.", "Rok je 15 dana.", "Stav tri."]},
]


def run(edits, base=None):
    articles = copy.deepcopy(base or BASE)
    log = amend.apply(articles, edits)
    return articles, log


class Operations(unittest.TestCase):
    def test_replace_counts_and_scope(self):
        a, _ = run([{"op": "replace", "by": "x", "article": "čl. 1", "old": "državni organi",
                     "new": "republički organi uprave", "count": 2}])
        self.assertEqual(a[0]["paragraphs"][1], "Postupaju i preduzeća, kao i republički organi uprave.")
        with self.assertRaisesRegex(amend.EditError, "found 2 times, expected 1"):
            run([{"op": "replace", "by": "x", "article": "čl. 1", "old": "državni organi", "new": "y"}])
        a, _ = run([{"op": "replace", "by": "x", "article": "čl. 1", "paragraph": 2, "old": "državni organi",
                     "new": "y"}])
        self.assertEqual(a[0]["paragraphs"][0], "Po ovom zakonu postupaju državni organi.")

    def test_replace_whole_act_includes_titles(self):
        a, _ = run([{"op": "replace", "by": "x", "article": "*", "word": True, "old": "državnim organima",
                     "new": "republičkim organima uprave"}])
        self.assertEqual(a[1]["section"], "1. Nadležnost / c) Dostavljanje republičkim organima uprave")

    def test_replace_in_a_title_field(self):
        a, _ = run([{"op": "replace", "by": "x", "article": "čl. 2", "field": "section", "old": "državnim",
                     "new": "republičkim"}])
        self.assertIn("republičkim", a[1]["section"])

    def test_title_field_in_every_article_that_has_it(self):
        a, _ = run([{"op": "replace", "by": "x", "article": "*", "field": "section", "old": "1. Nadležnost",
                     "new": "1. Mjesna nadležnost"}])   # čl. 1 has no section: skipped, not an error
        self.assertTrue(a[1]["section"].startswith("1. Mjesna nadležnost / "))
        with self.assertRaisesRegex(amend.EditError, "has no 'section'"):
            run([{"op": "replace", "by": "x", "article": "čl. 1", "field": "section", "old": "a", "new": "b"}])

    def test_word_boundaries(self):
        base = [{"article": "čl. 1", "paragraphs": ["preduzeće i preduzećem"]}]
        a, _ = run([{"op": "replace", "by": "x", "article": "čl. 1", "word": True, "old": "preduzeće",
                     "new": "privredno društvo"}], base)
        self.assertEqual(a[0]["paragraphs"][0], "privredno društvo i preduzećem")

    def test_paragraph_operations_and_expect(self):
        a, _ = run([
            {"op": "replace_paragraph", "by": "x", "article": "čl. 2", "paragraph": 2, "expect": "Rok je",
             "text": "Rok je osam dana."},
            {"op": "insert_paragraph", "by": "x", "article": "čl. 2", "after": 2, "text": "Novi stav."},
            {"op": "delete_paragraph", "by": "x", "article": "čl. 2", "paragraph": 4, "expect": "Stav tri"},
        ])
        self.assertEqual(a[1]["paragraphs"][1:], ["Rok je osam dana.", "Novi stav."])
        with self.assertRaisesRegex(amend.EditError, "expected 'Stav'"):
            run([{"op": "delete_paragraph", "by": "x", "article": "čl. 2", "paragraph": 2, "expect": "Stav"}])
        with self.assertRaisesRegex(amend.EditError, "has 3 paragraphs, not 5"):
            run([{"op": "delete_paragraph", "by": "x", "article": "čl. 2", "paragraph": 5}])

    def test_deleted_article_drops_its_heading(self):
        edit = {"op": "replace_article", "by": "x", "article": "čl. 1", "paragraphs": ["(brisano)"], "drop_heading": True}
        a, _ = run([edit])
        self.assertEqual((a[0]["paragraphs"], "heading" in a[0]), (["(brisano)"], False))
        with self.assertRaises(amend.EditError):   # čl. 2 has no heading to drop
            run([dict(edit, article="čl. 2")])

    def test_not_applied_keeps_the_positions(self):
        before = run([])[0][1]["paragraphs"]
        a, log = run([{"op": "not_applied", "by": "56/18", "article": "čl. 2", "paragraph": 2, "expect": before[1][:5]}])
        self.assertEqual(a[1]["paragraphs"], [before[0], amend.NOT_APPLIED, *before[2:]])
        self.assertEqual(log, ["56/18: not_applied čl. 2"])
        with self.assertRaisesRegex(amend.EditError, "expected 'Nema'"):
            run([{"op": "not_applied", "by": "56/18", "article": "čl. 2", "paragraph": 2, "expect": "Nema"}])

    def test_insert_article_inherits_part_and_section(self):
        a, log = run([{"op": "insert_article", "by": "50/10 čl. 6", "after": "čl. 1",
                       "article": {"article": "čl. 1a", "paragraphs": ["Novi član."]}},
                      {"op": "insert_article", "by": "50/10 čl. 6", "after": "čl. 2",
                       "article": {"article": "čl. 2a", "section": "5a. Novi odjeljak", "heading": "Naslov",
                                   "paragraphs": ["Drugi novi član."]}}])
        self.assertEqual([x["article"] for x in a], ["čl. 1", "čl. 1a", "čl. 2", "čl. 2a"])
        self.assertEqual(a[1], {"article": "čl. 1a", "part": "PRVI DEO", "paragraphs": ["Novi član."]})
        self.assertEqual(a[3]["section"], "5a. Novi odjeljak")
        self.assertEqual(list(a[3]), ["article", "part", "section", "heading", "paragraphs"])
        self.assertEqual(log[0], "50/10 čl. 6: insert_article čl. 1a")
        annex, _ = run([{"op": "insert_article", "by": "26/22 čl. 7", "after": "čl. 1",
                         "article": {"article": "Prilog 1", "part": "", "paragraphs": ["x"]}}])
        self.assertNotIn("part", next(x for x in annex if x["article"] == "Prilog 1"))   # MH-3131
        new, _ = run([{"op": "insert_article", "by": "15/21 čl. 1", "after": "čl. 1",
                       "article": {"article": "čl. 1a", "part": "NOVA GLAVA", "paragraphs": ["Novi član."]}}])
        self.assertEqual([x["part"] for x in new][:2], ["PRVI DEO", "NOVA GLAVA"])
        with self.assertRaisesRegex(amend.EditError, "exists already"):
            run([{"op": "insert_article", "by": "x", "after": "čl. 2", "article": {"article": "čl. 1",
                                                                                  "paragraphs": ["x"]}}])

    def test_set_title_over_a_range(self):
        a, log = run([{"op": "set_title", "by": "x", "article": "čl. 1", "through": "čl. 2", "field": "section",
                       "text": "1. Novi odjeljak"}])
        self.assertEqual([x["section"] for x in a], ["1. Novi odjeljak"] * 2)
        self.assertEqual(list(a[0]), ["article", "part", "section", "heading", "paragraphs"])
        self.assertEqual(log, ["x: set_title čl. 1"])
        with self.assertRaises(amend.EditError):
            run([{"op": "set_title", "by": "x", "article": "čl. 2", "through": "čl. 1", "field": "section", "text": "t"}])
        with self.assertRaises(amend.EditError):
            run([{"op": "set_title", "by": "x", "article": "čl. 1", "field": "section", "text": ""}])

    def test_delete_title_over_a_range(self):
        base = copy.deepcopy(BASE)
        base[0]["section"] = base[1]["section"]
        a, log = run([{"op": "delete_title", "by": "x", "article": "čl. 1", "through": "čl. 2", "field": "section",
                       "expect": "1. Nadležnost / c) Dostavljanje državnim organima"}], base)
        self.assertEqual(["section" in x for x in a], [False, False])
        self.assertEqual(log, ["x: delete_title čl. 1"])
        with self.assertRaises(amend.EditError):   # čl. 1 has no section title in BASE
            run([{"op": "delete_title", "by": "x", "article": "čl. 1", "through": "čl. 2", "field": "section",
                  "expect": "1. Nadležnost / c) Dostavljanje državnim organima"}])

    def test_replace_article_keeps_titles(self):
        a, log = run([{"op": "replace_article", "by": "x", "article": "čl. 2", "expect": "Mesna",
                       "paragraphs": ["(1) Prvi.", "(2) Drugi."]}])
        self.assertEqual(a[1]["paragraphs"], ["(1) Prvi.", "(2) Drugi."])
        self.assertEqual(a[1]["section"], BASE[1]["section"])
        self.assertEqual(log, ["x: replace_article čl. 2"])
        with self.assertRaisesRegex(amend.EditError, "expected 'Rok'"):
            run([{"op": "replace_article", "by": "x", "article": "čl. 2", "expect": "Rok", "paragraphs": ["y"]}])

    def test_repeal_empties_a_range_and_keeps_titles(self):
        # MH-392: another act repeals articles of this one ("stavljaju se van snage članovi od … do …").
        a, log = run([{"op": "repeal", "by": "2/12 čl. 90", "article": "čl. 1", "through": "čl. 2",
                       "expect": ["Po ovom", "Mesna"]}])
        self.assertEqual([x["paragraphs"] for x in a], [[], []])
        self.assertEqual(a[1]["section"], BASE[1]["section"])
        self.assertEqual(log, ["2/12 čl. 90: repeal čl. 1"])
        with self.assertRaisesRegex(amend.EditError, "expected 'Rok'"):
            run([{"op": "repeal", "by": "x", "article": "čl. 2", "expect": ["Rok"]}])
        with self.assertRaisesRegex(amend.EditError, "2 expected starts for 1 articles"):
            run([{"op": "repeal", "by": "x", "article": "čl. 2", "expect": ["Mesna", "x"]}])
        with self.assertRaisesRegex(amend.EditError, "has no text to repeal"):
            run([{"op": "repeal", "by": "x", "article": "čl. 1"}] * 2)
        with self.assertRaisesRegex(amend.EditError, "cannot be undone"):
            amend.invert(a, [{"op": "repeal", "by": "x", "article": "čl. 1"}])

    def test_duplicate_article_only_when_flagged(self):
        a, _ = run([{"op": "insert_article", "by": "x", "after": "čl. 1", "duplicate": True,
                     "article": {"article": "čl. 2", "paragraphs": ["Drugi član 2."]}}])
        self.assertEqual([x["article"] for x in a], ["čl. 1", "čl. 2", "čl. 2"])
        self.assertEqual(a[1]["paragraphs"], ["Drugi član 2."])
        with self.assertRaisesRegex(amend.EditError, "is not a duplicate"):
            run([{"op": "insert_article", "by": "x", "after": "čl. 1", "duplicate": True,
                  "article": {"article": "čl. 1a", "paragraphs": ["x"]}}])

    def test_delete_and_renumber_articles(self):
        base = copy.deepcopy(BASE) + [{"article": "čl. 3", "paragraphs": ["Treći."]}]
        a, log = run([{"op": "delete_article", "by": "x", "article": "čl. 2", "expect": "Mesna"},
                      {"op": "renumber_article", "by": "x", "article": "čl. 3", "to": "čl. 2"}], base)
        self.assertEqual([x["article"] for x in a], ["čl. 1", "čl. 2"])
        self.assertEqual(a[1]["paragraphs"], ["Treći."])
        self.assertEqual(log, ["x: delete_article čl. 2", "x: renumber_article čl. 3"])
        with self.assertRaisesRegex(amend.EditError, "exists already"):
            run([{"op": "renumber_article", "by": "x", "article": "čl. 2", "to": "čl. 1"}])
        with self.assertRaisesRegex(amend.EditError, "expected"):
            run([{"op": "delete_article", "by": "x", "article": "čl. 2", "expect": "Rok"}])
        # a renumbering is undone; a deletion is not (the text is gone)
        b = copy.deepcopy(a)
        amend.invert(b, [{"op": "renumber_article", "by": "x", "article": "čl. 3", "to": "čl. 2"}])
        self.assertEqual([x["article"] for x in b], ["čl. 1", "čl. 3"])
        with self.assertRaisesRegex(amend.EditError, "cannot be undone"):
            amend.invert(copy.deepcopy(a), [{"op": "delete_article", "by": "x", "article": "čl. 2"}])

    def test_absent_and_errors_name_the_edit(self):
        with self.assertRaisesRegex(amend.EditError, r"edit 1 \(check, absent\): čl. 1 still has 'državni organi'"):
            run([{"op": "absent", "by": "check", "pattern": r"državn\w* organ\w*"}])
        run([{"op": "absent", "by": "check", "pattern": r"državn\w* organ\w*", "allow": ["čl. 1", "čl. 2"]}])
        with self.assertRaisesRegex(amend.EditError, "no article 'čl. 9'"):
            run([{"op": "replace", "by": "x", "article": "čl. 9", "old": "a", "new": "b"}])
        with self.assertRaisesRegex(amend.EditError, "unknown op"):
            run([{"op": "renumber", "by": "x"}])


class RsZoup(unittest.TestCase):
    """The committed RS act agrees with the edits file it was built from."""

    @classmethod
    def setUpClass(cls):
        cls.edits = json.loads(rs_zoup.EDITS.read_text(encoding="utf8"))
        cls.articles = [json.loads(x) for x in (ACT / "articles.jsonl").read_text(encoding="utf8").splitlines()]
        cls.meta = json.loads((ACT / "meta.json").read_text(encoding="utf8"))

    def test_edits_are_well_formed(self):
        ops = {"replace", "replace_paragraph", "delete_paragraph", "insert_paragraph", "insert_article", "absent"}
        for edit in self.edits:
            self.assertIn(edit["op"], ops)
            self.assertRegex(edit["by"], r"^(87/07|50/10|66/18) ")

    def test_inserted_text_is_in_the_act(self):
        paragraphs = {p for a in self.articles for p in a["paragraphs"]}
        ids = {a["article"] for a in self.articles}
        for edit in self.edits:
            if edit["op"] == "insert_article":
                self.assertIn(edit["article"]["article"], ids)
                for p in edit["article"]["paragraphs"]:
                    self.assertTrue(any(p in q for q in paragraphs), p[:50])
            elif edit["op"] in ("insert_paragraph", "replace_paragraph"):
                self.assertTrue(any(edit["text"] in q for q in paragraphs), edit["text"][:50])

    def test_replaced_terms_are_gone(self):
        text = json.dumps(self.articles, ensure_ascii=False)
        for pattern in (r"државни орган", r"државног органа", r"предузеће", r"предузећа", r"јавни тужилац",
                        r"Јавни тужилац", r"јавног тужиоца", "телеграфски"):
            self.assertNotIn(pattern, text)

    def test_meta(self):
        self.assertFalse(self.meta["consolidated"])
        self.assertEqual(self.meta["articles"], len(self.articles))
        self.assertEqual(self.meta["gazette"], "Službeni glasnik Republike Srpske 13/02, 87/07 (ispravka), 50/10, 66/18")
        self.assertEqual(len(self.articles), 277 + 11)

    def test_squeeze_ignores_layout(self):
        self.assertEqual(rs_zoup.squeeze("Над зор над спро во ђе њем – „x“"), rs_zoup.squeeze("Надзор над спровођењем x"))
        # Letter for letter in the script: a transliteration is not the text (MH-407).
        self.assertNotEqual(rs_zoup.squeeze("Надзор над спровођењем"), rs_zoup.squeeze("Nadzor nad sprovođenjem"))
        self.assertTrue(rs_zoup.verify_insertions(
            [{"op": "insert_paragraph", "by": "50/10 čl. 32", "text": "Надзор над провођењем"}],
            {"50/10": "Над зор над спро во ђе њем"}))
        self.assertFalse(rs_zoup.verify_insertions(
            [{"op": "insert_paragraph", "by": "50/10 čl. 32", "text": "Надзор над спровођењем"}],
            {"50/10": "Над зор над спро во ђе њем"}))

    def test_no_latin_words_brought_in(self):
        problems = rs_zoup.verify_insertions(
            [{"op": "replace", "by": "66/18 čl. 10", "article": "čl. 206", "old": "у року од мјесец дана", "new": "u roku od 30 dana"},
             {"op": "insert_paragraph", "by": "66/18 čl. 1", "text": "Глава XVIII и члан 5."}], {})
        self.assertEqual(problems, ["66/18 čl. 10: Latin letters in 'u roku od 30 dana'"])

    def test_text_is_cyrillic(self):
        text = " ".join(p for a in self.articles for p in a["paragraphs"])
        self.assertIsNone(rs_zoup.LATIN_WORD.search(text))
        self.assertEqual(self.meta["title"], "Закон о општем управном поступку")


if __name__ == "__main__":
    unittest.main()
