"""Tests of the amendment regression lint (scripts/lint/amendment.py, MH-353, MH-365) on the fictional acts in
fixtures/amendment: an amendment that leaves stale references, the same amendment corrected, an instruction that
misses its target, undoing edits (amend.invert), and points, indents and renumbering clauses (articles-items.jsonl)."""
import copy
import io
import json
import sys
import unittest
from contextlib import redirect_stdout
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent / "corpus"))
import amend  # noqa: E402
import amendment  # noqa: E402

FIX = HERE / "fixtures" / "amendment"


def report(edits: str | list, tmp: Path | None = None, base: str = "articles.jsonl") -> dict:
    if isinstance(edits, list):
        path = tmp / "edits.json"
        path.write_text(json.dumps(edits, ensure_ascii=False), encoding="utf8")
        edits = str(path)
    args = amendment.argparse.Namespace(act=None, base=str(FIX / base), meta=str(FIX / "meta.json"),
                                        edits=edits, rel="fixture/zakon-o-probnoj-dozvoli", pilot=None, json=None)
    return amendment.run(args, [])[1]


def ids(items: list[dict]) -> list[tuple]:
    return sorted((d["category"], d["article"], d["target"]) for d in items)


class Regression(unittest.TestCase):
    def test_stale_references(self):
        data = report(str(FIX / "edits-stale.json"))
        self.assertEqual(ids(data["new"]), [("broken_internal_ref", "čl. 7", "čl. 6 st. 2"),
                                            ("ref_to_deleted", "čl. 5", "čl. 4"),
                                            ("shifted_ref", "čl. 3", "čl. 2 st. 3")])
        self.assertTrue(all(d["kind"] == "stale" for d in data["new"]))
        shifted = next(d for d in data["new"] if d["category"] == "shifted_ref")
        self.assertEqual(shifted["now"], 4)
        self.assertEqual(shifted["caused_by"], ["Nacrt čl. 1 insert_paragraph čl. 2"])
        self.assertEqual(ids(data["persisting"]), [("broken_internal_ref", "čl. 1", "čl. 12")])
        self.assertEqual(data["resolved"], [])

    def test_corrected_amendment(self):
        data = report(str(FIX / "edits-fixed.json"))
        self.assertEqual(data["new"], [])
        self.assertEqual(ids(data["persisting"]), [("broken_internal_ref", "čl. 1", "čl. 12")])

    def test_resolved(self):
        import tempfile
        with tempfile.TemporaryDirectory() as tmp:
            data = report([{"op": "replace", "by": "Nacrt čl. 1", "article": "čl. 1", "old": "člana 12.",
                            "new": "člana 6."}], Path(tmp))
        self.assertEqual(data["new"], [])
        self.assertEqual(ids(data["resolved"]), [("broken_internal_ref", "čl. 1", "čl. 12")])
        self.assertEqual(data["resolved"][0]["caused_by"], ["Nacrt čl. 1 replace čl. 1"])

    def test_instruction_misses_target(self):
        import tempfile
        with tempfile.TemporaryDirectory() as tmp:
            for edit, why in [({"op": "delete_paragraph", "by": "Nacrt čl. 1", "article": "čl. 9", "paragraph": 1},
                               "no article 'čl. 9'"),
                              ({"op": "delete_paragraph", "by": "Nacrt čl. 1", "article": "čl. 6", "paragraph": 3},
                               "čl. 6 has 2 paragraphs, not 3"),
                              ({"op": "replace", "by": "Nacrt čl. 1", "article": "čl. 3", "old": "stav 5.", "new": "x"},
                               "found 0 times")]:
                with self.assertRaises(SystemExit) as e:
                    report([edit], Path(tmp))
                self.assertIn("misses its target", str(e.exception))
                self.assertIn(why, str(e.exception))


class Items(unittest.TestCase):
    """Points, indents and renumbering clauses (MH-365): čl. 1 st. 1 lists points a) to c), st. 2 two indents; čl. 2
    cites "stav 1. tačka c)", čl. 3 "stav 2. alineja 2.", čl. 5 "člana 4. stav 3."."""

    def items(self, name: str) -> dict:
        return report(str(FIX / name), base="articles-items.jsonl")

    def test_stale(self):
        data = self.items("edits-items-stale.json")
        self.assertEqual(ids(data["new"]), [("shifted_ref", "čl. 2", "čl. 1 st. 1 tač. c"),
                                            ("shifted_ref", "čl. 3", "čl. 1 st. 2 al. 2"),
                                            ("shifted_ref", "čl. 5", "čl. 4 st. 3")])
        self.assertEqual({d["target"]: d["now"] for d in data["new"]},
                         {"čl. 1 st. 1 tač. c": "d", "čl. 1 st. 2 al. 2": "3", "čl. 4 st. 3": 4})
        self.assertTrue(all(d["kind"] == "stale" for d in data["new"]))
        point, para = data["renumbering"]
        self.assertTrue(point["agrees"])
        self.assertEqual(point["computed"], {"b": "c", "c": "d"})
        self.assertFalse(para["agrees"])   # the clause says st. 4 and 5; the text is at st. 3 and 4
        self.assertEqual(para["computed"], {"2": "3", "3": "4"})
        self.assertIn("2 → 4: the text of 2 before is 3 after, not 4", para["problems"])
        # the indents moved, and no clause says so
        self.assertEqual(data["unstated_shifts"], [{"article": "čl. 1", "unit": "indent", "paragraph": 2,
                                                    "from": ["1", "2"], "to": ["2", "3"]}])

    def test_fixed(self):
        data = self.items("edits-items-fixed.json")
        self.assertEqual(data["new"], [])
        self.assertEqual(len(data["renumbering"]), 3)
        self.assertTrue(all(c["agrees"] for c in data["renumbering"]))
        self.assertEqual(data["unstated_shifts"], [])

    def test_closing_punctuation(self):
        # appending a point turns the last point's "." into ";": the point is still the same text
        lead, kind, texts = amendment.item_texts("1. Zahtjev sadrži:\na) ime;\nb) adresu; i\nc) predmet.")
        self.assertEqual((lead, kind), ("Zahtjev sadrži:", "letter"))
        self.assertEqual(texts, {"a": "ime", "b": "adresu", "c": "predmet"})
        self.assertEqual(amendment.item_texts("Bez liste.")[1], None)

    def test_clause_cannot_be_checked(self):
        import tempfile
        with tempfile.TemporaryDirectory() as tmp:
            data = report([{"op": "replace", "by": "Nacrt čl. 1", "article": "čl. 1", "paragraph": 1,
                            "old": "c) predmet zahtjeva.", "new": "c) predmet i razlog zahtjeva.",
                            "renumber": {"unit": "point", "paragraph": 1, "from": ["c"], "to": ["d"]}}],
                          Path(tmp), base="articles-items.jsonl")
        (note,) = data["renumbering"]
        self.assertFalse(note["agrees"])
        self.assertIn("cannot be checked", note["problems"][0])

    def test_malformed_note(self):
        import tempfile
        with tempfile.TemporaryDirectory() as tmp:
            with self.assertRaisesRegex(SystemExit, "renumber note needs"):
                report([{"op": "replace", "by": "Nacrt čl. 1", "article": "čl. 4", "old": "30 dana", "new": "20 dana",
                         "renumber": {"unit": "stav", "from": [2], "to": [3]}}], Path(tmp), base="articles-items.jsonl")

    def test_clause_in_words_only_is_passed_over(self):
        import tempfile
        with tempfile.TemporaryDirectory() as tmp:
            data = report([{"op": "replace", "by": "Nacrt čl. 1", "article": "čl. 4", "old": "30 dana", "new": "20 dana",
                            "renumber": "Dosadašnji stav 2. postaje stav 3."}], Path(tmp), base="articles-items.jsonl")
        self.assertEqual(data["renumbering"], [])


class Invert(unittest.TestCase):
    def base(self) -> list[dict]:
        return amendment.read_jsonl(FIX / "articles.jsonl")

    def test_round_trip(self):
        edits = [{"op": "insert_paragraph", "by": "a", "article": "čl. 2", "after": 1, "text": "Novi stav."},
                 {"op": "replace", "by": "b", "article": "čl. 3", "old": "30 dana", "new": "60 dana"},
                 {"op": "insert_article", "by": "c", "after": "čl. 5",
                  "article": {"article": "čl. 5a", "heading": "Novi član", "paragraphs": ["Tekst."]}}]
        after = self.base()
        amend.apply(after, edits)
        before = copy.deepcopy(after)
        amend.invert(before, edits)
        self.assertEqual(before, self.base())

    def test_not_invertible(self):
        after = self.base()
        edits = json.loads((FIX / "edits-stale.json").read_text(encoding="utf8"))
        amend.apply(after, edits)
        with self.assertRaisesRegex(amend.EditError, "cannot be undone"):
            amend.invert(after, edits)

    def test_ambiguous_replace(self):
        # the new text was in the act before the edit: undoing it would change both places
        after = self.base()
        edits = [{"op": "replace", "by": "a", "article": "čl. 4", "old": "najviše za 15 dana", "new": "15 dana"}]
        amend.apply(after, edits)
        with self.assertRaisesRegex(amend.EditError, "found 2 times"):
            amend.invert(after, [{**edits[0], "article": "*", "count": 1}])

    def test_meta_before(self):
        # 'repealed' records the text after: before it the article has text, or is not there yet
        before = [{"article": "čl. 1", "paragraphs": ["Tekst."]}, {"article": "čl. 2", "paragraphs": []}]
        meta = {"title": "x", "repealed": {"čl. 1": {"footnote": "a"}, "čl. 2": {"footnote": "b"}, "čl. 2a": {"footnote": "c"}}}
        self.assertEqual(amendment.meta_before(meta, before)["repealed"], {"čl. 2": {"footnote": "b"}})
        self.assertEqual(len(meta["repealed"]), 3)


class Cli(unittest.TestCase):
    def test_text_report(self):
        out = io.StringIO()
        args = amendment.argparse.Namespace(act=None, base=str(FIX / "articles.jsonl"), meta=str(FIX / "meta.json"),
                                            edits=str(FIX / "edits-stale.json"), rel=None, pilot=None, json=None)
        with redirect_stdout(out):
            text, _ = amendment.run(args, [])
        self.assertIn("new 3 (stale 3), persisting 1, resolved 0", text)
        self.assertIn("amendment in force: unknown (open; nothing assumed)", text)


if __name__ == "__main__":
    unittest.main()
