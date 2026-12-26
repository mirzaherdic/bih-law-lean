"""Model routing (MH-2329): policy, router, wrapper commands with a fake `claude`, proof guard, regression cases, report."""
import json
import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from unittest import mock

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import proof_guard  # noqa: E402
import regress  # noqa: E402
import report  # noqa: E402
import route  # noqa: E402

OPUS, SONNET = "claude-opus-5-6", "claude-sonnet-5-6"
EXTRACT = "Extract norms: rest of the state election law"
TAIL = "Follow the deliver-issue skill (x)."


def start(title, issue="MH-1"):
    return f'Deliver Linear issue {issue} ("{title}") unattended, following the deliver-issue skill (x).'


def resume(note, issue="MH-1"):
    return f"The session was interrupted: {note}. Continue delivering {issue} from where you stopped, following x."


class State(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.state = Path(tmp.name)
        patch = mock.patch.object(route, "STATE", self.state)
        patch.start()
        self.addCleanup(patch.stop)

    def pilot(self, *missing):
        (self.state / "routing.json").write_text(json.dumps({"mode": "pilot", "unavailable": missing}))

    def decide(self, prompt):
        row = route.decide(prompt)
        route.record(row)
        return row


class Classify(unittest.TestCase):
    def test_types(self):
        for title, task in {
            EXTRACT: "norm_extraction",
            "Ingest and extract norms: insolvency in RS": "mixed",
            "Ingest: family code of RS": "mixed",
            "Certify: bars because of an indictment (batch 1): BIH-3299": "certification",
            "Cross-check: BIH-2685, BIH-2686": "certification",
            "Find candidates: rest of the state election law": "discovery",
            "Extract norms and find candidates: labour law": "mixed",
            "Bosnian text of Amendments XLVI-XLVIII": "unrecognized",
            "": "unrecognized",
        }.items():
            self.assertEqual(route.classify(title), task, title)

    def test_maintenance_wins_over_every_other_type(self):
        for title in ("Extract norms: speed up scripts/corpus/coverage.py", "Extract norms and fix the CI cache",
                      "Find candidates: refactor the discovery schedules", "Extract norms: update lean-toolchain",
                      "Pilot task-based Claude model selection for BiH law and keep repository maintenance on Opus"):
            self.assertEqual(route.classify(title), "maintenance", title)


class Decide(State):
    def test_opus_only_without_a_readable_pilot_switch(self):
        for text in (None, "{", "[]", '{"mode": "Pilot"}', '{"mode": "pilot", "unavailable": 3}', '{"mode": "opus-only"}'):
            if text is not None:
                (self.state / "routing.json").write_text(text)
            self.assertEqual(route.decide(start(EXTRACT))["model"], "opus", text)

    def test_only_extraction_leaves_opus(self):
        self.pilot()
        self.assertEqual(route.decide(start(EXTRACT))["model_id"], SONNET)
        for title in ("Certify: x", "Cross-check: BIH-0001", "Find candidates: x", "Ingest and extract norms: x", "x", "Merge queue"):
            self.assertEqual(route.decide(start(title))["model_id"], OPUS, title)
        self.assertEqual(route.decide("some other prompt")["model_id"], OPUS)

    def test_maintenance_stays_on_opus_on_retries_and_defers_without_it(self):
        self.pilot("sonnet", "haiku")
        title = start("Extract norms: repair the queue script")
        self.assertEqual(self.decide(title)["model"], "opus")
        self.assertEqual(self.decide(resume("the build failed"))["model"], "opus")
        self.pilot("opus")
        self.assertIsNone(self.decide(resume("the build failed"))["model"])
        (self.state / "routing.json").write_text(json.dumps({"mode": "opus-only", "unavailable": ["opus"]}))
        self.assertIsNone(route.decide(title)["model"])

    def test_failure_escalates_and_stays(self):
        self.pilot()
        self.assertEqual(self.decide(start(EXTRACT))["model"], "sonnet")
        row = self.decide(resume("The final report did not match its schema"))
        self.assertEqual((row["model"], row["task"], row["attempt"]), ("opus", "norm_extraction", 2))
        self.assertEqual((row["previous_model"], row["escalation"]), ("sonnet", "the earlier session failed"))
        self.assertEqual(self.decide(resume("the previous agent (claude) hit its usage limit"))["model"], "opus")

    def test_a_usage_limit_is_no_failure(self):
        self.pilot()
        self.decide(start(EXTRACT))
        note = "the previous agent (claude) hit its usage limit"
        self.assertEqual(self.decide(resume(note))["model"], "sonnet")
        again = f'Continue delivering Linear issue MH-1 ("{EXTRACT}") unattended. An earlier session stopped: {note}. {TAIL}'
        self.assertEqual(self.decide(again)["model"], "sonnet")

    def test_missing_models(self):
        self.pilot("sonnet")
        row = route.decide(start(EXTRACT))
        self.assertEqual((row["model"], row["escalation"]), ("opus", "sonnet unavailable"))
        self.pilot()
        self.decide(start(EXTRACT))
        gone = resume("There's an issue with the selected model (claude-sonnet-5-6). It may not exist")
        row = self.decide(gone)
        self.assertEqual((row["model"], row["escalation"]), ("opus", "sonnet was reported missing"))
        row = self.decide(gone)     # now Opus is the one reported
        self.assertIsNone(row["model"])
        row = self.decide(resume("the previous agent (claude) hit its usage limit"))
        self.assertEqual(row["model"], "opus", "after the wait Opus is tried again, not Sonnet")

    def test_work_begun_before_routing_stays_on_opus(self):
        self.pilot()
        self.assertEqual(route.decide(resume("x"))["model"], "opus")
        self.assertEqual(route.decide(f'Continue delivering Linear issue MH-1 ("{EXTRACT}") unattended. '
                                      f"An earlier session stopped: x. {TAIL}")["model"], "opus")

    def test_runner_prompts_are_the_ones_parsed(self):
        self.assertEqual(route.read_prompt(start(EXTRACT)), ("MH-1", EXTRACT, None))
        self.assertEqual(route.read_prompt(resume("a. b")), ("MH-1", None, "a. b"))


class Helpers(State):
    def task(self, *args):
        with mock.patch("builtins.print") as out:
            code = route.main(["task", *args])
        return code, out.call_args[0][0]

    def test_proofs_get_one_repair_then_opus(self):
        self.pilot()
        self.assertEqual([self.task("proof_fixed", "--failed", str(n))[1] for n in range(4)], ["sonnet", "sonnet", "opus", "opus"])
        last = json.loads((self.state / "routing.jsonl").read_text().splitlines()[2])
        self.assertEqual((last["task"], last["failed"], last["escalation"]), ("proof_fixed", 2, "2 failed"))

    def test_fields_climb(self):
        self.pilot()
        self.assertEqual([self.task("field_extraction", "--failed", str(n))[1] for n in range(3)], ["haiku", "sonnet", "opus"])
        self.pilot("haiku")
        self.assertEqual(self.task("field_extraction")[1], "sonnet")

    def test_maintenance_flag_and_unknown_task(self):
        self.pilot()
        self.assertEqual(self.task("proof_compile_error", "--maintenance"), (0, "opus"))
        self.assertEqual(self.task("certification")[0], 2)
        self.pilot("opus")
        self.assertEqual(self.task("field_extraction", "--maintenance")[0], route.EXIT_DEFERRED)

    def test_second_opinion_never_comes_from_the_model_it_checks(self):
        self.pilot()
        self.assertEqual(self.task("second_opinion"), (0, "sonnet"))
        self.pilot("sonnet")
        self.assertEqual(self.task("second_opinion")[0], route.EXIT_DEFERRED)

    def test_opus_only(self):
        self.assertEqual(self.task("field_extraction")[1], "opus")


class Launch(State):
    """The commands of documentation/routing/README.md: router, then the rest of the wrapper, as real processes."""

    def run_wrapper(self, prompt, *extra):
        fake = self.state / "gate.py"
        fake.write_text("import json, sys\nprint(json.dumps(sys.argv[1:]))\n")
        command = [sys.executable, str(HERE / "route.py"), "launch", "--", sys.executable, str(fake), "claude", "-p", prompt,
                   "--session-id", "s1", "--model", OPUS, *extra, "--effort", "low"]
        return subprocess.run(command, env={**os.environ, "BIH_BURST_ROOT": str(self.state)}, capture_output=True, text=True)

    def test_model_is_set_before_the_session_starts(self):
        self.pilot()
        done = self.run_wrapper(start(EXTRACT), "--fallback-model", "haiku")
        args = json.loads(done.stdout)
        self.assertEqual(args, ["claude", "-p", start(EXTRACT), "--session-id", "s1", "--effort", "low", "--model", SONNET])
        row = json.loads((self.state / "routing.jsonl").read_text())
        self.assertEqual((row["issue"], row["task"], row["model_id"], row["session"]), ("MH-1", "norm_extraction", SONNET, "s1"))
        (self.state / "routing.json").unlink()      # the rollback
        self.assertEqual(json.loads(self.run_wrapper(start(EXTRACT, "MH-2")).stdout)[-1], OPUS)

    def test_deferral_reads_as_a_usage_limit(self):
        self.pilot("opus")
        done = self.run_wrapper(start("Repair CI"))
        event = json.loads(done.stdout)
        self.assertEqual(done.returncode, route.EXIT_DEFERRED)
        self.assertTrue(event["is_error"])
        self.assertRegex(event["result"], r"usage limit: resets \d{4}-\d\d-\d\dT\d\d:\d\d:\d\dZ")     # runner: isQuotaError, quotaResetAt

    def test_a_broken_router_keeps_the_runner_s_model(self):
        self.pilot()
        with mock.patch.object(route, "decide", side_effect=KeyError("tasks")), mock.patch.object(route.os, "execvp") as run:
            run.side_effect = SystemExit
            with self.assertRaises(SystemExit):
                route.launch(["claude", "-p", "x", "--model", OPUS])
        run.assert_called_once_with("claude", ["claude", "-p", "x", "--model", OPUS])


class ProofGuard(unittest.TestCase):
    fixed = (HERE / "fixtures/fixed.lean").read_text(encoding="utf8")

    def fill(self, *proofs, text=None):
        text = text or self.fixed
        for proof in proofs or ["by omega"] * self.fixed.count(":= sorry"):
            text = text.replace(":= sorry", ":=" + ("" if proof.startswith("\n") else " ") + proof, 1)
        return text

    def test_filled_proofs_pass(self):
        self.assertEqual(proof_guard.problems(self.fixed, self.fill()), [])
        self.assertEqual(proof_guard.problems(self.fixed, self.fill("\n  fun h => by\n  omega", "x", "y", "z")), [])

    def test_weakened_statements_and_assumptions_are_rejected(self):
        for old, new in (("18 < years", "19 < years"), ("(paid : 0 < salary)", "(paid : 0 < salary) (no : False)"),
                         ("amount ≤ 6 * salary", "amount ≤ 7 * salary"), ("↔", "→"), ("namespace Rou", "axiom a : False\nnamespace Rou")):
            self.assertIn(old, self.fixed)
            self.assertEqual(len(proof_guard.problems(self.fixed, self.fill().replace(old, new, 1))), 1, new)

    def test_shortcuts_and_smuggled_commands_are_rejected(self):
        for proof in ("sorry", "by native_decide", "by admit", "by trivial\n  axiom a : False", "by omega /-", "by omega --",
                      "x\ntheorem y : True := trivial", "by omega\n  local instance : A := b", "by omega\n  set_option x true"):
            self.assertTrue(proof_guard.problems(self.fixed, self.fill(proof, "x", "y", "z")), proof)

    def test_toolchain_must_be_the_pinned_one(self):
        pinned = (proof_guard.ROOT / "lean-toolchain").read_text().strip().rsplit(":v", 1)[1]
        def lean(version):
            return lambda *a, **k: mock.Mock(stdout=f"Lean (version {version}, x86_64)")
        self.assertIsNone(proof_guard.toolchain_problem(run=lean(pinned)))
        self.assertIn("pinned", proof_guard.toolchain_problem(run=lean("4.0.0")))


class Regression(unittest.TestCase):
    def right(self):
        return {c["id"]: {k: v[1] for k, v in c["fields"].items()} for c in regress.CASES}

    def test_expected_answers_and_reversed_venue(self):
        answer = self.right()
        self.assertEqual(regress.differences(answer), [])
        answer["venue"]["residence_of"] = "defendant"
        self.assertEqual(len(regress.differences(answer)), 1)
        self.assertIn("rule reversed", regress.differences(answer)[0])

    def test_numbers_types_and_gaps(self):
        answer = self.right()
        answer["vat_gifts"]["small_gift_limit_km"] = 200
        answer["severance"]["due_if_dismissed_for_breach"] = 0
        del answer["venue"]["years_from_violation"]
        self.assertEqual(len(regress.differences(answer)), 3)
        self.assertEqual(len(regress.differences({})), sum(len(c["fields"]) for c in regress.CASES))

    def test_the_provisions_are_in_the_prompt(self):
        text = regress.prompt()
        for phrase in ("jedne trećine prosječne", "20,00 KM", "tužilac ima prebivalište"):
            self.assertIn(phrase, text)


class Report(unittest.TestCase):
    def test_groups_and_allowance(self):
        def run(issue, model, ok=True, outcome="implemented", started="1"):
            return {"issue": issue, "started": started, "model": model, "outcome": outcome, "ok": ok, "minutes": 10, "cost": 2.0}
        issues = report.by_issue([run("MH-1", SONNET), run("MH-2", SONNET, False, None), run("MH-2", OPUS, started="2"),
                                  run("MH-3", OPUS, outcome="handed_back")], {f"MH-{n}": EXTRACT for n in (1, 2, 3)})
        rows = {r["model"]: r for r in report.groups(issues)}
        self.assertEqual((rows[SONNET]["accepted"], rows[OPUS]["accepted"]), (1, 0))
        both = rows[f"{OPUS} + {SONNET}"]       # an escalated issue is not counted for either model alone
        self.assertEqual((both["accepted"], both["extra"], both["failed"], both["minutes"]), (1, 1, 1, 20))
        self.assertEqual(report.allowance([80, 84, 0, 3]), 7)

    def test_reads_first_and_last_events(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "MH-1-2026-12-26T00-00-00-000Z-claude.jsonl"
            path.write_text("\n".join(json.dumps(e, separators=(",", ":")) for e in [
                {"type": "system", "subtype": "init", "model": OPUS}, {"type": "x"},
                {"type": "result", "is_error": False, "duration_ms": 60000, "total_cost_usd": 1.5,
                 "structured_output": {"outcome": "implemented"}, "modelUsage": {OPUS: {}, SONNET: {}}}]))
            row = report.read_session(path)
        self.assertEqual((row["model"], row["outcome"], row["ok"], row["minutes"]), (OPUS, "implemented", True, 1))


if __name__ == "__main__":
    unittest.main()
