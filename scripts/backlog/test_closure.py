"""Tests for the closure audit's counts (MH-239). No network."""
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import closure  # noqa: E402


class ClosureTest(unittest.TestCase):
    def test_every_open_candidate_is_in_one_group(self):
        def f(i, kind="duty_conflict", status="candidate", lean=None):
            return {"id": i, "kind": kind, "status": status, "lean": lean}
        with tempfile.TemporaryDirectory() as tmp:
            folder = Path(tmp) / "BihLaw/Findings"
            folder.mkdir(parents=True)
            (folder / "Bih0001CrossCheck.lean").touch()
            got = closure.candidates([f("BIH-0001", lean={}), f("BIH-0002", lean={"module": "m"}), f("BIH-0003", "gap"),
                                      f("BIH-0004"), f("BIH-0005", status="certified"), f("BIH-0006", status="rejected")],
                                     Path(tmp))
        self.assertEqual(got, {"cross_checked": ["BIH-0001"], "proved_once": ["BIH-0002"], "no_predicate": ["BIH-0003"],
                               "unproved": ["BIH-0004"]})

    def test_searches_count_only_core_acts(self):
        ledger = {a: {"techniques": {"gap": {"status": s}}} for a, s in (("a", "searched"), ("b", "partial"), ("c", "stale"))}
        self.assertEqual(closure.searches(ledger, {"a", "b"}), {"gap": {"searched": 1, "partial": 1}})


if __name__ == "__main__":
    unittest.main()
