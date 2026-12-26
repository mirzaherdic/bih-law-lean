#!/usr/bin/env python3
"""Compares models on real issues of the same task type (MH-2329). Reads only; run it on the runner host.

  report.py --since 2026-12-24 [--task norm_extraction] [--ci] [--jsonl]

One group per task type and main model, from the runner's session logs: issues, accepted ones (outcome `implemented`,
which the runner confirms with the merged PR), sessions beyond the first, failed sessions, and medians per issue of
minutes and of the CLI's list-price figure (API prices, not subscription use). --ci (with --task) adds the failed CI
runs of each issue's branch; `-` when GitHub did not answer for all of them. Candidates of the merge queue run on other branches and are not counted. Titles come from Linear.

The weekly Max allowance is measured for the whole subscription only: the last line divides the issues accepted in the
period by the percentage points used in it. It cannot be split by model or task while several sessions run at once.
Missed legal issues are not in any log: they show in cross-checks and later corrections, and are compared by hand.
"""
import argparse
import json
import os
import re
import subprocess
import sys
from collections import defaultdict
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime, timezone
from pathlib import Path
from statistics import median

sys.path.insert(0, str(Path(__file__).resolve().parent))
import route  # noqa: E402

ROOT = Path(__file__).resolve().parents[2]
LOGS = Path(os.environ.get("AGENT_RUNNER_LOGS", Path.home() / ".local/state/agent-runner/bih-law/logs"))
NAME = re.compile(r"^([A-Z]+-\d+)-(\d{4}-\d\d-\d\dT[\d-]+Z)-claude\.jsonl$")
TAIL = 400_000


def read_session(path):
    """First and last events only: the logs are large."""
    issue, started = NAME.match(path.name).groups()
    row = {"issue": issue, "started": started, "model": None, "outcome": None, "ok": False, "minutes": None, "cost": None,
           "models": []}
    with path.open("rb") as f:
        for line in (f.readline() for _ in range(20)):
            if b'"subtype":"init"' in line:
                row["model"] = json.loads(line).get("model")
                break
        f.seek(0, 2)
        f.seek(max(0, f.tell() - TAIL))
        lines = f.read().splitlines()
    for line in reversed(lines):
        if b'"result"' not in line:
            continue
        try:
            event = json.loads(line)
        except ValueError:
            continue
        if event.get("type") == "result":
            report = event.get("structured_output") or {}
            row.update(ok=not event.get("is_error") and bool(report), outcome=report.get("outcome"),
                       minutes=(event.get("duration_ms") or 0) / 60000, cost=event.get("total_cost_usd"),
                       models=sorted(event.get("modelUsage") or {}))
            break
    return row


def by_issue(sessions, titles):
    grouped = defaultdict(list)
    for s in sorted(sessions, key=lambda s: s["started"]):
        grouped[s["issue"]].append(s)
    out = []
    for issue, runs in grouped.items():
        models = {r["model"] for r in runs if r["model"]}
        out.append({"issue": issue, "task": route.classify(titles.get(issue)) if titles.get(issue) else "unknown title",
                    "model": " + ".join(sorted(models)) or "none", "accepted": runs[-1]["outcome"] == "implemented",
                    "extra": len(runs) - 1, "failed": sum(not r["ok"] for r in runs),
                    "minutes": sum(r["minutes"] or 0 for r in runs), "cost": sum(r["cost"] or 0 for r in runs)})
    return out


def groups(issues):
    out = defaultdict(list)
    for i in issues:
        out[i["task"], i["model"]].append(i)
    rows = []
    for (task, model), g in sorted(out.items()):
        done = [i for i in g if i["accepted"]]
        rows.append({"task": task, "model": model, "issues": len(g), "accepted": len(done), "extra": sum(i["extra"] for i in g),
                     "failed": sum(i["failed"] for i in g), "minutes": median(i["minutes"] for i in done) if done else None,
                     "cost": median(i["cost"] for i in done) if done else None,
                     "ci_failed": sum(i["ci_failed"] for i in g) if all(i.get("ci_failed") is not None for i in g) else None})
    return rows


def allowance(samples):
    """Percentage points used: the rises of the meter; a fall is a reset and starts again from its new value."""
    used, last = 0.0, None
    for value in samples:
        if last is not None:
            used += value - last if value >= last else value
        last = value
    return used


def meter(since):
    start = datetime.fromisoformat(since).replace(tzinfo=timezone.utc).timestamp()
    samples = []
    with (Path(os.environ["BIH_BURST_ROOT"]) / "metrics.jsonl").open() as f:
        for line in f:
            row = json.loads(line)
            if row["at"] >= start and isinstance(row.get("weekly_usage_pct"), (int, float)):
                samples.append(row["weekly_usage_pct"])
    return allowance(samples)


def linear_titles(issues):
    sys.path.append(str(ROOT / "scripts"))
    import importlib.util
    spec = importlib.util.spec_from_file_location("bih_queue", ROOT / "scripts/queue.py")
    queue = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(queue)
    numbers = [int(i.split("-")[1]) for i in issues]
    return {i["identifier"]: i["title"] for i in queue.issues({"number": {"in": numbers}})}


def ci_failures(issue):
    done = subprocess.run(["gh", "run", "list", "--workflow", "ci.yml", "--branch", f"agent/{issue.lower()}", "--limit", "50",
                           "--json", "conclusion"], cwd=ROOT, capture_output=True, text=True)
    if done.returncode:
        print(f"{issue}: {done.stderr.strip()}", file=sys.stderr)
        return None
    return sum(r["conclusion"] in ("failure", "timed_out") for r in json.loads(done.stdout))


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--since", required=True, help="YYYY-MM-DD, UTC")
    parser.add_argument("--task")
    parser.add_argument("--ci", action="store_true")
    parser.add_argument("--jsonl", action="store_true", help="one line per issue instead of the table")
    args = parser.parse_args(argv)
    if args.ci and not args.task:
        parser.error("--ci needs --task: it asks GitHub once per issue, and all sessions share its rate limit")
    paths = [p for p in LOGS.glob("*-claude.jsonl") if (m := NAME.match(p.name)) and m[2] >= args.since]
    with ThreadPoolExecutor(4) as pool:
        sessions = [s for s in pool.map(read_session, paths)]
        # an issue still running has no last event; it is neither accepted nor failed yet
        running = {i for i, s in {s["issue"]: s for s in sorted(sessions, key=lambda s: s["started"])}.items() if s["minutes"] is None}
        issues = by_issue([s for s in sessions if s["issue"] not in running], linear_titles({s["issue"] for s in sessions}))
        accepted = sum(i["accepted"] for i in issues)
        issues = [i for i in issues if args.task in (None, i["task"])]
        if args.ci:
            for i, n in zip(issues, pool.map(ci_failures, [i["issue"] for i in issues])):
                i["ci_failed"] = n
    if args.jsonl:
        print("\n".join(json.dumps(i) for i in issues))
        return 0
    print("| Task | Model | Issues | Accepted | Extra sessions | Failed sessions | CI failures | Minutes | List price USD |")
    print("|---|---|--:|--:|--:|--:|--:|--:|--:|")
    for r in groups(issues):
        cell = lambda v, f: "-" if v is None else format(v, f)  # noqa: E731
        print(f"| {r['task']} | {r['model']} | {r['issues']} | {r['accepted']} | {r['extra']} | {r['failed']} | "
              f"{cell(r['ci_failed'], 'd')} | {cell(r['minutes'], '.0f')} | {cell(r['cost'], '.2f')} |")
    print(f"\nWithout a last event (running or killed), left out: {len(running)} issues.")
    try:
        used = meter(args.since)
        print(f"All tasks and models: {accepted} accepted issues, {used:.1f} points of the weekly Max allowance used"
              + (f", {accepted / used:.1f} issues per point." if used else "."))
    except (OSError, KeyError) as error:
        print(f"Weekly allowance not available ({error!r}).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
