"""Tests for validity.py (MH-358): fictional acts in a temporary directory, then the real corpus."""
import json
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import validity  # noqa: E402

FINAL = "Ova odluka stupa na snagu osmog dana od dana objavljivanja u „Službenim novinama“, a primjenjuje se od 30.06.2026. godine."
TOC = "act list (test)"


def bound(date, article="čl. 3", words=None, evidence="text", **extra):
    b = {"date": date, "evidence": evidence, "article": article, "words": words or FINAL}
    b.update(extra)
    return b


def good_validity():
    in_force = bound("2026-01-08", evidence="reckoned", rule="published_plus_8",
                     words="Ova odluka stupa na snagu osmog dana od dana objavljivanja")
    return {
        "in_force": in_force,
        "applies_from": bound("2026-06-30", words="a primjenjuje se od 30.06.2026. godine"),
        "ends": {"unrepealed": "act lists 2025–2026 read 2026-12-16"},
        "issue": "MH-358",
    }


class Fixture(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.folder = Path(self.tmp.name) / "fbih" / "odluka-test"
        self.folder.mkdir(parents=True)
        articles = [{"article": "čl. 1", "paragraphs": ["(1) Banka je dužna …"]},
                    {"article": "čl. 2", "paragraphs": ["Član 1. primjenjuje se …"]},
                    {"article": "čl. 3", "heading": "Stupanje na snagu", "paragraphs": [FINAL]}]
        (self.folder / "articles.jsonl").write_text(
            "".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
        amending = [{"act": "5/26", "article": "čl. 2",
                     "paragraphs": ["(1) Ova odluka stupa na snagu osmog dana od dana objave.",
                                    "(2) Član 1. ove odluke primjenjuje se od 31.12.2026. godine."]}]
        (self.folder / "amending_acts.jsonl").write_text(
            "".join(json.dumps(a, ensure_ascii=False) + "\n" for a in amending), encoding="utf8")

    def tearDown(self):
        self.tmp.cleanup()

    def check(self, v, published="2025-12-31"):
        meta = {"title": "Odluka", "validity": v}
        if published:
            meta["published"] = {"issue": "100/25", "date": published, "source": TOC}
        (self.folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False), encoding="utf8")
        return validity.check_act(validity.Act(self.folder))

    def test_good(self):
        problems, unknown, review = self.check(good_validity())
        self.assertEqual((problems, unknown, review), ([], [], []))

    def test_bad_calendar_day(self):
        v = good_validity()
        v["applies_from"]["date"] = "2026-02-30"
        self.assertIn("not a calendar day", " ".join(self.check(v)[0]))

    def test_reckoning(self):
        v = good_validity()
        v["in_force"]["date"] = "2026-01-07"   # publication day plus seven
        self.assertIn("plus eight", " ".join(self.check(v)[0]))

    def test_reckoning_needs_published(self):
        problems = self.check(good_validity(), published=None)[0]
        self.assertIn("no published date is known", " ".join(problems))

    def test_reckoning_needs_eighth_day_words(self):
        v = good_validity()
        v["in_force"]["words"] = "a primjenjuje se od 30.06.2026. godine"
        self.assertIn("do not say 'osmog dana", " ".join(self.check(v)[0]))

    def test_eighth_day_nakon(self):
        # 'osmog dana nakon objavljivanja' (state Zakon o ministarstvima 42/04, MH-479) is the same rule.
        self.assertTrue(validity.EIGHTH_DAY.search("Ovaj zakon stupa na snagu osmog dana nakon objavljivanja u …"))
        self.assertFalse(validity.EIGHTH_DAY.search("Ovaj zakon stupa na snagu osmog dana nakon potpisivanja"))

    def test_eighth_day_words_with_latin_twins(self):   # MH-484: 'Oвaj прaвилник ступa нa снaгу oсмoг дaнa …'
        self.assertTrue(validity.EIGHTH_DAY.search("ступa нa снaгу oсмoг дaнa oд дaнa oбjaвљивaњa".translate(
            validity.LATIN_TWINS)))
        self.assertIsNone(validity.EIGHTH_DAY.search("ступa нa снaгу oсмoг дaнa oд дaнa oбjaвљивaњa"))

    def test_words_must_occur(self):
        v = good_validity()
        v["applies_from"]["words"] = "a primjenjuje se od 01.07.2026. godine"
        self.assertIn("words not in čl. 3", " ".join(self.check(v)[0]))

    def test_words_in_other_article(self):
        v = good_validity()
        v["applies_from"]["article"] = "čl. 2"
        self.assertIn("words not in čl. 2", " ".join(self.check(v)[0]))

    def test_order(self):
        v = good_validity()
        v["ends"] = bound("2026-06-30", words="a primjenjuje se od 30.06.2026. godine")
        self.assertIn("not before its end", " ".join(self.check(v)[0]))
        v = good_validity()
        v["in_force"].update(date="2025-12-30", evidence="text")   # before publication (and not reckoned)
        self.assertIn("before published", " ".join(self.check(v)[0]))

    def repealing_act(self):
        later = Path(self.tmp.name) / "fbih" / "odluka-nova"
        later.mkdir()
        (later / "meta.json").write_text("{}", encoding="utf8")
        rows = [{"article": "čl. 9", "paragraphs": ["Danom stupanja na snagu ove odluke prestaje da važi Odluka 100/25."]},
                {"article": "čl. 10", "paragraphs": ["Ova odluka stupa na snagu osmog dana od dana objavljivanja."]}]
        (later / "articles.jsonl").write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows),
                                              encoding="utf8")

    def repealed(self, date="2026-09-09", words="prestaje da važi Odluka 100/25"):
        v = good_validity()
        v["ends"] = bound(date, article="čl. 10", evidence="reckoned", rule="published_plus_8",
                          words="Ova odluka stupa na snagu osmog dana od dana objavljivanja",
                          repealed_by={"act": "fbih/odluka-nova", "article": "čl. 9", "words": words,
                                       "published": {"issue": "70/26", "date": "2026-09-01", "source": TOC}})
        return v

    def test_repealed_by_later_act(self):   # MH-447
        self.repealing_act()
        self.assertEqual(self.check(self.repealed())[0], [])
        self.assertIn("not the publication day", " ".join(self.check(self.repealed(date="2026-09-08"))[0]))
        self.assertIn("words not in čl. 9", " ".join(self.check(self.repealed(words="prestaje Uredba"))[0]))
        v = self.repealed()
        del v["ends"]["repealed_by"]["published"]
        self.assertIn("'published' record", " ".join(self.check(v)[0]))

    def test_repealed_by_act_must_exist(self):
        self.assertIn("is not in corpus/", " ".join(self.check(self.repealed())[0]))

    def test_retroactive_is_review(self):
        v = good_validity()
        v["applies_from"] = bound("2025-06-30", words="a primjenjuje se od 30.06.2026. godine")
        v["applies_from"]["evidence"] = "gazette"
        v["applies_from"]["source"] = TOC
        problems, _, review = self.check(v)
        self.assertEqual(problems, [])
        self.assertEqual(len(review), 1)
        self.assertIn("retroactive", review[0])

    def test_unknown_needs_reason(self):
        v = good_validity()
        v["applies_from"] = {"unknown": "no day named"}
        self.assertIn("decided_by", " ".join(self.check(v)[0]))
        v["applies_from"]["decided_by"] = "the Agency"
        problems, unknown, _ = self.check(v)
        self.assertEqual(problems, [])
        self.assertEqual(len(unknown), 1)

    def test_from_in_force(self):
        v = good_validity()
        v["applies_from"] = dict(v["in_force"], rule="from_in_force")
        self.assertEqual(self.check(v)[0], [])
        v["applies_from"]["date"] = "2026-01-09"
        self.assertIn("from_in_force", " ".join(self.check(v)[0]))

    def amended(self, **over):
        v = good_validity()
        group = {"provisions": ["čl. 1 st. 1"], "by": "5/26",
                 "published": {"issue": "5/26", "date": "2026-01-20", "source": TOC},
                 "in_force": {"date": "2026-01-28", "evidence": "reckoned", "rule": "published_plus_8",
                              "article": "čl. 2", "words": "Ova odluka stupa na snagu osmog dana od dana objave."},
                 "applies_from": {"date": "2026-12-31", "evidence": "text", "article": "čl. 2",
                                  "words": "Član 1. ove odluke primjenjuje se od 31.12.2026. godine."}}
        group.update(over)
        v["provisions"] = [group]
        return v

    def test_amending_act(self):
        self.assertEqual(self.check(self.amended())[0], [])

    def test_amending_act_words_checked_there(self):
        v = self.amended(applies_from={"date": "2026-12-31", "evidence": "text", "article": "čl. 3",
                                       "words": "a primjenjuje se od 30.06.2026. godine"})
        self.assertIn("no article 'čl. 3' in amending_acts.jsonl", " ".join(self.check(v)[0]))

    def test_amending_act_must_be_recorded(self):
        self.assertIn("no entry in amending_acts.jsonl", " ".join(self.check(self.amended(by="6/26"))[0]))

    def enacted(self):   # MH-598: a consolidated text without its own final article
        v = good_validity()
        v["enacted_by"] = "100/25"
        v["in_force"] = bound("2026-01-08", article="čl. 9", evidence="reckoned", rule="published_plus_8",
                              words="Ova odluka stupa na snagu osmog dana od dana objave.")
        v["applies_from"] = bound("2026-01-08", article="čl. 9", evidence="reckoned", rule="from_in_force",
                                  words="Ova odluka stupa na snagu osmog dana od dana objave.")
        with (self.folder / "amending_acts.jsonl").open("a", encoding="utf8") as f:
            f.write(json.dumps({"act": "100/25", "role": "enactment", "article": "čl. 9",
                                "paragraphs": ["Ova odluka stupa na snagu osmog dana od dana objave."]},
                               ensure_ascii=False) + "\n")
        return v

    def test_enacted_by_reads_the_first_publication(self):
        self.assertEqual(self.check(self.enacted()), ([], [], []))

    def test_enacted_by_must_be_recorded_and_published(self):
        v = self.enacted()
        v["enacted_by"] = "7/26"
        problems = " ".join(self.check(v)[0])
        self.assertIn("enacted_by '7/26' has no entry", problems)
        self.assertIn("is not the published issue", problems)
        self.assertIn("no article 'čl. 9' in amending_acts.jsonl (7/26)", problems)

    def test_without_enacted_by_words_are_the_acts(self):
        v = self.enacted()
        del v["enacted_by"]
        self.assertIn("no article 'čl. 9' in articles.jsonl", " ".join(self.check(v)[0]))

    def test_provision_must_exist(self):
        self.assertIn("no article for 'čl. 9'", " ".join(self.check(self.amended(provisions=["čl. 9"]))[0]))

    def warnings(self, provisions, edits, paragraphs=("(1) Banka je dužna …", "(2) Banka može …")):
        rows = [json.loads(line) for line in (self.folder / "articles.jsonl").read_text(encoding="utf8").splitlines()]
        rows[0]["paragraphs"] = list(paragraphs)
        (self.folder / "articles.jsonl").write_text(
            "".join(json.dumps(a, ensure_ascii=False) + "\n" for a in rows), encoding="utf8")
        meta = {"title": "Odluka", "validity": self.amended(provisions=provisions),
                "published": {"issue": "100/25", "date": "2025-12-31", "source": TOC}}
        (self.folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False), encoding="utf8")
        act = validity.Act(self.folder)
        act.edits = edits
        found = []
        problems, _, _ = validity.check_act(act, found)
        self.assertEqual(problems, [])
        return found

    def test_whole_article_changed_in_part_warned(self):
        edit = {"op": "replace", "by": "5/26 čl. 1", "article": "čl. 1", "paragraph": 2, "old": "može", "new": "mora"}
        self.assertIn("5/26 edited only some paragraphs of čl. 1", " ".join(self.warnings(["čl. 1"], [edit])))
        self.assertEqual(self.warnings(["čl. 1 st. 2"], [edit]), [])
        insert = {"op": "insert_paragraph", "by": "5/26 čl. 1", "article": "čl. 1", "after": 2, "text": "(3) …"}
        self.assertEqual(len(self.warnings(["čl. 1"], [insert])), 1)

    def test_whole_article_kept_when_written_whole_or_single(self):
        whole = {"op": "replace_article", "by": "5/26 čl. 1", "article": "čl. 1", "paragraphs": ["(1) …", "(2) …"]}
        part = {"op": "replace", "by": "5/26 čl. 1", "article": "čl. 1", "paragraph": 1, "old": "dužna", "new": "obavezna"}
        self.assertEqual(self.warnings(["čl. 1"], [part, whole]), [])
        self.assertEqual(self.warnings(["čl. 1"], [part], paragraphs=("Banka je dužna …",)), [])
        other = {**part, "by": "6/26 čl. 1"}
        self.assertEqual(self.warnings(["čl. 1"], [other]), [])

    def test_required(self):
        (self.folder / "meta.json").write_text(json.dumps({"title": "Odluka"}), encoding="utf8")
        act = validity.Act(self.folder)
        problems, *_ = validity.run([self.folder], [act.name])
        self.assertIn("no validity (required", " ".join(problems))


class Corpus(unittest.TestCase):
    def test_corpus(self):
        warnings = []
        problems, _, _, checked = validity.run(validity.acts([]), validity.REQUIRED, warnings)
        self.assertEqual(problems, [])
        self.assertEqual(warnings, [])
        self.assertGreaterEqual(checked, len(validity.REQUIRED))

    def test_required_exist(self):
        for name in validity.REQUIRED:
            self.assertTrue((validity.CORPUS / name / "meta.json").exists(), name)


if __name__ == "__main__":
    unittest.main()
