"""Tests for the MH-354 benchmark sample (scripts/benchmark/cases.json).

    python3 -m unittest discover -s scripts/benchmark
"""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import run  # noqa: E402

ROOT = run.ROOT


class SampleTest(unittest.TestCase):
    def setUp(self):
        self.cases = run.load_cases()["cases"]
        self.findings = run.findings_by_id()

    def test_ids_exist(self):
        for c in self.cases:
            self.assertIn(c["id"], self.findings, c["id"])

    def test_issue_requirements(self):
        ids = {c["id"] for c in self.cases}
        self.assertTrue({"BIH-0075", "BIH-0057"} <= ids)
        self.assertGreaterEqual(sum(c["status"] == "rejected" for c in self.cases), 2)
        self.assertTrue(any(c["search"] == "finite" for c in self.cases), "a non-numeric case")
        self.assertTrue(any(c["controls"] for c in self.cases), "repaired controls")

    def test_modules_exist_and_are_imported(self):
        imports = (ROOT / "BihLaw/Benchmark.lean").read_text(encoding="utf8")
        for c in self.cases:
            self.assertTrue((ROOT / c["module"]).exists(), c["module"])
            mod = c["module"].removesuffix(".lean").replace("/", ".")
            self.assertIn(f"import {mod}\n", imports, mod)
            for e in c["existing"]:
                self.assertTrue((ROOT / e).exists(), e)

    def test_existing_modules_match_findings(self):
        """The existing modules listed are the ones findings.json names (no proof is rewritten)."""
        for c in self.cases:
            lean = self.findings[c["id"]].get("lean") or {}
            named = {m["module"] for m in (lean, lean.get("cross_check") or {}) if m.get("module")}
            listed = {e.removesuffix(".lean").replace("/", ".") for e in c["existing"]
                      if e.startswith("BihLaw/Findings/")}
            self.assertEqual(named, listed, c["id"])

    def test_benchmark_modules_change_no_finding(self):
        for f in self.findings.values():
            lean = f.get("lean") or {}
            for ref in (lean, lean.get("cross_check") or {}):
                self.assertFalse(ref.get("module", "").startswith("BihLaw.Benchmark"), f["id"])

    def test_code_lines(self):
        self.assertEqual(run.code_lines("/-! doc\nmore -/\n\ndef x := 1\n-- note\n  theorem y : True := trivial\n"), 2)

    def test_drift_reports_status_change(self):
        cases = {"cases": [{"id": "BIH-9999", "status": "candidate", "kind": "duty_conflict"},
                           {"id": "BIH-9998", "status": "candidate", "kind": "duty_conflict"}]}
        now = {"BIH-9999": {"status": "certified", "kind": "duty_conflict"}}
        self.assertEqual(run.drift(cases, now),
                         ["BIH-9999: frozen candidate, now certified", "BIH-9998: no longer in findings.json"])


if __name__ == "__main__":
    unittest.main()
