"""Tests for the queue priority policy (MH-727) and the closed plan (MH-2298). No network. The queue itself: test_tier1.py."""
import importlib.util
import io
import sys
import unittest
from contextlib import redirect_stdout
from pathlib import Path
from unittest import mock

HERE = Path(__file__).resolve().parent
SCRIPTS = HERE.parent
sys.path.insert(0, str(HERE))

from queue_policy import BREADTH_PRIORITY, FOLLOW_UP_DEFAULT, PLANNED_DEFAULT, classify, priority  # noqa: E402


def load(name: str, path: Path):
    # scripts/queue.py would shadow the standard library's `queue` if imported by its own name.
    spec = importlib.util.spec_from_file_location(name, path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


BREADTH = [
    # ingestion, also follow-up splits and hand consolidation
    "Ingest labour laws (state, FBiH, RS, Brčko)",
    "Ingest tax bylaws, part 5 (remaining RS profit and income tax rulebooks)",
    "Ingest remaining labour bylaws (FBiH rulebooks, state trainees, Brčko)",
    "Ingest RS Zakon o radu: hand consolidation (1/16 with 66/18, 119/21, 112/23, 39/24, 59/26)",
    "Re-ingest the RS rulebook on tax returns and the tax card (new rulebook 17/24, amended 45/24)",
    "Ingest: RS Krivični zakonik for education candidate BIH-0318",
    "Constitutions: ingest BiH, FBiH and RS constitutions and the Brčko Statute",
    # a missing framework act
    "Ingest the FBiH Zakon o prostornom planiranju i korištenju zemljišta na nivou FBiH (framework for the cantons)",
    "Kanton Sarajevo: file the missing FBiH framework law on health care",
    # mixed ingestion, extraction and screening
    "Tuzlanski kanton: ingest and extract health care laws",
    "Ingest and extract the state Zakon o azilu (parent law of the health insurance rulebook)",
    "Ingest the FBiH rules on paying public revenues; screen Zakon o porezu na dohodak čl. 37 st. 1",
    "Ingest FBiH Zakon o računovodstvu i reviziji and decide BIH-0471 (IOS as a condition)",
    "Extract and screen the rest of the old FBiH Zakon o šumama (20/02) and Uredba o šumama (83/09)",
    # norm extraction, also splits
    "Extract norms: misdemeanour laws",
    "Extract norms: RS Zakon o uređenju prostora i građenju, part 2 (čl. 86–199)",
    "Extract the remaining norms of the BiH–Serbia social security agreement",
    # source acquisition
    "Sources: catalogue official free sources of BiH legislation",
    "Find and apply the Ispravka 55/09 of the RS Zakon o nasljeđivanju",
    "RS Zakon o srednjem obrazovanju i vaspitanju: find decree 35/20 and apply 35/20, 92/20, 55/23",
    "Find the gazette pages of the RS Zakon o penzijskom i invalidskom osiguranju 134/11",
    "Brčko Zakon o sprečavanju pranja novca 14/03: recover its text or record why it is not ingested",
    # a canton's candidate search, also its follow-up parts
    "Zeničko-dobojski kanton: find candidates in education",
    "Kanton 10: find candidates in spatial planning and construction",
    "Unsko-sanski kanton: find candidates in education (part 2)",
    "Find candidates: USK internal affairs laws vs the FBiH Zakon o unutrašnjim poslovima",
]

CERTIFICATION = [
    "Certify: tax (batch 1)",
    "Unsko-sanski kanton: certify (batch 2)",
    "Medicines and medical devices, professional exams: certify (batch 1)",
    "Medical devices rulebook: certify BIH-0587 (Rule 5 čl. 13 tač. a 2 against tač. b 2)",
    "Cross-check: BIH-0640, BIH-0641, BIH-0642, BIH-0643, BIH-0644",
    # a cross-check whose parenthesis names an act and extraction words stays a cross-check
    "Cross-check: BIH-0617, BIH-0618 (FBiH Zakon o pripadnosti javnih prihoda: extract of the payment rulebook)",
    "Prove BIH-0617, BIH-0618 (FBiH Zakon o pripadnosti javnih prihoda: profit tax of gambling companies)",
    # mixed: ingestion with certification stays certification work
    "Ingest the List (Prilog 1) and certify BIH-0154",
    "Extract norms: FBiH Zakon o doprinosima; cross-check BIH-0700",
]

OTHER = [
    # domain and federal candidate searches (not a canton's)
    "Find candidates: tax",
    "Find candidates: health insurance, part 2 (RS rulebooks 48/23, 106/23, 44/23)",
    "Find candidates: FBiH Zakon o organizaciji organa uprave (within the act) and vs the USK law",
    # tooling, method, plan, maintenance, verification of texts already read
    "Tooling: PDF text extraction in the corpus fetcher",
    "Tooling: extract tables from scanned gazette pages",
    "Lexifina 3: explicit subdivision-level norm extraction coverage report",
    "Linter: broken cross-references, with a Lean certificate per error",
    "Maintenance: amendments to ingested acts (round 1)",
    "Plan: review coverage and file the next backlog",
    "Check the FBiH tax rulebooks against the original and amending rulebooks",
    "BIH-0114: correct the cross-check header on 103/26",
    "Method: a blind second formalization before a conflict counts as certified",
    "Telemetry: measure token use after MH-637 (30 sessions on the split method)",
    "Retrospective sweep (MH-509) continuation 6: the 103 counted-unit groups that touch no finding",
]


class ClassifyTest(unittest.TestCase):
    def test_breadth_titles(self):
        for title in BREADTH:
            with self.subTest(title=title):
                self.assertEqual(classify(title), "breadth")
                self.assertEqual(priority(title, FOLLOW_UP_DEFAULT), BREADTH_PRIORITY)
                self.assertEqual(priority(title, PLANNED_DEFAULT), BREADTH_PRIORITY)

    def test_certification_titles_keep_the_default(self):
        for title in CERTIFICATION:
            with self.subTest(title=title):
                self.assertEqual(classify(title), "certification")
                self.assertEqual(priority(title, FOLLOW_UP_DEFAULT), 3)
                self.assertEqual(priority(title, PLANNED_DEFAULT), 4)

    def test_other_titles_keep_the_default(self):
        for title in OTHER:
            with self.subTest(title=title):
                self.assertEqual(classify(title), "other")
                self.assertEqual(priority(title, FOLLOW_UP_DEFAULT), 3)
                self.assertEqual(priority(title, PLANNED_DEFAULT), 4)

    def test_case_and_spacing(self):
        self.assertEqual(classify("  INGEST   the RS Zakon o sportu "), "breadth")
        self.assertEqual(classify("tuzlanski KANTON:   find candidates in education"), "breadth")


class PlannedBacklogTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.plan_backlog = load("plan_backlog_under_test", SCRIPTS / "plan_backlog.py")
        cls.items = cls.plan_backlog.plan()

    def test_every_planned_issue_has_its_policy_priority(self):
        for item in self.items:
            t = item["title"]
            with self.subTest(title=t):
                breadth = (t.startswith(("Ingest ", "Extract norms: "))
                           or ": ingest and extract " in t or ": find candidates in " in t)
                self.assertEqual(item["priority"], 2 if breadth else 4)

    def test_certify_and_domain_searches_stay_low(self):
        by_title = {item["title"]: item["priority"] for item in self.items}
        self.assertEqual(by_title["Certify: tax (batch 1)"], 4)
        self.assertEqual(by_title["Kanton 10: certify (batch 1)"], 4)
        self.assertEqual(by_title["Find candidates: tax"], 4)
        self.assertEqual(by_title["Plan: review coverage and file the next backlog"], 4)
        self.assertEqual(by_title["Kanton 10: find candidates in education"], 2)
        self.assertEqual(by_title["Kanton 10: ingest and extract education laws"], 2)
        self.assertEqual(by_title["Ingest tax laws (state, FBiH, RS, Brčko)"], 2)

    def test_the_plan_is_only_printed(self):
        pb = self.plan_backlog
        for args, code in ((["--dry-run"], 0), ([], 2), (["--refresh"], 2), (["--reprioritize"], 2),
                           (["--reprioritize", "--dry-run"], 2)):
            with self.subTest(args=args), mock.patch.object(sys, "argv", ["plan_backlog.py", *args]), \
                    redirect_stdout(io.StringIO()) as out:
                self.assertEqual(pb.main(), code)
                self.assertEqual("177 planned issues" in out.getvalue(), code == 0)
        source = (SCRIPTS / "plan_backlog.py").read_text(encoding="utf8")
        for word in ("urllib", "issueCreate", "issueUpdate", "LINEAR_API_KEY"):
            self.assertNotIn(word, source)


if __name__ == "__main__":
    unittest.main()
