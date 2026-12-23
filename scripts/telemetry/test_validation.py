"""GitHub Actions runs every check, cheap ones first; delivery sessions a part of them (MH-954, MH-1154).

  python3 -m unittest discover -s scripts/telemetry

The list is scripts/check_all.py `STEPS`. These tests fail when the workflow gets a check of its own, when a stage is
not run in CI, when a check that CI had before MH-954 is lost, or when the skills stop calling the preflight."""
import contextlib
import io
import json
import os
import re
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from unittest import mock

ROOT = Path(__file__).resolve().parent.parent.parent
sys.path.insert(0, str(ROOT / "scripts"))

import check_all  # noqa: E402
import check_json  # noqa: E402

CI = (ROOT / ".github/workflows/ci.yml").read_text(encoding="utf8")
SKILL = (ROOT / ".claude/skills/deliver-issue/SKILL.md").read_text(encoding="utf8")
NIGHTLY = (ROOT / ".github/workflows/nightly.yml").read_text(encoding="utf8")
CREATE_PR = (ROOT / ".claude/skills/create-pr/SKILL.md").read_text(encoding="utf8")

# Every check command of .github/workflows/ci.yml before MH-954 (bb9cec5f).
CI_BEFORE = [
    "lake build",
    "python3 scripts/audit/run.py",
    "python3 -m unittest discover -s scripts/audit",
    "python3 -m unittest discover -s scripts/corpus",
    "python3 scripts/corpus/validity.py",
    "python3 scripts/corpus/validity_lean.py --check",
    "python3 -m unittest discover -s scripts/lint",
    "python3 -m unittest discover -s scripts/schema",
    "python3 -m unittest discover -s scripts/benchmark",
    "python3 scripts/discovery/run.py --check",
    "python3 -m unittest discover -s scripts/discovery",
    "python3 scripts/screening/check.py --stale",
    "python3 -m unittest discover -s scripts/screening",
    "python3 scripts/ledger/ledger.py --check",
    "python3 -m unittest discover -s scripts/ledger",
    "python3 -m unittest discover -s scripts/maintenance",
    "python3 scripts/bulk/batch.py check --all",
    "python3 -m unittest discover -s scripts/bulk",
    "python3 -m unittest discover -s scripts/telemetry",
    "python3 -m unittest discover -s scripts/site",
    "python3 scripts/legal_review/packets.py --check",
    "python3 -m unittest discover -s scripts/legal_review",
    "python3 -m unittest discover -s scripts/lexifina",
    "python3 -m unittest discover -s scripts/intel",
    "python3 -m unittest discover -s scripts/backlog",
    "python3 scripts/check_findings.py",
    "python3 scripts/render_report.py --check",
]
STEP = check_all.Step


class Manifest(unittest.TestCase):
    def test_every_earlier_ci_command_is_a_step(self):
        ours = [s.cmd for s in check_all.STEPS]
        for cmd in CI_BEFORE:
            self.assertEqual(ours.count(cmd), 1, cmd)

    def test_every_test_folder_is_a_step(self):
        ours = {s.cmd for s in check_all.STEPS}
        for folder in {p.parent.relative_to(ROOT / "scripts").as_posix() for p in (ROOT / "scripts").rglob("test_*.py")
                       if "fixtures" not in p.parts}:
            self.assertIn(check_all.tests(folder), ours, folder)

    def test_steps_are_well_formed(self):
        names = [s.name for s in check_all.STEPS]
        self.assertEqual(len(set(names)), len(names))
        self.assertEqual({s.stage for s in check_all.STEPS}, set(check_all.STAGES))
        self.assertEqual(check_all.PREFLIGHT, check_all.STAGES[:2])
        self.assertFalse([s for s in check_all.STEPS if s.stage != "lean" and "lake" in s.cmd])
        self.assertEqual([s.name for s in check_all.STEPS if s.stage == "lean"][0], "lake build")

    def test_verification_does_not_run_a_generator(self):
        writes = {cmd for _, cmd in check_all.REGENERATE}
        self.assertFalse(writes & {s.cmd for s in check_all.STEPS})

    def test_every_generated_file_is_verified(self):
        ours = {s.cmd for s in check_all.STEPS}
        for g in check_all.integrate.GENERATORS:
            if g.name != "lint lean":   # check_findings.py compares the lint modules (check_lint)
                self.assertIn(g.check, ours, g.name)

    def test_known_expensive_or_lean_steps_are_not_in_the_preflight(self):
        late = {s.name for s in check_all.STEPS if s.stage not in check_all.PREFLIGHT}
        self.assertLessEqual({"lake build", "audit", "audit tests", "discovery tests", "corpus tests"}, late)


class Workflow(unittest.TestCase):
    def test_ci_runs_every_stage_in_order_and_no_check_of_its_own(self):
        runs = [cmd for cmd in re.findall(r"(?m)^\s+(?:- )?(?:run: )?(.*\b(?:python3|lake|lean)\b .*)$", CI)
                if not cmd.lstrip().startswith("#")]
        self.assertEqual(runs, ["python3 scripts/check_all.py --preflight",
                                *(f"python3 scripts/check_all.py --stage {s}" for s in check_all.STAGES[2:])])

    def test_ci_cannot_pass_over_a_failure(self):
        for word in ("continue-on-error", "|| true", "--no-build", "--regenerate"):
            self.assertNotIn(word, CI)
        self.assertNotRegex(CI, r"(?m)^\s+(- )?if:")

    def test_ci_fails_before_lean_is_installed_and_when_a_check_writes(self):
        self.assertLess(CI.index("--preflight"), CI.index("elan-init.sh"))
        self.assertIn("run: git diff --exit-code", CI)


    def test_the_nightly_build_runs_everything_without_a_cache(self):
        self.assertIn("run: python3 scripts/check_all.py\n", NIGHTLY)
        for word in ("actions/cache", "continue-on-error", "--no-build", "self-hosted"):
            self.assertNotIn(word, NIGHTLY)


class Changed(unittest.TestCase):
    def test_paths_to_modules(self):
        for path, module in (("BihLaw/Findings/Bih0001.lean", "BihLaw.Findings.Bih0001"), ("BihLaw.lean", "BihLaw"),
                             ("vendor/lexifina/Logic/A.lean", "Logic.A"), ("vendor/LexifinaCompat.lean", "LexifinaCompat"),
                             ("scripts/audit/fixtures/Bad.lean", None), ("lakefile.lean", None), ("BihLaw/x.md", None)):
            self.assertEqual(check_all.lean_module(path), module, path)

    def test_changed_modules_committed_or_not_without_index_and_deleted_ones(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)

            def git(*args):
                subprocess.run(["git", "-c", "user.name=t", "-c", "user.email=t@t", *args], cwd=root, check=True,
                               capture_output=True)

            def write(name, text):
                (root / name).parent.mkdir(parents=True, exist_ok=True)
                (root / name).write_text(text, encoding="utf8")

            git("init", "-q", "-b", "main")
            for name in ("Same", "Gone", "Edited"):
                write(f"BihLaw/{name}.lean", "def a := 1\n")
            write("BihLaw/Findings.lean", "import BihLaw.Same\n")
            git("add", "-A")
            git("commit", "-qm", "base")
            git("checkout", "-qb", "work")
            write("BihLaw/New.lean", "import BihLaw.Same\ntheorem t : True := trivial\n")
            write("BihLaw/Findings.lean", "/-! Index.\nTwo lines. -/\nimport BihLaw.Same\nimport BihLaw.New\n")
            git("rm", "-q", "BihLaw/Gone.lean")
            git("add", "-A")
            git("commit", "-qm", "work")
            write("BihLaw/Edited.lean", "def a := 2\n")
            write("BihLaw/Untracked.lean", "def b := 2\n")
            self.assertEqual(check_all.changed_modules(root, "main"),
                             (["BihLaw.Edited", "BihLaw.New", "BihLaw.Untracked"], ["BihLaw.Findings"]))
            with self.assertRaises(subprocess.CalledProcessError):   # never "nothing changed" without a base
                check_all.changed_modules(root, "origin/main")


class Skills(unittest.TestCase):
    def test_sessions_regenerate_build_what_they_changed_and_push_through_the_preflight(self):
        self.assertIn("python3 scripts/check_all.py --regenerate\n", SKILL)
        self.assertIn("python3 scripts/check_all.py --changed\n", SKILL)
        self.assertNotIn("python3 scripts/check_all.py\n", SKILL)   # the full validation is CI's (MH-1154)
        push = "python3 scripts/check_all.py --preflight && git push"
        self.assertIn(push, SKILL)
        self.assertIn(push, CREATE_PR)
        for text in (SKILL, CREATE_PR):   # no push without it
            self.assertEqual(text.count("git push"), text.count(push))


class Running(unittest.TestCase):
    def verify(self, steps, stages=check_all.STAGES, **kw):
        out = io.StringIO()
        with tempfile.TemporaryDirectory() as tmp, contextlib.redirect_stdout(out), \
                mock.patch.object(check_all, "STEPS", steps), \
                mock.patch.dict(os.environ, {"GITHUB_STEP_SUMMARY": tmp + "/summary", "GITHUB_ACTIONS": "true"}):
            code = check_all.verify(stages, Path(tmp), **kw)
            summary = Path(tmp, "summary").read_text(encoding="utf8")
        return code, out.getvalue(), summary

    def test_all_failures_of_a_stage_are_reported_and_later_stages_do_not_run(self):
        code, out, summary = self.verify([
            STEP("a", "fast", "echo first problem; exit 3", ""), STEP("b", "fast", "echo fine", ""),
            STEP("c", "fast", "echo second problem; exit 1", ""), STEP("d", "tests", "echo EXPENSIVE", ""),
            STEP("e", "lean", "echo EXPENSIVE", "")])
        self.assertEqual(code, 1)
        for text in ("first problem", "second problem", "2 failed: a, c", "not run, because an earlier check failed: d, e",
                     "::error title=Check failed: a::", "::error title=Check failed: c::"):
            self.assertIn(text, out)
        self.assertNotIn("EXPENSIVE", out)
        self.assertIn("| d | not run | |", summary)

    def test_failed_build_stops_the_lean_stage(self):
        with mock.patch.object(check_all, "shell_command", lambda c: "exit 1" if c == "lake build" else c):
            code, out, _ = self.verify([STEP("build", "lean", "lake build", ""), STEP("audit", "lean", "echo AUDITED", "")])
        self.assertEqual(code, 1)
        self.assertNotIn("AUDITED", out)

    def test_passing(self):
        code, out, summary = self.verify([STEP("a", "fast", "echo fine", ""), STEP("b", "lean", "echo $CI", "")])
        self.assertEqual(code, 0)
        self.assertIn("all checks passed", out)
        self.assertIn("| b | ok |", summary)

    def test_regenerate_is_refused_in_ci(self):
        with mock.patch.dict(os.environ, {"GITHUB_ACTIONS": "true"}), contextlib.redirect_stdout(io.StringIO()):
            self.assertEqual(check_all.regenerate(), 2)


class Json(unittest.TestCase):
    """The invalid JSON two merged branches left in findings/findings.json, and its relatives."""

    def test_lost_comma_and_conflict_marker_are_located(self):
        self.assertEqual(check_json.check_text("findings/findings.json", '[\n {"id": "BIH-0001"}\n {"id": "BIH-0002"}\n]'),
                         ["findings/findings.json:3:2: invalid JSON: Expecting ',' delimiter"])
        self.assertIn("a.json:2:1", check_json.check_text("a.json", '[\n<<<<<<< HEAD\n1]')[0])

    def test_json_lines_name_the_line(self):
        self.assertIn("a.jsonl:3:1", check_json.check_text("a.jsonl", '{"a": 1}\n\n}\n')[0])
        self.assertEqual(check_json.check_text("a.jsonl", '{"a": "x\u2028y"}\n'), [])

    def test_repeated_keys_and_ids(self):
        self.assertIn("repeated key 'a'", check_json.check_text("a.json", '{"a": 1, "a": 2}')[0])
        twice = json.dumps([{"id": "BIH-0001"}, {"id": "BIH-0001"}])
        self.assertEqual(check_json.check_text("findings/findings.json", twice),
                         ["findings/findings.json: duplicate id BIH-0001"])

    def test_article_entries(self):
        self.assertTrue(check_json.check_text("corpus/x/y/articles.jsonl", '{"article": "čl. 1", "paragraphs": "a"}'))
        self.assertEqual(check_json.check_text("corpus/x/y/articles.jsonl", '{"article": "čl. 1", "paragraphs": ["a"]}'), [])


if __name__ == "__main__":
    unittest.main()
