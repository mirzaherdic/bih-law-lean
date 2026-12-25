"""Regression fixture of the maintenance delta (scripts/maintenance/delta.py, MH-510).

fixtures/ holds a fictional act, Zakon o probnom registru (1/25), before and after two fictional amending acts:
2/26 (known dates: published 10. 2., in force 18. 2., applied from 1. 3. 2026) changes čl. 1 (resolving its reference
to a čl. 12 that does not exist), inserts čl. 2 st. 2 with a renumbering clause (čl. 3's unedited reference to
"stav 2." now names another paragraph) and deletes čl. 4 st. 2 (čl. 5's unedited reference to it breaks); 3/26 (dates
unknown, recorded as such) replaces čl. 6. A fictional bylaw, Pravilnik o probnom registru, stops applying on
1. 3. 2026. Five fictional findings: a renumbered citation with an overlapping window, a deleted provision, an unknown
date, a handover with no common day, and a negative control the amendment does not touch."""
import copy
import json
import shutil
import sys
import tempfile
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import delta  # noqa: E402

FIX = HERE / "fixtures"
ACT = "fixture/zakon-o-probnom-registru"
LEAN = delta.LEAN_DIR / "Fixture.lean"


def build(after: Path = FIX / "after", before: Path = FIX / "before") -> dict:
    return delta.build("MH-510", [ACT], delta.Tree(before), after, [], "fixture")


def act(report: dict) -> dict:
    return report["acts"][0]


def finding(report: dict, fid: str) -> dict | None:
    return next((f for f in act(report)["findings"] if f["id"] == fid), None)


class Fixture(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.report = build()
        cls.d = act(cls.report)

    def test_case_number_is_no_gazette_number(self):
        text = "Službene novine Federacije BiH 37/12, 80/14, 96/16 (presuda Ustavnog suda FBiH U-8/16)"
        self.assertEqual(delta.GAZETTE_NO.findall(text), ["37/12", "80/14", "96/16"])

    def test_edits_validated(self):
        self.assertEqual(self.d["mode"], "validated")
        self.assertEqual(self.d["amending_acts"], ["2/26", "3/26"])
        self.assertEqual(self.d["edits"], 4)

    def test_affected_provisions(self):
        got = [(u["provision"], u["effect"], u["by"]) for u in self.d["affected"]]
        self.assertEqual(got, [("čl. 1", "changed", "2/26"), ("čl. 2 st. 2", "inserted", "2/26"),
                               ("čl. 4 st. 2", "deleted", "2/26"), ("čl. 6", "replaced", "3/26")])

    def test_amendment_resolves_and_introduces_defects(self):
        lint = self.d["lint"]
        self.assertEqual(sorted((x["category"], x["article"], x["target"], x["kind"]) for x in lint["new"]),
                         [("broken_internal_ref", "čl. 5", "čl. 4 st. 2", "stale"),
                          ("shifted_ref", "čl. 3", "čl. 2 st. 2", "stale")])
        self.assertEqual([(x["category"], x["article"], x["target"]) for x in lint["resolved"]],
                         [("broken_internal_ref", "čl. 1", "čl. 12")])
        self.assertEqual([c["agrees"] for c in lint["renumbering"]], [True])

    def test_dates_recorded_and_unknown_kept(self):
        v = self.d["validity"]
        self.assertEqual(v["problems"], [])
        self.assertEqual(v["groups"]["2/26"]["dates"],
                         {"published": "2026-02-10", "in_force": "2026-02-18", "applies_from": "2026-03-01"})
        self.assertEqual(v["groups"]["2/26"]["missing"], [])
        self.assertEqual(v["groups"]["3/26"]["dates"],
                         {"published": "unknown", "in_force": "unknown", "applies_from": "unknown"})
        self.assertEqual(len(v["unknown"]), 3)
        self.assertEqual(self.report["totals"]["open_records"], 0)

    def test_overlap_after_renumbering(self):
        f = finding(self.report, "FIX-0001")
        self.assertEqual(f["citations"][0]["now"], "čl. 2 st. 3")
        self.assertEqual(f["windows"], "overlap")
        self.assertEqual(f["pairs"][0]["from"], "2026-03-01")

    def test_citation_of_a_point_without_a_paragraph(self):
        """'čl. 2 tač. c' and 'čl. 2 tač. 1' name no paragraph: no paragraph shift applies (MH-238)."""
        for cited in ("čl. 2 tač. c", "čl. 2 tač. 1"):
            self.assertEqual(delta.map_citation(cited, {("čl. 2", 1): 2}, [], []), (cited, None))
        self.assertEqual(delta.map_citation("čl. 2 st. 1", {("čl. 2", 1): 2}, [], [])[0], "čl. 2 st. 2")

    def test_deleted_provision(self):
        f = finding(self.report, "FIX-0002")
        self.assertIn("čl. 4 st. 2 deleted by 2/26", f["citations"][1]["affected_by"])
        self.assertIn("resolved by", f["action"])
        known = f["pairs"][0]["known"][0]
        self.assertEqual(known["right"]["stop"], "2026-03-01")   # the deleted wording ends when 2/26 applies

    def test_unknown_date_is_not_inferred(self):
        f = finding(self.report, "FIX-0003")
        self.assertEqual(f["windows"], "unknown")
        self.assertEqual(f["pairs"][0]["known"], [])
        self.assertTrue(any("3/26" in u for u in f["pairs"][0]["unknown"]))
        self.assertIn("certified on the wording before", f["action"])

    def test_handover_no_common_day(self):
        f = finding(self.report, "FIX-0004")
        self.assertEqual(f["windows"], "no common day")
        self.assertIn("not_genuine_of_endsBefore", f["action"])

    def test_untouched_finding_not_listed(self):
        self.assertIsNone(finding(self.report, "FIX-0005"))

    def test_ledger_rechecks_only_affected(self):
        got = {(e["technique"], e["verdict"]) for e in self.d["ledger"]}
        self.assertEqual(got, {("semantic", "recheck"), ("definition_defect", "recheck"),
                               ("threshold_grid", "untouched")})

    def test_lean_module_current(self):
        self.assertEqual(LEAN.read_text(encoding="utf8"), delta.lean_module(self.report, "Fixture"),
                         "regenerate: python3 -m unittest scripts/maintenance/test_delta.py with WRITE_LEAN=1")

    def test_deterministic(self):
        self.assertEqual(json.dumps(build(), ensure_ascii=False), json.dumps(self.report, ensure_ascii=False))
        self.assertEqual(delta.markdown(build()), delta.markdown(self.report))


class Controls(unittest.TestCase):
    """Negative controls: what the delta must refuse to take as recorded."""

    def copy_after(self, tmp: Path) -> Path:
        out = tmp / "after"
        shutil.copytree(FIX / "after", out)
        return out

    def test_missing_date_group_is_an_open_record(self):
        with tempfile.TemporaryDirectory() as tmp:
            after = self.copy_after(Path(tmp))
            meta_path = after / "corpus" / ACT / "meta.json"
            meta = json.loads(meta_path.read_text(encoding="utf8"))
            meta["validity"]["provisions"] = [g for g in meta["validity"]["provisions"] if g["by"] != "2/26"]
            meta_path.write_text(json.dumps(meta, ensure_ascii=False), encoding="utf8")
            report = build(after)
        d = act(report)
        self.assertFalse(d["validity"]["groups"]["2/26"]["recorded"])
        self.assertEqual(d["validity"]["groups"]["2/26"]["expected"], ["čl. 1", "čl. 2 st. 2"])
        self.assertGreater(report["totals"]["open_records"], 0)
        # without the group, čl. 1 has the act's window: the handover finding now overlaps
        self.assertEqual(finding(report, "FIX-0004")["windows"], "overlap")

    def test_provision_missing_from_group(self):
        with tempfile.TemporaryDirectory() as tmp:
            after = self.copy_after(Path(tmp))
            meta_path = after / "corpus" / ACT / "meta.json"
            meta = json.loads(meta_path.read_text(encoding="utf8"))
            meta["validity"]["provisions"][0]["provisions"] = ["čl. 1"]
            meta_path.write_text(json.dumps(meta, ensure_ascii=False), encoding="utf8")
            d = act(build(after))
        self.assertEqual(d["validity"]["groups"]["2/26"]["missing"], ["čl. 2 st. 2"])
        self.assertTrue(any(x["kind"] == "record" and "čl. 2 st. 2" in x["what"] for x in d["actions"]))

    def test_no_validity_means_unknown(self):
        with tempfile.TemporaryDirectory() as tmp:
            after = self.copy_after(Path(tmp))
            meta_path = after / "corpus" / ACT / "meta.json"
            meta = json.loads(meta_path.read_text(encoding="utf8"))
            del meta["validity"]
            meta_path.write_text(json.dumps(meta, ensure_ascii=False), encoding="utf8")
            report = build(after)
        self.assertEqual({f["windows"] for f in act(report)["findings"]}, {"unknown"})
        self.assertTrue(any(x["kind"] == "record" and "add meta.json `validity`" in x["what"]
                            for x in act(report)["actions"]))

    def test_repealed_article(self):
        """A whole article repealed (meta.json 'repealed'): the act before is linted with its text (MH-882)."""
        with tempfile.TemporaryDirectory() as tmp:
            after = self.copy_after(Path(tmp))
            folder = after / "corpus" / ACT
            articles = [json.loads(x) for x in (folder / "articles.jsonl").read_text(encoding="utf8").splitlines()]
            next(x for x in articles if x["article"] == "čl. 5")["paragraphs"] = []
            (folder / "articles.jsonl").write_text(
                "".join(json.dumps(x, ensure_ascii=False) + "\n" for x in articles), encoding="utf8")
            meta = json.loads((folder / "meta.json").read_text(encoding="utf8"))
            meta["repealed"] = {"čl. 5": {"by": "4/26 čl. 1", "footnote": "Stavlja se van snage član 5.", "kind": "act"}}
            (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False), encoding="utf8")
            path = after / "scripts/corpus/amendments/fixture-zakon-o-probnom-registru.json"
            edits = json.loads(path.read_text(encoding="utf8"))
            edits.append({"op": "repeal", "by": "4/26 čl. 1", "article": "čl. 5", "expect": ["Izuzetno od člana 4."]})
            path.write_text(json.dumps(edits, ensure_ascii=False), encoding="utf8")
            d = act(build(after))
        self.assertEqual(d["mode"], "validated")
        self.assertIn(("čl. 5", "repealed"), [(u["provision"], u["effect"]) for u in d["affected"]])

    def test_text_changed_beside_the_edits_is_unsupported(self):
        with tempfile.TemporaryDirectory() as tmp:
            after = self.copy_after(Path(tmp))
            path = after / "corpus" / ACT / "articles.jsonl"
            path.write_text(path.read_text(encoding="utf8").replace("Registar je javan.", "Registar je tajan."),
                            encoding="utf8")
            d = act(build(after))
        self.assertEqual(d["mode"], "unsupported")
        self.assertIsNone(d["lint"])
        self.assertTrue(any(x["kind"] == "read" and "unsupported" in x["what"] for x in d["actions"]))

    def test_refetched_text_is_compared_as_article_edits(self):
        with tempfile.TemporaryDirectory() as tmp:
            after = self.copy_after(Path(tmp))
            (after / "scripts" / "corpus" / "amendments" / "fixture-zakon-o-probnom-registru.json").unlink()
            d = act(build(after))
        self.assertEqual(d["mode"], "derived from the texts")
        self.assertEqual(d["amending_acts"], ["2/26", "3/26"])   # from the gazette numbers in meta.json
        self.assertEqual({u["provision"] for u in d["affected"]}, {"čl. 1", "čl. 2", "čl. 4", "čl. 6"})
        self.assertEqual(len(d["lint"]["resolved"]), 1)

    def test_removed_article_is_unsupported(self):
        with tempfile.TemporaryDirectory() as tmp:
            after = self.copy_after(Path(tmp))
            (after / "scripts" / "corpus" / "amendments" / "fixture-zakon-o-probnom-registru.json").unlink()
            path = after / "corpus" / ACT / "articles.jsonl"
            lines = [x for x in path.read_text(encoding="utf8").splitlines() if '"čl. 6"' not in x]
            path.write_text("\n".join(lines) + "\n", encoding="utf8")
            d = act(build(after))
        self.assertEqual(d["mode"], "unsupported")
        self.assertIn("not expressible", d["problem"])

    def test_new_paragraph_number_is_a_renumbering(self):
        before = [{"article": "čl. 1", "paragraphs": ["(1) Prvi.", "(3) Treći."]}]
        after = [{"article": "čl. 1", "paragraphs": ["(1) Prvi.", "(2) Treći."]}]
        edit = {"op": "replace", "by": "2/26 čl. 1", "article": "čl. 1", "paragraph": 2, "old": "(3) ", "new": "(2) "}
        unit = delta.affected_units([edit], before, after)[0]
        self.assertEqual((unit["provision"], unit["effect"]), ("čl. 1 st. 2", "renumbered"))
        edit |= {"old": "(3) Treći", "new": "(2) Drugi"}
        self.assertEqual(delta.affected_units([edit], before, after)[0]["effect"], "changed")

    def test_points_named(self):
        before = [{"article": "čl. 1", "paragraphs": ["Uvod.", "Organ:\na) prvo;\nb) drugo."]}]
        edits = [{"op": "replace", "by": "9/26 čl. 1", "article": "čl. 1", "paragraph": 2, "old": "b) drugo.",
                  "new": "b) treće."}]
        after = copy.deepcopy(before)
        delta.amend.apply(after, edits)
        self.assertEqual(delta.affected_units(edits, before, after)[0]["provision"], "čl. 1 st. 2 tač. b")


if __name__ == "__main__":
    import os
    if os.environ.get("WRITE_LEAN"):
        LEAN.parent.mkdir(parents=True, exist_ok=True)
        LEAN.write_text(delta.lean_module(build(), "Fixture"), encoding="utf8")
        delta.LEAN_INDEX.write_text(delta.lean_index(), encoding="utf8")
    unittest.main()
