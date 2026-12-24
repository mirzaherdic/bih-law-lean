"""Tests of the analysis coverage ledger (MH-507): python3 -m unittest discover -s scripts/ledger

Each test copies the screening fixture tree (scripts/screening/fixtures/tree: a fictional act, its findings and one
applicable-analysis record), changes one thing, rebuilds the ledger and checks the rows: partial coverage, an act
whose norms are not available, a stale input, a search with no defect, idempotence and supersession. The repository's
own ledger is checked by `ledger.py --check` in CI."""
import contextlib
import io
import json
import shutil
import sys
import tempfile
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import ledger  # noqa: E402

TREE = HERE.parent / "screening/fixtures/tree"
RECORD = "documentation/screening/mh-9001.json"
ACT = "fixture/zakon-o-primjeru"


class Base(unittest.TestCase):
    def setUp(self):
        self.tmp = Path(tempfile.mkdtemp())
        self.root = self.tmp / "tree"
        shutil.copytree(TREE, self.root)
        self.rec = json.loads((self.root / RECORD).read_text(encoding="utf8"))

    def tearDown(self):
        shutil.rmtree(self.tmp)

    def write_record(self, rec=None, name=RECORD):
        rec = self.rec if rec is None else rec
        (self.root / name).write_text(json.dumps(rec, ensure_ascii=False), encoding="utf8")

    def write_seed(self, entries):
        p = self.root / ledger.SEED
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(json.dumps({"entries": entries}, ensure_ascii=False), encoding="utf8")

    def build(self, ok=True):
        rows, errors = ledger.build(self.root)
        if ok:
            self.assertEqual(errors, [])
        return {r["act"]: r for r in rows}, errors

    def tech(self, tech, act=ACT):
        return self.build()[0][act]["techniques"][tech]

    def add_act(self, slug, gazette="Fictional 2/26", norms=False, edits=None):
        d = self.root / "corpus/fixture" / slug
        d.mkdir(parents=True)
        (d / "meta.json").write_text(json.dumps({"title": slug, "jurisdiction": "fixture", "rank": "law",
                                                 "gazette": gazette, "articles": 1}), encoding="utf8")
        (d / "articles.jsonl").write_text(json.dumps({"article": "čl. 1", "paragraphs": ["Tekst."]},
                                                     ensure_ascii=False) + "\n", encoding="utf8")
        if norms:
            src = self.root / "corpus" / ACT / "norms.jsonl"
            (d / "norms.jsonl").write_text(src.read_text(encoding="utf8"), encoding="utf8")
        if edits is not None:
            e = self.root / "scripts/corpus/amendments"
            e.mkdir(parents=True, exist_ok=True)
            (e / f"fixture-{slug}.json").write_text(json.dumps(edits), encoding="utf8")
        return f"fixture/{slug}"

    def seed_entry(self, **kw):
        act = ledger.corpus_acts(self.root)[ACT]
        base = {"issue": "MH-9000", "date": "2026-12-01", "commit": "abcdef1", "technique": "dead_rule",
                "state": "searched", "whole_act": True, "note": "Pilot (fixture).",
                "evidence": ["documentation/review/definitions.md"],
                "acts": [{"dir": ACT, "fingerprint": act["fingerprint"], "version": act["version"]}]}
        base.update(kw)
        return base


class FromRecords(Base):
    def test_every_act_and_technique_has_a_status(self):
        self.add_act("drugi-zakon")
        rows, _ = self.build()
        self.assertEqual(set(rows), {ACT, "fixture/drugi-zakon"})
        for r in rows.values():
            self.assertEqual(set(r["techniques"]), set(ledger.TECHNIQUES))
            for t in r["techniques"].values():
                self.assertIn(t["status"], ledger.STATUSES)
                self.assertTrue(t["entries"])
                for e in t["entries"]:
                    self.assertIn(e["state"], ledger.STATES)

    def test_identity_and_version_from_meta(self):
        r = self.build()[0][ACT]
        self.assertEqual((r["title"], r["jurisdiction"], r["rank"], r["version"]),
                         ("Zakon o primjeru (fictional)", "fixture", "law", "Fictional 1/26"))
        self.assertEqual(r["fingerprint"], self.rec["acts"][0]["fingerprint"])

    def test_no_defect_on_some_provisions_leaves_the_rest_pending(self):
        # impossible_duty: searched_no_defect on "čl. 1–2", not marked whole_act
        t = self.tech("impossible_duty")
        self.assertEqual(t["status"], "partial")
        searched, rest = t["entries"]
        self.assertEqual((searched["state"], searched["results"]), ("searched", {"findings": 0, "related": 0}))
        self.assertEqual((rest["state"], rest["provisions"], rest["derived"]), ("pending", ["the rest of the act"], True))

    def test_no_defect_on_the_whole_act_is_clean(self):
        self.rec["techniques"]["impossible_duty"][0]["whole_act"] = True
        self.write_record()
        t = self.tech("impossible_duty")
        self.assertEqual(t["status"], "searched")
        self.assertEqual([e["state"] for e in t["entries"]], ["searched"])
        self.assertEqual(t["entries"][0]["results"]["findings"], 0)

    def test_found_counts_results(self):
        self.rec["techniques"]["semantic"][0]["whole_act"] = True
        self.write_record()
        t = self.tech("semantic")
        self.assertEqual(t["status"], "searched")
        self.assertEqual(t["entries"][0]["findings"], ["BIH-9101"])
        self.assertEqual(t["entries"][0]["results"], {"findings": 1, "related": 0})

    def test_unsupported_part_is_never_clean(self):
        t = self.tech("threshold_grid")   # searched čl. 1 st. 2, unsupported čl. 1 st. 1, rest pending
        self.assertEqual(t["status"], "partial")
        self.assertEqual([e["state"] for e in t["entries"]], ["searched", "unsupported", "pending"])
        self.rec["techniques"]["threshold_grid"][1]["whole_act"] = True   # the unsupported part closes the act
        self.write_record()
        self.assertEqual(self.tech("threshold_grid")["status"], "limited")

    def test_not_applicable_covers_the_act(self):
        t = self.tech("finite_case")
        self.assertEqual((t["status"], len(t["entries"])), ("not_applicable", 1))

    def test_deferred_is_pending_with_its_issue_in_the_work_list(self):
        rows, _ = self.build()
        t = rows[ACT]["techniques"]["gap"]
        self.assertEqual(t["status"], "pending")
        self.assertEqual(t["entries"][0]["deferred_to"], "MH-9002")
        work = [i for i in ledger.outstanding(list(rows.values())) if i["technique"] == "gap"][0]["work"]
        self.assertEqual(work[0], {"state": "pending", "provisions": ["čl. 1"], "issue": "MH-9002", "from": "MH-9001"})

    def test_record_naming_a_missing_act_is_an_error(self):
        self.rec["acts"].append({"dir": "fixture/nema-ga", "fingerprint": "0" * 64, "coverage": {}})
        self.write_record()
        _, errors = self.build(ok=False)
        self.assertTrue(any("fixture/nema-ga is not in corpus/" in e for e in errors))


class Unavailable(Base):
    def test_act_without_norms_is_blocked(self):
        d = self.add_act("bez-normi")
        t = self.build()[0][d]["techniques"]
        for tech in ledger.TECHNIQUES:
            if tech in ledger.TEXT_ONLY:
                continue
            self.assertEqual(t[tech]["status"], "blocked", tech)
            self.assertIn("no norms.jsonl", t[tech]["entries"][0]["note"])
        self.assertEqual(t["definition_defect"]["status"], "pending")   # reads the text, not norms
        self.assertEqual(t["definition_defect"]["entries"][0]["provisions"], ["the whole act"])

    def test_seeded_blocked_source_stays_open(self):
        self.write_seed([self.seed_entry(state="blocked", whole_act=False, provisions=["Aneks I (table not ingested)"],
                                         technique="threshold_grid")])
        rows, _ = self.build()
        t = rows[ACT]["techniques"]["threshold_grid"]
        self.assertIn("blocked", [e["state"] for e in t["entries"]])
        self.assertIn(t["status"], ledger.OPEN)
        self.assertTrue(any(i["act"] == ACT and i["technique"] == "threshold_grid"
                            for i in ledger.outstanding(list(rows.values()))))

    def test_unread_units_are_blocked(self):
        act = ledger.corpus_acts(self.root)[ACT]
        act = {**act, "coverage": {"paragraphs_unread": 2, "paragraphs_ambiguous": 0, "items_unread": 1,
                                   "items_ambiguous": 0}}
        states = [e["state"] for e in ledger.derived_entries(act, "semantic", False, True)]
        self.assertEqual(states, ["pending", "blocked"])
        self.assertEqual(ledger.derived_entries(act, "semantic", True), [])


class Amendments(Base):
    def test_one_version_is_not_applicable(self):
        self.assertEqual(self.tech("amendment_regression")["status"], "not_applicable")

    def test_amended_without_edit_list_is_unsupported(self):
        d = self.add_act("izmijenjen", gazette="Fictional 2/26, 5/26")
        self.assertEqual(self.tech("amendment_regression", d)["status"], "unsupported")

    def test_edit_list_is_pending(self):
        d = self.add_act("s-izmjenama", gazette="Fictional 2/26, 5/26", edits=[{"op": "replace"}] * 3)
        t = self.tech("amendment_regression", d)
        self.assertEqual(t["status"], "pending")
        self.assertIn("3 edits", t["entries"][0]["note"])


class Stale(Base):
    def change_text(self):
        p = self.root / "corpus" / ACT / "articles.jsonl"
        p.write_text(p.read_text(encoding="utf8").replace("dana", "dana ", 1), encoding="utf8")

    def test_changed_act_makes_entries_stale(self):
        self.change_text()
        rows, _ = self.build()
        t = rows[ACT]["techniques"]["impossible_duty"]
        self.assertEqual(t["status"], "stale")
        self.assertTrue(t["entries"][0]["stale"])
        work = [i for i in ledger.outstanding(list(rows.values())) if i["technique"] == "impossible_duty"][0]
        self.assertEqual(work["status"], "stale")
        self.assertEqual(work["work"][0]["state"], "stale")
        # a stale whole-act entry no longer closes the act: the rest is pending again
        self.rec["techniques"]["impossible_duty"][0]["whole_act"] = True
        self.write_record()
        t = self.build()[0][ACT]["techniques"]["impossible_duty"]
        self.assertEqual([e["state"] for e in t["entries"]], ["searched", "pending"])

    def test_later_search_on_the_new_text_supersedes(self):
        self.change_text()
        later = json.loads(json.dumps(self.rec))
        later["issue"], later["date"] = "MH-9003", "2026-12-21"
        later["acts"][0]["fingerprint"] = ledger.corpus_acts(self.root)[ACT]["fingerprint"]
        later["techniques"]["impossible_duty"][0]["whole_act"] = True
        self.write_record(later, "documentation/screening/mh-9003.json")
        t = self.tech("impossible_duty")
        self.assertEqual(t["status"], "searched")
        self.assertEqual([e["issue"] for e in t["entries"]], ["MH-9003"])
        self.assertEqual(t["superseded"], ["MH-9001 (documentation/screening/mh-9001.json)"])

    def test_replaces_on_the_same_day_goes_by_the_text(self):   # MH-1152: a lower issue number, a newer text
        self.change_text()
        later = json.loads(json.dumps(self.rec))
        later["issue"] = "MH-9000"
        later["acts"][0]["fingerprint"] = ledger.corpus_acts(self.root)[ACT]["fingerprint"]
        entry = later["techniques"]["impossible_duty"][0]
        self.write_record(later, "documentation/screening/mh-9000.json")
        self.assertIn("MH-9001", [e.get("issue") for e in self.tech("impossible_duty")["entries"]])
        entry["replaces"] = ["MH-9001"]
        self.write_record(later, "documentation/screening/mh-9000.json")
        t = self.tech("impossible_duty")
        self.assertEqual([e["issue"] for e in t["entries"] if not e.get("derived")], ["MH-9000"])
        self.assertEqual(t["superseded"], ["MH-9001 (documentation/screening/mh-9001.json)"])

    def test_replaces_supersedes_provision_entries(self):
        later = json.loads(json.dumps(self.rec))
        later["issue"], later["date"] = "MH-9003", "2026-12-21"
        later["techniques"] = {"gap": [{"state": "searched_no_defect", "provisions": ["čl. 1 (every value)"],
                                        "note": "fixture", "replaces": ["MH-9001"]}]}
        self.write_record(later, "documentation/screening/mh-9003.json")
        t = self.tech("gap")
        self.assertEqual([(e["state"], e.get("issue")) for e in t["entries"]],
                         [("searched", "MH-9003"), ("pending", None)])

    def test_deferral_resolved_by_the_issue_it_names(self):   # MH-598
        # MH-9001 defers gap on "čl. 1" to MH-9002; an earlier record of MH-9002 searched it already
        for issue, closes in (("MH-9004", False), ("MH-9002", True)):
            earlier = json.loads(json.dumps(self.rec))
            earlier["issue"], earlier["date"] = issue, "2026-12-01"
            earlier["techniques"] = {"gap": [{"state": "searched_no_defect", "provisions": ["čl. 1"], "note": "fixture"}]}
            self.write_record(earlier, f"documentation/screening/{issue.lower()}.json")
            t = self.tech("gap")
            states = [(e["state"], e.get("issue")) for e in t["entries"] if not e.get("derived")]
            if closes:
                self.assertNotIn(("pending", "MH-9001"), states)
                self.assertIn("MH-9001 (documentation/screening/mh-9001.json)", t["superseded"])
            else:
                self.assertIn(("pending", "MH-9001"), states)
            (self.root / f"documentation/screening/{issue.lower()}.json").unlink()

    def test_text_fingerprint_ignores_norm_changes(self):
        act = ledger.corpus_acts(self.root)[ACT]
        self.write_seed([self.seed_entry(technique="definition_defect", command=["definitions.py"],
                                         acts=[{"dir": ACT, "text_fingerprint": act["text_fingerprint"],
                                                "version": act["version"]}])])
        def seeded():
            return [e for e in self.tech("definition_defect")["entries"] if e.get("issue") == "MH-9000"][0]
        p = self.root / "corpus" / ACT / "norms.jsonl"
        p.write_text(p.read_text(encoding="utf8") + "\n", encoding="utf8")
        self.assertFalse(seeded()["stale"])           # the text the definitions were read from is unchanged
        self.change_text()
        self.assertTrue(seeded()["stale"])

    def test_version_change_is_stale(self):
        self.write_seed([self.seed_entry()])
        t = self.tech("dead_rule")
        self.assertEqual(t["status"], "searched")   # the seed (whole act) closes the act; MH-9001 entries are later
        meta = self.root / "corpus" / ACT / "meta.json"
        m = json.loads(meta.read_text(encoding="utf8"))
        m["gazette"] = "Fictional 1/26, 9/26"
        meta.write_text(json.dumps(m), encoding="utf8")
        self.assertEqual(self.tech("dead_rule")["status"], "stale")


class Seed(Base):
    def test_seed_problems_are_reported(self):
        e = self.seed_entry(evidence=["documentation/nema.md"], technique="dead_rule")
        e["acts"] = [{"dir": ACT, "findings": ["BIH-0000"]}, {"dir": "fixture/nema"}]
        self.write_seed([e, {**self.seed_entry(), "technique": "magic"}])
        _, errors = self.build(ok=False)
        joined = "\n".join(errors)
        for w in ("evidence `documentation/nema.md` does not exist", "needs the act's `fingerprint`",
                  "BIH-0000 is not in findings/findings.json", "fixture/nema is not in corpus/", "technique `magic`"):
            self.assertIn(w, joined)

    def test_text_fingerprint_only_for_text_techniques(self):
        e = self.seed_entry()
        e["acts"][0]["text_fingerprint"] = "0" * 64
        self.write_seed([e])
        _, errors = self.build(ok=False)
        self.assertTrue(any("`text_fingerprint` is for text-only techniques" in x for x in errors))


def quiet_main(argv):
    with contextlib.redirect_stdout(io.StringIO()):
        return ledger.main(argv)


class Idempotent(Base):
    def test_rebuild_is_identical_and_check_passes(self):
        self.write_seed([self.seed_entry()])
        first = ledger.render(ledger.build(self.root)[0])
        second = ledger.render(ledger.build(self.root)[0])
        self.assertEqual(first, second)
        self.assertEqual(quiet_main(["--root", str(self.root)]), 0)
        self.assertEqual(quiet_main(["--root", str(self.root), "--check"]), 0)
        # rebuilding unchanged input writes the same bytes: no duplicated entries or work
        before = {p: (self.root / p).read_bytes() for p in first}
        self.assertEqual(quiet_main(["--root", str(self.root)]), 0)
        self.assertEqual(before, {p: (self.root / p).read_bytes() for p in first})
        # a changed act invalidates: the stored ledger is no longer current
        p = self.root / "corpus" / ACT / "articles.jsonl"
        p.write_text(p.read_text(encoding="utf8") + "\n", encoding="utf8")
        self.assertEqual(quiet_main(["--root", str(self.root), "--check"]), 1)

    def test_same_record_read_twice_adds_no_entry(self):
        rows1 = self.build()[0]
        n1 = sum(len(t["entries"]) for t in rows1[ACT]["techniques"].values())
        n2 = sum(len(t["entries"]) for t in self.build()[0][ACT]["techniques"].values())
        self.assertEqual(n1, n2)


class Repository(unittest.TestCase):
    def test_every_technique_is_documented(self):
        method = (ledger.ROOT / "docs/method/candidates.md").read_text(encoding="utf8")
        readme = (ledger.ROOT / ledger.OUT / "README.md").read_text(encoding="utf8")
        for t in ledger.TECHNIQUES:
            self.assertIn(f"`{t}`", method + readme, t)
        for s in ledger.STATUSES:
            self.assertIn(f"`{s}`", readme, s)

    def test_domains_cover_known_domains(self):
        self.assertEqual(ledger.domain_of("state/zakon-o-javnim-nabavkama"), "procurement")
        self.assertEqual(ledger.domain_of("fbih/zakon-o-radu"), "labour")
        self.assertEqual(ledger.domain_of("rs/zakon-o-penzijskom-i-invalidskom-osiguranju"), "pensions")
        self.assertEqual(ledger.domain_of("fbih/zakon-o-zdravstvenom-osiguranju"), "health")
        self.assertEqual(ledger.domain_of("state/zakon-o-azilu"), "other")


if __name__ == "__main__":
    unittest.main()
