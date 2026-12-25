"""The merge queue on simulated pull requests (MH-957): python3 -m unittest discover -s scripts/merging

`origin` is a real bare repository holding the small repository of test_integrate.py, so merges, rebuilds and pushes are
real; GitHub's answers (PR state, check runs) come from `FakeGitHub`. A hook of the bare repository records every commit
main ever had, and each test ends by checking that CI had passed on every one the queue put there."""
import json
import os
import re
import sqlite3
import subprocess
import sys
import tempfile
import threading
import unittest
from pathlib import Path
from unittest import mock

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))
sys.path.insert(0, str(ROOT / "scripts/integration"))
import findings_store  # noqa: E402
import integrate  # noqa: E402
import merge_queue as mq  # noqa: E402
from test_integrate import ENV, change_finding, make_repository  # noqa: E402

PREFLIGHT = """import pathlib, sys
pathlib.Path(__file__).resolve().parents[2].joinpath("preflight-ran").touch()
sys.exit("the queue ran the preflight")
"""     # CI's work (MH-1463): the queue never runs it
LOG = "# Progress\n\nNewest first.\n\n- 2026-12-01 · MH-1 · First.\n"


class FakeGitHub:
    """PR n is the branch pr-n. CI passes a commit unless `verdict` says otherwise."""

    def __init__(self, test):
        self.test, self.closed, self.asked, self.reruns = test, set(), [], []
        self.verdict = lambda sha: "success"
        self.on_checks = lambda sha: None

    def pull(self, n):
        t, branch = self.test, f"pr-{n}"
        head = t.origin_git("rev-parse", "-q", "--verify", branch, code=None).strip()
        if head:
            t.last_head[n] = head
        merged = t.last_head.get(n) in t.origin_git("rev-list", "main").split()
        return {"state": "MERGED" if merged else "CLOSED" if n in self.closed else "OPEN", "draft": False, "base": "main",
                "branch": branch, "sha": head, "title": f"MH-{n}: change {n}", "fork": False}

    def required(self):
        return {"check"}

    def checks(self, sha):
        if not self.asked or self.asked[-1] != sha:
            self.asked.append(sha)
        self.on_checks(sha)
        verdict = self.verdict(sha)
        if verdict is None:
            return []
        if verdict == "success":
            self.test.passed.add(sha)
        return [{"id": len(self.reruns), "name": "check", "app": "github-actions", "status": "completed",
                 "conclusion": verdict, "url": "https://ci.invalid"}]

    def rerun(self, sha):
        self.reruns.append(sha)


class Simulated(unittest.TestCase):
    """The repository, GitHub and the worker; also for scripts/merge_train/test_merge_train.py."""

    @classmethod
    def setUpClass(cls):
        cls.base = tempfile.TemporaryDirectory()
        cls.addClassCleanup(cls.base.cleanup)
        seed = Path(cls.base.name) / "seed"
        make_repository(seed)
        (seed / "scripts/check_all.py").write_text(PREFLIGHT)
        (seed / "docs").mkdir(exist_ok=True)
        (seed / integrate.PROGRESS).write_text(LOG, encoding="utf8")
        (seed / ".gitignore").write_text("__pycache__/\n")
        for cmd in (["git", "init", "-q", "-b", "main"], ["git", "add", "-A"], ["git", "commit", "-q", "-m", "canonical"],
                    [sys.executable, "scripts/integrate.py"], ["git", "add", "-A"], ["git", "commit", "-q", "-m", "derived"]):
            subprocess.run(cmd, cwd=seed, env=ENV, check=True, capture_output=True)
        cls.seed = seed

    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.tmp = Path(tmp.name)
        env = mock.patch.dict(os.environ, ENV, clear=True)
        env.start()
        self.addCleanup(env.stop)
        self.origin, self.dev, self.folder = self.tmp / "origin.git", self.tmp / "dev", self.tmp / "queue"
        subprocess.run(["git", "clone", "-q", "--bare", str(self.seed), str(self.origin)], check=True)
        hook = self.origin / "hooks/post-update"
        hook.write_text('#!/bin/sh\n[ "$1" = refs/heads/main ] && git rev-parse main >> mains\nexit 0\n')
        hook.chmod(0o755)
        subprocess.run(["git", "clone", "-q", str(self.origin), str(self.dev)], check=True)
        self.passed, self.outside, self.last_head = set(), set(), {}
        self.start = self.origin_git("rev-parse", "main").strip()
        self.hub, self.store = FakeGitHub(self), mq.Store(self.folder)
        self.worker = self.new_worker()
        quiet = mock.patch.object(mq, "log")
        self.log = quiet.start()
        self.addCleanup(quiet.stop)

    def tearDown(self):
        """No commit reached main that CI had not passed, whatever the test did."""
        mains = (self.origin / "mains").read_text().split() if (self.origin / "mains").exists() else []
        self.assertFalse((self.folder / "preflight-ran").exists(), "the queue ran the preflight itself")
        for sha in mains:
            self.assertIn(sha, self.passed | self.outside, "a commit CI never passed reached main")

    def new_worker(self):
        return mq.Worker(self.folder, self.store, self.hub, str(self.origin), poll=0)

    def cmd(self, cwd, *args, code=0):
        r = subprocess.run(args, cwd=cwd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
        if code is not None:
            self.assertEqual(r.returncode, code, r.stdout)
        return r.stdout if r.returncode == 0 or code else ""

    def origin_git(self, *args, code=0):
        return self.cmd(self.origin, "git", *args, code=code)

    def git(self, *args):
        return self.cmd(self.dev, "git", *args)

    def push(self, n, change, start=None, branch=None):
        """Commits `change(root)` on `start` (default: the first commit, so the branch may be stale) and pushes it."""
        self.git("fetch", "-q", "origin")
        self.git("checkout", "-q", "--detach", start or self.start)
        change(self.dev)
        self.git("add", "-A")
        self.git("commit", "-q", "-m", f"MH-{n}: work\n\nCo-Authored-By: A <a@example.invalid>")
        self.git("push", "-q", "-f", "origin", f"HEAD:refs/heads/{branch or f'pr-{n}'}")
        return self.git("rev-parse", "HEAD").strip()

    def enqueue(self, n, *deps):
        self.store.add(n, self.origin_git("rev-parse", f"pr-{n}").strip(), f"pr-{n}", list(deps))

    def outside_merge(self, name):
        sha = self.push(0, lambda r: (r / name).write_text("x"), "origin/main", branch="outside")
        self.outside.add(sha)
        self.git("push", "-q", "origin", "HEAD:refs/heads/main")
        return sha

    def state(self, n):
        return self.store.get(n)["state"]

    def main_file(self, path):
        return self.origin_git("show", f"main:{path}")

    @staticmethod
    def note(n):
        """A new finding module (its import index is derived) and a line in the progress log."""
        def change(root):
            (root / f"BihLaw/Findings/Bih{n}.lean").write_text("-- fictional\n")
            log = root / integrate.PROGRESS
            text = log.read_text(encoding="utf8")
            log.write_text(text.replace("- 2026-12-01", f"- 2026-12-02 · MH-{n} · Work {n}.\n- 2026-12-01", 1), encoding="utf8")
            subprocess.run([sys.executable, "scripts/indexes.py"], cwd=root, check=True, capture_output=True)
        return change

    @staticmethod
    def title(text):
        def change(root):
            change_finding(root, "BIH-9101", title=text)
            subprocess.run([sys.executable, "scripts/findings_store.py", "build"], cwd=root, check=True, capture_output=True)
        return change


class Queue(Simulated):
    # --- the acceptance case
    def test_stale_pr_lands_after_rebuild_and_conflicting_pr_stays_visible(self):
        self.push(1, self.note(9201))
        self.push(2, self.note(9202))                  # stale once 1 is merged: index and progress log conflict
        self.push(3, lambda r: (self.note(9203)(r), self.title("Title of 3")(r)))
        conflicting = self.push(4, self.title("Title of 4"))
        for n in (1, 2, 3, 4):
            self.enqueue(n)
        self.worker.drain()

        self.assertEqual([self.state(n) for n in (1, 2, 3, 4)], ["merged", "merged", "merged", "conflict"])
        index = self.main_file("BihLaw/Findings.lean")
        for n in (9201, 9202, 9203):
            self.assertIn(f"import BihLaw.Findings.Bih{n}\n", index)
        self.assertEqual(re.findall(r"MH-(\d+)", self.main_file(integrate.PROGRESS)), ["9203", "9202", "9201", "1"])
        self.assertIn("Title of 3", self.main_file("FINDINGS.md"))
        self.assertIn("findings/records/BIH-9101.json", self.store.get(4)["message"])
        self.assertEqual(self.origin_git("rev-parse", "pr-4").strip(), conflicting)    # nothing pushed
        # One CI run per merged PR, on the commit that is now on main; none for the conflict.
        self.assertEqual(self.origin_git("rev-list", "--reverse", f"{self.start}..main").split(), self.hub.asked)
        self.assertEqual(self.origin_git("log", "-1", "--format=%B", "main").strip(),
                         "MH-3: change 3 (#3)\n\n* MH-3: work\n\nCo-Authored-By: A <a@example.invalid>")
        self.assertNotIn("pr-1", self.origin_git("branch"))

    def test_two_workers_at_once_have_one_authority(self):
        self.push(1, self.note(9201))
        self.push(2, self.note(9202))
        self.enqueue(1)
        self.enqueue(2)
        results = []

        def go():
            with mq.worker_lock(self.folder) as mine:
                results.append(mine)
                if mine:
                    barrier.wait(60)
                    mq.Worker(self.folder, mq.Store(self.folder), self.hub, str(self.origin), poll=0).drain()
                else:
                    barrier.wait(60)
        barrier = threading.Barrier(2)
        threads = [threading.Thread(target=go) for _ in range(2)]
        for t in threads:
            t.start()
        for t in threads:
            t.join()
        self.assertEqual(sorted(results), [False, True])
        self.assertEqual((self.state(1), self.state(2)), ("merged", "merged"))

    # --- nothing unvalidated
    def test_main_moving_after_ci_passed_is_refused_by_git_and_validated_again(self):
        self.push(1, self.note(9201))
        self.enqueue(1)
        real, moved = self.worker.publish, []

        def publish(candidate, base):
            if not moved:
                moved.append(self.outside_merge("outside.txt"))     # after the last look at main, before the push
            return real(candidate, base)
        with mock.patch.object(self.worker, "publish", publish):
            self.worker.drain()
        self.assertEqual(self.state(1), "merged")
        self.assertEqual(len(self.hub.asked), 2)
        self.assertNotEqual(*self.hub.asked)
        self.assertEqual(self.origin_git("rev-parse", "main^").strip(), moved[0])
        self.assertTrue(self.origin_git("log", "-1", "--format=%B", "main").startswith("MH-1: change 1 (#1)\n\n* MH-1: work"))

    def test_main_that_keeps_moving_ends_the_attempt(self):
        self.push(1, self.note(9201))
        self.enqueue(1)
        self.hub.on_checks = lambda sha: self.outside_merge(f"o{len(self.hub.asked)}.txt")
        self.worker.drain()
        self.assertEqual(self.state(1), "failed")
        self.assertIn("main moved", self.store.get(1)["message"])
        self.assertLessEqual(len(self.hub.asked), mq.MAX_REBUILDS)

    def test_failed_ci_does_not_merge_and_does_not_stop_the_next(self):
        self.push(1, lambda r: (r / "fails-ci").write_text("x"))
        self.push(2, self.note(9202))
        self.hub.verdict = lambda sha: "failure" if "fails-ci" in self.origin_git("ls-tree", "--name-only", sha) else "success"
        self.outside_merge("moved.txt")
        for n in (1, 2):
            self.enqueue(n)
        self.worker.drain()
        self.assertEqual([self.state(n) for n in (1, 2)], ["failed", "merged"])
        self.assertRegex(self.store.get(1)["message"],     # how the session repeats a failed preflight
                         r"CI failed.*integrate\.py --merge origin/main.*check_all\.py --preflight")

    def test_a_pr_that_removes_a_published_finding_is_stopped_before_ci(self):
        """CI's shallow checkout cannot compare with main, so this must not depend on CI's preflight."""
        def remove(root):
            (root / "findings/records/BIH-9101.json").unlink()
            path = root / "findings/findings.json"         # current, as `build` would write it
            left = {f["id"]: f for f in json.loads(path.read_text(encoding="utf8")) if f["id"] != "BIH-9101"}
            path.write_text(findings_store.render(left), encoding="utf8")
        self.push(1, remove)
        self.outside_merge("moved.txt")
        self.enqueue(1)
        self.worker.drain()
        self.assertEqual((self.state(1), self.hub.asked), ("conflict", []))
        self.assertIn("BIH-9101: is on main and has no record here", self.store.get(1)["message"])

    def test_missing_foreign_or_unfinished_check_never_counts(self):
        self.push(1, self.note(9201))
        self.enqueue(1)
        good = {"id": 1, "name": "check", "app": "github-actions", "status": "completed", "conclusion": "success", "url": ""}
        for runs in ([], [{**good, "name": "other"}], [{**good, "app": "someone"}], [{**good, "conclusion": "skipped"}],
                     [{**good, "status": "in_progress", "conclusion": None}],
                     [good, {**good, "id": 2, "name": "extra", "status": "queued", "conclusion": None}]):
            with self.subTest(runs=runs), mock.patch.object(self.hub, "checks", lambda sha: runs), \
                    mock.patch.object(mq, "CI_TIMEOUT", 0):
                self.enqueue(1)
                self.store.set(1, attempts=0)
                self.worker.drain()
                self.assertEqual(self.state(1), "failed")
                self.assertIn("did not finish", self.store.get(1)["message"])
        self.assertEqual(self.origin_git("rev-parse", "main").strip(), self.start)

    def test_branch_changed_after_queueing_is_not_merged(self):
        self.push(1, self.note(9201))
        self.enqueue(1)
        self.push(1, self.note(9202))
        self.worker.drain()
        self.assertEqual(self.state(1), "failed")
        self.assertIn("changed after", self.store.get(1)["message"])
        self.assertEqual(self.origin_git("rev-parse", "main").strip(), self.start)

    def test_a_branch_changed_after_queueing_costs_no_attempt(self):
        self.push(1, self.note(9201))
        self.enqueue(1)
        self.store.set(1, attempts=mq.MAX_ATTEMPTS - 1)
        self.push(1, self.note(9202))
        self.worker.drain()
        self.assertEqual((self.state(1), self.store.get(1)["attempts"]), ("failed", mq.MAX_ATTEMPTS - 1))
        self.enqueue(1)                                        # needs no --retry
        self.worker.drain()
        self.assertEqual(self.state(1), "merged")

    def test_publish_refuses_a_commit_that_is_not_on_its_base(self):
        head = self.push(1, self.note(9201))
        self.worker.prepare()
        self.worker.git("fetch", "-q", "origin", head)
        with self.assertRaises(mq.Rejected):
            self.worker.publish(head, head)

    # --- reruns, recovery, cancellation, order
    def test_current_single_commit_is_merged_as_it_is(self):
        head = self.push(1, self.note(9201))
        self.enqueue(1)
        self.worker.drain()
        self.assertEqual(self.origin_git("rev-parse", "main").strip(), head)
        self.assertEqual(self.hub.asked, [head])

    def test_interrupted_ci_is_rerun_once(self):
        self.push(1, self.note(9201))
        self.enqueue(1)
        self.hub.verdict = lambda sha: "success" if self.hub.reruns else "cancelled"
        self.worker.drain()
        self.assertEqual((self.state(1), len(self.hub.reruns)), ("merged", 1))
        self.push(2, self.note(9202))
        self.enqueue(2)
        self.hub.verdict = lambda sha: "cancelled"
        self.worker.drain()
        self.assertEqual((self.state(2), len(self.hub.reruns)), ("failed", 2))

    def killed(self, where):
        """The worker dies like a killed process: at `where`, with the lock's file left behind."""
        class Killed(BaseException):
            pass
        real = self.worker.git

        def git(*args, **kw):
            if where == "push" and args[0] == "push":     # the candidate is recorded, not yet on GitHub
                raise Killed
            return real(*args, **kw)
        at = mock.patch.object(self.worker, "git", git) if where == "push" else \
            mock.patch.object(self.worker, where, side_effect=Killed)
        with at, self.assertRaises(Killed):
            self.worker.drain()
        self.assertEqual(self.state(1), "working")
        (self.folder / "repo/.git/index.lock").touch()
        self.new_worker().drain()
        self.assertEqual(self.state(1), "merged")

    def test_worker_killed_at_each_step_is_continued(self):
        for where in ("build", "push", "ci_passed", "publish", "finish"):
            with self.subTest(where):
                self.setUp()
                self.outside_merge("moved.txt")
                self.push(1, self.note(9201))
                self.enqueue(1)
                self.killed(where)
                self.assertEqual(self.origin_git("rev-list", "--count", f"{self.start}..main").strip(), "2")
                if where in ("ci_passed", "publish", "finish"):       # CI's work is not repeated
                    self.assertEqual(len(self.hub.asked), 1)
                self.tearDown()

    def test_cancelled_and_closed(self):
        for n in (1, 2, 3):
            self.push(n, self.note(9200 + n))
            self.enqueue(n)
        self.store.set(1, cancel=1)
        self.hub.closed.add(2)
        self.hub.on_checks = lambda sha: self.store.set(3, cancel=1)     # while its CI runs
        self.worker.drain()
        self.assertEqual([self.state(n) for n in (1, 2, 3)], ["cancelled"] * 3)
        self.assertEqual(self.store.get(1)["attempts"], 0)
        self.assertEqual(self.origin_git("rev-parse", "main").strip(), self.start)

    def test_dependency_queued_later_goes_first(self):
        for n in (1, 2, 3, 4):
            self.push(n, self.note(9200 + n))
        self.enqueue(1, 2)
        self.enqueue(3)
        self.worker.drain()
        self.assertEqual((self.state(1), self.state(3)), ("queued", "merged"))     # one that waits blocks nobody
        self.enqueue(2)
        self.worker.drain()
        self.assertEqual((self.state(1), self.state(2)), ("merged", "merged"))
        order = self.origin_git("log", "--reverse", "--format=%s", f"{self.start}..main")
        self.assertLess(order.index("MH-2"), order.index("MH-1:"))
        self.push(5, self.note(9205))
        self.enqueue(5, 4)
        self.hub.closed.add(4)
        self.worker.drain()
        self.assertEqual(self.state(5), "failed")

    def test_circular_dependency_is_refused(self):
        for n in (1, 2):
            self.push(n, self.note(9200 + n))
        self.enqueue(1, 2)
        with self.assertRaisesRegex(mq.Rejected, "wait for itself"):
            self.enqueue(2, 1)
        self.enqueue(2)

    def test_attempts_and_tool_errors_are_bounded(self):
        self.push(1, self.note(9201))
        with mock.patch.object(self.hub, "pull", side_effect=mq.ToolError("no network")):
            for _ in range(mq.MAX_ATTEMPTS):
                self.enqueue(1)
                self.worker.drain()
                self.assertEqual(self.state(1), "failed")
        with self.assertRaisesRegex(mq.Rejected, "Do not hand back yet"):
            self.enqueue(1)
        self.store.add(1, self.origin_git("rev-parse", "pr-1").strip(), "pr-1", [], reset=True)
        self.worker.drain()
        self.assertEqual(self.state(1), "merged")

    def use_up(self, **values):
        self.store.set(1, state="failed", attempts=mq.MAX_ATTEMPTS, seen=1, **values)

    def again(self, **kw):
        return self.store.add(1, self.origin_git("rev-parse", "pr-1").strip(), "pr-1", [], **kw)

    def test_a_session_starts_a_new_round_only_with_a_cause_and_a_fix(self):
        self.push(1, self.note(9201))
        self.enqueue(1)
        self.use_up()
        for why in (None, "  "):
            with self.assertRaisesRegex(mq.Rejected, "--retry"):
                self.again(retry=why)
        with self.assertRaisesRegex(mq.Rejected, "push a fix first"):
            self.again(retry="the index was stale; rebuilt")
        self.push(1, self.note(9202))
        e = self.again(retry="the index was stale; rebuilt")
        self.assertEqual((e["state"], e["attempts"], e["rounds"]), ("queued", 0, 2))
        self.worker.drain()
        self.assertEqual(self.state(1), "merged")

    def test_the_same_commit_may_go_again_when_the_pr_was_not_the_cause(self):
        self.push(1, self.note(9201))
        self.enqueue(1)
        self.store.set(1, attempts=mq.MAX_ATTEMPTS - 1)
        with mock.patch.object(self.hub, "pull", side_effect=mq.ToolError("no network")):
            self.worker.drain()
        self.assertEqual(self.store.get(1)["outside"], 1)
        self.assertEqual(self.again(retry="GitHub was down; it answers again")["rounds"], 2)

    def test_rounds_are_bounded_and_an_ordinary_attempt_keeps_the_round(self):
        self.push(1, self.note(9201))
        self.enqueue(1)
        for n in range(2, mq.MAX_ROUNDS + 1):
            self.use_up(outside=1)
            self.assertEqual(self.again(retry="x")["rounds"], n)
            self.store.set(1, state="failed", attempts=1)
            self.assertEqual(self.again()["rounds"], n)
        self.use_up(outside=1)
        with self.assertRaisesRegex(mq.Rejected, "Hand back"):
            self.again(retry="x")
        self.assertEqual(self.again(reset=True)["rounds"], 1)

    def test_a_queue_from_before_rounds_is_taken_over(self):
        folder = self.tmp / "old"
        folder.mkdir()
        old = {k: v for k, v in mq.Store.COLUMNS.items() if k not in ("rounds", "outside")}
        db = sqlite3.connect(folder / "queue.sqlite")
        db.execute("CREATE TABLE entries (" + ", ".join(f"{k} {v}" for k, v in old.items()) + ")")
        db.execute("INSERT INTO entries (pr, seq, state, attempts) VALUES (7, 1, 'failed', 5)")
        db.commit()
        db.close()
        mq.Store(folder)
        e = mq.Store(folder).get(7)
        self.assertEqual((e["attempts"], e["rounds"], e["outside"]), (5, 1, 0))

    def test_result_that_came_between_two_calls_is_reported_once(self):
        self.push(1, self.title("Mine"))
        self.push(2, self.title("Theirs"))
        self.git("push", "-q", "origin", "HEAD:refs/heads/main")
        self.outside.add(self.git("rev-parse", "HEAD").strip())
        self.enqueue(1)
        args = mock.Mock(pr=1, after=[], wait=0, reset=False, retry=None)
        with mock.patch.object(mq, "GitHub", lambda repo: self.hub), mock.patch.object(mq, "slug", str), \
                mock.patch.object(mq, "ensure_worker"), mock.patch("builtins.print") as said, \
                mock.patch.object(Path, "cwd", lambda: self.dev), mock.patch.object(mq, "run", self.in_dev(mq.run)):
            self.assertEqual(mq.land(self.folder, args), mq.PENDING)
            self.worker.drain()
            self.assertEqual(mq.land(self.folder, args), 1)
            self.assertIn("#1 conflict", said.call_args.args[0])
            self.assertEqual(self.state(1), "conflict")
            self.assertEqual(mq.land(self.folder, args), mq.PENDING)      # asked for again: a new attempt

    def in_dev(self, real):
        """`land` runs git in the session's worktree, its current directory."""
        return lambda cmd, cwd=None, **kw: real(cmd, cwd or self.dev, **kw)

    def test_queued_again_keeps_its_place(self):
        for n in (1, 2):
            self.push(n, self.note(9200 + n))
            self.enqueue(n)
        self.enqueue(1)
        self.assertEqual([e["pr"] for e in self.store.active()], [1, 2])


class Host(unittest.TestCase):
    """The queue runs only where the agent runner keeps the state of this project."""

    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.runner, self.folder = Path(tmp.name) / "runner", Path(tmp.name) / "queue"
        env = mock.patch.dict(os.environ, {"AGENT_STATE_ROOT": str(self.runner), "BIH_MERGE_QUEUE_DIR": str(self.folder)})
        env.start()
        self.addCleanup(env.stop)

    def call(self, *argv):
        with mock.patch("builtins.print") as said, mock.patch.object(mq, "land", return_value=0) as land, \
                mock.patch.object(mq, "work", return_value=0) as work:
            code = mq.main(list(argv))
        return code, land.called or work.called, str(said.call_args)

    def test_another_machine_is_refused_and_leaves_nothing(self):
        for argv in (["land", "1"], ["work", "url"], ["status"], ["cancel", "1"]):
            with self.subTest(argv):
                code, ran, said = self.call(*argv)
                self.assertEqual((code, ran), (1, False))
                self.assertIn("only on the runner host", said)
        self.assertFalse(self.folder.exists())

    def test_a_queue_already_begun_there_ends_with_the_reason(self):
        store = mq.Store(self.folder)
        store.add(1, "a", "pr-1", [])
        self.assertEqual(self.call("work", "url")[:2], (1, False))     # also what an old checkout's `land` starts
        self.assertEqual(store.get(1)["state"], "failed")
        self.assertIn("only on the runner host", store.get(1)["message"])

    def test_the_runner_host_is_served(self):
        (self.runner / "bih-law").mkdir(parents=True)
        for argv in (["land", "1"], ["work", "url"]):
            self.assertEqual(self.call(*argv)[:2], (0, True))

    def test_the_default_is_the_runner_s_own_folder(self):
        del os.environ["AGENT_STATE_ROOT"]
        self.assertEqual(mq.runner_state(), Path.home() / ".local/state/agent-runner/bih-law")


class Protection(unittest.TestCase):
    def required(self, rules, protected=False, classic=None):
        hub = mq.GitHub("o/r")
        answer = subprocess.CompletedProcess([], 0 if classic else 1, json.dumps(classic or {}), "HTTP 404")
        with mock.patch.object(hub, "api", lambda path: rules if "/rules/" in path else {"protected": protected}), \
                mock.patch.object(mq, "run", return_value=answer):
            return hub.required()

    def test_required_names_only_grow(self):
        rule = {"type": "required_status_checks", "parameters": {"required_status_checks": [{"context": "extra"}]}}
        self.assertEqual(self.required([]), {"check"})
        self.assertEqual(self.required([rule, {"type": "non_fast_forward"}]), {"check", "extra"})
        self.assertEqual(self.required([], True, {"required_status_checks": {"contexts": ["old"]}}), {"check", "old"})

    def test_a_rule_the_push_would_bypass_stops_the_queue(self):
        for args in (([{"type": "pull_request"}],), ([{"type": "merge_queue"}],), ([{"type": "update"}],),
                     ([], True, {"required_pull_request_reviews": {"x": 1}}), ([], True, {"lock_branch": {"enabled": True}})):
            with self.subTest(args), self.assertRaisesRegex(mq.Rejected, "owner decides"):
                self.required(*args)


class ProgressLog(unittest.TestCase):
    A, B = "- 2026-12-02 · MH-2 · A.\n", "- 2026-12-03 · MH-3 · B.\n"

    def test_only_added_lines_are_combined(self):
        def put(line):
            return LOG.replace("- 2026", line + "- 2026", 1)
        self.assertEqual(integrate.combined_log(LOG, put(self.B), put(self.A)), put(self.B + self.A))
        for other in (put(self.A).replace("First", "Changed"), LOG.replace("- 2026-12-01 · MH-1 · First.\n", ""),
                      put("free text\n"), put(self.A).replace("Newest", "Oldest")):
            self.assertIsNone(integrate.combined_log(LOG, put(self.B), other), other)


    def test_a_line_main_has_further_down_stays_there(self):
        """The first trains put lines below the top of the list; branches from before them still merge."""
        self.assertEqual(integrate.combined_log(LOG, LOG.replace("- 2026", self.B + "- 2026", 1), LOG + self.A),
                         LOG.replace("- 2026", self.B + "- 2026", 1) + self.A)

    def test_lines_main_added_between_existing_ones(self):
        """As seen in MH-1329: main keeps its order, the branch's line goes on top."""
        head, first, second, third = "# Progress\n\n", *(f"- 2026-12-01 · MH-{n} · x.\n" for n in (13, 12, 11))
        base = head + first + second + third
        main = head + self.A + first + second + "- 2026-12-02 · MH-4 · C.\n" + third + "- 2026-12-02 · MH-5 · D.\n"
        self.assertEqual(integrate.combined_log(base, head + self.B + first + second + third, main),
                         main.replace(head, head + self.B))
        for bad in (head + second + first + third, head + self.B + first + third, head + first + second + "- 2026-12-01 · MH-11 · y.\n"):
            self.assertIsNone(integrate.combined_log(base, bad, main), bad)
            self.assertIsNone(integrate.combined_log(base, head + self.B + first + second + third, bad), bad)


class Workflow(unittest.TestCase):
    CI = (ROOT / ".github/workflows/ci.yml").read_text(encoding="utf8")

    def test_ci_runs_on_the_exact_commit_and_only_cancels_the_same_pr(self):
        self.assertIn("ref: ${{ github.event.pull_request.head.sha || github.sha }}", self.CI)
        self.assertIn("format('pr-{0}', github.event.pull_request.number) || startsWith(github.ref_name, 'merge-queue/') "
                      "&& github.ref_name || github.run_id }}", self.CI)
        self.assertIn("cancel-in-progress: ${{ github.event_name == 'pull_request' || "
                      "startsWith(github.ref_name, 'merge-queue/') }}", self.CI)

    def test_ci_runs_on_the_queue_s_branches(self):
        self.assertIn(f'branches: [main, "{mq.QUEUE_BRANCH}*"]', self.CI)

    def test_the_required_check_is_a_job(self):
        for name in mq.REQUIRED:
            self.assertRegex(self.CI, rf"(?m)^  {name}:$")

    def test_only_publish_writes_main(self):
        source = (ROOT / "scripts/merge_queue.py").read_text(encoding="utf8")
        self.assertEqual(source.count(":refs/heads/{MAIN}\"]"), 1)
        self.assertNotIn('"--force"', source)


if __name__ == "__main__":
    unittest.main()
