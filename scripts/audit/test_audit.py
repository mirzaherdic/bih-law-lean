"""Tests and negative controls for the proof integrity audit (MH-344).

Run after `lake build`: python3 -m unittest discover -s scripts/audit

The fixtures in fixtures/ are fictional and disposable (no finding depends on them):
- Conflict.lean: a law's 8-day appeal deadline against its bylaw's 15 days, proved a genuine conflict.
  Passes the audit (positive control).
- Repaired.lean: the bylaw repaired to 8 days, and that no conflict remains proved. Passes (the passing
  control for the repaired case).
- RepairedFalseProof.lean: the proof of Conflict.lean, unchanged, on the repaired norms. Must not compile:
  a proof is checked against the norms, not trusted because it once worked.
- RepairedSorry / RepairedAxiom / RepairedNativeDecide / RepairedExit.lean: the conflict (or a step of it)
  claimed by a shortcut that Lean itself accepts with at most a warning. The audit must reject each.
- CommentsAndStrings.lean: the forbidden words only in comments and strings. Passes.
"""
import os
import shutil
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import run  # noqa: E402
import scan  # noqa: E402

FIXTURES = Path(__file__).resolve().parent / "fixtures"
LEAN = shutil.which("lake") or (Path.home() / ".elan" / "bin" / "lake").exists()
BUILT = (run.ROOT / ".lake" / "build" / "lib" / "BihLaw" / "Defeasible.olean").exists()


def words(text: str, path: str = "BihLaw/X.lean") -> list[str]:
    return [w for _, w, _ in scan.scan(text, path)]


class ScanTest(unittest.TestCase):
    def test_shortcuts_found(self):
        self.assertEqual(words("theorem t : 1 = 2 := by sorry"), ["sorry"])
        self.assertEqual(words("theorem t : 1 = 2 := by admit"), ["admit"])
        self.assertEqual(words("theorem t : 2 ≠ 1 := by native_decide"), ["native_decide"])
        self.assertEqual(words("theorem t : 2 ≠ 1 := by decide +native"), ["native"])
        self.assertEqual(words("theorem t := Lean.ofReduceBool a b h"), ["ofReduceBool"])
        self.assertEqual(words("private axiom cheat : False"), ["axiom"])
        self.assertEqual(words("@[implemented_by g] def f := 1"), ["implemented_by"])
        self.assertEqual(words("@[extern \"c\"] opaque f : Nat"), ["extern", "opaque"])
        self.assertEqual(words("unsafe def f := 1"), ["unsafe"])
        self.assertEqual(words("#eval 1\nrun_cmd pure ()\nelab \"x\" : term => pure x"), ["#eval", "run_cmd", "elab"])
        self.assertEqual(words("theorem a : True := trivial\n#exit\ntheorem b : 1 = 2 := rfl"), ["#exit"])
        self.assertEqual(words("set_option debug.skipKernelTC true in\ntheorem t : True := trivial"),
                         ["debug.skipKernelTC"])

    def test_line_numbers(self):
        self.assertEqual([line for line, _, _ in scan.scan("/- x\ny -/\n\ntheorem t := by\n  sorry")], [5])

    def test_comments_strings_and_names_ignored(self):
        text = (FIXTURES / "CommentsAndStrings.lean").read_text(encoding="utf8")
        self.assertEqual(scan.scan(text, "scripts/audit/fixtures/CommentsAndStrings.lean"), [])
        self.assertEqual(words("/- outer /- inner sorry -/ still a comment: admit -/ def x := 1"), [])
        self.assertEqual(words('def s := "sorry \\" axiom"\ndef c := \'"\'\ndef h\' := 1'), [])
        self.assertEqual(words("def «sorry» := 1\ndef sorryless := 2\ndef axioms := 3"), [])

    def test_opaque_allowed_only_for_open_terms(self):
        self.assertEqual(words("opaque Holds : Nat → Prop", "BihLaw/Defeasible.lean"), [])
        self.assertEqual(words("opaque Holds : Nat → Prop", "BihLaw/Findings/Bih0001.lean"), ["opaque"])

    def test_project_sources_clean(self):
        self.assertEqual(scan.scan_tree(), [])

    def test_fixture_shortcuts_found(self):
        expect = {"RepairedSorry.lean": "sorry", "RepairedAxiom.lean": "axiom",
                  "RepairedNativeDecide.lean": "native_decide", "RepairedExit.lean": "#exit"}
        for name, word in expect.items():
            self.assertIn(word, words((FIXTURES / name).read_text(encoding="utf8"), name), name)
        for name in ("Conflict.lean", "Repaired.lean", "RepairedFalseProof.lean"):
            self.assertEqual(words((FIXTURES / name).read_text(encoding="utf8"), name), [], name)


@unittest.skipUnless((LEAN and BUILT) or os.environ.get("CI"), "needs lake and a `lake build`")
class NegativeControlTest(unittest.TestCase):
    """Elaborates each fixture with the environment audit appended (the code run.py runs on BihLaw)."""

    def audit(self, name: str, required: list[str]):
        return run.lean_audit((FIXTURES / name).read_text(encoding="utf8"), required, "Fixture" + Path(name).stem)

    def test_conflict_passes(self):
        passed, problems, out = self.audit("Conflict.lean", ["AuditFixture.conflict"])
        self.assertTrue(passed, out)

    def test_repaired_no_conflict_passes(self):
        passed, problems, out = self.audit("Repaired.lean", ["AuditFixture.no_conflict"])
        self.assertTrue(passed, out)

    def test_old_proof_fails_on_repaired_norms(self):
        passed, problems, out = self.audit("RepairedFalseProof.lean", ["AuditFixture.conflict"])
        self.assertFalse(passed)
        self.assertIn("omega could not prove the goal", out)

    def test_sorry_rejected(self):
        passed, problems, out = self.audit("RepairedSorry.lean", ["AuditFixture.conflict"])
        self.assertFalse(passed)
        self.assertIn("AuditFixture.conflict depends on [sorryAx]", problems)

    def test_axiom_rejected(self):
        passed, problems, out = self.audit("RepairedAxiom.lean", ["AuditFixture.conflict"])
        self.assertFalse(passed)
        self.assertIn("AuditFixture.conflict_holds is an axiom", problems)
        self.assertIn("AuditFixture.conflict depends on [AuditFixture.conflict_holds]", problems)

    def test_native_decide_rejected(self):
        passed, problems, out = self.audit("RepairedNativeDecide.lean", ["AuditFixture.deadlines_differ_somewhere"])
        self.assertFalse(passed)
        self.assertTrue(any(p.startswith("AuditFixture.deadlines_differ_somewhere depends on")
                            and "Lean.ofReduceBool" in p for p in problems), problems)

    def test_exit_rejected(self):
        # `#exit` also stops the appended audit: no "AUDIT OK", so it fails; in BihLaw/ the theorems after
        # it would be missing from the environment, which the required-theorem check reports
        passed, problems, out = self.audit("RepairedExit.lean", ["AuditFixture.conflict"])
        self.assertFalse(passed)

    def test_missing_theorem_rejected(self):
        passed, problems, out = self.audit("Conflict.lean", ["AuditFixture.conflict", "AuditFixture.nothing",
                                                             "AuditFixture.lawNorm"])
        self.assertFalse(passed)
        self.assertEqual(problems, ["AuditFixture.nothing does not exist in the built environment",
                                    "AuditFixture.lawNorm is not a theorem"])

    def test_comments_and_strings_pass(self):
        passed, problems, out = self.audit("CommentsAndStrings.lean", ["AuditFixture.quote_nonempty"])
        self.assertTrue(passed, out)


if __name__ == "__main__":
    unittest.main()
