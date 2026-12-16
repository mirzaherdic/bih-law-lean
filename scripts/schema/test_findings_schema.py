"""Tests of the finding model (MH-346): the defect kinds beside conflicts, on fictional fixtures.

  python3 -m unittest discover -s scripts/schema

Each enabled defect kind has one valid fictional finding in fixtures/defect_kinds.json. The tests show that each
passes, that dropping any field of its claim (its scope or evidence) or citing a norm that is not there fails, that
no defect kind can carry a Lean theorem or be certified, and that every finding already in findings/findings.json
still passes unchanged.
"""
import copy
import json
import re
import sys
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
sys.path.insert(0, str(ROOT / "scripts"))
import check_findings  # noqa: E402
import render_report  # noqa: E402

FIXTURES = json.loads((HERE / "fixtures" / "defect_kinds.json").read_text(encoding="utf8"))


def problems(f: dict, imports: set[str] = frozenset()) -> list[str]:
    out: list[str] = []
    check_findings.check_finding(f.get("id", "#"), f, set(imports), out)
    return out


def by_kind(kind: str) -> dict:
    return copy.deepcopy(next(f for f in FIXTURES if f["kind"] == kind))


class DefectKinds(unittest.TestCase):
    def test_every_defect_kind_has_a_fixture(self):
        self.assertEqual({f["kind"] for f in FIXTURES}, set(check_findings.DEFECT_KINDS))

    def test_fixtures_pass(self):
        for f in FIXTURES:
            with self.subTest(kind=f["kind"]):
                self.assertEqual(problems(f), [])

    def test_missing_defect_fails(self):
        for f in FIXTURES:
            f = copy.deepcopy(f)
            del f["defect"]
            with self.subTest(kind=f["kind"]):
                self.assertTrue(any("needs defect" in p for p in problems(f)))

    def test_every_claim_field_is_required(self):
        for f in FIXTURES:
            for key in check_findings.DEFECT_KINDS[f["kind"]]:
                g = copy.deepcopy(f)
                del g["defect"][key]
                with self.subTest(kind=f["kind"], field=key):
                    self.assertTrue(any(f"defect.{key}" in p or f"missing {key}" in p for p in problems(g)),
                                    problems(g))

    def test_blank_claim_fields_fail(self):
        for f in FIXTURES:
            for key, want in check_findings.DEFECT_KINDS[f["kind"]].items():
                if want in ("text", "list"):
                    g = copy.deepcopy(f)
                    g["defect"][key] = "  " if want == "text" else []
                    with self.subTest(kind=f["kind"], field=key):
                        self.assertNotEqual(problems(g), [])

    def test_gap_needs_an_explicit_domain(self):
        g = by_kind("gap")
        del g["defect"]["domain"]
        del g["defect"]["domain_norm"]
        found = problems(g)
        self.assertTrue(any("missing domain" in p for p in found))
        self.assertTrue(any("defect.domain_norm" in p for p in found))

    def test_gap_needs_the_provisions_read(self):
        g = by_kind("gap")
        g["defect"]["searched"] = ["", "čl. 1"]
        self.assertTrue(any("defect.searched" in p for p in problems(g)))

    def test_gap_needs_why_not_discretion(self):
        g = by_kind("gap")
        del g["defect"]["not_discretion"]
        self.assertTrue(any("missing not_discretion" in p for p in problems(g)))

    def test_inverted_rule_needs_a_sourced_purpose(self):
        g = by_kind("inverted_rule")
        g["defect"]["purpose"] = "da se zaštite podnosioci"  # not in the quote of purpose_norm
        self.assertTrue(any("not verbatim" in p for p in problems(g)))
        g = by_kind("inverted_rule")
        g["defect"]["purpose_norm"] = 3  # no third norm
        self.assertTrue(any("defect.purpose_norm" in p for p in problems(g)))

    def test_dead_rule_condition_is_verbatim(self):
        g = by_kind("dead_rule")
        g["defect"]["condition"] = "mlađe od 18 i starije od 65 godina"
        self.assertTrue(any("not verbatim" in p for p in problems(g)))

    def test_definition_term_and_failure(self):
        g = by_kind("definition_defect")
        g["defect"]["term"] = "Porodica"
        self.assertTrue(any("not verbatim" in p for p in problems(g)))
        g = by_kind("definition_defect")
        g["defect"]["failure"] = "circular"  # a cycle alone is not a defect: say which failure it causes
        self.assertTrue(any("defect.failure" in p for p in problems(g)))
        g = by_kind("definition_defect")
        g["defect"]["definition_norms"] = []
        self.assertTrue(any("defect.definition_norms" in p for p in problems(g)))

    def test_norm_index_must_be_a_number_in_range(self):
        for bad in (0, 9, "1", True, None):
            g = by_kind("impossible_duty")
            g["defect"]["duty_norm"] = bad
            with self.subTest(index=bad):
                self.assertTrue(any("defect.duty_norm" in p for p in problems(g)))

    def test_unknown_claim_field_fails(self):
        g = by_kind("dead_rule")
        g["defect"]["unsound"] = True
        self.assertTrue(any("defect.unsound is not a field" in p for p in problems(g)))

    def test_one_norm_is_enough_for_a_defect_but_none_is_not(self):
        self.assertEqual(len(by_kind("dead_rule")["norms"]), 1)
        g = by_kind("dead_rule")
        g["norms"] = []
        self.assertNotEqual(problems(g), [])

    def test_defect_kinds_cannot_be_certified_or_carry_lean(self):
        for f in FIXTURES:
            g = copy.deepcopy(f)
            g["status"] = "certified"
            with self.subTest(kind=f["kind"], case="certified"):
                self.assertTrue(any("cannot be certified" in p for p in problems(g)))
            g = copy.deepcopy(f)
            g["lean"] = {"module": "BihLaw.Findings.Bih9001", "theorem": "BihLaw.Findings.Bih9001.conflict"}
            with self.subTest(kind=f["kind"], case="lean"):
                self.assertTrue(any("no Lean proof predicate yet" in p for p in problems(g)))

    def test_rejected_defect_needs_a_reason(self):
        g = by_kind("gap")
        g["status"] = "rejected"
        self.assertTrue(any("rejected_reason" in p for p in problems(g)))
        g["rejected_reason"] = "čl. 31 governs changes of entries"
        self.assertEqual(problems(g), [])


class Conflicts(unittest.TestCase):
    """The conflict model is unchanged: two norms, certified only with a theorem and its cross-check."""

    def setUp(self):
        self.findings = json.loads((ROOT / "findings" / "findings.json").read_text(encoding="utf8"))
        self.imports = set(re.findall(r"^import\s+(\S+)", (ROOT / "BihLaw/Findings.lean").read_text(encoding="utf8"),
                                      re.M))

    def test_existing_findings_still_pass(self):
        for f in self.findings:
            with self.subTest(id=f["id"]):
                self.assertEqual(problems(f, self.imports), [])

    def test_certified_findings_are_conflicts(self):
        for f in self.findings:
            if f["status"] == "certified":
                self.assertIn(f["kind"], check_findings.PROOF_PREDICATE, f["id"])

    def test_conflict_needs_two_norms(self):
        f = copy.deepcopy(next(f for f in self.findings if f["kind"] == "duty_conflict"))
        f["norms"] = f["norms"][:1]
        self.assertTrue(any("at least two norms" in p for p in problems(f, self.imports)))

    def test_conflict_takes_no_defect(self):
        f = copy.deepcopy(next(f for f in self.findings if f["kind"] == "duty_conflict"))
        f["defect"] = by_kind("dead_rule")["defect"]
        self.assertTrue(any("defect is only for" in p for p in problems(f, self.imports)))

    def test_certified_needs_the_cross_check(self):
        f = copy.deepcopy(next(f for f in self.findings if f["status"] == "certified"))
        del f["lean"]["cross_check"]
        self.assertTrue(any("needs lean.cross_check" in p for p in problems(f, self.imports)))

    def test_competence_and_other_cannot_be_certified(self):
        for kind in ("competence", "other"):
            f = copy.deepcopy(next(f for f in self.findings if f["status"] == "certified"))
            f["kind"] = kind
            with self.subTest(kind=kind):
                self.assertTrue(any("cannot be certified" in p for p in problems(f, self.imports)))


class LegalReview(unittest.TestCase):
    def test_review_fields(self):
        g = by_kind("gap")
        g["legal_review"] = {"reviewer": "A. Lawyer (fictional)", "date": "2026-12-16", "verdict": "agrees",
                             "note": "fictional"}
        self.assertEqual(problems(g), [])
        g["legal_review"]["verdict"] = "certified"
        self.assertTrue(any("legal_review.verdict" in p for p in problems(g)))
        del g["legal_review"]["reviewer"]
        self.assertTrue(any("legal_review is missing reviewer" in p for p in problems(g)))


class Report(unittest.TestCase):
    def test_defects_render_as_candidates_with_their_claim(self):
        reviewed = by_kind("dead_rule")
        reviewed["legal_review"] = {"reviewer": "A. Lawyer (fictional)", "date": "2026-12-16", "verdict": "unsure",
                                    "note": "fictional"}
        text = render_report.render([f for f in FIXTURES if f["kind"] != "dead_rule"] + [reviewed])
        candidates = text.split("## Candidates (not yet proven)")[1].split("## Mechanical errors")[0]
        for f in FIXTURES:
            self.assertIn(f["id"], candidates)
        self.assertIn("- Intended domain: changes (promjena)", candidates)
        self.assertIn("- declared in: Zakon o fiktivnom registru (fictional fixture), čl. 1", candidates)
        self.assertIn("- Condition no situation meets: mlađe od 18", candidates)
        self.assertIn("- Failure: indeterminate", candidates)
        self.assertIn("No Lean proof predicate for this kind yet: candidate only", candidates)
        self.assertIn("Human legal review: unsure (A. Lawyer (fictional), 2026-12-16)", candidates)
        self.assertIn("None yet.", text.split("## Certified conflicts")[1].split("## Candidates")[0])


if __name__ == "__main__":
    unittest.main()
