"""The split method stays complete and routed, the helpers keep blind review blind (MH-637).

  python3 -m unittest discover -s scripts/telemetry
"""
import json
import os
import re
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent
sys.path.insert(0, str(ROOT / "scripts"))
sys.path.insert(0, str(ROOT / "scripts/telemetry"))

import check_all  # noqa: E402
import context_size  # noqa: E402
import sessions  # noqa: E402
import show  # noqa: E402

METHOD = ROOT / "docs/method"
SKILL = (ROOT / ".claude/skills/deliver-issue/SKILL.md").read_text(encoding="utf8")
CORE = (ROOT / "docs/method.md").read_text(encoding="utf8")

# Every heading and bold lead of docs/method.md before the split (e956a661), and the module that holds it now.
OLD_SECTIONS = {
    "## What counts as a conflict": "conflicts.md",
    "## Applicable analysis in every candidate search": "candidates.md",
    "**The coverage ledger (MH-507).**": "candidates.md",
    "**Bulk runs (MH-508).**": "candidates.md",
    "**Retrospective sweep (MH-509).**": "candidates.md",
    "## Formalizing a candidate": "formalizing.md",
    "## Exceptions, priority rules and open terms": "formalizing.md",
    "**Exceptions.**": "formalizing.md",
    "**Priority data.**": "formalizing.md",
    "**Open terms.**": "formalizing.md",
    "**Finite-case search (MH-348).**": "search-tools.md",
    "**Joint compliance (MH-352, experimental).**": "search-tools.md",
    "**Threshold-grid search (MH-351).**": "search-tools.md",
    "**Deterministic discovery (MH-355, MH-374, MH-383, MH-387, MH-394, pilot).**": "discovery.md",
    "## Temporal scope": "temporal.md",
    "**Generated dates (MH-368).**": "temporal.md",
    "**Four dates, kept apart.**": "temporal.md",
    "**Evidence, and unknown dates.**": "temporal.md",
    "**Dating a norm.**": "temporal.md",
    "**What it proves.**": "temporal.md",
    "## Maintenance: amendments": "maintenance.md",
    "## Cross-check": "cross-check.md",
    "**Dead rules and impossible duties (MH-357).**": "cross-check.md",
    "**Definition defects (MH-363).**": "cross-check.md",
    "## Proof integrity": "formalizing.md",
    "**Axioms and open terms differ.**": "formalizing.md",
    "## Recording a finding": "findings.md",
    "## Defects other than conflicts": "defects.md",
    "**Proof predicates (MH-357, MH-363).**": "defects.md",
    "**Formalizing a dead rule or an impossible duty**": "defects.md",
    "**Formalizing a definition defect**": "defects.md",
    "**Definition circles**": "defects.md",
    "## Four separate axes": "findings.md",
    "## Mechanical errors": "mechanical-errors.md",
}

# The per-type procedures the skill held before, now the "Procedure" sections of the modules.
PROCEDURES = {
    "## Procedure: sources and ingest": "corpus-work.md",
    "## Procedure: extract norms": "corpus-work.md",
    "## Procedure: find candidates": "candidates.md",
    "## Procedure: bulk and retrospective runs": "candidates.md",
    "## Procedure: certify": "formalizing.md",
    "## Procedure: cross-check": "cross-check.md",
    "## Procedure: maintenance": "maintenance.md",
}


def modules() -> dict[str, str]:
    return {p.name: p.read_text(encoding="utf8") for p in METHOD.glob("*.md") if p.name != "README.md"}


class MethodSplit(unittest.TestCase):
    def test_every_old_section_is_in_its_module_once(self):
        mods = modules()
        for heading, module in {**OLD_SECTIONS, **PROCEDURES}.items():
            holders = [m for m, text in mods.items()
                       if re.search(r"(?m)^(- )?" + re.escape(heading) + r"( |$)", text)]
            self.assertEqual(holders, [module], heading)

    def test_honesty_rules_stay_in_the_core(self):
        self.assertIn("## Honesty rules", CORE)
        self.assertIn("A wrong certified finding costs more than a missed one.", CORE)

    def test_core_lists_every_module_and_only_existing_ones(self):
        listed = set(re.findall(r"`docs/method/([a-z-]+\.md)`", CORE))
        self.assertEqual(listed, set(modules()))

    def test_section_map_names_every_module(self):
        readme = (METHOD / "README.md").read_text(encoding="utf8")
        for module in set(OLD_SECTIONS.values()) | set(PROCEDURES.values()):
            self.assertIn(f"`{module}`", readme, module)

    def test_skill_routes_every_type_to_existing_modules(self):
        rows = context_size.routing(SKILL)
        for kind in ("Sources / ingest", "Extract norms", "Find candidates", "Bulk and retrospective runs",
                     "Certify", "Cross-check: BIH-…", "Maintenance", "Plan"):
            self.assertIn(kind, rows)
            self.assertTrue(rows[kind][0], kind)
        cited = set(re.findall(r"`([a-z-]+\.md)`", SKILL)) - {"SKILL.md"}
        for name in cited:
            self.assertTrue((METHOD / name).exists() or name in ("README.md",), name)

    def test_each_procedure_module_is_read_first_by_its_type(self):
        rows = context_size.routing(SKILL)
        first = {"Sources / ingest": "corpus-work.md", "Extract norms": "corpus-work.md",
                 "Find candidates": "candidates.md", "Bulk and retrospective runs": "candidates.md",
                 "Certify": "formalizing.md", "Cross-check: BIH-…": "cross-check.md", "Maintenance": "maintenance.md"}
        for kind, module in first.items():
            self.assertEqual(Path(rows[kind][0][0]).name, module, kind)

    def test_cross_check_type_reads_the_blind_rule(self):
        mandatory = [Path(m).name for m in context_size.routing(SKILL)["Cross-check: BIH-…"][0]]
        self.assertIn("cross-check.md", mandatory)
        self.assertIn("does not open the first", CORE.replace("\n", " "))

    def test_no_reference_to_a_missing_module(self):
        for path in [ROOT / "CLAUDE.md", ROOT / "AGENTS.md", ROOT / "docs/roadmap.md", ROOT / "README.md",
                     *METHOD.glob("*.md"), ROOT / "docs/method.md", *(ROOT / "scripts").rglob("*.py")]:
            for name in re.findall(r"docs/method/([A-Za-z-]+\.md)", path.read_text(encoding="utf8")):
                self.assertTrue((METHOD / name).exists(), f"{path}: docs/method/{name}")


class BlindView(unittest.TestCase):
    FINDING = {"id": "BIH-9999", "title": "claim", "kind": "duty_conflict", "scope": "intra_act",
               "status": "candidate", "explanation": "SECRET", "explanation_bs": "SECRET",
               "lean": {"module": "BihLaw.Findings.Bih9999", "theorem": "SECRET"},
               "open_terms": [{"term": "SECRET"}], "defect": {"rule_norm": 1},
               "norms": [{"jurisdiction": "state", "act": "Zakon", "gazette": "1/01", "article": "čl. 1",
                          "url": "https://x", "quote": "SECRET quote", "rank": "law"}]}

    def test_blind_view_hides_the_first_formalization(self):
        out = json.dumps(show.blind(self.FINDING), ensure_ascii=False)
        self.assertNotIn("SECRET", out)
        self.assertNotIn("Bih9999", out)
        self.assertIn("čl. 1", out)
        self.assertIn("rule_norm", out)

    def test_blind_refuses_hidden_fields(self):
        code = subprocess.run([sys.executable, str(ROOT / "scripts/show.py"), "finding", "BIH-0007", "--blind",
                               "--fields", "explanation"], capture_output=True, text=True).returncode
        self.assertEqual(code, 2)


class CheckAll(unittest.TestCase):
    def test_every_ci_command_is_run_by_check_all(self):
        ci = (ROOT / ".github/workflows/ci.yml").read_text(encoding="utf8")
        commands = [line.strip() for line in re.findall(r"(?m)^\s+(?:run: )?(python3 .+)$", ci)]
        ours = " && ".join(cmd for _, cmd in check_all.SKILL_STEPS + check_all.CI_STEPS)
        for cmd in commands:
            self.assertIn(cmd, ours, cmd)

    def test_skill_check_commands_are_run(self):
        for script in ("scripts/audit/run.py", "scripts/check_findings.py", "scripts/screening/check.py",
                       "scripts/render_report.py --check", "scripts/ledger/ledger.py --check"):
            self.assertIn(script, " ".join(cmd for _, cmd in check_all.SKILL_STEPS))
            self.assertIn(script.split()[0], SKILL)


class Progress(unittest.TestCase):
    def test_line_goes_on_top_of_the_list(self):
        import progress
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "progress.md"
            path.write_text("# Progress\n\nOne line per finished issue.\n\n- 2026-12-18 · MH-1 · old\n", encoding="utf8")
            line = progress.add(path, "MH-2", "new  work", "2026-12-19")
            self.assertEqual(line, "- 2026-12-19 · MH-2 · new work")
            self.assertEqual(path.read_text(encoding="utf8").splitlines()[4:6], [line, "- 2026-12-18 · MH-1 · old"])


class Sessions(unittest.TestCase):
    def test_reads_a_runner_log_without_copying_text(self):
        with tempfile.TemporaryDirectory() as tmp:
            log = Path(tmp) / "MH-1-2026-12-19T07-04-54-061Z-claude.jsonl"
            lines = [
                {"type": "system", "subtype": "init", "session_id": "s1"},
                {"type": "assistant", "message": {"usage": {"input_tokens": 2, "cache_creation_input_tokens": 100,
                                                            "cache_read_input_tokens": 50},
                                                  "content": [{"type": "tool_use", "id": "t1", "name": "Bash",
                                                               "input": {"command": "cat docs/method.md"}}]}},
                {"type": "user", "message": {"content": [{"type": "tool_result", "tool_use_id": "t1",
                                                          "content": "x" * 1000}]}},
                {"type": "result", "subtype": "success", "num_turns": 3, "duration_ms": 120000,
                 "total_cost_usd": 1.0, "usage": {"input_tokens": 5, "cache_creation_input_tokens": 200,
                                                  "cache_read_input_tokens": 900, "output_tokens": 40}},
            ]
            log.write_text("\n".join(json.dumps(x) for x in lines) + "\n", encoding="utf8")
            transcripts = Path(tmp) / "t"
            transcripts.mkdir()
            (transcripts / "s1.jsonl").write_text(json.dumps({"type": "user", "message": {"content":
                'Deliver Linear issue MH-1 ("Unsko-sanski kanton: certify (batch 6)") unattended, …'}}) + "\n")
            row = sessions.read_log(log, transcripts)
        self.assertEqual((row["status"], row["turns"], row["minutes"]), ("success", 3, 2.0))
        self.assertEqual((row["first_ctx"], row["cache_read"], row["output"]), (152, 900, 40))
        self.assertEqual((row["instr_chars"], row["tool_chars"]), (1000, 1000))
        self.assertEqual(row["kind"], "certify")

    def test_kinds(self):
        self.assertEqual(sessions.kind_of("Cross-check: BIH-0001, BIH-0002"), "cross-check")
        self.assertEqual(sessions.kind_of("Find candidates: labour"), "candidates")
        self.assertEqual(sessions.kind_of("Extract norms: labour"), "extract")
        self.assertEqual(sessions.kind_of(None), "unknown")


if __name__ == "__main__":
    unittest.main()
