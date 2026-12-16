"""Unit handling of the numerical proof templates (BihLaw/Patterns/Numeric.lean, MH-350).

Run after `lake build`: python3 -m unittest discover -s scripts/audit

The Lean controls of the templates (overlap, hole, repaired, exception, lex specialis, ceilings) are
theorems in BihLaw/Patterns/Tests.lean and are checked by `lake build`. What a theorem cannot show is
that something does *not* compile; these tests do, on fictional fixtures:
- PatternUnitSame.lean: two calendar-day deadlines compared. Compiles and passes the audit.
- PatternUnitMismatch.lean: eight working days compared with fifteen calendar days. Must not compile:
  the units are different types and the templates have no calendar to convert them.
"""
import os
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import run  # noqa: E402
import scan  # noqa: E402
from test_audit import BUILT, FIXTURES, LEAN  # noqa: E402

BUILT_PATTERNS = (run.ROOT / ".lake" / "build" / "lib" / "BihLaw" / "Patterns" / "Numeric.olean").exists()


class PatternSourceTest(unittest.TestCase):
    def test_fixtures_have_no_shortcut(self):
        for name in ("PatternUnitSame.lean", "PatternUnitMismatch.lean"):
            text = (FIXTURES / name).read_text(encoding="utf8")
            self.assertEqual(scan.scan(text, name), [], name)


@unittest.skipUnless((LEAN and BUILT and BUILT_PATTERNS) or os.environ.get("CI"), "needs lake and a `lake build`")
class PatternUnitTest(unittest.TestCase):
    def audit(self, name: str):
        return run.lean_audit((FIXTURES / name).read_text(encoding="utf8"), ["PatternFixture.shorter"],
                              "Fixture" + Path(name).stem)

    def test_same_unit_compiles(self):
        passed, problems, out = self.audit("PatternUnitSame.lean")
        self.assertTrue(passed, out)

    def test_working_and_calendar_days_do_not_compare(self):
        passed, problems, out = self.audit("PatternUnitMismatch.lean")
        self.assertFalse(passed)
        self.assertIn("QUnit.workingDay", out)
        self.assertIn("QUnit.calendarDay", out)


if __name__ == "__main__":
    unittest.main()
