"""Tests and negative controls for applicable-analysis records (MH-506): python3 -m unittest discover -s scripts/screening

The fixture tree (fixtures/tree) is a fictional act, findings and one record that passes; each test breaks one thing
in a copy of it and expects the checker to say so. The repository's own records must pass too."""
import copy
import json
import os
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from unittest import mock

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check  # noqa: E402

TREE = HERE / "fixtures/tree"
RECORD = "documentation/screening/mh-9001.json"


class Base(unittest.TestCase):
    def setUp(self):
        self.tmp = Path(tempfile.mkdtemp())
        self.root = self.tmp / "tree"
        shutil.copytree(TREE, self.root)
        self.rec = json.loads((self.root / RECORD).read_text(encoding="utf8"))

    def tearDown(self):
        shutil.rmtree(self.tmp)

    def errors(self, rec=None, stale=None):
        if rec is not None:
            (self.root / RECORD).write_text(json.dumps(rec, ensure_ascii=False), encoding="utf8")
        return check.check_all(self.root, stale)

    def fails(self, rec, *words):
        errs = self.errors(rec)
        self.assertTrue(errs, "expected a problem")
        joined = "\n".join(errs)
        for w in words:
            self.assertIn(w, joined)
        return errs

    def entry(self, rec, tech, i=0):
        return rec["techniques"][tech][i]


class Passing(Base):
    def test_repository_records_pass(self):
        self.assertEqual(check.check_all(check.ROOT), [])

    def test_fixture_passes(self):
        self.assertEqual(self.errors(), [])

    def test_every_technique_in_method_is_checked(self):
        method = (check.ROOT / "docs/method/candidates.md").read_text(encoding="utf8")
        for t in check.TECHNIQUES:
            self.assertTrue(f"`{t}`" in method, f"docs/method/candidates.md does not name technique `{t}`")

    def test_skeleton_must_be_filled(self):
        sk = check.skeleton("MH-9001", ["fixture/zakon-o-primjeru"], root=self.root)
        self.assertEqual(set(sk["techniques"]), set(check.TECHNIQUES))
        self.fails(sk, "state `todo`")

    def test_older_unlisted_finding_is_exempt(self):
        # BIH-9102 was found before ENFORCED_FROM and has no record: no problem (fixture passes).
        self.assertLess("2026-12-10", check.ENFORCED_FROM)


class Completeness(Base):
    def test_missing_technique(self):
        rec = copy.deepcopy(self.rec)
        del rec["techniques"]["joint_compliance"]
        self.fails(rec, "technique `joint_compliance` is missing")

    def test_unknown_state(self):
        rec = copy.deepcopy(self.rec)
        self.entry(rec, "gap")["state"] = "clean"
        self.fails(rec, "state `clean`")

    def test_note_required(self):
        rec = copy.deepcopy(self.rec)
        self.entry(rec, "finite_case")["note"] = ""
        self.fails(rec, "`note`")

    def test_unsupported_names_its_provisions(self):
        rec = copy.deepcopy(self.rec)
        self.entry(rec, "threshold_grid", 1)["provisions"] = []
        self.fails(rec, "`provisions`")

    def test_deferred_needs_an_issue(self):
        rec = copy.deepcopy(self.rec)
        del self.entry(rec, "gap")["issue"]
        self.fails(rec, "deferred needs the `issue`")

    def test_semantic_reading_is_never_skipped(self):
        rec = copy.deepcopy(self.rec)
        rec["techniques"]["semantic"] = [{"state": "not_applicable", "note": "tools found nothing"}]
        self.fails(rec, "always applicable")

    def test_file_name_matches_issue(self):
        rec = copy.deepcopy(self.rec)
        rec["issue"] = "MH-9009"
        self.fails(rec, "name the file mh-9009.json")


class Evidence(Base):
    def test_grid_search_cites_its_artifact(self):
        rec = copy.deepcopy(self.rec)
        self.entry(rec, "threshold_grid")["evidence"] = []
        self.fails(rec, "cites the artifact")

    def test_definition_search_lists_the_command(self):
        rec = copy.deepcopy(self.rec)
        rec["techniques"]["definition_defect"] = [{"state": "searched_no_defect", "provisions": ["čl. 1"],
                                                    "note": "read", "evidence": ["documentation/review/definitions.md"]}]
        self.fails(rec, "scripts/corpus/definitions.py")
        rec["techniques"]["definition_defect"][0]["command"] = ["python3 scripts/corpus/definitions.py corpus/fixture/zakon-o-primjeru"]
        self.assertEqual(self.errors(rec), [])

    def test_evidence_must_exist(self):
        rec = copy.deepcopy(self.rec)
        self.entry(rec, "threshold_grid")["evidence"].append("scripts/discovery/schedules/missing.json")
        self.fails(rec, "does not exist")

    def test_act_needs_norms(self):
        rec = copy.deepcopy(self.rec)
        rec["acts"][0]["dir"] = "fixture/nema"
        self.fails(rec, "no norms.jsonl")


class Findings(Base):
    def test_lint_entries_stay_separate(self):
        rec = copy.deepcopy(self.rec)
        self.entry(rec, "semantic")["findings"].append("LINT-00001")
        self.fails(rec, "lint entry")

    def test_kind_must_match_technique(self):
        rec = copy.deepcopy(self.rec)
        self.entry(rec, "dead_rule", 1)["related"] = ["BIH-9101"]
        self.fails(rec, "does not produce")

    def test_new_finding_must_be_from_this_issue(self):
        rec = copy.deepcopy(self.rec)
        self.entry(rec, "semantic")["findings"].append("BIH-9102")
        self.fails(rec, "list it under `related`")

    def test_unknown_finding(self):
        rec = copy.deepcopy(self.rec)
        self.entry(rec, "semantic")["findings"].append("BIH-9999")
        self.fails(rec, "not in findings/findings.json")

    def test_found_lists_something(self):
        rec = copy.deepcopy(self.rec)
        self.entry(rec, "semantic")["findings"] = []
        self.fails(rec, "`found` lists")

    def test_only_found_lists_findings(self):
        rec = copy.deepcopy(self.rec)
        self.entry(rec, "impossible_duty")["related"] = ["BIH-9103"]
        self.fails(rec, "only a `found` entry")

    def test_joint_compliance_has_no_finding_kind(self):
        rec = copy.deepcopy(self.rec)
        rec["techniques"]["joint_compliance"] = [{"state": "found", "provisions": ["čl. 1"], "note": "x",
                                                  "evidence": ["BihLaw/Discovery/Primjer.lean"], "related": ["BIH-9101"]}]
        self.fails(rec, "no finding kind")

    def test_new_finding_needs_its_issue_record(self):
        rec = copy.deepcopy(self.rec)
        rec["techniques"]["semantic"] = [{"state": "searched_no_defect", "provisions": ["čl. 1–2"], "note": "read"}]
        self.fails(rec, "BIH-9101: found in MH-9001")

    def test_ledger_fields_pass_when_well_formed(self):
        rec = copy.deepcopy(self.rec)
        e = self.entry(rec, "impossible_duty")
        e.update({"whole_act": True, "acts": ["fixture/zakon-o-primjeru"], "replaces": ["MH-9000"]})
        rec["techniques"]["amendment_regression"] = [{"state": "not_applicable", "note": "one version"}]
        self.assertEqual(self.errors(rec), [])

    def test_ledger_fields_are_checked(self):
        rec = copy.deepcopy(self.rec)
        e = self.entry(rec, "impossible_duty")
        e.update({"whole_act": "yes", "acts": ["fixture/drugi"], "replaces": ["9000"]})
        self.entry(rec, "gap")["whole_act"] = True
        self.fails(rec, "`whole_act` is true or false", "`acts` lists act dirs", "`replaces` lists issue ids",
                   "a deferred entry covers nothing yet")

    def test_amendment_regression_search_cites_its_command(self):
        rec = copy.deepcopy(self.rec)
        rec["techniques"]["amendment_regression"] = [{"state": "searched_no_defect", "provisions": ["1/26"],
                                                      "note": "x"}]
        self.fails(rec, "scripts/lint/amendment.py")
        for command in ("python3 scripts/lint/amendment.py fixture/x", "python3 scripts/maintenance/delta.py --issue MH-1"):
            rec["techniques"]["amendment_regression"][0]["command"] = [command]
            self.assertFalse([e for e in self.errors(rec) if "amendment_regression" in e])  # MH-510: either run

    def test_record_missing_entirely(self):
        (self.root / RECORD).unlink()
        errs = self.errors()
        self.assertTrue(any(e.startswith("BIH-9101") for e in errs))


class Coverage(Base):
    def test_stale_record_warns_only(self):
        norms = self.root / "corpus/fixture/zakon-o-primjeru/norms.jsonl"
        norms.write_text(norms.read_text(encoding="utf8").splitlines()[0] + "\n", encoding="utf8")
        stale: list[str] = []
        self.assertEqual(self.errors(stale=stale), [])
        self.assertEqual(len(stale), 1)

    def test_coverage_must_match_while_fresh(self):
        rec = copy.deepcopy(self.rec)
        rec["acts"][0]["coverage"]["paragraphs_unread"] = 1
        rec["acts"][0]["coverage_note"] = "x"
        self.fails(rec, "does not match coverage.py")

    def test_unread_provisions_need_a_note(self):
        norms = self.root / "corpus/fixture/zakon-o-primjeru/norms.jsonl"
        norms.write_text("\n".join(norms.read_text(encoding="utf8").splitlines()[:2]) + "\n", encoding="utf8")
        d = self.root / "corpus/fixture/zakon-o-primjeru"
        rec = copy.deepcopy(self.rec)
        rec["acts"][0]["fingerprint"] = check.fingerprint(d)
        rec["acts"][0]["coverage"] = check.coverage_counts(d, self.root)
        self.assertEqual(rec["acts"][0]["coverage"]["paragraphs_unread"], 1)
        self.fails(rec, "coverage_note")
        rec["acts"][0]["coverage_note"] = "čl. 2 not extracted; deferred to MH-9003"
        self.assertEqual(self.errors(rec), [])


class CountsCache(Base):
    """coverage_of keeps counts between runs, keyed by all they depend on."""
    def setUp(self):
        super().setUp()
        patch = mock.patch.dict(os.environ, {"COVERAGE_CACHE": str(self.tmp / "cache")})
        patch.start()
        self.addCleanup(patch.stop)
        self.act = self.root / "corpus/fixture/zakon-o-primjeru"

    def counted(self):
        """(result, acts counted afresh)"""
        with mock.patch.object(check, "coverage_counts", wraps=check.coverage_counts) as count:
            return check.coverage_of([self.act], self.root)[self.act], count.call_count

    def test_second_run_reads_the_cache(self):
        first = self.counted()
        self.assertEqual(first, (check.coverage_counts(self.act, self.root), 1))
        self.assertEqual(self.counted(), (first[0], 0))

    def test_every_file_of_the_act_counts(self):
        self.counted()
        norms = self.act / "norms.jsonl"
        norms.write_text("\n".join(norms.read_text(encoding="utf8").splitlines()[:2]) + "\n", encoding="utf8")
        self.assertEqual(self.counted(), (check.coverage_counts(self.act, self.root), 1))
        for name in ("articles.jsonl", "meta.json", "coverage.jsonl"):
            path = self.act / name
            path.write_text((path.read_text(encoding="utf8") if path.exists() else "") + "\n", encoding="utf8")
            self.assertEqual(self.counted()[1], 1, name)

    def test_changed_code_and_damaged_cache_count_again(self):
        first, _ = self.counted()
        extra = self.tmp / "code.py"
        extra.write_text("x = 1\n", encoding="utf8")
        with mock.patch.object(check, "counting_code", return_value=[extra]):
            self.assertEqual(self.counted(), (first, 1))
        for damage in ("", "[]", '{"a": 1}'):
            check.counts_cache().write_text(damage, encoding="utf8")
            self.assertEqual(self.counted(), (first, 1))

    def test_off_and_unusable_folder(self):
        with mock.patch.dict(os.environ, {"COVERAGE_CACHE": "off"}):
            self.assertEqual([self.counted()[1], self.counted()[1]], [1, 1])
        (self.tmp / "cache").write_text("a file", encoding="utf8")
        self.assertEqual(self.counted()[1], 1)

    def test_key_names_all_code_that_is_loaded(self):
        code = ("import sys; from pathlib import Path; root = Path(sys.argv[1]); sys.path.insert(0, str(root / 'scripts/corpus')); "
                "import coverage; print(*[m.__file__ for m in list(sys.modules.values()) if getattr(m, '__file__', None) "
                "and root in Path(m.__file__).parents], sep='\\n')")
        loaded = subprocess.run([sys.executable, "-c", code, str(check.ROOT)], check=True, capture_output=True, text=True).stdout
        self.assertTrue(loaded.strip())
        self.assertEqual({Path(p) for p in loaded.split("\n") if p} - set(check.counting_code()), set())


if __name__ == "__main__":
    unittest.main()
