#!/usr/bin/env python3
"""How often CI fails, why, and what the failures cost, from the GitHub Actions API (MH-956). Read-only, no AI.

  python3 scripts/telemetry/ci_report.py                                    # the last 7 days
  python3 scripts/telemetry/ci_report.py --since 2026-12-23 --until 2026-12-24
  python3 scripts/telemetry/ci_report.py --since 2026-12-23T02:00Z --baseline 2026-12-19..2026-12-22T22:32Z
  python3 scripts/telemetry/ci_report.py --since 2026-12-19 --json > before.json    # later: --baseline before.json
  python3 scripts/telemetry/ci_report.py --failures                         # one line per failed attempt as well

It needs `gh`, signed in with read access to Actions. Times are UTC unless they carry an offset; an --until date
includes that day. Definitions, categories and their limits: documentation/telemetry/ci.md.

Requests are bounded (--max-runs, newest first; --max-failures logs). On a rate limit, a missing permission or a lost
connection the report is printed from what was read and says it is partial (exit 3). A finished attempt never changes, so
its jobs and a redacted, shortened extract of its log are kept in --cache (default ~/.cache/bih-law-ci-report;
--no-cache). Raw logs are never written. `gh` runs only in class GitHub: the tests replace it and need no network.
"""
import argparse
import json
import math
import os
import re
import statistics
import subprocess
import sys
import threading
import time
from collections import Counter, defaultdict
from datetime import datetime, timedelta, timezone
from pathlib import Path

CACHE_VERSION = 1
API_CAP = 1000          # GitHub returns at most 1,000 runs for one filtered query
PAGE = 100
WORKERS = 6
LINE = 240              # characters kept of a log line
FAILED = {"failure", "timed_out", "startup_failure"}
DECIDED = FAILED | {"success"}      # cancelled, skipped, … and unfinished runs say nothing about the change

PROOF, DATA, STALE, MERGE, INFRA, UNKNOWN = "proof/test", "canonical data", "stale generated", "merge interference", \
    "infrastructure/flake", "unclassified"
CATEGORIES = (PROOF, DATA, STALE, MERGE, INFRA, UNKNOWN)


# --- GitHub -------------------------------------------------------------------------------------------------------

class Unavailable(Exception):
    """This one resource cannot be read (an expired log, a deleted run)."""


class Stop(Exception):
    """No further request makes sense (rate limit, no permission, no connection)."""


class GitHub:
    def __init__(self, repo: str = "{owner}/{repo}", retries: int = 2, pause: float = 2.0):
        self.repo, self.retries, self.pause = repo, retries, pause
        self.requests = 0

    def text(self, path: str) -> str:
        cmd = ["gh", "api", "--method", "GET", "--allow-escape-sequences", f"repos/{self.repo}/{path}"]
        for attempt in range(self.retries + 1):
            self.requests += 1
            try:
                p = subprocess.run(cmd, capture_output=True, text=True, errors="replace", timeout=15)
            except FileNotFoundError:
                raise Stop("the `gh` command is not installed")
            except subprocess.TimeoutExpired:
                err = "no answer in 15 s"
            else:
                if p.returncode == 0:
                    return p.stdout
                err = p.stderr.strip()
                kind = error_kind(err)
                if kind == "gone":
                    raise Unavailable(err[:LINE])
                if kind == "stop":
                    raise Stop(redact(err)[:LINE])
            if attempt < self.retries:
                time.sleep(self.pause * (attempt + 1))
        raise Stop(redact(err)[:LINE])

    def json(self, path: str) -> dict:
        return json.loads(self.text(path))


def error_kind(err: str) -> str:
    """`gone` (this resource only), `stop` (every request would fail) or `retry`."""
    if re.search(r"rate limit|HTTP 429|HTTP 401|HTTP 403|gh auth login", err, re.I):
        return "stop"
    if re.search(r"HTTP 4(04|10)", err):
        return "gone"
    return "retry"


# --- text ---------------------------------------------------------------------------------------------------------

SECRETS = [
    (re.compile(r"\b(gh[pousr]_|github_pat_|sk-|lin_api_|xox[a-z]-|AKIA)[A-Za-z0-9_\-]{8,}"), "[redacted]"),
    (re.compile(r"\beyJ[\w\-]{8,}\.[\w\-]+\.?[\w\-]*"), "[redacted]"),
    (re.compile(r"(?i)\b(authorization|[\w-]*(?:token|secret|password|passwd|api[_-]?key))(\"?\s*[:=]\s*)"
                r"(?:(?:bearer|basic|token)\s+)?[^\s,;]+"), r"\1\2[redacted]"),
    (re.compile(r"(?i)\b(bearer|basic)\s+[\w+/.=\-]{16,}"), r"\1 [redacted]"),
    (re.compile(r"://[^/\s:@]+:[^/\s@]+@"), "://[redacted]@"),
    (re.compile(r"[\w.+\-]+@[\w\-]+(?:\.[\w\-]+)+"), "[email]"),
]


def redact(text: str) -> str:
    for pattern, into in SECRETS:
        text = pattern.sub(into, text)
    return text


def clean_lines(log: str) -> list[str]:
    log = re.sub(r"\x1b\[[0-9;?]*[A-Za-z]", "", log)
    out = [re.sub(r"^\ufeff?\d{4}-\d\d-\d\dT[\d:.]+Z ?", "", x) for x in log.split("\n")]
    return ["".join(c for c in x if c == "\t" or c.isprintable()).rstrip() for x in out]


FAIL_LINE = re.compile(r"^FAIL  (\S.*?)\s+[\d.]+s  exit -?\d+: (.*)$")      # scripts/check_all.py `report`
TEST_LINE = re.compile(r"^(?:FAIL|ERROR): (\S+) \(([\w.]+)\)")
NOISE = re.compile(r"^(warning:|note:|##\[|-{5}|={5}|Traceback|\s*$|shell: |env:|\s{2,}(PATH|LEAN|ELAN))|^\s*[~^]+\s*$"
                   r"|^\d+ screening record|^ledger: |^bulk: |^[.EFsx]+$|^Ran \d+ test|^FAILED \(")
KEY = re.compile(r"^(?:FAIL|ERROR): |^[\w.]*(?:Error|Exception|Interrupted)\b|^error: |[Ii]nvalid JSON|not current|"
                 r" stale: |stale generated|^<{7}|CONFLICT \(|repeated key|duplicate id|No space left|"
                 r"[Cc]ould not resolve|curl: \(|lost communication|shutdown signal|^✖|^##\[error\]|^fatal: |^info: stderr")


def failing_section(log: str) -> dict:
    """The failing check and its own output: `{check, lines, behind_merge}`. Shortened and redacted."""
    lines = clean_lines(log)
    merged = next((m.groups() for m in (re.search(r"HEAD is now at \w+ Merge (\w{40}) into (\w{40})", x) for x in lines)
                   if m), None)
    end = next((i for i, x in enumerate(lines) if x.startswith("##[error]")), len(lines))
    start = max((i for i in range(end) if lines[i].startswith("##[group]Run ")), default=0)
    check = None
    body = lines[start:end + 1]
    for i in range(len(body)):
        m = FAIL_LINE.match(body[i])
        if m:       # check_all.py: only the output of the first failing check
            check = m[1]
            stop = next((k for k in range(i, len(body)) if body[k] == "----- end -----"), len(body))
            body = body[i + 1:stop]
            break
    else:           # the step's own script, printed by the runner up to ##[endgroup], is not output
        head = next((k for k, x in enumerate(body) if x.startswith("##[endgroup]")), -1)
        body = body[head + 1:]
    body = [x for x in body if x.strip() and not x.startswith(("warning:", "note: ", "⚠ ", "✔ "))]
    keep = set(range(15)) | set(range(len(body) - 15, len(body)))
    keep |= set([i for i, x in enumerate(body) if KEY.search(x)][:60])
    return {"check": check, "merged": list(merged) if merged else None,
            "lines": [redact(body[i])[:LINE] for i in sorted(keep) if 0 <= i < len(body)]}


def normalize(line: str) -> str:
    """The same failure on two branches gives the same text: names, ids, numbers and quotes are left out."""
    s = line.strip()
    s = re.sub(r"(/tmp|/home/runner)/\S+", "<path>", s)
    s = re.sub(r"\b(corpus|documentation|findings|BihLaw|docs|scripts)/[^\s:;,'\"`)]+",
               lambda m: m[0] if re.search(r"(\.py|ledger/\w+\.\w+)$", m[0]) else f"{m[1]}/<file>", s)
    s = re.sub(r"\bBihLaw\.[\w.]+", "BihLaw.<module>", s)
    s = re.sub(r"\b(BIH|MH)-\d+", r"\1-<n>", s)
    s = re.sub(r"\b(?=\d*[a-f])(?=[a-f]*\d)[0-9a-f]{7,64}\b", "<sha>", s)
    s = re.sub(r"'[^']*'|\"[^\"]*\"", "<text>", s)
    s = re.sub(r"\b\d{4}-\d\d-\d\d\b", "<date>", s)
    s = re.sub(r"(?<![A-Za-z\d])\d+", "<n>", s)
    return re.sub(r"\s+", " ", s)[:140]


# --- classification -----------------------------------------------------------------------------------------------

SETUP_STEP = re.compile(r"^(Set up job|Install elan|Run actions/|Post |Complete job|Initialize)", re.I)
INFRA_LINE = re.compile(r"No space left on device|[Cc]ould not resolve host|curl: \(\d+\)|lost communication|"
                        r"received a shutdown signal|HTTP(?: Error)? 50[0234]|Connection (?:reset|refused)|"
                        r"[Tt]emporary failure in name resolution|TLS handshake|ENOSPC")
MERGE_LINE = re.compile(r"^(<{7}|>{7}) |CONFLICT \(|duplicate id |conflict marker")
STALE_LINE = re.compile(r"\bis stale: run |\bis not current: run |^stale generated files")
DATA_LINE = re.compile(r"invalid JSON|JSONDecodeError|has no legal domain|repeated key |: must be a JSON|"
                       r"an entry needs `article`")
# Tests that read the repository's own data and documents: their failure is an act without a domain, a file over its
# cap, a lost block; not a broken tool.
DATA_TEST = re.compile(r"^(test_site\.Domains|test_corpus_sources|test_corpus_readme|test_instructions\.(?!CheckAll))")
DATA_CHECK = re.compile(r"^(json|legal domains|findings|screening|validity|bulk|legal review)$|Applicable-analysis records|"
                        r"^Findings (and|are|check)", re.I)
PROOF_CHECK = re.compile(r"^(lake build|audit|proof shortcuts)$|^(Build|Lean|Proof integrity)\b", re.I)
RECORD = re.compile(r"documentation/screening/(mh-\d+)\.json", re.I)


def complaint(lines: list[str]) -> str | None:
    """The line that says what went wrong, when no test and no known message names it."""
    for i, x in enumerate(lines):
        if x.startswith("info: stderr") and i + 1 < len(lines):     # Lean's own message, printed by lake
            return lines[i + 1]
    generic = re.compile(r"error: (Lean exited|build failed)")
    for pattern in (r"error: |[\w.]*(?:Error|Exception)\b", r"fatal: "):
        hit = next((x for x in lines if re.match(pattern, x) and not generic.match(x)), None)
        if hit:
            return hit
    hit = next((x for x in lines if x.startswith("##[error]") and "Process completed with exit code" not in x
                and "reproduce with:" not in x), None)
    return hit.removeprefix("##[error]") if hit else None


def classify(step: str | None, section: dict | None, branch: str = "", conclusion: str = "failure",
             merge_head=lambda: False) -> dict:
    """`{category, check, signature}` of one failed job, from its log. `merge_head()` tells whether the tested commit of
    the branch is a merge; it is asked only when a JSON file is broken."""
    lines = (section or {}).get("lines") or []
    check = (section or {}).get("check") or re.sub(r"\s*\(.*$", "", step or "") or "(no step)"

    def out(category: str, signature: str) -> dict:
        return {"category": category, "check": check, "signature": signature}

    infra = next((x for x in lines if INFRA_LINE.search(x)), None)
    if conclusion == "startup_failure":
        return out(UNKNOWN, "the workflow did not start")
    if step and SETUP_STEP.match(step):
        first = infra or complaint(lines)
        return out(INFRA, normalize(first) if first else "setup step failed")
    if conclusion == "timed_out":
        return out(UNKNOWN, "job passed its time limit")     # a hang or a slow runner: the log cannot tell
    if not step:
        return out(INFRA, normalize(infra) if infra else "job failed without a failed step")

    test = next((m for m in map(TEST_LINE.match, lines) if m), None)
    if test:
        name = test[2] if test[2].endswith(test[1]) else f"{test[2]}.{test[1]}"
        return out(DATA if DATA_TEST.match(name) else PROOF, name)
    if infra:
        return out(INFRA, normalize(infra))
    for pattern, category in ((MERGE_LINE, MERGE), (STALE_LINE, STALE), (DATA_LINE, DATA)):
        hit = next((x for x in lines if pattern.search(x)), None)
        if hit:
            if category == DATA and re.search(r"invalid JSON|JSONDecodeError", hit) and merge_head():
                category = MERGE        # a conflict left in the file (seen in both such commits of 2026-12-22)
            return out(category, normalize(hit))
    first = complaint(lines) or next((x for x in lines if not NOISE.search(x)), None)
    signature = normalize(first) if first else "no message in the log" if section else "log not available"
    if DATA_CHECK.search(check):
        own = re.search(r"mh-\d+", branch, re.I)
        foreign = own and next((x for x in lines for n in RECORD.findall(x) if n.lower() != own[0].lower()), None)
        if foreign:     # another issue's record no longer fits: an id both took, or a merge that lost a side
            return out(MERGE, normalize(foreign))
        return out(DATA, signature)
    if PROOF_CHECK.search(check):
        return out(PROOF, signature)
    return out(UNKNOWN, signature)


# --- reading ------------------------------------------------------------------------------------------------------

def when(text: str) -> datetime:
    return datetime.fromisoformat(text.replace("Z", "+00:00"))


def stamp(t: datetime) -> str:
    return t.astimezone(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def moment(text: str, end: bool = False) -> datetime:
    """A date or time from the command line, UTC unless it has an offset. As an end, a date is its last second."""
    try:
        t = when(text)
    except ValueError:
        raise argparse.ArgumentTypeError(f"not a date or time: {text!r}")
    if t.tzinfo is None:
        t = t.replace(tzinfo=timezone.utc)
    return t + timedelta(days=1, seconds=-1) if end and len(text) == 10 else t


def minutes(a: str | None, b: str | None) -> float:
    return max(0.0, (when(b) - when(a)).total_seconds() / 60) if a and b else 0.0


class Reader:
    def __init__(self, api, workflow: str = "ci.yml", cache: Path | None = None, max_runs: int = 3000,
                 max_failures: int = 300):
        self.api, self.workflow, self.cache = api, workflow, cache
        self.max_runs, self.max_failures = max_runs, max_failures
        self.notes: list[str] = []

    def note(self, text: str) -> None:
        if text not in self.notes:
            self.notes.append(text)

    # one file per attempt; a file from another version or cut short is read again
    def remembered(self, key: str, make):
        path = self.cache / f"{key}.json" if self.cache else None
        if path and path.exists():
            try:
                value = json.loads(path.read_text(encoding="utf8"))
                if value.get("version") == CACHE_VERSION:
                    return value["value"]
            except (ValueError, AttributeError, KeyError, OSError):
                pass
        value = make()
        if path:
            try:
                path.parent.mkdir(parents=True, exist_ok=True)
                part = path.with_suffix(f".{os.getpid()}.{threading.get_ident()}.part")
                part.write_text(json.dumps({"version": CACHE_VERSION, "value": value}), encoding="utf8")
                part.replace(path)
            except OSError as e:
                self.note(f"cache not written: {e.strerror}")
        return value

    def runs(self, since: datetime, until: datetime) -> list[dict]:
        """The runs created in the range, newest first. A range with over 1,000 is halved until each part fits."""
        found: dict[int, dict] = {}
        parts = [(since, until)]

        def page(a: datetime, b: datetime, n: int) -> dict:
            got = self.api.json(f"actions/workflows/{self.workflow}/runs?per_page={PAGE}&page={n}"
                                f"&created={stamp(a)}..{stamp(b)}")
            if n > 1 or got["total_count"] <= API_CAP or b - a <= timedelta(seconds=2):
                found.update((r["id"], r) for r in got["workflow_runs"])
            return got

        try:
            while parts and len(found) < self.max_runs:
                a, b = parts.pop()
                total = page(a, b, 1)["total_count"]
                if total > API_CAP and b - a > timedelta(seconds=2):
                    mid = (a + (b - a) / 2).replace(microsecond=0)
                    parts += [(a, mid), (mid + timedelta(seconds=1), b)]      # the newer half is read first
                    continue
                wanted = min(total, API_CAP, self.max_runs - len(found) + PAGE)
                each(list(range(2, math.ceil(wanted / PAGE) + 1)), lambda n: page(a, b, n))
        except (Stop, Unavailable) as e:
            self.note(f"list of runs cut short: {e}")
        if len(found) > self.max_runs or parts and len(found) == self.max_runs:
            self.note(f"only the newest {self.max_runs} runs were read (--max-runs)")
        return self.ordered(found)[:self.max_runs]

    @staticmethod
    def ordered(found: dict[int, dict]) -> list[dict]:
        return sorted(found.values(), key=lambda r: (r["created_at"], r["id"]), reverse=True)

    def attempts(self, run: dict) -> list[dict]:
        """Every attempt of the run, oldest first: the list shows only the last one."""
        out = []
        for n in range(1, run["run_attempt"]):
            out.append(self.remembered(f"{run['id']}-{n}-run", lambda n=n: {
                k: v for k, v in self.api.json(f"actions/runs/{run['id']}/attempts/{n}").items()
                if k in ("conclusion", "status", "run_started_at", "updated_at")}))
        out.append(run)
        return [{"attempt": n, "conclusion": a["conclusion"], "status": a["status"], "start": a["run_started_at"],
                 "end": a["updated_at"]} for n, a in enumerate(out, 1)]

    def jobs(self, run_id: int, attempt: int) -> list[dict]:
        def make():
            got = self.api.json(f"actions/runs/{run_id}/attempts/{attempt}/jobs?per_page={PAGE}")
            return [{"id": j["id"], "conclusion": j["conclusion"],
                     "minutes": minutes(j.get("started_at"), j.get("completed_at")),
                     "step": next((s["name"] for s in j.get("steps") or [] if s["conclusion"] in FAILED), None)}
                    for j in got["jobs"]]
        return self.remembered(f"{run_id}-{attempt}-jobs", make)

    def section(self, job_id: int) -> dict | None:
        try:
            return self.remembered(f"job-{job_id}-log",
                                   lambda: failing_section(self.api.text(f"actions/jobs/{job_id}/logs")))
        except Unavailable:
            self.note("some logs are no longer on GitHub: those failures are classified by step name only")
            return None

    def is_merge(self, sha: str) -> bool:
        try:
            return self.remembered(f"parents-{sha}", lambda: len(self.api.json(f"commits/{sha}")["parents"])) > 1
        except Unavailable:
            return False

    def behind(self, merged: list[str]) -> int | None:
        """How many commits of main the branch did not have when CI tested its merge with main."""
        head, base = merged
        try:
            return self.remembered(f"behind-{head}-{base}", lambda: self.api.json(
                f"compare/{base}...{head}?per_page=1")["behind_by"])
        except Unavailable:
            return None


def each(items: list, work) -> None:
    """work(item) on a few threads. After a Stop no new item is started; the Stop is raised at the end."""
    waiting, lock, stopped = list(items), threading.Lock(), []

    def loop() -> None:
        while True:
            with lock:
                if stopped or not waiting:
                    return
                item = waiting.pop(0)
            try:
                work(item)
            except Exception as e:      # any error ends the loop and is raised below, not lost with the thread
                with lock:
                    stopped.append(e)

    # plain threads: concurrent.futures imports `queue`, which scripts/queue.py hides when scripts/ is on the path
    threads = [threading.Thread(target=loop) for _ in range(WORKERS)]
    for t in threads:
        t.start()
    for t in threads:
        t.join()
    if stopped:
        raise next((e for e in stopped if not isinstance(e, Stop)), stopped[0])


def collect(reader: Reader, since: datetime, until: datetime) -> dict:
    rows = []
    for r in reader.runs(since, until):
        side = "pr" if r["event"] == "pull_request" else "main" if r["event"] == "push" and r["head_branch"] == "main" \
            else None
        if side:
            rows.append({"id": r["id"], "side": side, "branch": r["head_branch"], "created": r["created_at"],
                         "head": r["head_sha"], "raw": r, "attempts": None})

    def guarded(items: list, work, what: str) -> None:
        try:
            each(items, work)
        except Stop as e:
            reader.note(f"{what} cut short: {e}")

    def read_attempts(row: dict) -> None:
        try:
            row["attempts"] = reader.attempts(row["raw"])
        except Unavailable:
            pass

    guarded([r for r in rows if r["raw"]["run_attempt"] > 1], read_attempts, "earlier attempts of rerun runs")
    for row in rows:
        r = row.pop("raw")
        if row["attempts"] is None:     # not rerun, or its earlier attempts could not be read
            row["attempts"] = [{"attempt": r["run_attempt"], "conclusion": r["conclusion"], "status": r["status"],
                                "start": r["run_started_at"], "end": r["updated_at"]}]
            if r["run_attempt"] > 1:
                reader.note("earlier attempts of some rerun runs could not be read: their failures are not counted")

    todo = [(row, a) for row in rows for a in row["attempts"]
            if a["status"] == "completed" and (a["conclusion"] in FAILED or a["conclusion"] == "cancelled")]
    failing = [x for x in todo if x[1]["conclusion"] in FAILED]
    if len(failing) > reader.max_failures:
        reader.note(f"only the newest {reader.max_failures} failures were read in detail (--max-failures)")
    detailed = {id(a) for _, a in failing[:reader.max_failures]}

    def detail(item: tuple) -> None:
        row, a = item
        try:
            jobs = reader.jobs(row["id"], a["attempt"])
        except Unavailable:
            return
        a["job_minutes"] = sum(j["minutes"] for j in jobs)
        if a["conclusion"] == "cancelled":
            return
        job = next((j for j in jobs if j["conclusion"] in FAILED), None)
        section = reader.section(job["id"]) if job and job["conclusion"] == "failure" else None
        a["failure"] = classify(job["step"] if job else None, section, row["branch"],
                                job["conclusion"] if job else a["conclusion"], lambda: reader.is_merge(row["head"]))
        if section and section["merged"] and a["failure"]["category"] in (STALE, MERGE, DATA):
            a["failure"]["behind"] = reader.behind(section["merged"])

    guarded([x for x in todo if x[1]["conclusion"] == "cancelled" or id(x[1]) in detailed], detail,
            "details of failed and cancelled runs")
    for row in rows:
        done = [a for a in row["attempts"] if a["conclusion"] in FAILED]
        for a in done:
            a.setdefault("failure", {"category": UNKNOWN, "check": "(not read)", "signature": "details not read"})
            if any(b["attempt"] > a["attempt"] and b["conclusion"] == "success" for b in row["attempts"]):
                a["failure"] = {**a["failure"], "category": INFRA, "flake": True}   # same commit, no change, passed
    return {"since": stamp(since), "until": stamp(until), "notes": list(reader.notes), "rows": rows}


# --- figures ------------------------------------------------------------------------------------------------------

def percentile(values: list[float], p: float) -> float | None:
    """Nearest rank: a value that occurred."""
    return sorted(values)[max(0, math.ceil(p / 100 * len(values)) - 1)] if values else None


def figures(rows: list[dict]) -> dict:
    """The numbers of one side (PRs or main). A run's result is its last attempt's; one branch is one PR."""
    last = [(r, r["attempts"][-1]) for r in rows]
    decided = [(r, a) for r, a in last if a["status"] == "completed" and a["conclusion"] in DECIDED]
    failed = [(r, a) for r, a in decided if a["conclusion"] in FAILED]
    attempts = [(r, a) for r in rows for a in r["attempts"] if a["status"] == "completed"]
    lost = [(r, a) for r, a in attempts if a["conclusion"] in FAILED]
    cancelled = [a for _, a in attempts if a["conclusion"] == "cancelled"]
    cost = lambda a: a.get("job_minutes", minutes(a["start"], a["end"]))        # noqa: E731

    order = defaultdict(list)       # branch -> its decided attempts, oldest first
    for r, a in sorted(attempts, key=lambda x: (x[1]["start"], x[1]["attempt"])):
        if a["conclusion"] in DECIDED:
            order[r["branch"]].append(a)
    first_pass = sum(x[0]["conclusion"] == "success" for x in order.values())
    recovery = []
    for x in order.values():
        bad = next((i for i, a in enumerate(x) if a["conclusion"] in FAILED), None)
        good = next((a for a in x[bad:] if a["conclusion"] == "success"), None) if bad is not None else None
        if good:
            recovery.append(minutes(x[bad]["end"], good["end"]))
    per_branch = Counter(r["branch"] for r, _ in lost)

    groups: dict[tuple, dict] = {}
    for r, a in lost:
        f = a["failure"]
        g = groups.setdefault((f["category"], f["signature"]), {
            "category": f["category"], "signature": f["signature"], "checks": set(), "runs": 0, "branches": set(),
            "minutes": 0.0, "flakes": 0, "behind": 0, "last": ""})
        g["checks"].add(f["check"])
        g["runs"] += 1
        g["branches"].add(r["branch"])
        g["minutes"] += cost(a)
        g["flakes"] += bool(f.get("flake"))
        g["behind"] += bool(f.get("behind"))
        g["last"] = max(g["last"], a["start"])
    signatures = [{**g, "checks": sorted(g["checks"]), "branches": sorted(g["branches"]),
                   "minutes": round(g["minutes"], 1)}
                  for g in sorted(groups.values(), key=lambda g: (-g["runs"], g["category"], g["signature"]))]
    categories = {c: {"runs": sum(g["runs"] for g in signatures if g["category"] == c),
                      # one cause on one branch is one problem, however often it was pushed or rerun
                      "problems": sum(len(g["branches"]) for g in signatures if g["category"] == c),
                      "minutes": round(sum(g["minutes"] for g in signatures if g["category"] == c), 1)}
                  for c in CATEGORIES}
    wall = [minutes(a["start"], a["end"]) for _, a in decided]
    good = [minutes(a["start"], a["end"]) for _, a in decided if a["conclusion"] == "success"]
    middle = lambda v: round(statistics.median(v), 1) if v else None            # noqa: E731
    ninety = lambda v: round(percentile(v, 90), 1) if v else None               # noqa: E731
    share = lambda n, d: round(100 * n / d, 1) if d else None                   # noqa: E731
    return {
        "runs": len(rows), "decided": len(decided), "failed": len(failed), "failed_pct": share(len(failed), len(decided)),
        "excluded": dict(sorted(Counter(a["conclusion"] or a["status"] for _, a in last
                                        if (a["conclusion"] or a["status"]) not in DECIDED).items())),
        "branches": len(order), "branches_failed": len(per_branch),
        "first_pass": first_pass, "first_pass_pct": share(first_pass, len(order)),
        "failed_attempts": len(lost),
        "failed_per_branch": round(len(lost) / len(order), 2) if order else None,
        "most_failed": [list(x) for x in sorted(per_branch.items(), key=lambda x: (-x[1], x[0]))[:5] if x[1] > 1],
        "reruns": sum(len(r["attempts"]) - 1 for r in rows),
        "rerun_minutes": round(sum(cost(a) for _, a in attempts if a["attempt"] > 1), 1),
        "flakes": sum(bool(a["failure"].get("flake")) for _, a in lost),
        "median_min": middle(wall), "p90_min": ninety(wall),
        "median_success_min": middle(good), "p90_success_min": ninety(good),
        "failed_minutes": round(sum(cost(a) for _, a in lost), 1),
        "cancelled_minutes": round(sum(cost(a) for a in cancelled), 1),
        "median_recovery_min": middle(recovery),
        "categories": categories, "signatures": signatures,
    }


def summarize(data: dict) -> dict:
    return {"format": "bih-law-ci-report/1", "since": data["since"], "until": data["until"], "notes": data["notes"],
            "pr": figures([r for r in data["rows"] if r["side"] == "pr"]),
            "main": figures([r for r in data["rows"] if r["side"] == "main"])}


# --- printing -----------------------------------------------------------------------------------------------------

METRICS = [
    ("Runs with a result", "decided", ""), ("Failed runs", "failed", ""), ("Failed runs, share", "failed_pct", "%"),
    ("PRs (branches) with a result", "branches", ""), ("PRs with a failure", "branches_failed", ""),
    ("First run passed", "first_pass", ""), ("First run passed, share", "first_pass_pct", "%"),
    ("Failed attempts per PR", "failed_per_branch", ""), ("Reruns of the same commit", "reruns", ""),
    ("Failures that passed on rerun", "flakes", ""),
    ("Median duration", "median_min", " min"), ("90th percentile", "p90_min", " min"),
    ("Median duration, passed runs", "median_success_min", " min"), ("90th percentile, passed", "p90_success_min", " min"),
    ("Runner minutes of failed attempts", "failed_minutes", " min"),
    ("Runner minutes of reruns", "rerun_minutes", " min"),
    ("Runner minutes of cancelled runs", "cancelled_minutes", " min"),
    ("Median time from first failure to a pass", "median_recovery_min", " min"),
]
PR_ONLY = {"branches", "branches_failed", "first_pass", "first_pass_pct", "failed_per_branch", "median_recovery_min"}


def show(value, unit: str) -> str:
    return "-" if value is None else f"{value}{unit}"


def table(head: list[str], rows: list[list[str]]) -> list[str]:
    cells = [[str(c).replace("|", "\\|") for c in r] for r in rows]
    return [f"| {' | '.join(head)} |", "|" + "---|" * len(head)] + [f"| {' | '.join(r)} |" for r in cells]


def render(now: dict, before: dict | None = None, top: int = 15) -> str:
    out = [f"# CI report, {now['since']} to {now['until']}", ""]
    if before:
        out += [f"Compared with {before['since']} to {before['until']}.", ""]
    for label, r in (("", now), ("baseline: ", before)):
        out += [f"**Partial**: {label}{n}." for n in (r["notes"] if r else [])]
    if out[-1]:
        out.append("")
    for side, title in (("pr", "Pull requests"), ("main", "main")):
        f, g = now[side], before[side] if before else None
        out += [f"## {title}", ""]
        rows = []
        for name, key, unit in METRICS:
            if side == "main" and key in PR_ONLY:
                continue
            row = [name, show(f[key], unit)]
            if g:
                a, b = g.get(key), f[key]
                row += [show(a, unit), "-" if a is None or b is None else f"{b - a:+.4g}"]
            rows.append(row)
        out += table(["Measure", "Value"] + (["Baseline", "Difference"] if g else []), rows) + [""]
        left = ", ".join(f"{n} {k}" for k, n in f["excluded"].items())
        out += [f"Not counted as passed or failed: {left or 'none'}.", ""]
        if f["most_failed"] and side == "pr":
            out += ["Most failed attempts: " + ", ".join(f"{b} ({n})" for b, n in f["most_failed"]) + ".", ""]
        if f["failed_attempts"] or (g and g["failed_attempts"]):
            rows = [[c, *f["categories"][c].values()] + ([g["categories"][c]["runs"]] if g else []) for c in CATEGORIES]
            out += table(["Category", "Failed attempts", "Problems (cause × branch)", "Minutes"]
                         + (["Baseline attempts"] if g else []), rows) + [""]
        if f["signatures"]:
            rows = [[s["runs"], len(s["branches"]), s["category"], ", ".join(s["checks"]), f"`{s['signature']}`",
                     s["minutes"], s["behind"] or ""] for s in f["signatures"][:top]]
            out += table(["Attempts", "Branches", "Category", "Check", "First failure", "Minutes", "Behind main"], rows)
            more = len(f["signatures"]) - top
            out += [f"… and {more} more (--top)." if more > 0 else "", ""]
    out += interpretation(now, before)
    return re.sub(r"\n{3,}", "\n\n", "\n".join(out)).rstrip() + "\n"


def interpretation(now: dict, before: dict | None) -> list[str]:
    f = now["pr"]
    out = ["## Reading it", ""]
    if not f["decided"]:
        return out + ["- No pull request run with a result in this range."]
    met = lambda ok: "met" if ok else "not met"                                 # noqa: E731
    out.append(f"- Target under 5% failed PR runs: {met(f['failed_pct'] < 5)} ({f['failed_pct']}%). Target median 3 to "
               f"5 min: {met(f['median_min'] <= 5)} ({f['median_min']} min).")
    top = max(f["categories"].items(), key=lambda x: x[1]["runs"])
    if top[1]["runs"]:
        out.append(f"- Largest category: {top[0]}, {top[1]['runs']} of {f['failed_attempts']} failed attempts, "
                   f"{top[1]['problems']} separate problem(s).")
    if f["decided"] < 100 or (before and before["pr"]["decided"] < 100):
        out.append("- Fewer than 100 runs on a side: one failure moves the rate by over a point.")
    if before:
        out.append("- A difference between two periods is not the effect of one change: the work and the branches differ too.")
    if now["notes"] or (before and before["notes"]):
        out.append("- Partial data: do not compare these figures with a complete report.")
    return out


def failure_lines(data: dict) -> str:
    out = ["", "## Failed attempts", ""]
    rows = [[a["start"], r["branch"], f"{r['id']}/{a['attempt']}", a["failure"]["category"], a["failure"]["check"],
             f"`{a['failure']['signature']}`"]
            for r in data["rows"] for a in r["attempts"] if a["conclusion"] in FAILED]
    return "\n".join(out + table(["Start", "Branch", "Run/attempt", "Category", "Check", "First failure"], rows)) + "\n"


def saved(path: Path) -> dict:
    try:
        value = json.loads(path.read_text(encoding="utf8"))
    except (OSError, ValueError) as e:
        raise SystemExit(f"--baseline {path}: {e}")
    if not isinstance(value, dict) or value.get("format") != "bih-law-ci-report/1":
        raise SystemExit(f"--baseline {path}: not the output of ci_report.py --json")
    return value


def main(argv: list[str] | None = None, api=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--since", type=moment, help="first moment, a date or time (default: 7 days before --until)")
    ap.add_argument("--until", type=lambda s: moment(s, end=True), help="last moment (default: now)")
    ap.add_argument("--baseline", metavar="SINCE..UNTIL|FILE", help="another range, or a file saved with --json")
    ap.add_argument("--json", action="store_true", help="print the figures as JSON (usable as --baseline)")
    ap.add_argument("--failures", action="store_true", help="add one line per failed attempt")
    ap.add_argument("--top", type=int, default=15, help="failure signatures to print")
    ap.add_argument("--repo", default="{owner}/{repo}", help="OWNER/NAME (default: the repository of this folder)")
    ap.add_argument("--workflow", default="ci.yml")
    ap.add_argument("--max-runs", type=int, default=3000, help="runs to read per range, newest first")
    ap.add_argument("--max-failures", type=int, default=300, help="failures to read in detail per range")
    ap.add_argument("--cache", type=Path, default=Path(os.environ.get("XDG_CACHE_HOME") or Path.home() / ".cache")
                    / "bih-law-ci-report")
    ap.add_argument("--no-cache", action="store_true")
    args = ap.parse_args(argv)
    until = args.until or datetime.now(timezone.utc).replace(microsecond=0)
    since = args.since or until - timedelta(days=7)
    if since > until:
        ap.error("--since is after --until")
    span = None
    if args.baseline and ".." in args.baseline and not Path(args.baseline).is_file():
        a, _, b = args.baseline.partition("..")
        try:
            span = moment(a), moment(b, end=True)
        except argparse.ArgumentTypeError as e:
            ap.error(f"--baseline: {e}")
        if span[0] > span[1]:
            ap.error("--baseline: its start is after its end")
    before = saved(Path(args.baseline)) if args.baseline and not span else None

    def read(a: datetime, b: datetime) -> dict:
        reader = Reader(api or GitHub(args.repo), args.workflow, None if args.no_cache else args.cache, args.max_runs,
                        args.max_failures)
        return collect(reader, a, b)

    data = read(since, until)
    now = summarize(data)
    if span:
        before = summarize(read(*span))
    if args.json:
        print(json.dumps({**now, **({"baseline": before} if before else {})}, ensure_ascii=False, indent=1))
    else:
        print(render(now, before, args.top) + (failure_lines(data) if args.failures else ""), end="")
    return 3 if now["notes"] or (before and before["notes"]) else 0


if __name__ == "__main__":
    sys.exit(main())
