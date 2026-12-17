"""Tests of scripts/bulk/retro.py (MH-509): citations and owners."""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import retro as R  # noqa: E402

ACT = {"act": "x/y", "domain": "labour", "prior_findings": ["BIH-0001"], "disposition": {"in_sweep": True}}
DISP = {"semantic_prior_stage": "not redone",
        "owners": [{"issue": "MH-1", "techniques": ["gap"], "domains": ["labour"], "what": "reading"},
                   {"issue": "MH-2", "techniques": ["gap"], "domains": None, "what": "rest"}]}


class Retro(unittest.TestCase):
    def test_base_article(self):
        self.assertEqual(R.base_article("čl. 91 st. 2"), "čl. 91")
        self.assertEqual(R.base_article("čl. 10a st. 1 tač. b"), "čl. 10a")
        self.assertEqual(R.base_article("čl. IV.B.4 st. 1"), "čl. IV.B.4")

    def test_owner_by_domain_then_default(self):
        self.assertEqual(R.owner_of(DISP, ACT, "gap")["owner"], "MH-1")
        self.assertEqual(R.owner_of(DISP, {**ACT, "domain": "health"}, "gap")["owner"], "MH-2")

    def test_semantic_of_a_searched_act_is_dispositioned_not_owned(self):
        o = R.owner_of(DISP, ACT, "semantic")
        self.assertIsNone(o["owner"])
        self.assertEqual(o["why"], "not redone")
        self.assertEqual(R.owner_of(DISP, {**ACT, "prior_findings": []}, "semantic")["why"], "no owner recorded")

    def test_unextracted_act_keeps_its_owner(self):
        act = {**ACT, "disposition": {"in_sweep": False, "owner": "MH-75", "reason": "tax extraction"}}
        self.assertEqual(R.owner_of(DISP, act, "gap")["owner"], "MH-75")

    def test_deferral_to_an_issue_without_a_record_owns_it(self):
        row = {"status": "partial", "entries": [{"state": "searched", "issue": "MH-3"},
                                                {"state": "pending", "issue": "MH-3", "deferred_to": "MH-4"}]}
        self.assertEqual(R.owner_of(DISP, ACT, "gap", row, frozenset({"MH-3"}))["owner"], "MH-4")
        # once MH-4 has its own record, the deferral no longer names the owner: the rules below decide
        self.assertEqual(R.owner_of(DISP, ACT, "gap", row, frozenset({"MH-3", "MH-4"}))["owner"], "MH-1")

    def test_rest_of_an_act_read_on_leads_is_dispositioned(self):
        disp = {**DISP, "reading_rest_of_act": {"issue": "MH-3", "domains": ["labour"], "techniques": ["gap"],
                                                "why": "leads only"}}
        row = {"status": "partial", "entries": [{"state": "searched", "issue": "MH-3"},
                                                {"derived": True, "state": "pending"}]}
        o = R.owner_of(disp, ACT, "gap", row, frozenset({"MH-3"}))
        self.assertIsNone(o["owner"])
        self.assertEqual(o["why"], "leads only")
        # a cell the leads reading did not touch keeps its owner
        self.assertEqual(R.owner_of(disp, ACT, "gap", {"status": "pending", "entries": []}, frozenset())["owner"], "MH-1")


if __name__ == "__main__":
    unittest.main()
