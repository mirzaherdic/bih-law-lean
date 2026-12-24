"""The CI report (MH-956), on fictional runs and logs. No network: the only class that calls `gh` is replaced or its
subprocess is.

  python3 -m unittest discover -s scripts/telemetry
"""
import io
import json
import re
import subprocess
import sys
import tempfile
import unittest
from contextlib import redirect_stderr, redirect_stdout
from datetime import datetime, timedelta, timezone
from pathlib import Path
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parent))

import ci_report as ci  # noqa: E402

DAY = datetime(2030, 1, 1, tzinfo=timezone.utc)
SHA = "a1" * 20


def log(*lines, command="python3 scripts/x.py", stamp="2030-01-01T00:00:00.0000000Z "):
    body = [f"##[group]Run {command}", command, "shell: /usr/bin/bash -e {0}", "##[endgroup]", *lines,
            "##[error]Process completed with exit code 1."]
    return "\n".join(stamp + x for x in body) + "\n"


def check_all(name, *lines):
    return log("ok    json                  0.1s  2 JSON files parse", f"FAIL  {name}          1.4s  exit 1: python3 x.py",
               "----- output (/tmp/x.log) -----", *lines, "----- end -----",
               "FAIL  another          1.4s  exit 1: python3 y.py", "invalid JSON: the second failure")


class Fake:
    """The Actions API over a list of runs. A run: (branch, minute it starts, attempts as (conclusion, minutes, step, log))."""

    def __init__(self, runs, stop_at=None, missing=()):
        self.runs, self.asked, self.stop_at, self.missing = {}, [], stop_at, missing
        for i, (branch, start, attempts) in enumerate(runs, 1):
            self.runs[i] = {"branch": branch, "start": DAY + timedelta(minutes=start), "attempts": attempts}

    def view(self, i, n):
        r = self.runs[i]
        concl, length, *_ = r["attempts"][n - 1]
        start = r["start"] + timedelta(minutes=60 * (n - 1))
        unfinished = concl is None
        return {"id": i, "event": "push" if r["branch"] == "main" else "pull_request", "head_branch": r["branch"],
                "head_sha": SHA, "created_at": ci.stamp(r["start"]), "run_attempt": n, "conclusion": concl,
                "status": "in_progress" if unfinished else "completed", "run_started_at": ci.stamp(start),
                "updated_at": ci.stamp(start + timedelta(minutes=length))}

    def json(self, path):
        self.asked.append(path)
        if self.stop_at and re.search(self.stop_at, path):
            raise ci.Stop("API rate limit exceeded")
        if m := re.match(r"actions/workflows/ci.yml/runs\?per_page=(\d+)&page=(\d+)&created=(.+)\.\.(.+)$", path):
            size, page, a, b = int(m[1]), int(m[2]), m[3], m[4]
            hits = [self.view(i, len(r["attempts"])) for i, r in self.runs.items() if a <= ci.stamp(r["start"]) <= b]
            hits = hits[::-1]
            return {"total_count": len(hits), "workflow_runs": hits[:ci.API_CAP][(page - 1) * size:page * size]}
        if m := re.match(r"actions/runs/(\d+)/attempts/(\d+)/jobs", path):
            v = self.view(int(m[1]), int(m[2]))
            _, _, *rest = self.runs[int(m[1])]["attempts"][int(m[2]) - 1]
            step = rest[0] if rest else None
            return {"jobs": [{"id": int(m[1]) * 100 + int(m[2]), "conclusion": v["conclusion"],
                              "started_at": v["run_started_at"], "completed_at": v["updated_at"],
                              "steps": [{"name": "Set up", "conclusion": "success"}]
                              + ([{"name": step, "conclusion": "failure"}] if step else [])}]}
        if m := re.match(r"actions/runs/(\d+)/attempts/(\d+)$", path):
            return self.view(int(m[1]), int(m[2]))
        if path.startswith("commits/"):
            return {"parents": [{}, {}]}
        if path.startswith("compare/"):
            return {"behind_by": 3}
        raise AssertionError(path)

    def text(self, path):
        self.asked.append(path)
        job = int(re.match(r"actions/jobs/(\d+)/logs$", path)[1])
        if job in self.missing:
            raise ci.Unavailable("HTTP 410")
        return self.runs[job // 100]["attempts"][job % 100 - 1][3]


def collected(api, cache=None, **bounds):
    return ci.collect(ci.Reader(api, cache=cache, **bounds), DAY - timedelta(days=1), DAY + timedelta(days=30))


STALE_LOG = log("FINDINGS.md is stale: run python3 scripts/render_report.py")
TEST_LOG = check_all("tool tests", "FAIL: test_a (test_tool.Case.test_a)", "Traceback (most recent call last):",
                     "AssertionError: 3 != 4")


class Classify(unittest.TestCase):
    def kind(self, step, text, branch="agent/mh-1", merge=False, conclusion="failure"):
        return ci.classify(step, ci.failing_section(text), branch, conclusion, lambda: merge)

    def test_proof_and_tool_tests(self):
        got = self.kind("Tooling tests (a, b)", TEST_LOG)
        self.assertEqual(got, {"category": ci.PROOF, "check": "tool tests", "signature": "test_tool.Case.test_a"})
        build = log("✖ [3/9] Building BihLaw.Findings.Bih9999", "info: stderr:", "unsolved goals", "error: Lean exited with code 1",
                    "error: build failed", command="lake build")
        got = self.kind("Build (every theorem checked)", build)
        self.assertEqual((got["category"], got["check"], got["signature"]), (ci.PROOF, "Build", "unsolved goals"))

    def test_canonical_data(self):
        for step, text in (
                ("Preflight", check_all("legal domains", "corpus/x/zakon-a has no legal domain (no domains.json): read it")),
                ("Preflight", check_all("json", "findings/records/BIH-9999.json:3:1: invalid JSON: Expecting value")),
                ("Site", log("FAIL: test_every_act_has_a_domain (test_site.Domains.test_every_act_has_a_domain)")),
                ("Applicable-analysis records (MH-0)", log("documentation/screening/mh-1.json gap[0]: is wrong"))):
            with self.subTest(text=text[:80]):
                self.assertEqual(self.kind(step, text)["category"], ci.DATA)

    def test_stale_file(self):
        self.assertEqual(self.kind("Report is current", STALE_LOG)["category"], ci.STALE)
        ledger = log("warning: mh-2.json is stale: run nothing", "documentation/ledger/ledger.jsonl is not current: run `x`",
                     "ledger: 3 acts, 9 stale (act, technique) pair(s)")
        got = self.kind("Coverage ledger is current (MH-0)", ledger)
        self.assertEqual(got["category"], ci.STALE)
        self.assertTrue(got["signature"].startswith("documentation/ledger/ledger.jsonl is not current"))

    def test_a_stale_warning_is_not_a_stale_failure(self):
        got = self.kind("Applicable-analysis records", log("warning: mh-2.json: changed (stale)",
                                                           "documentation/screening/mh-1.json gap[0]: is wrong",
                                                           "9 screening record(s), 1 problem(s), 4 stale (checked)"))
        self.assertEqual((got["category"], got["signature"]), (ci.DATA, "documentation/<file> gap[<n>]: is wrong"))

    def test_merge_interference(self):
        broken = log("json.decoder.JSONDecodeError: Expecting property name: line 5 column 1 (char 66)")
        self.assertEqual(self.kind("Proof integrity audit (x)", broken, merge=True)["category"], ci.MERGE)
        self.assertEqual(self.kind("Proof integrity audit (x)", broken, merge=False)["category"], ci.DATA)
        self.assertEqual(self.kind("Preflight", check_all("json", "findings/findings.json: duplicate id BIH-9999"))
                         ["category"], ci.MERGE)
        other = log("BIH-9999: found in MH-2 but not listed in documentation/screening/mh-2.json")
        self.assertEqual(self.kind("Applicable-analysis records", other, branch="agent/mh-1")["category"], ci.MERGE)
        self.assertEqual(self.kind("Applicable-analysis records", other, branch="agent/mh-2")["category"], ci.DATA)

    def test_infrastructure(self):
        net = log("curl: (28) Connection timed out after 300001 milliseconds")
        self.assertEqual(self.kind("Install elan", net)["category"], ci.INFRA)
        checkout = self.kind("Run actions/checkout@v4", log("fatal: unable to access 'https://x/': Failed to connect"))
        self.assertEqual((checkout["category"], checkout["signature"]),
                         (ci.INFRA, "fatal: unable to access <text>: Failed to connect"))
        self.assertEqual(self.kind(None, "")["category"], ci.INFRA)
        self.assertEqual(self.kind("Lean (build)", log("write failed: No space left on device"))["category"], ci.INFRA)

    def test_what_the_log_cannot_tell_stays_unclassified(self):
        self.assertEqual(self.kind("Something new", log("it broke"))["category"], ci.UNKNOWN)
        self.assertEqual(self.kind("Lean (build)", log("x"), conclusion="timed_out")["category"], ci.UNKNOWN)
        self.assertEqual(ci.classify("Something new", None)["signature"], "log not available")

    def test_only_the_first_failing_check_counts(self):
        got = self.kind("Preflight", check_all("report", "FINDINGS.md is stale: run x"))
        self.assertEqual((got["check"], got["category"]), ("report", ci.STALE))

    def test_same_failure_has_one_signature(self):
        a = ci.normalize("corpus/fbih/zakon-a has no legal domain: BIH-0001, 'Zakon A', 3f2a9bc, 12 of 2030-01-02")
        b = ci.normalize("corpus/rs/zakon-b has no legal domain: BIH-0777, 'Zakon B', 99ab12f, 7 of 2030-03-04")
        self.assertEqual(a, b)
        self.assertNotEqual(ci.normalize("run python3 scripts/a.py"), ci.normalize("run python3 scripts/b.py"))


class Redaction(unittest.TestCase):
    def test_secrets_colours_and_length(self):
        secrets = ["ghp_" + "A1b2" * 9, "github_pat_" + "Zz9_" * 8, "hunter2hunter2", "someone@example.org", "s3cr3tpw"]
        text = log(f"error: \x1b[31mAuthorization: Bearer {secrets[0]}\x1b[0m", f"error: {secrets[1]}",
                   f"LINEAR_API_KEY={secrets[2]}", f"by {secrets[3]}", f"https://user:{secrets[4]}@example.org/x", "error: " + "y" * 5000)
        section = ci.failing_section(text)
        kept = json.dumps(section)
        for s in secrets:
            self.assertNotIn(s, kept)
        self.assertNotIn("\\u001b", kept)
        self.assertTrue(all(len(x) <= ci.LINE for x in section["lines"]))

    def test_a_long_log_is_shortened_but_keeps_the_failure(self):
        noise = [f"line {i}" for i in range(5000)]
        section = ci.failing_section(log(*noise, "FAIL: test_a (test_tool.Case.test_a)", *noise))
        self.assertLess(len(section["lines"]), 100)
        self.assertIn("FAIL: test_a (test_tool.Case.test_a)", section["lines"])


class Figures(unittest.TestCase):
    RUNS = [
        ("agent/mh-1", 0, [("success", 4)]),
        ("agent/mh-2", 10, [("failure", 2, "Report is current", STALE_LOG)]),
        ("agent/mh-2", 20, [("failure", 2, "Report is current", STALE_LOG)]),
        ("agent/mh-2", 30, [("success", 6)]),
        ("agent/mh-3", 40, [("failure", 1, "Preflight", TEST_LOG), ("success", 5)]),    # rerun of the same commit
        ("agent/mh-4", 50, [("cancelled", 3)]),
        ("agent/mh-4", 60, [("success", 10)]),
        ("agent/mh-5", 70, [(None, 1)]),
        ("main", 80, [("success", 4)]),
        ("main", 90, [("failure", 2, "Install elan", log("curl: (6) Could not resolve host: x"))]),
    ]

    def setUp(self):
        self.data = collected(Fake(self.RUNS))
        self.report = ci.summarize(self.data)
        self.pr, self.main = self.report["pr"], self.report["main"]

    def test_unfinished_and_cancelled_runs_are_no_result(self):
        self.assertEqual((self.pr["runs"], self.pr["decided"], self.pr["failed"]), (8, 6, 2))
        self.assertEqual(self.pr["failed_pct"], 33.3)
        self.assertEqual(self.pr["excluded"], {"cancelled": 1, "in_progress": 1})
        self.assertEqual(self.pr["cancelled_minutes"], 3)

    def test_first_pass_is_the_first_attempt_with_a_result(self):
        # mh-1 and mh-4 passed at once; mh-3 only on its rerun; mh-5 has no result yet
        self.assertEqual((self.pr["branches"], self.pr["first_pass"], self.pr["branches_failed"]), (4, 2, 2))
        self.assertEqual(self.pr["failed_per_branch"], 0.75)

    def test_reruns_and_flakes(self):
        self.assertEqual((self.pr["reruns"], self.pr["flakes"], self.pr["failed_attempts"]), (1, 1, 3))
        self.assertEqual((self.pr["failed_minutes"], self.pr["rerun_minutes"]), (5, 5))
        self.assertEqual(self.pr["categories"][ci.INFRA]["runs"], 1)
        self.assertEqual(self.pr["categories"][ci.PROOF]["runs"], 0)

    def test_repeated_pushes_are_one_problem(self):
        self.assertEqual(self.pr["categories"][ci.STALE], {"runs": 2, "problems": 1, "minutes": 4})

    def test_main_is_apart(self):
        self.assertEqual((self.main["decided"], self.main["failed"]), (2, 1))
        self.assertEqual(self.main["categories"][ci.INFRA]["runs"], 1)

    def test_durations(self):
        self.assertEqual((self.pr["median_min"], self.pr["p90_min"]), (4.5, 10))
        self.assertEqual((self.pr["median_success_min"], self.pr["p90_success_min"]), (5.5, 10))
        self.assertIsNone(ci.percentile([], 90))
        self.assertEqual(ci.percentile(list(range(1, 11)), 90), 9)

    def test_printed_report_and_comparison(self):
        text = ci.render(self.report)
        self.assertIn("| Failed runs, share | 33.3% |", text)
        self.assertIn("not met (33.3%)", text)
        better = ci.summarize(collected(Fake([("agent/mh-9", 0, [("success", 4)])])))
        text = ci.render(better, self.report)
        self.assertIn("| Failed runs, share | 0.0% | 33.3% | -33.3 |", text)
        self.assertIn("is not the effect of one change", text)
        self.assertIn("No pull request run", ci.render(ci.summarize(collected(Fake([])))))
        self.assertIn("agent/mh-3", ci.failure_lines(self.data))


class Reading(unittest.TestCase):
    def test_a_range_over_the_api_cap_is_split(self):
        runs = [(f"agent/mh-{i}", i, [("success", 1)]) for i in range(57)]
        with mock.patch.multiple(ci, API_CAP=10, PAGE=4):
            data = collected(Fake(runs))
        self.assertEqual(len(data["rows"]), 57)
        self.assertEqual(data["notes"], [])

    def test_bounds(self):
        runs = [(f"agent/mh-{i}", i, [("failure", 1, "Report", STALE_LOG)]) for i in range(20)]
        with mock.patch.multiple(ci, PAGE=4):
            api = Fake(runs)
            data = collected(api, max_runs=10, max_failures=3)
        self.assertEqual([r["branch"] for r in data["rows"]], [f"agent/mh-{i}" for i in range(19, 9, -1)])
        self.assertEqual(sum("/logs" in p for p in api.asked), 3)
        self.assertEqual(len(data["notes"]), 2)
        self.assertEqual(ci.summarize(data)["pr"]["categories"][ci.UNKNOWN]["runs"], 7)

    def test_rate_limit_gives_a_partial_report(self):
        for where in ("runs\\?", "/jobs"):
            with self.subTest(where=where):
                data = collected(Fake(Figures.RUNS, stop_at=where))
                self.assertIn("rate limit", " ".join(data["notes"]))
                self.assertIn("**Partial**", ci.render(ci.summarize(data)))

    def test_unreadable_earlier_attempts_are_said_to_be_missing(self):
        data = collected(Fake(Figures.RUNS, stop_at=r"attempts/1$"))
        self.assertTrue(any("not counted" in n for n in data["notes"]))

    def test_expired_log(self):
        data = collected(Fake([("agent/mh-1", 0, [("failure", 1, "Report", STALE_LOG)])], missing={101}))
        self.assertEqual(data["rows"][0]["attempts"][0]["failure"]["signature"], "log not available")
        self.assertIn("no longer on GitHub", data["notes"][0])

    def test_an_error_in_a_thread_is_not_lost(self):
        def bad(_):
            raise KeyError("x")
        with self.assertRaises(KeyError):
            ci.each([1, 2], bad)

    def test_cache_spares_requests_and_survives_damage(self):
        with tempfile.TemporaryDirectory() as tmp:
            first, second, third = (Fake(Figures.RUNS) for _ in range(3))
            a = collected(first, Path(tmp))
            b = collected(second, Path(tmp))
            self.assertEqual(ci.summarize(a), ci.summarize(b))
            self.assertEqual([p for p in second.asked if "workflows" not in p], [])
            for f in Path(tmp).iterdir():
                f.write_text("{", encoding="utf8")
            self.assertEqual(ci.summarize(collected(third, Path(tmp))), ci.summarize(a))


class Client(unittest.TestCase):
    def answer(self, *results):
        out = [subprocess.CompletedProcess([], code, stdout, stderr) for code, stdout, stderr in results]
        return mock.patch.object(ci.subprocess, "run", side_effect=out)

    def test_only_reads(self):
        with self.answer((0, "{}", "")) as run:
            ci.GitHub().json("x")
        self.assertEqual(run.call_args[0][0][:4], ["gh", "api", "--method", "GET"])

    def test_errors(self):
        api = ci.GitHub(pause=0)
        for err, kind in (("gh: Not Found (HTTP 404)", ci.Unavailable), ("gh: Gone (HTTP 410)", ci.Unavailable),
                          ("gh: API rate limit exceeded (HTTP 403)", ci.Stop), ("gh: Forbidden (HTTP 403)", ci.Stop)):
            with self.subTest(err=err), self.answer((1, "", err)) as run, self.assertRaises(kind):
                api.text("x")
            self.assertEqual(run.call_count, 1)
        with self.answer((1, "", "HTTP 502"), (0, "ok", "")):
            self.assertEqual(api.text("x"), "ok")
        with self.answer(*[(1, "", "HTTP 502")] * 3), self.assertRaises(ci.Stop):
            api.text("x")
        with mock.patch.object(ci.subprocess, "run", side_effect=FileNotFoundError), self.assertRaises(ci.Stop):
            api.text("x")


class Command(unittest.TestCase):
    def run_main(self, *args, api=None):
        buf = io.StringIO()
        with redirect_stdout(buf):
            code = ci.main(["--no-cache", "--since", "2029-12-31", "--until", "2030-01-02", *args], api or Fake(Figures.RUNS))
        return code, buf.getvalue()

    def test_json_is_a_baseline(self):
        code, text = self.run_main("--json")
        self.assertEqual(code, 0)
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "before.json"
            path.write_text(text, encoding="utf8")
            code, text = self.run_main("--baseline", str(path))
            self.assertEqual(code, 0)
            self.assertIn("| Failed runs | 2 | 2 | +0 |", text)
            path.write_text("[]", encoding="utf8")
            with self.assertRaises(SystemExit):
                self.run_main("--baseline", str(path))

    def test_baseline_range_and_partial_exit(self):
        code, text = self.run_main("--baseline", "2029-12-01..2029-12-02")
        self.assertEqual(code, 0)
        self.assertIn("Compared with 2029-12-01T00:00:00Z to 2029-12-02T23:59:59Z", text)
        self.assertEqual(self.run_main(api=Fake([], stop_at="runs"))[0], 3)

    def test_dates(self):
        self.assertEqual(ci.stamp(ci.moment("2030-01-01T02:00+01:00")), "2030-01-01T01:00:00Z")
        self.assertEqual(ci.stamp(ci.moment("2030-01-01", end=True)), "2030-01-01T23:59:59Z")
        with redirect_stderr(io.StringIO()), self.assertRaises(SystemExit):
            self.run_main("--baseline", "yesterday..today")


if __name__ == "__main__":
    unittest.main()
