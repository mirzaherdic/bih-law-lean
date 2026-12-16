"""Tests of the MH-355 discovery pilot (no Lean needed: the answers are read from answers.json, and
`lake build` checks them as theorems)."""
import copy
import json
import os
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))

import run  # noqa: E402
import check_findings  # noqa: E402


def schedule(sid: str) -> dict:
    return next(s for s in run.load_schedules() if s["id"] == sid)


def rule(sch: dict, cite: str) -> dict:
    return next(r for r in sch["rules"] if r["cite"] == cite)


class Evidence(unittest.TestCase):
    def test_all_schedules_validate(self):
        for s in run.load_schedules():
            self.assertEqual(run.validate(s), [], s["id"])

    def test_wrong_endpoint_fails(self):
        s = copy.deepcopy(schedule("zjn-108"))
        rule(s, "čl. 108 st. 1 tač. g")["when"] = [["gt", "value", 9000000]]  # text: 'jednaka ili veća od'
        self.assertTrue(any("endpoint gt" in p for p in run.validate(s)))

    def test_wrong_threshold_fails(self):
        s = copy.deepcopy(schedule("zjn-108"))
        rule(s, "čl. 108 st. 1 tač. f")["when"][1][2] = 9000001
        self.assertTrue(any("threshold 9000001" in p for p in run.validate(s)))

    def test_wrong_unit_fails(self):
        s = copy.deepcopy(schedule("zjn-93"))
        s["variants"][0]["rules"][0]["when"][0][2] = 800000  # fening variant with the KM number
        self.assertTrue(any("threshold 800000 fening" in p for p in run.validate(s)))

    def test_altered_quote_fails(self):
        s = copy.deepcopy(schedule("zjn-93"))
        rule(s, "čl. 93 st. 8")["evidence"] = rule(s, "čl. 93 st. 8")["evidence"].replace("do 800", "manje od 800")
        self.assertTrue(any("not verbatim" in p for p in run.validate(s)))

    def test_wrong_outcome_fails(self):
        s = copy.deepcopy(schedule("zjn-108"))
        rule(s, "čl. 108 st. 1 tač. a")["out"] = 80000
        self.assertTrue(any("outcome 80000" in p for p in run.validate(s)))
        s = copy.deepcopy(schedule("zjn-93"))
        rule(s, "čl. 93 st. 7")["out"] = "filijala"
        self.assertTrue(any("outcome label" in p for p in run.validate(s)))

    def test_only_controls_alter(self):
        s = copy.deepcopy(schedule("zjn-108"))
        rule(s, "čl. 108 st. 1 tač. g")["altered"] = "tried"
        self.assertTrue(any("only a control" in p for p in run.validate(s)))

    def test_missing_article_fails(self):
        s = copy.deepcopy(schedule("zjn-93"))
        s["outside"][0]["article"] = "čl. 93 st. 40"
        self.assertTrue(any("not found" in p for p in run.validate(s)))

    def test_endpoint_words(self):
        cases = {"do": "le", "od": "ge", "manja od iznosa od": "lt", "jednaka ili manja od iznosa od": "le",
                 "u iznosu većem od": "gt", "jednaka ili veća od": "ge", "nije jednaka ili veća od": "lt",
                 "nije veća od": "le", "prelazi": "gt", "za": None}
        for words, op in cases.items():
            self.assertEqual(run.endpoint(words + " "), op, words)


class Answers(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.schedules = run.load_schedules()
        cls.answers = json.loads(run.ANSWERS.read_text(encoding="utf8"))
        cls.results, cls.cands = run.analyse(cls.schedules, cls.answers, run.known_findings())
        cls.by_id = {e["id"]: e for e in cls.results["schedules"]}

    def variant(self, sid, name):
        return next(v for v in self.by_id[sid]["variants"] if v["name"] == name)

    def test_generated_files_current(self):
        self.assertEqual(run.main(["--check"]), 0)

    def test_positive_control_found_and_genuine(self):
        k = self.by_id["zjn-108"]["known"][0]
        self.assertEqual((k["finding"], k["found"], k["verdict"]), ("BIH-0075", True, "genuine"))

    def test_repaired_control_clean(self):
        v = self.variant("zjn-108", "repaired")
        self.assertEqual((v["overlaps"], v["gaps"]), ("none", "none"))

    def test_settled_control(self):
        k = self.by_id["zjn-87"]["known"][0]
        self.assertEqual((k["finding"], k["found"], k["verdict"]), ("BIH-0084", True, "settled"))

    def test_broken_control_gap(self):
        v = self.variant("zjn-93", "broken")
        self.assertEqual((v["gaps"], v["gap_points"]), ("found", [[800000]]))

    def test_constraint_check(self):
        s = schedule("zjn-87")
        self.assertEqual(run.broken_constraints(s, [5, 0]), ["annual ge value"])
        self.assertEqual(run.broken_constraints(s, [0, 0]), [])

    def test_duplicates_marked(self):
        dups = {tuple(c["pair"]): [d["id"] for d in c["duplicate_of"]] for c in self.cands}
        self.assertEqual(dups[("čl. 108 st. 1 tač. f", "čl. 108 st. 1 tač. g")], ["BIH-0075"])
        self.assertEqual(dups[("čl. 87 st. 2", "čl. 87 st. 3")], ["BIH-0084"])

    def test_drafts_fit_the_findings_schema(self):
        for c in self.cands:
            problems = []
            check_findings.check_finding("draft", dict(c["finding_draft"], id="BIH-0000"), set(), problems)
            self.assertEqual(problems, [], c["pair"])


BUILT = (run.ROOT / ".lake/build/lib/BihLaw/Discovery/Core.olean").exists()
LAKE = shutil.which("lake", path=str(Path.home() / ".elan/bin") + os.pathsep + os.environ.get("PATH", ""))


@unittest.skipUnless((LAKE and BUILT) or os.environ.get("CI"), "needs lake and a `lake build`")
class TamperedAnswers(unittest.TestCase):
    """A module generated from a wrong stored answer must not compile: the answers are theorems."""

    def compiles(self, answers: dict) -> bool:
        schedules = run.load_schedules()
        res, _ = run.analyse(schedules, answers, run.known_findings())
        i = next(i for i, s in enumerate(schedules) if s["id"] == "zjn-108")
        text = run.module_text(schedules[i], answers["zjn-108"], res["schedules"][i])
        with tempfile.TemporaryDirectory() as d:
            path = Path(d) / "Tampered.lean"
            path.write_text(text, encoding="utf8")
            proc = subprocess.run(["lake", "env", "lean", str(path)], cwd=run.ROOT, env=run.lake_env(),
                                  capture_output=True, text=True)
        return proc.returncode == 0

    def test_true_answers_compile(self):
        self.assertTrue(self.compiles(json.loads(run.ANSWERS.read_text(encoding="utf8"))))

    def test_hidden_overlap_does_not_compile(self):
        answers = json.loads(run.ANSWERS.read_text(encoding="utf8"))
        answers["zjn-108"]["text"]["overlaps"] = {"result": "none"}
        self.assertFalse(self.compiles(answers))

    def test_invented_gap_does_not_compile(self):
        answers = json.loads(run.ANSWERS.read_text(encoding="utf8"))
        answers["zjn-108"]["repaired"]["gaps"] = {"result": "found", "points": [[9000000]]}
        self.assertFalse(self.compiles(answers))


if __name__ == "__main__":
    unittest.main()
