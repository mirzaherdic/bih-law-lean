"""Tests for coverage.py (MH-345), and the validity of every coverage.jsonl in corpus/."""
import io
import json
import shutil
import tempfile
import unittest
from contextlib import redirect_stdout
from pathlib import Path

import coverage

ARTICLES = [
    # a norm on st. 1 only: st. 2 was never read
    {"article": "čl. 1", "paragraphs": ["(1) Žalba se izjavljuje u roku od 15 dana od dana dostave rješenja.",
                                        "(2) Žalba se predaje prvostepenom organu koji je donio rješenje."]},
    # a list: one norm quotes every item, another quotes the lead-in only
    {"article": "čl. 2", "paragraphs": ["(1) Zahtjev sadrži:\na) ime i prezime podnosioca zahtjeva;\nb) adresu stanovanja podnosioca;\n"
                                        "c) potpis podnosioca zahtjeva.",
                                        "(2) Rješenje sadrži sljedeće podatke:\na) naziv organa koji ga donosi;\n"
                                        "b) dispozitiv rješenja o stvari;\nc) pouku o pravnom lijeku."]},
    # an article-level norm that quotes only the first paragraph
    {"article": "čl. 3", "paragraphs": ["Organ odlučuje u roku od 30 dana od prijema zahtjeva.",
                                        "Stranka se obavještava pismenim putem o svakoj radnji."]},
    {"article": "čl. 4", "paragraphs": ["(brisano)"]},
    # a printed duplicate paragraph number, and an unnumbered paragraph among numbered ones
    {"article": "čl. 5", "paragraphs": ["(1) Prvi stav ovog člana uređuje rokove.", "(2) Drugi stav uređuje troškove postupka.",
                                        "(2) Ponovljeni broj stava uređuje dostavu.", "Nenumerisani tekst uređuje izuzetke."]},
    # items printed in Cyrillic letters have no tač. form
    {"article": "čl. 6", "paragraphs": ["Орган води евиденцију о:\nа) поднесеним захтјевима странака;\nб) донесеним рјешењима органа."]},
    # the same article number printed twice
    {"article": "čl. 7", "paragraphs": ["Prvi član sa ovim brojem stupa na snagu odmah."]},
    {"article": "čl. 7", "paragraphs": ["Drugi član sa ovim brojem stupa na snagu kasnije."]},
    {"article": "preambula", "paragraphs": ["Na osnovu člana 1. Ustava donosi se ovaj zakon."]},
]


def norm(article: str, nid: str, quote: str) -> dict:
    return {"id": f"test/probni-zakon#{nid}", "article": article, "modality": "obligation", "addressee": "party",
            "action": "act", "conditions": [], "values": {}, "refs": [], "quote": quote}


NORMS = [
    norm("čl. 1 st. 1", "cl-1-1", "Žalba se izjavljuje u roku od 15 dana"),
    norm("čl. 2 st. 1", "cl-2-1", "Zahtjev sadrži: a) ime i prezime podnosioca zahtjeva; b) adresu stanovanja podnosioca; "
                                  "c) potpis podnosioca zahtjeva."),
    norm("čl. 2 st. 2", "cl-2-2", "Rješenje sadrži sljedeće podatke:"),
    norm("čl. 3", "cl-3", "Organ odlučuje u roku od 30 dana"),
    norm("čl. 5 st. 1", "cl-5-1", "Prvi stav ovog člana uređuje rokove."),
    norm("čl. 6", "cl-6", "Орган води евиденцију"),
    norm("čl. 7", "cl-7", "Drugi član sa ovim brojem stupa na snagu kasnije."),
]


class ActDir(unittest.TestCase):
    """A temporary act in corpus/, with the fixture's articles and norms."""

    def setUp(self):
        self.tmp = Path(tempfile.mkdtemp(dir=coverage.CORPUS))
        self.act = self.tmp / "probni-zakon"
        self.act.mkdir()
        self.addCleanup(shutil.rmtree, self.tmp)
        self.write("articles.jsonl", ARTICLES)
        self.write("norms.jsonl", NORMS)
        (self.act / "meta.json").write_text("{}")

    def write(self, name: str, rows: list[dict]) -> None:
        (self.act / name).write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows), encoding="utf8")

    def units(self, act=None) -> dict:
        act = act or coverage.load(self.act)
        return {u.key: u for en in act.entries for u in en.units}


class Fixture(ActDir):
    def test_keys(self):
        # a one-paragraph article's paragraph carries the article's key
        self.assertEqual(list(self.units()), [
            "čl. 1", "čl. 1 st. 1", "čl. 1 st. 2", "čl. 2", "čl. 2 st. 1", "čl. 2 st. 1 tač. a", "čl. 2 st. 1 tač. b",
            "čl. 2 st. 1 tač. c", "čl. 2 st. 2", "čl. 2 st. 2 tač. a", "čl. 2 st. 2 tač. b", "čl. 2 st. 2 tač. c", "čl. 3",
            "čl. 3 st. 1", "čl. 3 st. 2", "čl. 4", "čl. 5", "čl. 5 st. 1", "čl. 5 st. 2", "čl. 5 ¶3", "čl. 5 ¶4", "čl. 6",
            "čl. 7", "čl. 7@2"])
        units = self.units()
        self.assertIn("čl. 7@2", units)
        self.assertIn("čl. 5 ¶3", units)
        self.assertIn("repeats the printed number (2)", units["čl. 5 ¶3"].note)
        self.assertIn("unnumbered paragraph", units["čl. 5 ¶4"].note)
        self.assertNotIn("čl. 6 tač. a", units)   # Cyrillic item letters: no tač. form
        self.assertNotIn("preambula", " ".join(units))

    def test_missing_second_paragraph_is_unread(self):
        units = self.units()
        self.assertEqual(units["čl. 1 st. 1"].cls, "linked")
        self.assertEqual(units["čl. 1 st. 2"].cls, "unread")

    def test_one_norm_quoting_every_item_links_them(self):
        units = self.units()
        for t in "abc":
            self.assertEqual(units[f"čl. 2 st. 1 tač. {t}"].cls, "linked")
            self.assertEqual(units[f"čl. 2 st. 2 tač. {t}"].cls, "ambiguous")   # the norm quotes the lead-in only
            self.assertTrue(units[f"čl. 2 st. 2 tač. {t}"].why.startswith("parent only"))

    def test_article_norm_is_not_coverage_of_other_paragraphs(self):
        units = self.units()
        self.assertEqual(units["čl. 3 st. 1"].cls, "linked")      # its quote is there
        self.assertEqual(units["čl. 3 st. 2"].cls, "ambiguous")   # never "linked" by the article-level norm

    def test_deleted_and_duplicates(self):
        act = coverage.load(self.act)
        units = self.units(act)
        self.assertTrue(units["čl. 4"].deleted)
        self.assertEqual(units["čl. 5 ¶3"].cls, "unread")
        self.assertEqual(units["čl. 7"].cls, "unread")       # the norm's quote is in the second čl. 7
        self.assertEqual(units["čl. 7@2"].cls, "linked")
        self.assertEqual(act.no_id, 1)
        self.assertEqual(units["čl. 6"].cls, "ambiguous")    # two Cyrillic items, one norm
        self.assertIn("2 list items with no tač. form", units["čl. 6"].why)

    def test_review_records(self):
        self.write("coverage.jsonl", [
            {"provision": "čl. 2 st. 2", "status": "covered", "norms": ["test/probni-zakon#cl-2-2"], "note": "action lists a) to c)",
             "issue": "MH-345"},
            {"provision": "čl. 1 st. 2", "status": "no_norm", "note": "read: restates st. 1", "issue": "MH-345"},
            {"provision": "čl. 6", "status": "covered", "norms": ["test/probni-zakon#cl-6"], "note": "both items", "issue": "MH-345"},
        ])
        act = coverage.load(self.act)
        self.assertEqual(act.problems, [])
        units = self.units(act)
        self.assertEqual(units["čl. 2 st. 2 tač. b"].cls, "reviewed")
        self.assertEqual(units["čl. 1 st. 2"].cls, "reviewed")
        self.assertEqual(units["čl. 6"].cls, "linked")

    def test_invalid_records(self):
        self.write("coverage.jsonl", [
            {"provision": "čl. 9", "status": "no_norm", "note": "x", "issue": "MH-345"},
            {"provision": "čl. 1 st. 1", "status": "no_norm", "note": "x", "issue": "MH-345"},
            {"provision": "čl. 1 st. 2", "status": "covered", "norms": ["test/probni-zakon#cl-3"], "note": "x", "issue": "MH-345"},
            {"provision": "čl. 3 st. 2", "status": "covered", "norms": ["test/probni-zakon#cl-99"], "note": "x", "issue": "MH-345"},
            {"provision": "čl. 4", "status": "no_norm", "note": "x", "issue": "MH-345"},
            {"provision": "čl. 2 st. 2", "status": "maybe", "note": "", "issue": "345"},
        ])
        act = coverage.load(self.act)
        text = "\n".join(act.problems)
        for needle in ["names no provision unit", "has linked norms", "is not on the article of čl. 1 st. 2",
                       "cl-99 is not in norms.jsonl", "čl. 4 is deleted", "status must be one of", "note must be",
                       "issue must read"]:
            self.assertIn(needle, text)
        self.assertEqual(act.records, [])
        with redirect_stdout(io.StringIO()):
            self.assertEqual(coverage.main(["--check", str(self.act)]), 1)

    def test_partial_act(self):
        (self.act / "meta.json").write_text(json.dumps({"norms_partial": "only some provisions"}))
        units = self.units()
        self.assertEqual(units["čl. 1 st. 2"].cls, "unread")
        self.assertIn("norms_partial", units["čl. 1 st. 2"].why)

    def test_report_is_deterministic_and_never_fails(self):
        outs = []
        for _ in range(2):
            buf = io.StringIO()
            with redirect_stdout(buf):
                self.assertEqual(coverage.main([str(self.act)]), 0)
            outs.append(buf.getvalue())
        self.assertEqual(outs[0], outs[1])
        self.assertIn("`čl. 1 st. 2`: no norm on it or around it", outs[0])
        buf = io.StringIO()
        with redirect_stdout(buf):
            coverage.main(["--json", str(self.act)])
        self.assertEqual(json.loads(buf.getvalue())[0]["paragraphs"]["unread"], 5)   # čl. 1 st. 2, čl. 5 st. 2, ¶3, ¶4, čl. 7


class Quirks(ActDir):
    """MH-360: report quirks found in the MH-356 remediation."""

    def setUp(self):
        super().setUp()
        self.write("articles.jsonl", [
            # a line break of the source before a bracketed number inside a sentence (Brčko ZUP čl. 203 st. 2)
            {"article": "čl. 1", "paragraphs": [
                "(1) Organ je dužan da donese rješenje najkasnije u roku od trideset\n(30) dana od dana prijema zahtjeva.",
                "(2) Zahtjev sadrži\n(1) ime i prezime podnosioca zahtjeva;\n(2) adresu stanovanja podnosioca zahtjeva."]},
            # items printed with no space after the number (FBiH Zakon o radu čl. 171 st. 1)
            {"article": "čl. 2", "paragraphs": [
                "(1) Novčanom kaznom kaznit će se poslodavac ako:\n1. ne isplati plaću u roku;\n2.uskrati radniku godišnji odmor;\n"
                "3. ne vodi evidenciju o radnicima."]},
        ])
        self.write("norms.jsonl", [
            norm("čl. 1 st. 1", "cl-1-1", "Organ je dužan da donese rješenje najkasnije u roku od trideset (30) dana"),
            norm("čl. 1 st. 2", "cl-1-2", "Zahtjev sadrži"),
            norm("čl. 2 st. 1", "cl-2-1", "Novčanom kaznom kaznit će se poslodavac ako:"),
        ])

    def test_bracketed_number_after_line_break_is_no_item(self):
        units = self.units()
        st1 = units["čl. 1 st. 1"]
        self.assertEqual((st1.cls, st1.note, st1.unaddressed_items, st1.children), ("linked", "", 0, []))
        # a "(1)" after a lead-in with no colon still starts a list
        self.assertIn("čl. 1 st. 2 tač. 1", units)
        self.assertIn("čl. 1 st. 2 tač. 2", units)

    def test_unspaced_number_label_is_an_item(self):
        st1 = self.units()["čl. 2 st. 1"]
        self.assertEqual(st1.unaddressed_items, 3)
        self.assertEqual(st1.cls, "ambiguous")
        self.assertIn("3 list items with no tač. form, 1 norm(s) linked", st1.why)

    def test_linked_wins_over_reviewed(self):
        self.write("coverage.jsonl", [
            {"provision": "čl. 2 st. 1", "status": "covered", "norms": ["test/probni-zakon#cl-2-1"], "note": "all three items",
             "issue": "MH-360"},
            {"provision": "čl. 1 st. 1", "status": "covered", "norms": ["test/probni-zakon#cl-1-1"], "note": "one sentence",
             "issue": "MH-360"},
        ])
        act = coverage.load(self.act)
        self.assertEqual(act.problems, [])
        units = self.units(act)
        # the record settles the list with no tač. form, but the paragraph counts as linked, not reviewed
        self.assertEqual(units["čl. 2 st. 1"].cls, "linked")
        self.assertEqual(units["čl. 1 st. 1"].cls, "linked")
        self.assertEqual(act.metrics()["paragraphs"]["reviewed"], 0)


class Corpus(unittest.TestCase):
    def test_review_records_are_valid(self):
        with redirect_stdout(io.StringIO()) as out:
            code = coverage.main(["--check"])
        self.assertEqual(code, 0, out.getvalue())

    def test_dropped_paragraph_norms_are_found(self):
        """Pilot (MH-345): the labour law of the BiH institutions with the norms of one second paragraph removed."""
        src = coverage.CORPUS / "state" / "zakon-o-radu-u-institucijama-bosne-i-hercegovine"
        if not src.exists():
            self.skipTest("pilot act not in corpus")
        tmp = Path(tempfile.mkdtemp(dir=coverage.CORPUS))
        self.addCleanup(shutil.rmtree, tmp)
        act = tmp / src.name
        act.mkdir()
        for name in ("articles.jsonl", "meta.json"):
            shutil.copy(src / name, act / name)
        before = coverage.load(src)
        target = next(u for en in before.entries for u in en.units
                      if u.key.endswith(" st. 2") and u.cls == "linked" and u.direct and not u.children)
        lines = [ln for ln in (src / "norms.jsonl").read_text(encoding="utf8").splitlines()
                 if json.loads(ln)["id"] not in target.norms]
        (act / "norms.jsonl").write_text("\n".join(lines) + "\n", encoding="utf8")
        after = {u.key: u for en in coverage.load(act).entries for u in en.units}
        self.assertEqual(after[target.key].cls, "unread")


if __name__ == "__main__":
    unittest.main()
