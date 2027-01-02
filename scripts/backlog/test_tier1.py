"""Tests for the Tier 1 guard and the bounded queue (MH-2298). A fake Linear: no network, no real issue is written."""
import importlib.util
import io
import json
import sys
import tempfile
import unittest
from contextlib import redirect_stdout
from pathlib import Path
from unittest import mock

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import tier1  # noqa: E402
import tier2  # noqa: E402

LABOUR = "fbih/zakon-o-radu"
OUTSIDE = "fbih/zakon-o-placama-i-naknadama-policijskih-sluzbenika-federacije-bosne-i-hercegovine"


def norm(act: str) -> dict:
    meta = json.loads((tier1.ROOT / "corpus" / act / "meta.json").read_text(encoding="utf8"))
    return {"jurisdiction": meta["jurisdiction"], "act": meta["title"], "gazette": meta["gazette"], "article": "čl. 1"}


def finding(i: str, act: str = LABOUR, status: str = "candidate", lean: bool = True) -> dict:
    return {"id": i, "title": f"claim of {i}", "kind": "duty_conflict", "status": status, "norms": [norm(act)],
            "explanation": "SECRET first proof", **({"lean": {"module": "SECRET", "theorem": "SECRET"}} if lean else {})}


FINDINGS = {f["id"]: f for f in (
    finding("BIH-0001"), finding("BIH-0002"), finding("BIH-0003", OUTSIDE), finding("BIH-0004", status="rejected"),
    finding("BIH-0005", status="certified"), finding("BIH-0006", lean=False))}
DEPENDENCY = {"needs": "the FBiH law on police pay", "core_act": LABOUR, "provision": "čl. 1 st. 1",
              "decision": "whether čl. 1 covers police officers at all, which decides BIH-0001"}


def guard() -> tier1.Guard:
    return tier1.Guard(findings=FINDINGS)


def ref(**kw) -> dict:
    return {**{f: [] for f in tier1.FIELDS}, **kw}


class RegistryTest(unittest.TestCase):
    def test_the_committed_registry_holds(self):
        g = guard()
        self.assertEqual(g.registry_problems(), [])
        self.assertEqual(len(g.registry["core_acts"]), 106)
        self.assertEqual(len(g.registry["migration_issues"]), 136)
        self.assertEqual(g.registry["final_audit"], 239)

    def changed(self, change) -> list[str]:
        registry = json.loads(tier1.REGISTRY.read_text(encoding="utf8"))
        change(registry)
        return tier1.Guard(registry=registry, findings=FINDINGS).problems("Extract norms: x", ref(acts=[LABOUR]))

    def test_a_changed_seed_or_wrong_gap_act_stops_all_filing(self):
        self.assertEqual(self.changed(lambda r: None), [])
        self.assertTrue(self.changed(lambda r: r["core_acts"].append(OUTSIDE)))
        self.assertTrue(self.changed(lambda r: r["migration_issues"].append(1)))
        gap = "civil-procedure"
        self.assertEqual(self.changed(lambda r: r["core_gaps"][gap]["acts"].append("fbih/zakon-o-parnicnom-postupku")), [])
        self.assertTrue(self.changed(lambda r: r["core_gaps"][gap]["acts"].append(OUTSIDE)))
        self.assertTrue(self.changed(lambda r: r["core_gaps"][gap]["acts"].append("fbih/no-such-act")))
        self.assertTrue(self.changed(lambda r: r["core_gaps"][gap].update(approved_by=1)))


class ReferenceTest(unittest.TestCase):
    def ok(self, title, **kw):
        self.assertEqual(guard().problems(title, ref(**kw)), [], title)

    def bad(self, title, **kw):
        self.assertTrue(guard().problems(title, ref(**kw)), title)

    def test_missing_or_unknown_reference(self):
        for title in ("Extract norms: x", "Find candidates: x", "Tooling: x", "Certify: x (batch 1)", "Ingest x"):
            self.bad(title)
            self.bad(title, acts=[OUTSIDE])
            self.bad(title, acts=["fbih/no-such-act"])

    def test_core_act_and_gap(self):
        self.ok("Find candidates: FBiH Zakon o radu within itself", acts=[LABOUR])
        self.ok("Ingest civil procedure laws, part 2", gaps=["civil-procedure"])
        self.ok("Re-ingest the FBiH Zakon o radu", acts=[LABOUR])
        self.bad("Ingest the forestry laws", acts=[LABOUR])
        self.bad("Ingest x", gaps=["forests"])
        self.bad("Find candidates: x", gaps=["civil-procedure"])

    def test_full_gap(self):
        g = guard()
        g.gaps["civil-procedure"]["max_acts"] = 0
        self.assertTrue(g.problems("Ingest x", ref(gaps=["civil-procedure"])))

    def test_a_core_act_does_not_carry_a_named_outside_act(self):
        title = f"Find candidates: {norm(OUTSIDE)['act']} against the FBiH Zakon o radu"
        self.bad(title, acts=[LABOUR])
        self.ok(title, acts=[LABOUR], dependencies=[DEPENDENCY])

    def test_dependency(self):
        self.ok("Ingest the police pay law", dependencies=[DEPENDENCY])
        self.ok("Ingest the police pay law", dependencies=[{**DEPENDENCY, "finding": "BIH-0001"}])
        for change in ({"core_act": OUTSIDE}, {"provision": "čl. 99999"}, {"decision": "cited there"}, {"needs": " "},
                       {"finding": "BIH-0003"}, {"finding": "BIH-0004"}, {"finding": "BIH-9999"}, {"extra": "x"}):
            self.bad("Ingest the police pay law", dependencies=[{**DEPENDENCY, **change}])
        self.bad("Ingest the police pay law", dependencies=[{"needs": "x"}])
        self.bad("Ingest the police pay law", dependencies=["x"])

    def test_certify(self):
        self.ok("Certify: x (batch 2): BIH-0001, 0002", findings=["BIH-0001", "BIH-0002"])
        self.bad("Certify: x: BIH-0001, 0002", findings=["BIH-0001"])
        self.bad("Certify: x: BIH-0003", findings=["BIH-0003"], acts=[LABOUR])
        self.bad("Certify: x: BIH-0005", findings=["BIH-0005"])
        self.bad("Certify: x", acts=[LABOUR])

    def test_cross_check(self):
        self.ok("Cross-check: BIH-0001, BIH-0002", findings=["BIH-0001", "BIH-0002"])
        for i in ("BIH-0003", "BIH-0004", "BIH-0005", "BIH-0006", "BIH-9999"):
            self.bad(f"Cross-check: {i}", findings=[i])
        self.bad("Cross-check: BIH-0001", findings=["BIH-0001"], acts=[LABOUR])
        self.bad("Cross-check: BIH-0001 (the first proof uses x)", findings=["BIH-0001"])
        self.bad("Cross check BIH-0001", findings=["BIH-0001"])
        six = [f"BIH-{n:04}" for n in range(1, 7)]
        self.bad("Cross-check: " + ", ".join(six), findings=six)

    def test_problems_never_show_a_first_proof(self):
        for i in FINDINGS:
            self.assertNotIn("SECRET", " ".join(guard().problems(f"Cross-check: {i}", ref(findings=[i]))))

    def test_no_new_planning_cycle(self):
        for title in ("Plan: review coverage and file the next backlog", "Maintenance: amendments (round 9)",
                      "Retrospective sweep continuation 7"):
            self.bad(title, acts=[LABOUR])

    def test_finding_ids(self):
        self.assertEqual(tier1.finding_ids("x: BIH-2662 to 2664, BIH-0001, 0002 and BIH-0004 (rest of MH-1699)"),
                         ["BIH-2662", "BIH-2663", "BIH-2664", "BIH-0001", "BIH-0002", "BIH-0004"])
        self.assertEqual(tier1.finding_ids("BIH-3166 to BIH-3168"), ["BIH-3166", "BIH-3167", "BIH-3168"])

    def test_block(self):
        r = ref(acts=[LABOUR], dependencies=[DEPENDENCY])
        body = "text" + tier1.block(r)
        self.assertEqual(tier1.parse(body), r)
        for wrong in ("", None, "text", body + tier1.block(r), body.replace('"acts"', '"act"'), body.replace(": 1", ": 2")):
            self.assertIsNone(tier1.parse(wrong))


class FakeLinear:
    """Answers the queries of scripts/queue.py from a list of issues, two to a page."""

    def __init__(self, queue):
        self.queue, self.issues, self.created, self.relations, self.pages = queue, [], [], [], 0
        self.blocking, self.moved = [], []      # (blocker, blocked) pairs; issues moved to Todo

    def put(self, identifier, title, state="Todo", description="", kind="unstarted"):
        self.issues.append({"identifier": identifier, "title": title, "description": description,
                            "state": {"name": state}, "type": kind})

    def get(self, identifier):
        return next(i for i in self.issues if i["identifier"] == identifier)

    def __call__(self, query, variables):
        if "issueCreate" in query:
            self.created.append(variables["input"])
            return {"issueCreate": {"issue": {"id": "new", "identifier": "MH-9000", "url": "u"}}}
        if "issueRelationCreate" in query:
            self.relations.append(variables["input"])
            return {"issueRelationCreate": {"success": True}}
        if "issueUpdate" in query:
            assert variables["input"] == {"stateId": "todo"}, variables
            self.moved.append(variables["id"])
            self.get(variables["id"]).update(state={"name": "Todo"}, type="unstarted")
            return {"issueUpdate": {"success": True}}
        if "mutation" in query:
            raise AssertionError(query)
        if "issues(" in query:
            self.pages += 1
            f, found = variables["filter"], self.issues
            if "description" in f:
                found = [i for i in found if f["description"]["contains"] in i["description"]]
            if "type" in f.get("state", {}):
                found = [i for i in found if i["type"] not in f["state"]["type"]["nin"]]
            if "name" in f.get("state", {}):
                found = [i for i in found if i["state"]["name"] in f["state"]["name"]["in"]]
            start = int(variables["after"] or 0)
            return {"issues": {"nodes": found[start:start + 2],
                               "pageInfo": {"hasNextPage": start + 2 < len(found), "endCursor": str(start + 2)}}}
        if "elations(" in query:
            inverse = "inverseRelations(" in query
            field, end = ("inverseRelations", "issue") if inverse else ("relations", "relatedIssue")
            me = variables["id"]
            ends = [a if inverse else b for a, b in self.blocking if me == (b if inverse else a)]
            nodes = [{"type": "related", end: self.get(i["identifier"])} for i in self.issues if i["identifier"] != me]
            nodes += [{"type": "blocks", end: self.get(i)} for i in ends]
            start = int(variables["after"] or 0)
            return {"issue": {field: {"nodes": nodes[start:start + 2], "pageInfo": {
                "hasNextPage": start + 2 < len(nodes), "endCursor": str(start + 2)}}}}
        if "id identifier state" in query:
            return {"issue": {**self.get(variables["id"]), "id": variables["id"]}}
        if "issue(id" in query:
            known = [i for i in self.issues if i["identifier"] == variables["id"]]
            return {"issue": {**known[0], "id": "blocker"} if known else None}
        return {"teams": {"nodes": [{"id": "team", "states": {"nodes": [{"id": "todo", "name": self.queue.READY}]}}]},
                "issueLabels": {"nodes": [{"id": "label"}]}, "projects": {"nodes": [{"id": "project"}]}}


class QueueTest(unittest.TestCase):
    def setUp(self):
        spec = importlib.util.spec_from_file_location("queue_cli_under_test", HERE.parent / "queue.py")
        self.queue = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(self.queue)
        self.linear = FakeLinear(self.queue)
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.tmp = Path(tmp.name)
        real = tier1.Guard
        for patch in (mock.patch.object(self.queue, "gql", self.linear),
                      mock.patch.object(self.queue, "LEADS", self.tmp / "leads"),
                      mock.patch.object(self.queue.urllib.request, "urlopen", side_effect=AssertionError("network")),
                      mock.patch.object(self.queue.tier1, "Guard", lambda: real(findings=FINDINGS))):
            patch.start()
            self.addCleanup(patch.stop)

    def run_cli(self, *args):
        with mock.patch.object(sys, "argv", ["queue.py", *args]), redirect_stdout(io.StringIO()) as out:
            code = self.queue.main()
        return code, out.getvalue()

    def add(self, title, *options, body="body"):
        file = self.tmp / "body.md"
        file.write_text(body, encoding="utf8")
        return self.run_cli("add", "--title", title, "--body-file", str(file), *options)

    def test_an_old_call_without_a_reference_files_nothing(self):
        for title in ("Tooling: x", "Extract norms: x", "Find candidates: x", "Certify: x (batch 2)"):
            code, out = self.add(title)
            self.assertEqual(code, 2)
            self.assertIn("park", out)
        self.assertEqual((self.linear.created, self.linear.pages), ([], 0))

    def test_files_with_priority_and_block_that_check_accepts(self):
        for title, options, expected in (
                ("Ingest civil procedure laws, part 2", ["--core-gap", "civil-procedure"], 2),
                ("Extract norms: FBiH Zakon o radu, part 2", ["--core-act", LABOUR], 2),
                ("Find candidates: FBiH Zakon o radu", ["--core-act", LABOUR], 3),
                ("Certify: x (batch 2): BIH-0001", [], 3)):
            with self.subTest(title=title):
                self.linear.created.clear()
                self.assertEqual(self.add(title, *options)[0], 0)
                issue = self.linear.created[0]
                self.assertEqual(issue["priority"], expected)
                self.linear.issues.clear()
                self.linear.put("MH-9000", title, description=issue["description"])
                self.assertEqual(self.run_cli("check", "MH-9000")[0], 0)
                self.linear.issues.clear()

    def test_dependency_file_and_blocker(self):
        self.linear.put("MH-5", "x")
        file = self.tmp / "dependency.json"
        file.write_text(json.dumps(DEPENDENCY), encoding="utf8")
        self.assertEqual(self.add("Ingest the pay law", "--dependency", str(file), "--blocked-by", "MH-5")[0], 0)
        self.assertEqual(self.linear.relations, [{"issueId": "blocker", "relatedIssueId": "new", "type": "blocks"}])
        file.write_text("{", encoding="utf8")
        self.assertEqual(self.add("Ingest the other law", "--dependency", str(file))[0], 2)
        self.assertEqual(len(self.linear.created), 1)

    def test_dry_run_files_nothing(self):
        code, out = self.add("Find candidates: x", "--core-act", LABOUR, "--dry-run")
        self.assertEqual((code, self.linear.created), (0, []))
        self.assertIn("Would add", out)

    def test_cross_check_body_is_the_blind_one(self):
        title, blind = "Cross-check: BIH-0001", tier1.cross_check_issue.body(["BIH-0001"], FINDINGS)
        self.assertEqual(self.add(title, body=blind + "\nThe first proof uses x.")[0], 2)
        self.assertEqual(self.linear.created, [])
        self.assertEqual(self.add(title, body=blind)[0], 0)
        self.assertNotIn("SECRET", self.linear.created[0]["description"])

    def test_a_forged_block_is_refused(self):
        body = "x" + tier1.block(ref(acts=[LABOUR]))
        self.assertEqual(self.add("Find candidates: x", "--core-act", LABOUR, body=body)[0], 2)

    def lift_limits(self):
        """Without the owner's limits of January 2027, as when the programme goes on with other domains."""
        for patch in (mock.patch.object(tier2, "PAUSED", False), mock.patch.object(tier2, "limits", lambda *a, **k: [])):
            patch.start()
            self.addCleanup(patch.stop)

    def test_tier2_limits_open_no_paused_domain(self):
        self.assertEqual(self.run_cli("seed-tier2")[0], 2)
        self.assertEqual(self.add("Tier 2 inventory: Sport", "--tier2-domain", "Sport")[0], 2)
        code, out = self.add("Find candidates: police pay", "--tier2-domain", "Labour", "--tier2-act", OUTSIDE)
        self.assertEqual(code, 2)
        self.assertIn("paused", out)
        self.linear.put("MH-9000", "Find candidates: police pay", description=tier2.block("Labour", [OUTSIDE]))
        self.assertEqual(self.run_cli("check", "MH-9000")[0], 2)
        self.assertEqual(self.add("Certify: BIH-0006", "--tier2-domain", "Labour")[0], 0)
        self.assertEqual(self.linear.created[0]["priority"], 2)

    def test_tier2_limits_take_a_bylaw_only_for_a_live_finding(self):
        guard = tier1.Guard()
        title, act = "Find candidates: x", "fbih/x"
        with mock.patch.object(tier2, "is_bylaw", lambda g, a: a == act):
            self.assertTrue(tier2.limits(guard, title, "Education", [act]))
            self.assertEqual(tier2.limits(guard, title, "Education", [act, LABOUR]), [])
            self.assertEqual(tier2.limits(guard, title, "Education", [act], needed_for=["BIH-0001"]), [])
            self.assertTrue(tier2.limits(guard, title, "Education", [act], needed_for=["BIH-0005"]))
        ingest = "Ingest the rulebook"
        self.assertEqual(self.add(ingest, "--tier2-domain", "Education")[0], 2)
        self.assertEqual(self.add(ingest, "--tier2-domain", "Education", "--needed-for", "BIH-0001")[0], 0)
        body = self.linear.created[0]["description"]
        self.assertEqual(tier2.parse(body), {"domain": "Education", "acts": [], "needed_for": ["BIH-0001"]})
        self.assertEqual(self.linear.created[0]["priority"], 3)
        self.linear.put("MH-9000", ingest, description=body)
        self.assertEqual(self.run_cli("check", "MH-9000")[0], 0)

    def test_tier2_priority_puts_high_severity_proofs_first(self):
        guard = mock.Mock(findings={"BIH-0001": {**FINDINGS["BIH-0001"], "severity": "high"}})
        self.assertEqual(tier2.priority(guard, "Cross-check: BIH-0001"), 1)

    def test_tier2_search_references_and_admission(self):
        self.lift_limits()
        title = "Find candidates: police pay"
        domain = json.loads((tier1.ROOT / "corpus" / OUTSIDE / "domains.json").read_text())["domains"][0]
        self.assertEqual(self.add(title, "--tier2-domain", domain)[0], 2)
        self.assertEqual(self.add(title, "--tier2-domain", "Invalid", "--tier2-act", OUTSIDE)[0], 2)
        self.assertEqual(self.add(title, "--tier2-domain", domain, "--tier2-act", OUTSIDE, "--core-act", LABOUR)[0], 2)
        self.assertEqual(self.add(title, "--tier2-domain", domain, "--tier2-act", OUTSIDE)[0], 0)
        issue = self.linear.created[0]
        self.assertEqual(tier2.parse(issue["description"]), {"domain": domain, "acts": [OUTSIDE]})
        self.linear.put("MH-9000", title, description=issue["description"])
        self.assertEqual(self.run_cli("check", "MH-9000")[0], 0)

    def test_tier2_cross_check_keeps_the_blind_body(self):
        title, blind = "Cross-check: BIH-0003", tier1.cross_check_issue.body(["BIH-0003"], FINDINGS)
        domain = json.loads((tier1.ROOT / "corpus" / OUTSIDE / "domains.json").read_text())["domains"][0]
        self.assertEqual(self.add(title, "--tier2-domain", "Forests", body=blind)[0], 2)
        self.assertEqual(self.add(title, "--tier2-domain", domain, body=blind + "\nFirst proof details.")[0], 2)
        self.assertEqual(self.add(title, "--tier2-domain", domain, body=blind)[0], 0)
        self.assertNotIn("SECRET", self.linear.created[0]["description"])

    def test_tier2_uses_active_or_tier2_duplicates_but_not_legacy_backlog(self):
        title = "Ingest the current primary education acts, part 1"
        self.linear.put("MH-9001", title, "Backlog", kind="backlog")
        self.assertEqual(self.add(title, "--tier2-domain", "Education", "--primary-law", "Zakon")[0], 0)
        self.assertEqual(len(self.linear.created), 1)
        self.linear.put("MH-9002", title, "Backlog", tier2.block("Education", []), "backlog")
        self.assertIn("MH-9002 (Backlog)", self.add(title, "--tier2-domain", "Education", "--primary-law", "Zakon")[1])
        self.assertEqual(len(self.linear.created), 1)

    def test_tier2_cross_check_partial_overlap_names_the_remaining_findings(self):
        self.linear.put("MH-9001", "Cross-check: BIH-0001")
        named = ["BIH-0001", "BIH-0002"]
        blind = tier1.cross_check_issue.body(named, FINDINGS)
        code, out = self.add("Cross-check: " + ", ".join(named), "--tier2-domain", "Labour", body=blind)
        self.assertEqual(code, 2)
        self.assertIn("blind batch for BIH-0002", out)
        self.assertEqual(self.linear.created, [])

    def test_tier2_seed_covers_all_domains_and_skips_an_existing_inventory(self):
        self.lift_limits()
        domain = "Education"
        self.linear.put("MH-2785", "Launch Tier 2", "Backlog", kind="backlog")
        self.linear.put("MH-9001", f"Tier 2 inventory: {domain}", "Done", tier2.block(domain, []), "completed")
        self.assertEqual(self.run_cli("seed-tier2", "--dry-run")[0], 0)
        self.assertEqual(self.linear.created, [])
        self.assertEqual(self.run_cli("seed-tier2", "--parent", "MH-2785")[0], 0)
        self.assertEqual({tier2.parse(i["description"])["domain"] for i in self.linear.created},
                         set(tier2.domains()) - {domain})
        self.assertTrue(all(i["parentId"] == "blocker" for i in self.linear.created))

    def test_duplicates_on_a_later_page_and_in_the_backlog(self):
        for n in range(5):
            self.linear.put(f"MH-{n}", f"other {n}")
        self.linear.put("MH-7", "Find candidates:  the RS law", "Backlog", kind="backlog")
        self.linear.put("MH-8", "Cross-check: BIH-0002, BIH-0001", "Backlog", kind="backlog")
        self.linear.put("MH-9", "Find candidates: done once", "Done", kind="completed")
        code, out = self.add("find candidates: the RS law", "--core-act", LABOUR)
        self.assertEqual(code, 0)
        self.assertIn("MH-7 (Backlog)", out)
        out = self.add("Cross-check: BIH-0001", body=tier1.cross_check_issue.body(["BIH-0001"], FINDINGS))[1]
        self.assertIn("MH-8", out)
        self.assertEqual(self.linear.created, [])
        self.assertEqual(self.add("Find candidates: done once", "--core-act", LABOUR)[0], 0)

    def test_the_queue_is_bounded(self):
        for n in range(150):
            self.linear.put(f"MH-{n}", f"other {n}", "Backlog" if n == 0 else "Todo", kind="backlog" if n == 0 else "unstarted")
        self.assertEqual(self.add("Find candidates: x", "--core-act", LABOUR)[0], 0)     # 149 open
        self.linear.put("MH-900", "one more")
        self.assertEqual(self.add("Find candidates: y", "--core-act", LABOUR)[0], 2)
        self.assertEqual(len(self.linear.created), 1)

    def test_discovery_on_one_act_ends(self):
        for n in range(3):
            self.linear.put(f"MH-{n}", f"Find candidates: part {n}", "Done", tier1.block(ref(acts=[LABOUR])), "completed")
        self.assertEqual(self.add("Find candidates: part 4", "--core-act", LABOUR)[0], 2)
        self.assertEqual(self.add("Find candidates: part 4", "--core-act", "rs/zakon-o-radu")[0], 0)
        self.assertEqual(self.add("Certify: x: BIH-0001")[0], 0)

    def test_check_and_audit(self):
        self.linear.put("MH-77", "Find candidates: tax")                       # approved before the cutover
        self.linear.put("MH-8000", "Find candidates: forests")
        self.linear.put("MH-8001", "Find candidates: x", description=tier1.block(ref(acts=[OUTSIDE])))
        self.linear.put("MH-239", "Final audit", "Backlog", kind="backlog")
        codes = {i: self.run_cli("check", i)[0] for i in ("MH-77", "MH-8000", "MH-8001", "MH-239")}
        self.assertEqual(codes, {"MH-77": 0, "MH-8000": 2, "MH-8001": 2, "MH-239": 2})
        code, out = self.run_cli("audit")
        self.assertEqual(code, 2)
        self.assertIn("3 open, 2 may not run", out)
        self.assertEqual(self.linear.created, [])

    def test_an_empty_queue_stays_empty_and_opens_the_final_audit(self):
        self.linear.put("MH-239", "Final audit", "Backlog", kind="backlog")
        for command in (("list",), ("audit",), ("check", "MH-239")):
            self.assertEqual(self.run_cli(*command)[0], 0)
        self.assertEqual((self.linear.created, self.linear.relations), ([], []))

    def gate(self) -> tuple[int, bool]:
        """`check MH-239`, and whether `audit` lists MH-239 as one that may not run."""
        return self.run_cli("check", "MH-239")[0], "MH-239\t" in self.run_cli("audit")[1]

    def test_the_final_audit_does_not_wait_for_what_waits_for_it(self):
        self.linear.put("MH-239", "Final audit")
        self.linear.put("MH-2644", "Website: bilingual")
        self.assertEqual(self.gate(), (2, True))                  # without a relation it counts like any open issue
        self.linear.blocking = [("MH-239", "MH-2644")]
        self.assertEqual(self.gate(), (0, False))
        self.assertEqual(self.run_cli("check", "MH-2644")[0], 2)  # exempt from the wait, still not authorized
        self.assertIn("2 open, 1 may not run", self.run_cli("audit")[1])

    def test_the_final_audit_waits_for_pending_work(self):
        self.linear.put("MH-239", "Final audit")
        self.linear.put("MH-2644", "Website: bilingual")
        self.linear.blocking = [("MH-239", "MH-2644")]
        for state in ("Todo", "In Progress"):
            self.linear.put("MH-77", "Find candidates: tax", state)
            self.assertEqual(self.gate(), (2, True))
            self.assertIn("(1 other open issues: MH-77)", self.run_cli("check", "MH-239")[1])
            self.linear.issues.pop()

    def test_only_a_direct_one_way_relation_exempts_from_the_wait(self):
        for title, blocking in (("blocked by another issue", [("MH-500", "MH-77")]),
                                ("behind an issue the audit blocks", [("MH-239", "MH-500"), ("MH-500", "MH-77")]),
                                ("blocks the audit too", [("MH-239", "MH-77"), ("MH-77", "MH-239")])):
            with self.subTest(title):
                self.linear.issues.clear()
                self.linear.put("MH-239", "Final audit")
                self.linear.put("MH-500", "x", "Backlog", kind="backlog")
                self.linear.put("MH-77", "Find candidates: tax")
                self.linear.blocking = blocking
                self.assertEqual(self.gate(), (2, True))

    def test_handoff_waits_then_moves_the_audit_once(self):
        self.linear.put("MH-239", "Final audit", "Backlog", kind="backlog")
        self.linear.put("MH-2644", "Website: bilingual", "Backlog", kind="backlog")
        self.linear.put("MH-77", "Find candidates: tax", "In Progress", kind="started")
        self.linear.put("MH-78", "Cross-check: BIH-0001")
        self.linear.blocking = [("MH-239", "MH-2644")]
        self.assertIn("MH-78", self.run_cli("handoff", "--finished", "MH-77")[1])
        self.linear.get("MH-78").update(state={"name": "Done"}, type="completed")
        self.assertIn("MH-77", self.run_cli("handoff")[1])        # a caller that does not name itself still waits for it
        self.assertIn("Would move", self.run_cli("handoff", "--finished", "MH-77", "--dry-run")[1])
        self.assertEqual((self.linear.moved, self.linear.relations), ([], []))
        self.assertEqual(self.run_cli("handoff", "--finished", "MH-77")[0], 0)
        self.assertEqual(self.linear.relations, [{"issueId": "MH-77", "relatedIssueId": "MH-239", "type": "blocks"}])
        for state, kind in (("Todo", "unstarted"), ("In Progress", "started"), ("Done", "completed")):
            self.linear.get("MH-239").update(state={"name": state}, type=kind)
            self.assertIn("nothing to hand off", self.run_cli("handoff", "--finished", "MH-77")[1])
        self.assertEqual((self.linear.moved, len(self.linear.relations), self.linear.created), (["MH-239"], 1, []))
        self.assertEqual(self.linear.get("MH-2644")["state"]["name"], "Backlog")

    def test_handoff_on_an_empty_queue_and_after_the_audit_itself(self):
        self.linear.put("MH-239", "Final audit", "Backlog", kind="backlog")
        self.assertEqual(self.run_cli("handoff", "--finished", "MH-239")[0], 0)
        self.assertEqual(self.linear.moved, [])                   # a handed-back audit does not restart itself
        self.assertEqual(self.run_cli("handoff")[0], 0)
        self.assertEqual((self.linear.moved, self.linear.relations), (["MH-239"], []))

    def test_handoff_waits_for_a_blocker_handed_back_to_the_backlog(self):
        self.linear.put("MH-239", "Final audit", "Backlog", kind="backlog")
        self.linear.put("MH-77", "Find candidates: tax", "Backlog", kind="backlog")
        self.linear.blocking = [("MH-77", "MH-239")]
        for options in ((), ("--finished", "MH-77")):
            self.assertIn("for the owner to settle: MH-77", self.run_cli("handoff", *options)[1])
        self.assertEqual(self.linear.moved, [])

    def test_park_writes_a_file_and_no_ticket(self):
        lead = ("park", "--issue", "MH-12", "--title", "Forest law fines", "--reason", "sector law")
        self.assertEqual(self.run_cli(*lead)[0], 0)
        self.assertIn("Already parked", self.run_cli("park", "--issue", "MH-13", "--title", "forest  law fines",
                                                     "--reason", "x")[1])
        files = list((self.tmp / "leads").iterdir())
        self.assertEqual([f.name for f in files], ["mh-12.jsonl"])
        self.assertEqual(json.loads(files[0].read_text(encoding="utf8"))["title"], "Forest law fines")
        self.assertEqual((self.linear.created, self.linear.pages), ([], 0))


if __name__ == "__main__":
    unittest.main()
