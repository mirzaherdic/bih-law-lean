#!/usr/bin/env python3
"""Merges pull requests into main in order, each as the exact commit CI passed (MH-957); CI runs on several at once.

  python3 scripts/merge_queue.py land [PR] [--after PR …]   queue a PR (default: this branch's) and wait for the result
  python3 scripts/merge_queue.py status                     the queue and the last results
  python3 scripts/merge_queue.py cancel PR                  take a PR out (never after its commit is on main)

`land` exits 0 when the PR is merged, 1 when it was not (the reason and what to do are printed), and 75 when it is still
in the queue after --wait seconds: run the same command again; it keeps its place. Waiting needs no other polling.

All of it runs only on the runner host: a second queue elsewhere cannot see this one, and each would undo the other's CI runs.
A detached worker, the only one there (a file lock), keeps a train of up to PARALLEL PRs. For each it
  1. merges the PR into the commit before it (main's tip for the first, else the candidate of the PR ahead) with
     scripts/integrate.py: derived files are rebuilt, a conflict in a canonical file is reported, nothing pushed;
  2. makes one commit of the result whose only parent is that commit (the candidate) and runs the preflight on it;
  3. pushes the candidate to the branch merge-queue/<PR>, where CI runs on it, at the same time as on the others;
  4. when it is first and the required checks passed on that commit, pushes the same commit to the PR's branch and then,
     without force, to main.
Git accepts step 4 only while main is still the candidate's parent, so nothing CI has not seen can get in. A PR that fails
behind others is taken out of the train, and is judged only when what it was tested on is main. Those behind it, and all
of them when main moved from outside, are built again. The PR's own branch never holds another PR's unmerged work.

The state is $BIH_MERGE_QUEUE_DIR (default ~/.local/state/bih-law-merge-queue): queue.sqlite, worker.log and a clone of its
own. It survives a killed worker or session: the next `land` starts a worker, which continues. How it fits the runner,
recovery and rollback: documentation/merge-queue.md.
"""
import argparse
import contextlib
import fcntl
import json
import os
import re
import shutil
import sqlite3
import subprocess
import sys
import time
from pathlib import Path

HERE = Path(__file__).resolve()
MAIN = "main"
REQUIRED = ("check",)        # the job of .github/workflows/ci.yml; a repository rule can add names, never remove one
PARALLEL = 4                 # candidates CI runs on at once; GitHub runs 20 jobs at a time for a free account
QUEUE_BRANCH = "merge-queue/"   # .github/workflows/ci.yml runs on these branches
MAX_REBUILDS = 5             # candidates built for one attempt because main moved
MAX_ATTEMPTS = 5             # unsuccessful attempts of one PR in one round before `land` refuses it
MAX_ROUNDS = 3               # rounds of attempts a session may use (`land --retry`); after them only the owner's --reset
MAX_ERRORS = 5               # tool or network errors in one attempt
CI_TIMEOUT = 45 * 60
MERGED_TIMEOUT = 120         # for GitHub to show a push on the PR: its new head, then that it is merged
PENDING = 75                 # exit status: still queued
ACTIVE = ("queued", "working")
INTERRUPTED = ("cancelled", "timed_out", "startup_failure", "stale")   # the run did not finish: rerun once
RULES = ("required_status_checks", "deletion", "non_fast_forward", "required_linear_history")   # what a fast-forward keeps


class Rejected(Exception):
    """The attempt ends: `state` is failed, conflict or cancelled. Not `final`: it depends on what the PR was built on, so
    behind other PRs it counts only once those are merged. `outside`: the PR did not cause it, so the same commit may pass."""

    def __init__(self, state: str, message: str, final: bool = False, outside: bool = False):
        super().__init__(message)
        self.state, self.final, self.outside = state, final, outside


class Moved(Exception):
    """main is no longer the candidate's parent."""


class ToolError(Exception):
    """git, gh or the network failed; the step may be tried again."""


def state_dir() -> Path:
    return Path(os.environ.get("BIH_MERGE_QUEUE_DIR") or Path.home() / ".local/state/bih-law-merge-queue")


def runner_state() -> Path:
    """Where the agent runner keeps this project's state (its src/state.ts). Only the runner host has it."""
    return Path(os.environ.get("AGENT_STATE_ROOT") or Path.home() / ".local/state/agent-runner") / "bih-law"


def run(cmd: list[str], cwd: Path | None = None, timeout: int = 600) -> subprocess.CompletedProcess:
    try:
        return subprocess.run(cmd, cwd=cwd, capture_output=True, text=True, errors="replace", timeout=timeout)
    except (OSError, subprocess.TimeoutExpired) as e:
        raise ToolError(f"{' '.join(cmd[:3])}: {e}") from e


def log(text: str) -> None:
    print(time.strftime("%Y-%m-%d %H:%M:%S"), text, flush=True)


class GitHub:
    """What the queue asks GitHub, through gh."""

    def __init__(self, repo: str):
        self.repo = repo

    def api(self, path: str, *args: str):
        r = run(["gh", "api", f"repos/{self.repo}{path}", *args], timeout=60)
        if r.returncode:
            raise ToolError(f"gh api {path}: {(r.stderr or r.stdout).strip()[:300]}")
        return json.loads(r.stdout) if r.stdout.strip() else None

    def pull(self, number: int) -> dict:
        p = self.api(f"/pulls/{number}")
        return {"state": "MERGED" if p["merged"] else p["state"].upper(), "draft": p["draft"], "base": p["base"]["ref"],
                "branch": p["head"]["ref"], "sha": p["head"]["sha"], "title": p["title"],
                "fork": (p["head"]["repo"] or {}).get("full_name") != p["base"]["repo"]["full_name"]}

    def checks(self, sha: str) -> list[dict]:
        """The latest check runs of GitHub Actions and others on exactly this commit."""
        got = self.api(f"/commits/{sha}/check-runs?per_page=100&filter=latest")
        if got["total_count"] > 100:
            raise ToolError("over 100 check runs on one commit")
        return [{"id": c["id"], "name": c["name"], "app": (c["app"] or {}).get("slug"), "status": c["status"],
                 "conclusion": c["conclusion"], "url": c["html_url"]} for c in got["check_runs"]]

    def rerun(self, sha: str) -> None:
        for r in self.api(f"/actions/runs?head_sha={sha}&per_page=100")["workflow_runs"]:
            if r["conclusion"] in INTERRUPTED:
                self.api(f"/actions/runs/{r['id']}/rerun-failed-jobs", "-X", "POST")

    def required(self) -> set[str]:
        """The check names main requires. A rule the queue cannot satisfy stops it: the owner decides, it bypasses none."""
        names = set(REQUIRED)
        for rule in self.api(f"/rules/branches/{MAIN}"):
            if rule["type"] not in RULES:
                raise Rejected("failed", f"main has the rule {rule['type']}, which a fast-forward push would bypass or fail; "
                                         "hand back: the owner decides (documentation/merge-queue.md, Owner settings)")
            for c in rule.get("parameters", {}).get("required_status_checks", []):
                names.add(c["context"])
        branch = self.api(f"/branches/{MAIN}")
        if branch["protected"]:
            r = run(["gh", "api", f"repos/{self.repo}/branches/{MAIN}/protection"], timeout=60)
            if r.returncode and "HTTP 404" not in r.stderr:
                raise ToolError(f"branch protection unreadable: {r.stderr.strip()[:300]}")
            classic = json.loads(r.stdout) if r.returncode == 0 else {}
            blocked = [k for k in ("required_pull_request_reviews", "restrictions") if classic.get(k)]
            blocked += [k for k in ("required_signatures", "lock_branch") if classic.get(k, {}).get("enabled")]
            if blocked:
                raise Rejected("failed", f"main is protected by {', '.join(blocked)}, which a fast-forward push would bypass or "
                                         "fail; hand back: the owner decides (documentation/merge-queue.md, Owner settings)")
            names |= set((classic.get("required_status_checks") or {}).get("contexts", []))
        return names


class Store:
    """The queue: one row per PR, every change one transaction."""

    COLUMNS = {"pr": "INTEGER PRIMARY KEY", "seq": "INTEGER", "state": "TEXT", "head": "TEXT", "branch": "TEXT",
               "deps": "TEXT", "base": "TEXT", "candidate": "TEXT", "attempts": "INTEGER DEFAULT 0",
               "rebuilds": "INTEGER DEFAULT 0", "errors": "INTEGER DEFAULT 0", "reran": "INTEGER DEFAULT 0",
               "rounds": "INTEGER DEFAULT 1", "outside": "INTEGER DEFAULT 0",
               "cancel": "INTEGER DEFAULT 0", "seen": "INTEGER DEFAULT 0", "message": "TEXT DEFAULT ''", "updated": "REAL"}

    def __init__(self, folder: Path):
        folder.mkdir(parents=True, exist_ok=True, mode=0o700)
        self.db = sqlite3.connect(folder / "queue.sqlite", timeout=30, isolation_level=None)
        self.db.row_factory = sqlite3.Row
        self.db.execute("CREATE TABLE IF NOT EXISTS entries (" + ", ".join(f"{k} {v}" for k, v in self.COLUMNS.items()) + ")")
        for name in ("rounds", "outside"):     # a queue.sqlite from before these columns
            try:
                self.db.execute(f"ALTER TABLE entries ADD COLUMN {name} {self.COLUMNS[name]}")
            except sqlite3.OperationalError as e:
                if "duplicate column" not in str(e):
                    raise

    def get(self, pr: int) -> dict | None:
        row = self.db.execute("SELECT * FROM entries WHERE pr = ?", (pr,)).fetchone()
        return dict(row) if row else None

    def all(self) -> list[dict]:
        return [dict(r) for r in self.db.execute("SELECT * FROM entries ORDER BY seq")]

    def active(self) -> list[dict]:
        """In queue order; a PR a killed worker left half done comes first."""
        return sorted((e for e in self.all() if e["state"] in ACTIVE), key=lambda e: (e["state"] != "working", e["seq"]))

    def set(self, pr: int, **values) -> None:
        values["updated"] = time.time()
        self.db.execute(f"UPDATE entries SET {', '.join(k + ' = ?' for k in values)} WHERE pr = ?", (*values.values(), pr))

    def add(self, pr: int, head: str, branch: str, deps: list[int], reset: bool = False,
            retry: str | None = None) -> dict:
        """Queues the PR at the end. One already queued keeps its place. `retry`, the cause and what was done about it,
        starts a new round of attempts when the last one is used up."""
        self.db.execute("BEGIN IMMEDIATE")
        try:
            old = self.get(pr)
            if not (old and old["state"] in ACTIVE):
                attempts, rounds = (0, 1) if reset or not old else (old["attempts"], old["rounds"])
                if attempts >= MAX_ATTEMPTS:
                    attempts, rounds = 0, self.next_round(old, head, retry)
                graph = {e["pr"]: json.loads(e["deps"]) for e in self.all() if e["state"] in ACTIVE} | {pr: deps}
                seen, todo = set(), list(deps)
                while todo:
                    d = todo.pop()
                    if d == pr:
                        raise Rejected("failed", f"PR #{pr} would wait for itself (--after)")
                    if d not in seen:
                        seen.add(d)
                        todo += graph.get(d, [])
                seq = self.db.execute("SELECT COALESCE(MAX(seq), 0) + 1 FROM entries").fetchone()[0]
                self.db.execute("INSERT OR REPLACE INTO entries (pr, seq, state, head, branch, deps, attempts, rounds, updated) "
                                "VALUES (?, ?, 'queued', ?, ?, ?, ?, ?, ?)",
                                (pr, seq, head, branch, json.dumps(deps), attempts, rounds, time.time()))
            self.db.execute("COMMIT")
        except BaseException:
            self.db.execute("ROLLBACK")
            raise
        return self.get(pr)

    @staticmethod
    def next_round(old: dict, head: str, retry: str | None) -> int:
        """The number of the round `retry` starts; refuses one that would only repeat what failed."""
        why = f"PR #{old['pr']} was not merged in {old['attempts']} attempts (round {old['rounds']} of {MAX_ROUNDS}; last: {old['message']}). "
        if old["rounds"] >= MAX_ROUNDS:
            raise Rejected("failed", why + "Hand back with the cause of each round and what you tried. The owner can use --reset.")
        if not (retry or "").strip():
            raise Rejected("failed", why + "Do not hand back yet: find the cause, fix it in the worktree (merge origin/main, run the "
                                           f"checks), push, then: land {old['pr']} --retry \"<cause; what you changed>\"")
        if head == old["head"] and not old["outside"]:
            raise Rejected("failed", why + "The branch is still the commit that failed, so --retry would fail again: push a fix first.")
        return old["rounds"] + 1


@contextlib.contextmanager
def worker_lock(folder: Path):
    """The single merge authority. Yields False when another process holds it; the kernel frees it when that one dies."""
    with open(folder / "worker.lock", "a") as f:
        try:
            fcntl.flock(f, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError:
            yield False
            return
        yield True


class Worker:
    def __init__(self, folder: Path, store: Store, hub, url: str, poll: float = 15):
        self.folder, self.store, self.hub, self.url, self.poll = folder, store, hub, url, poll
        self.repo = folder / "repo"
        # What a new worker finds out again from the store and GitHub:
        self.train: list[int] = []            # the PRs with a candidate, in merge order
        self.doubts: dict[int, tuple[int, str, Rejected]] = {}   # out of the train: seq, the commit it was built on, why
        self.placed: set[str] = set()         # candidates known to be on GitHub
        self.green: set[str] = set()          # candidates behind the first whose checks all passed
        self.ignored: set[int] = set()        # check runs replaced by a rerun
        self.since: dict[str, float] = {}     # when the wait for a candidate's CI began
        self.asked: dict[int, float] = {}     # when GitHub was last asked about a PR others wait for
        self.outages = 0
        self.outdated = False                 # main has another version of this script

    # --- git, in the queue's own clone
    def git(self, *args: str, ok: tuple[int, ...] = (0,)) -> str:
        r = run(["git", *args], self.repo)
        if r.returncode not in ok:
            raise ToolError(f"git {' '.join(args[:3])}: {(r.stderr or r.stdout).strip()[-600:]}")
        return r.stdout.strip()

    def is_ancestor(self, a: str, b: str) -> bool:
        return run(["git", "merge-base", "--is-ancestor", a, b], self.repo).returncode == 0

    def prepare(self) -> None:
        if (self.repo / ".git").exists():
            for lock in (self.repo / ".git").rglob("*.lock"):   # left by a killed worker; nobody else uses this clone
                lock.unlink()
            return
        partial = self.folder / "repo.partial"
        shutil.rmtree(partial, ignore_errors=True)
        r = run(["git", "clone", "-q", self.url, str(partial)], timeout=1800)
        if r.returncode:
            raise ToolError(f"git clone: {r.stderr.strip()[-600:]}")
        partial.rename(self.repo)

    def tip(self) -> str:
        """main as GitHub has it now."""
        self.git("fetch", "-q", "--no-tags", "origin", f"+refs/heads/{MAIN}:refs/remotes/origin/{MAIN}")
        return self.git("rev-parse", f"origin/{MAIN}")

    def head(self, branch: str) -> str | None:
        return (self.git("ls-remote", "origin", f"refs/heads/{branch}").split() or [None])[0]

    def clean(self, commit: str) -> None:
        self.git("merge", "--abort", ok=(0, 128))
        self.git("reset", "-q", "--hard")
        self.git("clean", "-qffdx")
        self.git("checkout", "-q", "--detach", commit)

    # --- one pull request
    def inspect(self, e: dict) -> dict:
        """The PR as it is now; ends the attempt when it can no longer be merged as it was queued."""
        if self.store.get(e["pr"])["cancel"]:
            raise Rejected("cancelled", "cancelled with merge_queue.py cancel", final=True)
        pr = self.hub.pull(e["pr"])
        if pr["state"] == "CLOSED":
            raise Rejected("cancelled", "the PR was closed", final=True)
        if pr["state"] == "MERGED":
            return pr
        for bad, why in ((pr["draft"], "is a draft"), (pr["base"] != MAIN, f"targets {pr['base']}, not {MAIN}"),
                         (pr["fork"], "comes from a fork"), (pr["branch"] == MAIN, "has main as its branch")):
            if bad:
                raise Rejected("failed", f"the PR {why}", final=True)
        pr["head"] = self.head(pr["branch"])
        if pr["head"] not in (e["head"], e["candidate"]):
            raise Rejected("failed", f"the branch changed after the PR was queued (now {str(pr['head'])[:10]}); land it again",
                           final=True)
        return pr

    def build(self, e: dict, pr: dict, base: str) -> str:
        """The candidate: the PR merged into `base`, as one commit on `base`."""
        head = pr["head"]
        self.git("fetch", "-q", "--no-tags", "origin", head)
        if self.git("rev-list", "--parents", "-n", "1", head) == f"{head} {base}":
            return head            # already one commit on `base`: CI's result on it counts
        self.clean(base)           # so the scripts that merge are those before the PR, not its own
        r = run([sys.executable, "scripts/integrate.py", "--merge", head], self.repo, timeout=1800)
        if r.returncode:
            raise Rejected("conflict", "it does not merge into main by itself; nothing was pushed. In your worktree: git fetch origin && "
                                       "python3 scripts/integrate.py --merge origin/main, settle what it lists, run the checks, push, "
                                       f"land again.\n{(r.stdout + r.stderr).strip()[-3000:]}")
        self.git("add", "-A")
        tree = self.git("write-tree")
        if tree == self.git("rev-parse", f"{base}^{{tree}}"):
            raise Rejected("failed", "the PR changes nothing on main any more; close it")
        if head == e["candidate"] and f"(#{e['pr']})" in self.git("log", "-1", "--format=%s", head):   # built on an older main
            return self.git("commit-tree", tree, "-p", base, "-m", self.git("log", "-1", "--format=%B", head))
        bodies = self.git("log", "--reverse", "--no-merges", "--format=%B", f"{base}..{head}")
        subjects = self.git("log", "--reverse", "--no-merges", "--format=* %s", f"{base}..{head}")
        authors = dict.fromkeys(re.findall(r"(?mi)^co-authored-by: .+$", bodies))
        message = "\n\n".join(filter(None, [f"{pr['title']} (#{e['pr']})", subjects, "\n".join(authors)]))
        return self.git("commit-tree", tree, "-p", base, "-m", message)

    def preflight(self, candidate: str) -> None:
        self.clean(candidate)
        r = run([sys.executable, "scripts/check_all.py", "--preflight"], self.repo, timeout=1800)
        if r.returncode:
            raise Rejected("failed", "the preflight fails on the PR merged into main; nothing was pushed. In your worktree: git fetch "
                                     "origin && python3 scripts/integrate.py --merge origin/main, fix it, push, land again.\n"
                                     + (r.stdout + r.stderr).strip()[-3000:])

    def ci_passed(self, e: dict, first: bool) -> bool:
        """Whether every required check, and every other check run, passed on exactly the candidate; False while they run."""
        candidate = e["candidate"]
        if not first and candidate in self.green:
            return True                        # asked again when it is first
        started = self.since.setdefault(candidate, time.monotonic())
        runs = [c for c in self.hub.checks(candidate) if c["id"] not in self.ignored]
        done = [c for c in runs if c["status"] == "completed"]
        bad = [c for c in done if c["conclusion"] not in ("success", "neutral", "skipped")]
        cut = [c for c in bad if c["conclusion"] in INTERRUPTED]
        good = {c["name"] for c in done if c["conclusion"] == "success"
                and (c["name"] not in REQUIRED or c["app"] == "github-actions")}
        if bad and len(cut) == len(bad) and len(done) == len(runs) and not e["reran"]:
            log(f"#{e['pr']}: CI was interrupted; one rerun")
            self.store.set(e["pr"], reran=1)
            self.hub.rerun(candidate)
            self.ignored |= {c["id"] for c in bad}
            return False
        if bad:
            raise Rejected("failed", "CI failed on the PR merged into main: " + ", ".join(
                f"{c['name']} {c['conclusion']} {c['url']}" for c in bad)
                + ". In your worktree: git fetch origin && python3 scripts/integrate.py --merge origin/main, fix it, run the "
                  "checks, commit, push, land again")
        if len(done) == len(runs) and set(REQUIRED) <= good:
            if not first:
                self.green.add(candidate)
                return True
            if self.hub.required() <= good:    # read just before the merge: the owner may have added a rule
                return True
        if time.monotonic() - started > CI_TIMEOUT:
            raise Rejected("failed", f"the required checks did not finish in {CI_TIMEOUT // 60} minutes on {candidate[:10]}",
                           outside=True)
        return False

    def publish(self, candidate: str, base: str) -> None:
        """The one place that writes main. Without force, so git refuses it unless main is still an ancestor."""
        if self.git("rev-parse", f"{candidate}^@") != base:
            raise Rejected("failed", "internal: the candidate is not one commit on its base")
        r = run(["git", "push", "--porcelain", "origin", f"{candidate}:refs/heads/{MAIN}"], self.repo)
        if r.returncode and not self.is_ancestor(candidate, self.tip()):
            if self.git("rev-parse", f"origin/{MAIN}") != base:
                raise Moved
            text = (r.stdout + r.stderr).strip()[-600:]
            if "remote rejected" in text or "protected" in text:
                raise Rejected("failed", f"GitHub refused the push to main: {text}\nHand back if a repository setting causes it")
            raise ToolError(f"push to main: {text}")

    def on_github(self, e: dict) -> bool:
        """Whether the stored candidate is in the clone and was pushed, so a new worker need not build it again."""
        candidate = e["candidate"]
        if candidate not in self.placed:
            if run(["git", "cat-file", "-e", f"{candidate}^{{commit}}"], self.repo).returncode or candidate not in (
                    self.head(f"{QUEUE_BRANCH}{e['pr']}"), self.head(e["branch"])):
                return False
            self.placed.add(candidate)
        return True

    def place(self, e: dict, base: str, ahead: list[int]) -> None:
        """Builds the candidate on `base` and pushes it to the queue's branch for this PR, where CI starts."""
        n = e["pr"]
        pr = self.inspect(e)
        if pr["state"] == "MERGED":
            return self.merged(e, "merged")
        if not ahead and e["rebuilds"] >= MAX_REBUILDS:
            raise Rejected("failed", f"main moved {MAX_REBUILDS} times while this was checked: somebody merges outside the "
                                     "queue; land it again", final=True, outside=True)
        candidate = self.build(e, pr, base)
        after = f"CI runs on it together with {', '.join(f'#{a}' for a in ahead)}, ahead of it" if ahead else ""
        self.store.set(n, state="working", base=base, head=pr["head"], candidate=candidate, reran=0, message=after,
                       rebuilds=e["rebuilds"] + (not ahead))
        log(f"#{n}: candidate {candidate[:10]} on {f'#{ahead[-1]}' if ahead else 'main'} {base[:10]}")
        if candidate != pr["head"]:
            self.preflight(candidate)
            self.git("push", "-q", "origin", f"+{candidate}:refs/heads/{QUEUE_BRANCH}{n}")
        self.placed.add(candidate)

    def land(self, e: dict) -> None:
        """Merges the first PR, whose candidate CI passed."""
        n, candidate, base = e["pr"], e["candidate"], e["base"]
        pr = self.inspect(e)
        if pr["state"] == "MERGED":
            return self.merged(e, "merged")
        if self.tip() != base:
            raise Moved
        if pr["head"] != candidate:            # GitHub shows a PR as merged when its head gets on main
            self.git("push", "-q", f"--force-with-lease=refs/heads/{pr['branch']}:{pr['head']}", "origin",
                     f"{candidate}:refs/heads/{pr['branch']}")
        deadline = time.monotonic() + MERGED_TIMEOUT
        while self.hub.pull(n)["sha"] != candidate:     # on main before the PR has it, the PR would not count as merged
            if time.monotonic() > deadline:
                raise ToolError(f"GitHub does not show {candidate[:10]} as the head of #{n}")
            time.sleep(min(self.poll, 3))
        if self.inspect(e)["state"] != "MERGED":
            self.publish(candidate, base)
        self.merged(e, self.finish(e, candidate))

    def merged(self, e: dict, message: str) -> None:
        self.leave(e, "merged", message, 0)
        ours = run(["git", "show", f"origin/{MAIN}:scripts/merge_queue.py"], self.repo)
        self.outdated = not ours.returncode and ours.stdout != HERE.read_text(encoding="utf8")

    def leave(self, e: dict, state: str, message: str, attempts: int, outside: bool = False) -> None:
        n = e["pr"]
        self.store.set(n, state=state, message=message, attempts=attempts, outside=int(outside))
        log(f"#{n}: {state}: {message}")
        self.drop(n)
        run(["git", "push", "-q", "origin", f":refs/heads/{QUEUE_BRANCH}{n}"], self.repo)      # there may be none

    def drop(self, n: int) -> None:
        self.train = [t for t in self.train if t != n]
        self.doubts.pop(n, None)

    def finish(self, e: dict, candidate: str) -> str:
        deadline = time.monotonic() + MERGED_TIMEOUT
        while self.hub.pull(e["pr"])["state"] != "MERGED":
            if time.monotonic() > deadline:
                return f"merged as {candidate} (on main, but GitHub still shows the PR as open: close it with that commit named)"
            time.sleep(min(self.poll, 5))
        run(["git", "push", "-q", f"--force-with-lease=refs/heads/{e['branch']}:{candidate}", "origin",
             f":refs/heads/{e['branch']}"], self.repo)       # a branch already gone is fine
        return f"merged as {candidate}"

    def ready(self, e: dict, ahead: list[int]) -> bool:
        """Whether every PR it waits for is merged or ahead of it in the train. A closed one ends the attempt."""
        for d in json.loads(e["deps"]):
            known = (self.store.get(d) or {}).get("state")
            if d in ahead or known == "merged":
                continue
            state = "OPEN"
            if known not in ACTIVE and time.monotonic() - self.asked.get(d, float("-inf")) >= 4 * self.poll:
                state = self.hub.pull(d)["state"]
                self.asked[d] = time.monotonic()
            if state == "CLOSED":
                raise Rejected("failed", f"PR #{d}, which it waits for (--after), was closed without merging", final=True)
            if state != "MERGED":
                if e["message"] != f"waits for #{d}":
                    self.store.set(e["pr"], state="queued", message=f"waits for #{d}")
                return False
        return True

    def step(self) -> bool:
        """One look at the queue, which ends with the first change it makes; False when nothing can go on."""
        entries = {e["pr"]: e for e in self.store.active()}
        self.train = [n for n in self.train if n in entries]
        self.doubts = {n: d for n, d in self.doubts.items() if n in entries and entries[n]["seq"] == d[0]}
        if not entries:
            return False
        try:
            tip = self.tip()
            self.outages = 0
        except ToolError as err:               # no PR's fault
            self.outages += 1
            log(f"error {self.outages} of {MAX_ERRORS}: {err}")
            time.sleep(self.poll * self.outages)
            return self.outages < MAX_ERRORS   # the next `land` starts a worker again
        base, ahead, live = tip, [], {tip}
        # First the PRs to be judged now; then the train, so that one which can go only now costs the others no CI run.
        due = [n for n, d in self.doubts.items() if d[1] == tip]
        for n in due + self.train + [n for n in entries if n not in self.train and n not in due]:
            e = entries[n]
            try:
                if e["cancel"]:
                    raise Rejected("cancelled", "cancelled with merge_queue.py cancel", final=True)
                if e["candidate"] and self.is_ancestor(e["candidate"], tip):
                    self.merged(e, self.finish(e, e["candidate"]))     # the last worker died after the push to main
                    return True
                if n in self.doubts:
                    _, on, reason = self.doubts[n]
                    if on == tip:              # all it was tested with is on main now
                        reason.final = True
                        raise reason
                    if on in live:
                        continue
                    del self.doubts[n]         # what it was built on will not be merged like that
                if len(ahead) >= PARALLEL:
                    continue
                if not self.ready(e, ahead):
                    if n in self.train:
                        self.drop(n)
                    continue
                if n not in self.train:
                    self.train.append(n)
                    self.store.set(n, state="working", message="")
                if not (e["candidate"] and e["base"] == base and self.on_github(e)):
                    self.place(e, base, ahead)
                    return True
                if self.ci_passed(e, not ahead) and not ahead:
                    self.land(e)
                    return True
                if e["errors"]:
                    self.store.set(n, errors=0)
                ahead.append(n)
                base = e["candidate"]
                live.add(base)
            except Moved:
                log(f"#{n}: main moved; building again")
                return True
            except Rejected as r:
                if r.final or base == tip:
                    self.leave(e, r.state, str(r), e["attempts"] + (r.state != "cancelled"), r.outside)
                else:
                    log(f"#{n}: out of the train until #{ahead[-1]} is merged: {r.state}: {r}")
                    self.drop(n)
                    self.doubts[n] = (e["seq"], base, r)
                    self.store.set(n, state="queued", message=f"{r.state} together with {', '.join(f'#{a}' for a in ahead)}, "
                                                              "ahead of it; decided when they are merged or out")
                return True
            except Exception as err:      # one PR never stops the queue, and never retries without end
                errors = self.store.get(n)["errors"] + 1
                log(f"#{n}: error {errors} of {MAX_ERRORS}: {type(err).__name__}: {err}")
                if errors >= MAX_ERRORS:
                    self.leave(e, "failed", f"{errors} tool errors, last: {err}", e["attempts"] + 1, outside=True)
                else:
                    self.store.set(n, errors=errors)
                    time.sleep(self.poll * errors)
                return True
        if ahead:
            time.sleep(self.poll)
        return bool(ahead)

    def drain(self) -> None:
        self.prepare()
        while not self.outdated and self.step():
            pass


def origin_url(cwd: Path) -> str:
    r = run(["git", "remote", "get-url", "origin"], cwd)
    if r.returncode:
        raise ToolError("no git remote origin here")
    return r.stdout.strip()


def slug(url: str) -> str:
    m = re.search(r"github\.com[:/]([^/]+/[^/]+?)(?:\.git)?/?$", url)
    if not m:
        raise ToolError(f"origin is not a GitHub repository: {url}")
    return m[1]


def work(folder: Path, url: str) -> int:
    with worker_lock(folder) as mine:
        if not mine:
            return 0
        w = Worker(folder, Store(folder), GitHub(slug(url)), url)
        try:
            w.prepare()
            w.tip()
            ours = run(["git", "show", f"origin/{MAIN}:scripts/merge_queue.py"], w.repo)
        except ToolError as e:
            log(f"worker could not start: {e}")
            return 1
        if ours.returncode or ours.stdout == HERE.read_text(encoding="utf8") or os.environ.get("MERGE_QUEUE_FROM_MAIN"):
            w.drain()
            if not w.outdated:
                return 0
            log("main has a new version of the queue; going on with it")
            ours = run(["git", "show", f"origin/{MAIN}:scripts/merge_queue.py"], w.repo)
        (folder / "merge_queue.py").write_text(ours.stdout, encoding="utf8")
    # The code that decides is main's, whatever branch the caller has checked out.
    os.execve(sys.executable, [sys.executable, str(folder / "merge_queue.py"), "work", url],
              {**os.environ, "MERGE_QUEUE_FROM_MAIN": "1"})


def ensure_worker(folder: Path, url: str) -> None:
    with worker_lock(folder) as free:
        pass
    if free:
        with open(folder / "worker.log", "a") as out:
            subprocess.Popen([sys.executable, str(HERE), "work", url], cwd=folder, stdin=subprocess.DEVNULL, stdout=out,
                             stderr=subprocess.STDOUT, start_new_session=True)     # outlives the session that started it


def show(e: dict) -> str:
    deps = json.loads(e["deps"])
    return f"#{e['pr']} {e['state']}" + (f" (after {', '.join(f'#{d}' for d in deps)})" if deps else "") + (
        f": {e['message']}" if e["message"] else "")


def land(folder: Path, args) -> int:
    url, store = origin_url(Path.cwd()), Store(folder)
    hub, number = GitHub(slug(url)), args.pr
    branch = run(["git", "branch", "--show-current"]).stdout.strip()
    if number is None:
        r = run(["gh", "pr", "view", branch, "--json", "number", "--jq", ".number"], timeout=60)
        if r.returncode:
            raise ToolError(f"no PR for the branch {branch!r}: {r.stderr.strip()}")
        number = int(r.stdout)
    entry = store.get(number)
    if not (entry and entry["state"] in ACTIVE):
        pr = hub.pull(number)
        if pr["state"] == "MERGED":
            print(f"#{number} is already merged")
            return 0
        head = (run(["git", "ls-remote", "origin", f"refs/heads/{pr['branch']}"]).stdout.split() or [None])[0]
        if not head:
            raise ToolError(f"the branch {pr['branch']} is not on GitHub")
        if entry and not entry["seen"] and head in (entry["head"], entry["candidate"]):
            store.set(number, seen=1)      # ended between two calls of `land`: report it instead of trying the same again
            print(show(entry))
            return 1
        if branch == pr["branch"] and run(["git", "rev-parse", "HEAD"]).stdout.strip() != head:
            print(f"your commit is not what is on GitHub ({head[:10]}): push it first")
            return 1
        rounds = store.add(number, head, pr["branch"], args.after, args.reset, args.retry)["rounds"]
        if args.retry and rounds > (entry["rounds"] if entry else 1):
            with open(folder / "worker.log", "a", encoding="utf8") as out:
                print(time.strftime("%Y-%m-%d %H:%M:%S"), f"#{number}: round {rounds} of {MAX_ROUNDS}: {args.retry}", file=out)
    deadline, started = time.monotonic() + args.wait, float("-inf")
    while True:
        entry = store.get(number)
        if entry["state"] not in ACTIVE:
            store.set(number, seen=1)
            print(show(entry))
            return 0 if entry["state"] == "merged" else 1
        if time.monotonic() - started > 60:
            ensure_worker(folder, url)
            started = time.monotonic()
        if time.monotonic() >= deadline:
            before = [e["pr"] for e in store.active()].index(number)
            print(f"{show(entry)}; {before} before it. Still in the queue: run the same command again (exit {PENDING})")
            return PENDING
        time.sleep(min(2, max(0.05, deadline - time.monotonic())))


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)
    p = sub.add_parser("land", help="queue a PR and wait for the result")
    p.add_argument("pr", type=int, nargs="?")
    p.add_argument("--after", type=int, action="append", default=[], metavar="PR", help="merge only after this PR")
    p.add_argument("--wait", type=float, default=540, help="seconds before exit 75 (default 540)")
    p.add_argument("--retry", metavar="WHY", help=f"after {MAX_ATTEMPTS} unsuccessful attempts: start a new round, at most "
                                                  f"{MAX_ROUNDS} in all; WHY names the cause and what you changed")
    p.add_argument("--reset", action="store_true", help="owner: forget the earlier unsuccessful attempts")
    sub.add_parser("status")
    sub.add_parser("cancel").add_argument("pr", type=int)
    sub.add_parser("work").add_argument("url")
    args = ap.parse_args(argv)
    folder = state_dir()
    if not runner_state().is_dir():
        reason = (f"the merge queue runs only on the runner host (the mini PC), and this is another machine: {runner_state()} does "
                  "not exist. Nothing was merged. Leave the PR open and have it landed there: python3 scripts/merge_queue.py land <PR>. "
                  "Do not merge it another way (documentation/merge-queue.md, Only on the runner host)")
        if (folder / "queue.sqlite").exists():     # a queue begun here before this rule: whoever waits gets the reason
            store = Store(folder)
            for e in store.active():
                store.set(e["pr"], state="failed", message=reason)
        print(reason)
        return 1
    store = Store(folder)
    try:
        if args.cmd == "land":
            return land(folder, args)
        if args.cmd == "work":
            return work(folder, args.url)
    except (ToolError, Rejected) as e:
        print(e)
        return 1
    if args.cmd == "cancel":
        entry = store.get(args.pr)
        if not entry or entry["state"] not in ACTIVE:
            print(f"#{args.pr} is not in the queue")
            return 1
        store.set(args.pr, cancel=1)
        with worker_lock(folder) as free:
            if free and store.get(args.pr)["state"] in ACTIVE:
                store.set(args.pr, state="cancelled", message="cancelled with merge_queue.py cancel")
        print(f"#{args.pr}: cancelled; land shows the result")
        return 0
    entries = store.all()
    done = [e for e in entries if e["state"] not in ACTIVE][-10:]
    print("\n".join(show(e).splitlines()[0] for e in store.active()) or "the queue is empty")
    if done:
        print("last results:\n" + "\n".join("  " + show(e).splitlines()[0] for e in done))
    return 0


if __name__ == "__main__":
    sys.exit(main())
