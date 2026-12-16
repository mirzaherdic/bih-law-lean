"""Negative controls for the threshold-grid search (MH-351, BihLaw/Threshold.lean).

Run after `lake build`: python3 -m unittest discover -s scripts/audit

Fixtures (fictional, in fixtures/):
- ThresholdRepaired.lean: the adjacent fee schedule proved free of overlaps and gaps. Passes the audit.
- ThresholdFalseNoGap.lean: the same proof on the schedule with the endpoint gap. Must not compile.
- ThresholdFalseNoOverlap.lean: the same proof on the schedule whose tariffs overlap. Must not compile.
The counterexamples themselves are kernel-checked in BihLaw/ThresholdDemo.lean.
"""
import os
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import run  # noqa: E402
import scan  # noqa: E402
from test_audit import BUILT, FIXTURES, LEAN  # noqa: E402

NAMES = ("ThresholdRepaired.lean", "ThresholdFalseNoGap.lean", "ThresholdFalseNoOverlap.lean")


class ThresholdScanTest(unittest.TestCase):
    def test_fixtures_have_no_shortcut(self):
        for name in NAMES:
            self.assertEqual(scan.scan((FIXTURES / name).read_text(encoding="utf8"), name), [], name)


@unittest.skipUnless((LEAN and BUILT) or os.environ.get("CI"), "needs lake and a `lake build`")
class ThresholdNegativeControlTest(unittest.TestCase):
    def audit(self, name: str, required: list[str]):
        return run.lean_audit((FIXTURES / name).read_text(encoding="utf8"), required, "Fixture" + Path(name).stem)

    def test_repaired_passes(self):
        passed, problems, out = self.audit("ThresholdRepaired.lean", ["ThresholdFixture.repaired_consistent",
                                                                      "ThresholdFixture.repaired_complete"])
        self.assertTrue(passed, out)

    def test_gap_not_provable(self):
        passed, problems, out = self.audit("ThresholdFalseNoGap.lean", ["ThresholdFixture.repaired_complete"])
        self.assertFalse(passed)
        self.assertIn("tactic 'decide' proved that the proposition", out)

    def test_overlap_not_provable(self):
        passed, problems, out = self.audit("ThresholdFalseNoOverlap.lean", ["ThresholdFixture.repaired_consistent"])
        self.assertFalse(passed)
        self.assertIn("tactic 'decide' proved that the proposition", out)


if __name__ == "__main__":
    unittest.main()
