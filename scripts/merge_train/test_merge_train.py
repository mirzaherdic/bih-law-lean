"""The merge queue with CI running on several candidates at once: python3 -m unittest discover -s scripts/merge_train

On the simulated repository and GitHub of scripts/merging/test_merge_queue.py. A folder of its own, so that CI runs it beside
those tests and not after them."""
import sys
import unittest
from pathlib import Path
from unittest import mock

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts/merging"))
import test_merge_queue as simulated  # noqa: E402

mq = simulated.mq


class Train(simulated.Simulated):
    def three(self, *changes):
        for n, change in enumerate(changes, 1):
            self.push(n, change)
            self.enqueue(n)

    def steps_until(self, done, limit=30):
        for _ in range(limit):
            if done():
                return
            self.worker.step()
        self.fail("the queue did not get there")

    def fails_with(self, name):
        """CI fails every commit that has the file."""
        self.hub.verdict = lambda sha: "failure" if name in self.origin_git("ls-tree", "--name-only", sha).split() else "success"

    def test_ci_runs_on_several_at_once_and_each_is_tested_once(self):
        self.outside_merge("moved.txt")
        self.three(*(self.note(9200 + n) for n in range(1, 9)))
        heads = {n: self.origin_git("rev-parse", f"pr-{n}").strip() for n in range(1, 9)}
        self.hub.verdict = lambda sha: None                  # nothing has finished
        self.worker.prepare()
        for _ in range(16):
            self.worker.step()
        self.assertEqual(self.worker.train, [1, 2, 3, 4, 5, 6])  # PARALLEL
        base = self.origin_git("rev-parse", "main").strip()
        for n in (1, 2, 3, 4, 5, 6):                              # each candidate is one commit on the one ahead
            self.assertEqual(self.origin_git("rev-parse", f"merge-queue/{n}^").strip(), base)
            base = self.origin_git("rev-parse", f"merge-queue/{n}").strip()
        self.assertEqual({n: self.origin_git("rev-parse", f"pr-{n}").strip() for n in heads}, heads)     # untouched
        self.assertIn("together with #1, #2", self.store.get(3)["message"])

        self.hub.verdict = lambda sha: "success"
        self.worker.drain()
        self.assertEqual([self.state(n) for n in heads], ["merged"] * 8)
        self.assertEqual(self.origin_git("log", "--reverse", "--format=%s", "main~8..main").split("\n")[:8],
                         [f"MH-{n}: change {n} (#{n})" for n in heads])
        self.assertEqual(set(self.origin_git("rev-list", "main~8..main").split()), set(self.hub.asked))
        self.assertNotIn("merge-queue", self.origin_git("branch"))

    def test_the_log_stays_newest_first_and_a_later_pr_still_merges(self):
        self.outside_merge("moved.txt")
        self.three(self.note(9201), self.note(9202), self.note(9203))
        self.push(4, self.note(9204))                         # from the same old main, queued once the train has landed
        real, self.hub.verdict = self.hub.verdict, lambda sha: None
        self.worker.prepare()
        self.steps_until(lambda: len(self.worker.train) == 3 and self.store.get(3)["candidate"])
        self.hub.verdict = real
        self.worker.drain()
        self.enqueue(4)
        self.worker.drain()
        self.assertEqual([self.state(n) for n in (1, 2, 3, 4)], ["merged"] * 4)
        self.assertEqual(simulated.re.findall(r"MH-(\d+)", self.main_file(simulated.integrate.PROGRESS)),
                         ["9204", "9203", "9202", "9201", "1"])

    def test_a_pr_behind_passes_first_and_waits(self):
        self.outside_merge("moved.txt")
        self.three(self.note(9201), self.note(9202))
        self.hub.verdict = lambda sha: None if sha == self.store.get(1)["candidate"] else "success"
        self.worker.prepare()
        for _ in range(8):
            self.worker.step()
        self.assertEqual([self.state(n) for n in (1, 2)], ["working", "working"])
        self.assertEqual(self.origin_git("log", "-1", "--format=%s", "main").strip(), "MH-0: work")

    def test_failure_of_the_first_takes_its_change_out_of_the_others(self):
        self.outside_merge("moved.txt")
        self.three(lambda r: (r / "bad").write_text("x"), self.note(9202), self.note(9203))
        original = self.origin_git("rev-parse", "pr-1").strip()
        self.fails_with("bad")
        real, self.hub.verdict = self.hub.verdict, lambda sha: None
        self.worker.prepare()
        self.steps_until(lambda: len(self.worker.train) == 3 and self.store.get(3)["candidate"])
        self.hub.verdict = real
        self.worker.drain()
        self.assertEqual([self.state(n) for n in (1, 2, 3)], ["failed", "merged", "merged"])
        self.assertEqual([self.store.get(n)["attempts"] for n in (2, 3)], [0, 0])
        self.assertNotIn("bad", self.origin_git("ls-tree", "--name-only", "main").split())
        self.assertNotIn("MH-1:", self.origin_git("log", "--format=%B", "main"))
        self.assertEqual(self.origin_git("rev-parse", "pr-1").strip(), original)

    def test_a_candidate_whose_preflight_fails_in_ci_never_reaches_main(self):
        """The queue pushes it unchecked (MH-1463); CI's failed first step takes it out and those behind are built without it."""
        self.outside_merge("moved.txt")
        self.three(self.note(9201), lambda r: (r / "stale").write_text("x"), self.note(9203), self.note(9204))
        self.fails_with("stale")
        fails, self.hub.verdict = self.hub.verdict, lambda sha: None
        self.worker.prepare()
        self.steps_until(lambda: self.worker.train == [1, 2, 3, 4] and self.store.get(4)["candidate"])
        first = {n: self.store.get(n)["candidate"] for n in (1, 2, 3, 4)}
        self.assertEqual(self.origin_git("rev-parse", "merge-queue/2").strip(), first[2])     # pushed, so CI judges it
        self.hub.verdict = fails
        self.worker.drain()
        self.assertEqual([self.state(n) for n in (1, 2, 3, 4)], ["merged", "failed", "merged", "merged"])
        self.assertIn("check_all.py --preflight", self.store.get(2)["message"])
        main = self.origin_git("rev-list", "main").split()
        self.assertIn(first[1], main)
        for n in (2, 3, 4):                                   # 3 and 4 were built on 2: other commits now
            self.assertNotIn(first[n], main)
        self.assertNotIn("stale", self.origin_git("ls-tree", "--name-only", "main").split())
        self.assertEqual([self.store.get(n)["attempts"] for n in (2, 3, 4)], [1, 0, 0])

    def test_failure_in_the_middle_is_judged_once_the_ones_ahead_are_merged(self):
        self.outside_merge("moved.txt")
        self.three(self.note(9201), lambda r: (r / "bad").write_text("x"), self.note(9203))
        self.fails_with("bad")
        fails = self.hub.verdict
        self.hub.verdict = lambda sha: None if sha == self.store.get(1)["candidate"] else fails(sha)
        self.worker.prepare()
        self.steps_until(lambda: 2 in self.worker.doubts and self.worker.train == [1, 3])
        for _ in range(4):
            self.worker.step()
        self.assertEqual(self.state(2), "queued")           # 1 may be the cause
        self.assertEqual(self.store.get(3)["base"], self.store.get(1)["candidate"])
        self.hub.verdict = fails
        self.worker.drain()
        self.assertEqual([self.state(n) for n in (1, 2, 3)], ["merged", "failed", "merged"])
        self.assertEqual(self.store.get(2)["attempts"], 1)

    def test_a_conflict_with_a_pr_that_fails_is_forgotten(self):
        self.outside_merge("moved.txt")
        self.three(lambda r: (self.title("Mine")(r), (r / "bad").write_text("x")), self.title("Theirs"))
        self.fails_with("bad")
        fails, self.hub.verdict = self.hub.verdict, lambda sha: None
        self.worker.prepare()
        self.steps_until(lambda: 2 in self.worker.doubts)
        self.hub.verdict = fails
        self.worker.drain()
        self.assertEqual([self.state(n) for n in (1, 2)], ["failed", "merged"])
        self.assertIn("Theirs", self.main_file("FINDINGS.md"))

    def test_cancelling_the_first_rebuilds_the_others(self):
        self.outside_merge("moved.txt")
        self.three(self.note(9201), self.note(9202))
        self.hub.verdict = lambda sha: None
        self.worker.prepare()
        self.steps_until(lambda: self.worker.train == [1, 2] and self.store.get(2)["candidate"])
        self.store.set(1, cancel=1)
        self.hub.verdict = lambda sha: "success"
        self.worker.drain()
        self.assertEqual([self.state(n) for n in (1, 2)], ["cancelled", "merged"])
        self.assertNotIn("MH-1:", self.origin_git("log", "--format=%B", "main"))

    def test_a_new_worker_goes_on_with_the_same_candidates(self):
        self.outside_merge("moved.txt")
        self.three(self.note(9201), self.note(9202), self.note(9203))
        self.hub.verdict = lambda sha: None
        self.worker.prepare()
        self.steps_until(lambda: len(self.worker.train) == 3 and self.store.get(3)["candidate"])
        before = [self.store.get(n)["candidate"] for n in (1, 2, 3)]
        self.hub.verdict = lambda sha: "success"
        self.new_worker().drain()
        self.assertEqual(self.origin_git("rev-list", "--reverse", "main~3..main").split(), before)

    def test_the_pr_shows_the_candidate_before_main_gets_it(self):
        self.outside_merge("moved.txt")
        self.three(self.note(9201))
        real = self.worker.publish

        def publish(candidate, base):
            self.assertEqual(self.hub.pull(1)["sha"], candidate)
            return real(candidate, base)
        with mock.patch.object(self.worker, "publish", publish):
            self.worker.drain()
        self.assertEqual(self.state(1), "merged")

    def test_a_dependency_ahead_in_the_train_is_enough(self):
        self.outside_merge("moved.txt")
        for n in (1, 2):
            self.push(n, self.note(9200 + n))
        self.enqueue(1)
        self.enqueue(2, 1)
        self.hub.verdict = lambda sha: None
        self.worker.prepare()
        self.steps_until(lambda: self.worker.train == [1, 2])
        self.hub.verdict = lambda sha: "success"
        self.worker.drain()
        self.assertEqual([self.state(n) for n in (1, 2)], ["merged", "merged"])

    def test_a_merge_that_changes_the_queue_ends_the_worker_s_version(self):
        def change(root):
            (root / "scripts/merge_queue.py").write_text("# another version\n")
        self.three(change, self.note(9202))
        self.worker.drain()
        self.assertTrue(self.worker.outdated)
        self.assertEqual(self.state(1), "merged")
        self.assertIn(self.state(2), mq.ACTIVE)             # the new version goes on

    def test_the_worktree_the_worker_was_started_from_is_gone(self):
        """The session that started it removes its worktree once its PR is merged (MH-1465)."""
        def change(root):
            (root / "scripts/merge_queue.py").write_text("# another version\n")
        self.push(1, self.note(9201))
        self.enqueue(1)
        with mock.patch.object(mq, "HERE", self.tmp / "removed/scripts/merge_queue.py"):
            self.worker.drain()
            self.assertEqual(self.state(1), "merged")
            self.assertFalse(self.worker.outdated)          # main has the version that runs
            self.push(2, change, "origin/main")
            self.enqueue(2)
            self.worker.drain()
        self.assertEqual(self.state(2), "merged")
        self.assertTrue(self.worker.outdated)
        self.assertEqual([c.args[0] for c in self.log.call_args_list if "error" in c.args[0]], [])


if __name__ == "__main__":
    unittest.main()
