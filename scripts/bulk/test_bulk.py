"""Tests of the MH-508 bulk triage and batch runner on a fictional act (no Lean: the discovery step is not searched,
and the one schedule of the fixture is over the fixture's budget)."""
import copy
import json
import shutil
import sys
import tempfile
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(ROOT / "scripts/discovery"))

import batch as B  # noqa: E402
import run as R  # noqa: E402
import triage as T  # noqa: E402

ACT = "fixture/zakon-o-taksama"
ARTICLES = [
    {"article": "čl. 1", "heading": "(Predmet)", "paragraphs": [
        "(1) Ovim zakonom uređuju se takse za upis u registar.",
        "(2) Taksa, u smislu ovog zakona, znači iznos koji podnosilac zahtjeva plaća za upis."]},
    {"article": "čl. 2", "heading": "(Visina takse)", "paragraphs": [
        "(1) Podnosilac je dužan platiti taksu od 50,00 KM ako je vrijednost upisa do 1.000,00 KM.",
        "(2) Podnosilac je dužan platiti taksu od 100,00 KM ako je vrijednost upisa veća od 1.000,00 KM.",
        "(3) Podnosilac može platiti taksu u roku od 15 dana od dana upisa."]},
    {"article": "čl. 3", "heading": "(Oslobođenje)", "paragraphs": [
        "(1) Izuzetno od člana 2. ovog zakona, taksu ne plaća lice starije od 70 godina života i mlađe od 18 godina života.",
        "(2) Taksu ne plaća udruženje koje ima najmanje 10 članova."]},
    {"article": "čl. 4", "heading": "(Kazne)", "paragraphs": [
        "Novčanom kaznom od 500,00 KM do 1.000,00 KM kaznit će se podnosilac koji ne plati taksu."]},
]
NORMS = [
    {"id": f"{ACT}#cl-1-2", "article": "čl. 1 st. 2", "modality": "definition"},
    {"id": f"{ACT}#cl-2-1", "article": "čl. 2 st. 1", "modality": "obligation"},
    {"id": f"{ACT}#cl-2-2", "article": "čl. 2 st. 2", "modality": "obligation"},
    {"id": f"{ACT}#cl-2-3", "article": "čl. 2 st. 3", "modality": "permission"},
    {"id": f"{ACT}#cl-3-1", "article": "čl. 3 st. 1", "modality": "permission"},
    {"id": f"{ACT}#cl-3-2", "article": "čl. 3 st. 2", "modality": "permission"},
    {"id": f"{ACT}#cl-4", "article": "čl. 4", "modality": "obligation"},
]
SCHEDULE = {"act_dir": ACT, "id": "fixture-2", "module": "Fixture2", "measures": [{"field": "value", "unit": "KM"}],
            "rules": [{"cite": "čl. 2 st. 1", "when": [["le", "value", 1000]]},
                      {"cite": "čl. 2 st. 2", "when": [["gt", "value", 1000]]}]}


def make_root() -> Path:
    root = Path(tempfile.mkdtemp())
    d = root / "corpus" / ACT
    d.mkdir(parents=True)
    (d / "meta.json").write_text(json.dumps({"title": "Zakon o taksama", "jurisdiction": "fixture", "rank": "law",
                                             "gazette": "Fiktivni glasnik 1/26"}), encoding="utf8")
    (d / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in ARTICLES), encoding="utf8")
    (d / "norms.jsonl").write_text("".join(json.dumps(n, ensure_ascii=False) + "\n" for n in NORMS), encoding="utf8")
    (root / "scripts/discovery/schedules").mkdir(parents=True)
    (root / "findings").mkdir()
    (root / "findings/findings.json").write_text("[]", encoding="utf8")
    b = root / "documentation/bulk/test"
    b.mkdir(parents=True)
    (b / "batch.json").write_text(json.dumps({"id": "test", "issue": "MH-1", "title": "fixture", "acts": [ACT],
                                              "budget": {"max_grid_points": 2}}), encoding="utf8")
    return root


class Triage(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.root = make_root()
        cls.r = T.triage(ACT, cls.root, {})

    @classmethod
    def tearDownClass(cls):
        shutil.rmtree(cls.root)

    def group(self, gid):
        return next(g for g in self.r["groups"] if g["id"] == gid)

    def test_km_ladder_is_an_eligible_schedule_group(self):
        g = self.group("čl. 2/amount")
        self.assertTrue(g["eligible"])
        self.assertEqual(g["provisions"], ["čl. 2 st. 1", "čl. 2 st. 2"])
        self.assertEqual(g["tool"], "schedule")
        self.assertIn("mixed", g["flags"])  # a permission next to duties

    def test_deadline_and_sanction_are_not_conditions(self):
        self.assertNotIn("čl. 2/period", [g["id"] for g in self.r["groups"]])
        self.assertNotIn("čl. 4/amount", [g["id"] for g in self.r["groups"]])
        self.assertGreaterEqual(self.r["signals"]["deadline"], 1)
        self.assertEqual(self.r["signals"]["sanction"], 2)

    def test_amount_of_a_fee_after_od_is_no_endpoint(self):
        ts = T.thresholds("Podnosilac je dužan platiti taksu od 50,00 KM ako je vrijednost upisa do 1.000,00 KM.")
        self.assertEqual([t["endpoint"] for t in ts], [None, "do"])

    def test_dead_rule_lead_and_counted_unit(self):
        self.assertEqual([d["provision"] for d in self.r["leads"]["dead_rule"]], ["čl. 3 st. 1"])
        self.assertEqual(self.group("čl. 3/age")["tool"], "schedule")  # MH-525: run.py takes counted units

    def test_every_triage_unit_word_is_a_counted_unit_of_run_py(self):
        """MH-525: a group is `schedule` only because run.py's evidence check takes its unit words."""
        samples = {"dan": "10 dana", "radni dan": "10 radnih dana", "mjesec": "tri mjeseca", "godina": "pet godina",
                   "sat": "osam sati", "sedmica": "tri sedmice", "član": "pet članova", "radnik": "10 radnika",
                   "lice": "dva lica", "učenik": "30 učenika", "glas": "pet glasova", "bod": "50 bodova"}
        for unit, text in samples.items():
            self.assertTrue(R.counted_amounts(text, unit), unit)
            kind = next((k for k, rx in T.MEASURE_RES if rx.search(text)), None)
            self.assertEqual(T.SCHEDULE_TOOL[kind], "schedule", text)
        self.assertEqual(set(T.SCHEDULE_TOOL.values()), {"schedule"})

    def test_a_ladder_of_bands_is_no_dead_rule_lead(self):
        text = "škola do 250 učenika, 0,25 izvršioca, škola od 251-500 učenika, 0,50 izvršioca i škola preko 750 učenika"
        self.assertEqual(T.dead_leads(text), [])

    def test_covered_by_a_schedule(self):
        (self.root / "scripts/discovery/schedules/fixture-2.json").write_text(json.dumps(SCHEDULE), encoding="utf8")
        try:
            r = T.triage(ACT, self.root)
            g = next(g for g in r["groups"] if g["id"] == "čl. 2/amount")
            self.assertEqual(g["covered_by"], ["fixture-2"])
            self.assertEqual(r["leads"]["threshold_grid"], [x["id"] for x in r["groups"]
                                                            if x["eligible"] and not x["covered_by"]])
        finally:
            (self.root / "scripts/discovery/schedules/fixture-2.json").unlink()


class Batch(unittest.TestCase):
    def setUp(self):
        self.root = make_root()
        self.dir = self.root / "documentation/bulk/test"

    def tearDown(self):
        shutil.rmtree(self.root)

    def run_batch(self, **kw):
        return B.run_batch(self.dir, search=False, root=self.root, **kw)

    def outputs(self):
        return {p.name: p.read_bytes() for p in sorted(self.dir.rglob("*")) if p.is_file()}

    def test_rerun_of_unchanged_input_does_no_work_and_writes_the_same_bytes(self):
        self.run_batch()
        first = self.outputs()
        mtimes = {p: p.stat().st_mtime_ns for p in self.dir.rglob("*") if p.is_file()}
        b = self.run_batch()
        self.assertEqual(self.outputs(), first)
        self.assertEqual({p: p.stat().st_mtime_ns for p in self.dir.rglob("*") if p.is_file()}, mtimes)
        self.assertIn("triage: 0 of 1 acts triaged, 1 unchanged", b.log)
        self.assertIn("outputs: unchanged (nothing to do)", b.log)
        self.assertEqual(B.check_batch(self.dir, self.root), ([], []))

    def test_outputs_and_dedup(self):
        self.run_batch()
        out = [json.loads(x) for x in (self.dir / "outcomes.jsonl").read_text(encoding="utf8").splitlines()]
        grid = out[0]["techniques"]["threshold_grid"]
        self.assertIn("čl. 2/amount", [a["group"] for a in grid["awaiting_schedule"]])
        cands = json.loads((self.dir / "candidates.json").read_text(encoding="utf8"))["candidates"]
        keys = [c["key"] for c in cands]
        self.assertEqual(keys, sorted(set(keys)))
        self.assertIn("dead_rule", " ".join(keys))
        for k in ("semantic", "impossible_duty", "gap", "temporal_scope"):
            self.assertEqual(out[0]["techniques"][k]["by"], "reading")

    def test_changed_act_reruns_its_triage_and_check_warns(self):
        self.run_batch()
        p = self.root / "corpus" / ACT / "articles.jsonl"
        p.write_text(p.read_text(encoding="utf8").replace("1.000,00 KM.", "2.000,00 KM."), encoding="utf8")
        self.assertEqual(len(B.check_batch(self.dir, self.root)[1]), 1)  # stale, a warning
        b = self.run_batch()
        self.assertIn("triage: 1 of 1 acts triaged, 0 unchanged", b.log)
        self.assertEqual(B.check_batch(self.dir, self.root)[0], [])

    def test_check_fails_on_an_edited_report(self):
        self.run_batch()
        rp = self.dir / "REPORT.md"
        rp.write_text(rp.read_text(encoding="utf8") + "edited\n", encoding="utf8")
        self.assertEqual(len(B.check_batch(self.dir, self.root)[0]), 1)

    def test_schedule_over_budget_is_not_searched(self):
        (self.root / "scripts/discovery/schedules/fixture-2.json").write_text(json.dumps(SCHEDULE), encoding="utf8")
        self.run_batch()
        disc = json.loads((self.dir / "steps/discovery.json").read_text(encoding="utf8"))
        self.assertEqual(disc["schedules"], [])
        self.assertEqual([o["id"] for o in disc["over_budget"]], ["fixture-2"])
        self.assertEqual(disc["over_budget"][0]["grid_points"], 3)

    def test_scope_is_frozen_until_reselect(self):
        self.run_batch()
        spec = json.loads((self.dir / "batch.json").read_text(encoding="utf8"))
        sel = json.loads((self.dir / "steps/select.json").read_text(encoding="utf8"))
        self.assertEqual([a["act"] for a in sel["acts"]], spec["acts"])
        b = self.run_batch(reselect=True)
        self.assertIn("select: 1 acts", b.log)

    def test_record_draft_defers_what_has_no_schedule(self):
        sys.path.insert(0, str(ROOT / "scripts/screening"))
        self.run_batch()
        import check as C
        cov = C.coverage_counts
        C.coverage_counts = lambda d, root: {k: 0 for k in C.COVERAGE_KEYS}
        try:
            rec = B.Batch(self.dir, self.root).record_draft()
        finally:
            C.coverage_counts = cov
        states = [e["state"] for e in rec["techniques"]["threshold_grid"]]
        self.assertEqual(states, ["deferred"])
        self.assertEqual(rec["techniques"]["semantic"][0]["state"], "todo")  # the session's work, never filled in


class Discovery(unittest.TestCase):
    def test_select_and_input_key(self):
        schedules = R.load_schedules()
        self.assertEqual([s["id"] for s in R.select(schedules, ["zjn-87"], None)], ["zjn-87"])
        self.assertEqual({s["act_dir"] for s in R.select(schedules, None, ["fbih/zakon-o-bankama"])},
                         {"fbih/zakon-o-bankama"})
        self.assertEqual(R.select(schedules, None, None), schedules)
        with self.assertRaises(SystemExit):
            R.select(schedules, ["no-such-schedule"], None)
        s = next(x for x in schedules if x["id"] == "zjn-87")
        self.assertEqual(R.input_key(s), R.input_key(copy.deepcopy(s)))
        t = copy.deepcopy(s)
        t["rules"][0]["when"][0][2] = 49999
        self.assertNotEqual(R.input_key(s), R.input_key(t))

    def test_lean_sources_follow_imports(self):
        names = [p.relative_to(ROOT).as_posix() for p in R.lean_sources()]
        self.assertIn("BihLaw/Discovery/Core.lean", names)
        self.assertIn("BihLaw/Threshold.lean", names)
        self.assertTrue(any(n.startswith("vendor/lexifina/Logic/") for n in names))

    def test_preko_and_spaced_amounts(self):
        self.assertEqual(R.endpoint("za iznos gradivnog PDV preko "), "gt")
        self.assertEqual(R.km_amounts("do 2.000.000, 00 KM"), [(200000000, 3)])
        # MH-531: whole amounts printed without decimals, and never the tail of a longer number
        self.assertEqual(R.km_amounts("preko 30.000 KM,"), [(3000000, 6)])
        self.assertEqual(R.km_amounts("od 200.000 KM do 499.999 KM"), [(20000000, 3), (49999900, 17)])
        self.assertEqual(R.km_amounts("0,30 KM po litru"), [(30, 0)])
        self.assertEqual(R.km_amounts("1234 KM"), [])


if __name__ == "__main__":
    unittest.main()
