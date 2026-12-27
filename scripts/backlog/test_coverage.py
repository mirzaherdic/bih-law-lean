"""Tests for the Tier 1 register and its coverage command (MH-2299). No network."""
import copy
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import coverage  # noqa: E402

REAL = coverage.Coverage()


def changed(change) -> coverage.Coverage:
    c = copy.copy(REAL)
    c.register = copy.deepcopy(REAL.register)
    change(c.register)
    return c


def entry(c: coverage.Coverage, **match) -> dict:
    return next(r for r in c.rows() if all(r.get(k) == v for k, v in match.items()))


class RegisterTest(unittest.TestCase):
    def test_the_committed_register_has_no_hole(self):
        self.assertEqual(REAL.problems(), [])
        self.assertEqual(len(REAL.register["jurisdictions"]), 14)

    def test_errors_are_found(self):
        first = lambda r: r["entries"][0]  # noqa: E731
        for change in (lambda r: first(r).update(topic="fishing"), lambda r: first(r).update(dir="fbih/no-such-act"),
                       lambda r: first(r).update(batch="none"), lambda r: first(r).update(gap="none"),
                       lambda r: first(r).update(state="inapplicable", evidence="x"),
                       lambda r: first(r).update(state="unknown"), lambda r: first(r).update(state="covered", evidence="x"),
                       lambda r: r["entries"].__setitem__(slice(None), [e for e in r["entries"] if e["topic"] != "courts"])):
            self.assertTrue(changed(change).problems())

    def test_every_missing_act_names_an_issue_or_a_batch(self):
        for r in REAL.rows():       # a covered act that turns partial (a new amendment) is for `--linear`, not for CI
            if r["state"] == "missing":
                self.assertTrue(r["issues"] or r["unfiled"], r["title"])


class StateTest(unittest.TestCase):
    def setUp(self):
        self.c = changed(lambda r: None)
        self.act = "fbih/zakon-o-radu"
        self.c.ledger = {**self.c.ledger, self.act: {**self.c.ledger[self.act], "norms": 5, "norms_partial": False,
                                                     "coverage": {"paragraphs_unread": 0, "items_unread": 0}}}
        self.c.searched = {self.act}

    def state(self, **ledger) -> str:
        self.c.ledger[self.act] = {**self.c.ledger[self.act], **ledger}
        return entry(self.c, act=self.act)["state"]

    def test_covered_until_something_lacks(self):
        self.assertEqual(self.state(), "covered")
        self.assertEqual(self.state(coverage={"paragraphs_unread": 1, "items_unread": 0}), "partial")
        self.assertEqual(self.state(coverage=None, norms=None), "partial")
        self.c.searched = set()
        self.assertIn("candidate search", entry(self.c, act=self.act)["lacks"])

    def test_a_text_no_source_has_is_a_limit_and_not_work(self):
        self.c.register["entries"].append({"jurisdictions": ["fbih"], "topic": "employment", "title": "x", "dir": self.act, "text_gap": "čl. 1"})
        self.assertEqual(entry(self.c, title="x")["state"], "partial")
        self.c.register["entries"][-1]["text_limit"] = self.c.register["entries"][-1].pop("text_gap")
        self.assertEqual(entry(self.c, title="x")["state"], "covered")

    def test_a_missing_act_is_found_by_its_title_once_ingested(self):
        c = self.c
        c.register["entries"].append({"jurisdictions": ["rs"], "topic": "family", "title": "Zakon o  ŽENIDBI", "issues": ["MH-1"]})
        self.assertEqual(entry(c, title="Zakon o  ŽENIDBI")["state"], "missing")
        c.titles = {**c.titles, coverage.key("rs", "zakon o ženidbi"): self.act}
        self.assertEqual(entry(c, title="Zakon o  ŽENIDBI")["state"], "covered")

    def test_an_unknown_counts_only_with_work_attached(self):
        unknown = {"jurisdictions": ["rs"], "state": "unknown", "issues": [], "unfiled": None}
        self.assertEqual(coverage.remainder([unknown, {**unknown, "state": "inapplicable"}]), [])
        self.assertEqual(len(coverage.remainder([{**unknown, "unfiled": "x"}])), 1)

    def test_a_batch_filed_later_is_known_by_its_title(self):
        row = {"issues": ["MH-1"], "unfiled": "Ingest x"}
        self.assertEqual(coverage.orphaned([row], {"MH-1"}) + coverage.orphaned([row], {"Ingest x"}), [])
        self.assertEqual(coverage.orphaned([row, {"issues": [], "unfiled": None}], {"MH-2"}), [row, {"issues": [], "unfiled": None}])

    def test_a_core_act_outside_the_register_is_shown(self):
        c = changed(lambda r: r["entries"].pop(0))
        self.assertIn("(not in the register)", {r["topic"] for r in c.rows()})


if __name__ == "__main__":
    unittest.main()
