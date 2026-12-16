"""Tests of the amendment regression lint (scripts/lint/amendment.py, MH-353) on the fictional act in
fixtures/amendment: an amendment that leaves stale references, the same amendment corrected, an instruction that
misses its target, and undoing edits (amend.invert)."""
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


def report(edits: str | list, tmp: Path | None = None) -> dict:
    if isinstance(edits, list):
        path = tmp / "edits.json"
        path.write_text(json.dumps(edits, ensure_ascii=False), encoding="utf8")
        edits = str(path)
    args = amendment.argparse.Namespace(act=None, base=str(FIX / "articles.jsonl"), meta=str(FIX / "meta.json"),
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
