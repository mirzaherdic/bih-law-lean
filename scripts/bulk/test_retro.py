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


if __name__ == "__main__":
    unittest.main()
