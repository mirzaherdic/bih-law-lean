"""Tests of the finding model (MH-346): the defect kinds beside conflicts, on fictional fixtures.

  python3 -m unittest discover -s scripts/schema

Each enabled defect kind has one valid fictional finding in fixtures/defect_kinds.json. The tests show that each
passes, that dropping any field of its claim (its scope or evidence) or citing a norm that is not there fails, that
the defect kinds without a proof predicate can carry no Lean theorem and are never certified, that `dead_rule` and
`impossible_duty` (MH-357) can, with a theorem that proves their predicate (the fictional controls of
BihLaw/DefectsDemo.lean), that `definition_defect` (MH-363) can, with a theorem that proves the predicate of its
`failure` (BihLaw/DefinitionsDemo.lean), and that every finding already in findings/findings.json still passes unchanged.
"""
import copy
import json
import re
import sys
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
sys.path.append(str(ROOT / "scripts"))    # last: scripts/queue.py must not hide the standard module
import findings_store  # noqa: E402
sys.path.insert(0, str(ROOT / "scripts"))
import check_findings  # noqa: E402
import cross_check_issue  # noqa: E402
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

    def test_defect_kinds_without_predicate_cannot_be_certified_or_carry_lean(self):
        self.assertEqual({"gap", "inverted_rule"},
                         set(check_findings.DEFECT_KINDS) - set(check_findings.PROOF_PREDICATE))
        for f in FIXTURES:
            if f["kind"] in check_findings.PROOF_PREDICATE:
                continue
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


DEMO = {"BihLaw.DefectsDemo"}  # BihLaw/DefectsDemo.lean holds the fictional controls of the two provable defect kinds


def proved(kind: str, theorem: str, status: str = "candidate") -> dict:
    f = by_kind(kind)
    f["status"] = status
    f["lean"] = {"module": "BihLaw.DefectsDemo", "theorem": f"BihLaw.DefectsDemo.{theorem}"}
    return f


class ProvableDefects(unittest.TestCase):
    """dead_rule and impossible_duty have a Lean predicate (BihLaw/Defects.lean) and a cross-check contract."""

    def test_predicates(self):
        self.assertEqual(check_findings.PROOF_PREDICATE["dead_rule"], "DeadRule")
        self.assertEqual(check_findings.PROOF_PREDICATE["impossible_duty"], "ImpossibleDuty")

    def test_proved_once_passes(self):
        self.assertEqual(problems(proved("dead_rule", "benefit_dead"), DEMO), [])
        self.assertEqual(problems(proved("impossible_duty", "enclose_impossible"), DEMO), [])

    def test_theorem_must_prove_the_kinds_predicate(self):
        found = problems(proved("dead_rule", "enclose_impossible"), DEMO)
        self.assertTrue(any("must prove DeadRule" in p for p in found), found)
        found = problems(proved("impossible_duty", "benefit_dead"), DEMO)
        self.assertTrue(any("must prove ImpossibleDuty" in p for p in found), found)

    def test_negation_only_rejects(self):
        found = problems(proved("dead_rule", "benefitRepaired_live"), DEMO)
        self.assertTrue(any("proves ¬ DeadRule" in p for p in found), found)
        g = proved("impossible_duty", "encloseRepaired_possible", "rejected")
        g["rejected_reason"] = "every filing čl. 7 governs can enclose the certificate (encloseRepaired_possible)"
        self.assertEqual(problems(g, DEMO), [])

    def test_conclusion_skips_binders(self):
        self.assertEqual(check_findings.conclusion(" (h : ¬ Determined [t] w) : ImpossibleDuty n "), "ImpossibleDuty n")
        self.assertEqual(check_findings.conclusion(" : ¬ DeadRule n"), "¬ DeadRule n")
        self.assertEqual(check_findings.conclusion(" {s : S} (h : n.scope s) :\n    ¬ DeadRule n"), "¬ DeadRule n")

    def test_certified_needs_the_cross_check(self):
        g = proved("dead_rule", "benefit_dead", "certified")
        found = problems(g, DEMO)
        self.assertTrue(any("needs lean.cross_check" in p for p in found), found)
        self.assertFalse(any("cannot be certified" in p for p in found), found)
        g["lean"]["cross_check"] = {"module": "BihLaw.DefectsDemo", "theorem": "BihLaw.DefectsDemo.benefit_dead", "issue": "MH-357"}
        self.assertTrue(any("must be a second module" in p for p in problems(g, DEMO)))
        g["lean"]["cross_check"] = {"module": "BihLaw.Findings.Bih9002CrossCheck",
                                    "theorem": "BihLaw.Findings.Bih9002CrossCheck.defect", "issue": "MH-357"}
        found = problems(g, DEMO)
        self.assertTrue(found and all("Bih9002CrossCheck" in p for p in found), found)

    def test_render_like_conflicts(self):
        once = proved("dead_rule", "benefit_dead")
        done = proved("impossible_duty", "enclose_impossible", "certified")
        done["lean"]["cross_check"] = {"module": "BihLaw.Findings.Bih9003CrossCheck",
                                       "theorem": "BihLaw.Findings.Bih9003CrossCheck.defect", "issue": "MH-357"}
        text = render_report.render([once, done])
        certified = text.split("## Certified findings")[1].split("## Candidates")[0]
        candidates = text.split("## Candidates (not yet proven)")[1].split("## Mechanical errors")[0]
        self.assertIn("BIH-9003", certified)
        self.assertIn("Lean: `BihLaw.DefectsDemo.enclose_impossible`, cross-checked by "
                      "`BihLaw.Findings.Bih9003CrossCheck.defect` (MH-357)", certified)
        self.assertIn("- Situation in its scope: an association not yet registered", certified)
        self.assertIn("Proven once: `BihLaw.DefectsDemo.benefit_dead`, awaiting its cross-check", candidates)
        self.assertNotIn("No Lean proof predicate", text)
        self.assertIn("No Lean proof predicate", render_report.render([by_kind("gap")]))
        self.assertNotIn("No Lean proof predicate", render_report.render([by_kind("dead_rule")]))

    def test_cross_check_body_states_the_claim_from_defect(self):
        findings = {f["id"]: f for f in FIXTURES}
        for f in findings.values():
            f["explanation"] = "FIRST FORMALIZATION'S EXPLANATION"
        text = cross_check_issue.body(["BIH-9002", "BIH-9003"], findings)
        self.assertNotIn("FIRST FORMALIZATION", text)
        self.assertIn("Prove: the dead rule (`defect : DeadRule n`)", text)
        self.assertIn("Prove: the impossible duty (`defect : ImpossibleDuty n`)", text)
        self.assertIn("- Condition no situation meets: mlađe od 18 godina koje je navršilo 65 godina života", text)
        self.assertIn("- Why: an age below 18 and an age of at least 65 exclude each other", text)
        self.assertIn("- Situation in its scope: an association not yet registered files its first application", text)
        self.assertIn("- Duty: Zakon o fiktivnom registru (fictional fixture), čl. 7", text)
        self.assertIn("čl. 7; čl. 12", text)
        self.assertNotIn("BihLaw.DefectsDemo", text)

    def test_cross_check_goal_for_every_provable_kind(self):
        self.assertEqual(set(cross_check_issue.GOAL), set(check_findings.PROOF_PREDICATE))
        for kind, predicate in check_findings.PROOF_PREDICATE.items():
            if kind == "definition_defect":
                for name in check_findings.FAILURE_PREDICATE.values():
                    self.assertIn(name, predicate)
                    self.assertIn(name, cross_check_issue.GOAL[kind])
            else:
                self.assertIn(predicate, cross_check_issue.GOAL[kind])


DEFINITIONS_DEMO = {"BihLaw.DefinitionsDemo"}  # the fictional controls of BihLaw/Definitions.lean


def defined(theorem: str, failure: str = "indeterminate", status: str = "candidate") -> dict:
    f = by_kind("definition_defect")
    f["defect"]["failure"] = failure
    f["status"] = status
    f["lean"] = {"module": "BihLaw.DefinitionsDemo", "theorem": f"BihLaw.DefinitionsDemo.{theorem}"}
    return f


class DefinitionDefects(unittest.TestCase):
    """definition_defect has Lean predicates (BihLaw/Definitions.lean), one per failure, and a cross-check contract."""

    def test_predicates(self):
        self.assertIn("definition_defect", check_findings.PROOF_PREDICATE)
        self.assertEqual(check_findings.FAILURE_PREDICATE, {"unsatisfiable": "DefinitionUnsatisfiable",
                                                            "indeterminate": "DefinitionIndeterminate"})
        self.assertEqual(set(check_findings.FAILURE_PREDICATE), check_findings.DEFECT_KINDS["definition_defect"]["failure"])

    def test_proved_once_passes(self):
        self.assertEqual(problems(defined("household_indeterminate"), DEFINITIONS_DEMO), [])
        self.assertEqual(problems(defined("young_unsatisfiable", "unsatisfiable"), DEFINITIONS_DEMO), [])
        self.assertEqual(problems(defined("sector_paradox", "unsatisfiable"), DEFINITIONS_DEMO), [])

    def test_theorem_must_prove_the_failure_claimed(self):
        found = problems(defined("young_unsatisfiable", "indeterminate"), DEFINITIONS_DEMO)
        self.assertTrue(any("must prove DefinitionIndeterminate" in p for p in found), found)
        found = problems(defined("household_indeterminate", "unsatisfiable"), DEFINITIONS_DEMO)
        self.assertTrue(any("must prove DefinitionUnsatisfiable" in p for p in found), found)
        # a determinacy or least-meaning theorem is not the defect
        found = problems(defined("householdRepaired_determined"), DEFINITIONS_DEMO)
        self.assertTrue(any("must prove DefinitionIndeterminate" in p for p in found), found)
        found = problems(defined("supervision_least"), DEFINITIONS_DEMO)
        self.assertTrue(any("must prove DefinitionIndeterminate" in p for p in found), found)

    def test_negation_only_rejects(self):
        found = problems(defined("householdRepaired_not_indeterminate"), DEFINITIONS_DEMO)
        self.assertTrue(any("proves ¬ DefinitionIndeterminate" in p for p in found), found)
        g = defined("youngRepaired_satisfiable", "unsatisfiable", "rejected")
        g["rejected_reason"] = "čl. 30 defines the term for its own article only (youngRepaired_satisfiable)"
        self.assertEqual(problems(g, DEFINITIONS_DEMO), [])

    def test_reading_is_part_of_the_claim(self):
        g = defined("household_indeterminate")
        del g["defect"]["reading"]
        self.assertTrue(any("defect is missing reading" in p or "defect.reading" in p
                            for p in problems(g, DEFINITIONS_DEMO)), problems(g, DEFINITIONS_DEMO))

    def test_certified_needs_the_cross_check(self):
        g = defined("household_indeterminate", status="certified")
        found = problems(g, DEFINITIONS_DEMO)
        self.assertTrue(any("needs lean.cross_check" in p for p in found), found)
        self.assertFalse(any("cannot be certified" in p for p in found), found)
        g["lean"]["cross_check"] = {"module": "BihLaw.Findings.Bih9004CrossCheck",
                                    "theorem": "BihLaw.Findings.Bih9004CrossCheck.defect", "issue": "MH-363"}
        found = problems(g, DEFINITIONS_DEMO)
        self.assertTrue(found and all("Bih9004CrossCheck" in p for p in found), found)

    def test_render(self):
        once = defined("household_indeterminate")
        text = render_report.render([once])
        candidates = text.split("## Candidates (not yet proven)")[1].split("## Mechanical errors")[0]
        self.assertIn("Proven once: `BihLaw.DefinitionsDemo.household_indeterminate`, awaiting its cross-check",
                      candidates)
        self.assertIn("- Reading it rests on: both definitions read as fixed points", candidates)
        self.assertNotIn("No Lean proof predicate", text)

    def test_cross_check_body_states_the_claim_and_reading(self):
        findings = {f["id"]: f for f in FIXTURES}
        findings["BIH-9004"]["explanation"] = "FIRST FORMALIZATION'S EXPLANATION"
        text = cross_check_issue.body(["BIH-9004"], findings)
        self.assertNotIn("FIRST FORMALIZATION", text)
        self.assertIn("`defect : DefinitionIndeterminate D`", text)
        self.assertIn("- Failure: indeterminate", text)
        self.assertIn("- Reading it rests on: both definitions read as fixed points", text)
        self.assertIn("čl. 2 tač. 3; čl. 2 tač. 4", text)
        self.assertNotIn("BihLaw.DefinitionsDemo", text)


class Conflicts(unittest.TestCase):
    """The conflict model is unchanged: two norms, certified only with a theorem and its cross-check."""

    def setUp(self):
        self.findings = findings_store.load(ROOT)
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
        self.assertIn("None yet.", text.split("## Certified findings")[1].split("## Candidates")[0])


if __name__ == "__main__":
    unittest.main()
