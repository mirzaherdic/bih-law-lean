"""Tests for validity_lean.py (MH-368): fictional acts in a temporary directory, then the real corpus."""
import json
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import validity  # noqa: E402
import validity_lean  # noqa: E402
from test_validity import FINAL, TOC, good_validity  # noqa: E402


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

    def module(self, v, published="2025-12-31", **meta_extra):
        meta = {"title": "Odluka \"test\"", "jurisdiction": "fbih", "rank": "bylaw",
                "gazette": "Službene novine Federacije BiH 100/25", "validity": v}
        if published:
            meta["published"] = {"issue": "100/25", "date": published, "source": TOC}
        meta.update(meta_extra)
        (self.folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False), encoding="utf8")
        return validity_lean.act_module(validity.Act(self.folder), "fbih/odluka-test")

    def test_names_and_strings(self):
        self.assertEqual(validity_lean.module_name("fbih/odluka-o-velikim-izloženostima"),
                         "FbihOdlukaOVelikimIzlozenostima")
        self.assertEqual(len(validity_lean.module_name("rs/" + "dugo-" * 30)), 60)
        self.assertEqual(validity_lean.lean_str('a "b" \\ c\nd'), '"a \\"b\\" \\\\ c\\nd"')
        self.assertEqual(validity_lean.doc("x -/ y /- z"), "x - / y / - z")

    def test_known_dates(self):
        text = self.module(good_validity())
        self.assertIn("namespace BihLaw.Validity.Generated.FbihOdlukaTest", text)
        self.assertIn('act := "Odluka \\"test\\""', text)
        self.assertIn('.known (⟨2025, 12, 31⟩ : Date)\n      (.gazette "100/25" "act list (test)")', text)
        self.assertIn('inForce := .known (⟨2026, 1, 8⟩ : Date)\n      (.reckoned "published_plus_8', text)
        self.assertIn('(.text "čl. 3" "a primjenjuje se od 30.06.2026. godine")', text)
        self.assertIn('ends := .unrepealed\n      "act lists 2025–2026 read 2026-12-16"', text)
        for theorem in ("act_dates_valid", "act_inForce_reckoned", "act_wellFormed", "act_not_retroactive"):
            self.assertIn(f"theorem {theorem} ", text)
        self.assertNotIn("appliesFrom_reckoned", text)
        self.assertNotIn("group1", text)

    def test_from_in_force(self):
        v = good_validity()
        v["applies_from"] = dict(v["in_force"], rule="from_in_force")
        text = self.module(v)
        self.assertIn("theorem act_appliesFrom_reckoned (S : Type) :\n"
                      "    (act S).appliesFrom.date? = (act S).inForce.date? := rfl", text)

    def test_unknown(self):
        v = good_validity()
        v["applies_from"] = {"unknown": "no day named", "decided_by": "the Agency"}
        text = self.module(v)
        self.assertIn('appliesFrom := .unknown\n      { term := "dan početka primjene: Odluka \\"test\\"', text)
        self.assertIn('source := src "čl. 3"', text)
        self.assertIn('decidedBy := "the Agency",\n        why := "no day named" }', text)
        self.assertNotIn("act_appliesFrom", text)

    def test_unknown_published(self):
        v = good_validity()
        v["in_force"] = {"date": "2026-01-08", "evidence": "text", "article": "čl. 3",
                         "words": "Ova odluka stupa na snagu"}
        text = self.module(v, published=None)
        self.assertIn('published := .unknown\n      { term := "dan objavljivanja: ', text)

    def test_retroactive_follows_review(self):
        v = good_validity()
        v["applies_from"] = {"date": "2025-06-30", "evidence": "gazette", "issue": "100/25", "source": TOC}
        text = self.module(v)
        self.assertIn("theorem act_retroactive (S : Type) : (act S).retroactive = true := rfl", text)
        self.assertNotIn("act_not_retroactive", text)

    def test_group(self):
        v = good_validity()
        v["provisions"] = [{"provisions": ["čl. 1 st. 1"], "by": "5/26",
                            "published": {"issue": "5/26", "date": "2026-01-20", "source": TOC},
                            "in_force": {"date": "2026-01-28", "evidence": "reckoned", "rule": "published_plus_8",
                                         "article": "čl. 2", "words": "Ova odluka stupa na snagu osmog dana od dana objave."},
                            "applies_from": {"date": "2026-12-31", "evidence": "text", "article": "čl. 2",
                                             "words": "Član 1. ove odluke primjenjuje se od 31.12.2026. godine."}}]
        text = self.module(v)
        self.assertIn('def group1Provisions : List String :=\n  ["čl. 1 st. 1"]', text)
        self.assertIn('def group1By : String := "5/26"', text)
        self.assertIn('(.text "čl. 2 of 5/26" "Član 1. ove odluke primjenjuje se od 31.12.2026. godine.")', text)
        self.assertIn('.known (⟨2026, 1, 20⟩ : Date)\n      (.gazette "5/26"', text)
        group = text[text.index("def group1 "):]
        self.assertIn("ends := .unrepealed", group)   # the act's end
        for theorem in ("group1_dates_valid", "group1_inForce_reckoned", "group1_wellFormed", "group1_not_retroactive"):
            self.assertIn(f"theorem {theorem} ", text)
        self.assertIn("and 1 provision group(s)", text)

    def test_canton_and_enacted_by(self):   # MH-598
        v = good_validity()
        v["enacted_by"] = "100/25"
        words = "Ova odluka stupa na snagu osmog dana od dana objave."
        v["in_force"] = {"date": "2026-01-08", "evidence": "reckoned", "rule": "published_plus_8", "article": "čl. 9",
                         "words": words}
        v["applies_from"] = {"date": "2026-01-08", "evidence": "reckoned", "rule": "from_in_force", "article": "čl. 9",
                             "words": words}
        with (self.folder / "amending_acts.jsonl").open("a", encoding="utf8") as f:
            f.write(json.dumps({"act": "100/25", "article": "čl. 9", "paragraphs": [words]}, ensure_ascii=False) + "\n")
        text = self.module(v, jurisdiction="canton-unsko-sanski", rank="law")
        self.assertIn('jurisdiction := .canton "Unsko-sanski"', text)
        self.assertIn('"čl. 9 of 100/25"', text)

    def test_refuses_on_problems(self):
        v = good_validity()
        v["applies_from"]["words"] = "words not in the article"
        with self.assertRaises(validity_lean.GenerationError):
            self.module(v)

    def test_refuses_unknown_rank(self):
        with self.assertRaises(validity_lean.GenerationError):
            self.module(good_validity(), rank="treaty")


class Corpus(unittest.TestCase):
    def test_generated_files_are_current(self):
        files = validity_lean.render()
        dated = [m for m in validity.CORPUS.glob("*/*/meta.json") if "validity" in json.loads(m.read_text(encoding="utf8"))]
        self.assertEqual(len(files) - 1, len(dated))   # the required acts, and others that carry dates (MH-447)
        self.assertGreaterEqual(len(dated), len(validity.REQUIRED))
        self.assertEqual(validity_lean.stale(files), [], "run python3 scripts/corpus/validity_lean.py")


if __name__ == "__main__":
    unittest.main()
