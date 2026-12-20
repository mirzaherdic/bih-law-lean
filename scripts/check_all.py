#!/usr/bin/env python3
"""Runs the deliver skill's "Check" step with short output (MH-637).

Each step prints one line when it passes; a failing step prints its whole output (and the path of its log),
so nothing a fix needs is hidden. The steps and their order are the skill's; nothing is skipped.

  python3 scripts/check_all.py            the skill's checks (lake build first)
  python3 scripts/check_all.py --ci       also every other step of .github/workflows/ci.yml
  python3 scripts/check_all.py --no-build when `lake build` has just passed

`lake build` runs through "$BIH_BURST_ROOT/bin/lake" when that is set (the host's shared build slots), else
`lake` from PATH (~/.elan/bin added). Logs go to $TMPDIR/check_all/. Exit status: 0 when every step passed.
"""
import argparse
import os
import shlex
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

SKILL_STEPS = [
    ("audit", "python3 scripts/audit/run.py"),
    ("findings", "python3 scripts/check_findings.py"),
    ("screening", "python3 scripts/screening/check.py"),
    ("report", "python3 scripts/render_report.py && python3 scripts/render_report.py --check"),
    ("ledger", "python3 scripts/ledger/ledger.py && python3 scripts/ledger/ledger.py --check"),
]

# The rest of CI (.github/workflows/ci.yml), in its order.
CI_STEPS = [
    ("audit tests", "python3 -m unittest discover -s scripts/audit"),
    ("corpus tests", "python3 -m unittest discover -s scripts/corpus"),
    ("validity", "python3 scripts/corpus/validity.py"),
    ("validity lean", "python3 scripts/corpus/validity_lean.py --check"),
    ("lint tests", "python3 -m unittest discover -s scripts/lint"),
    ("schema tests", "python3 -m unittest discover -s scripts/schema"),
    ("benchmark tests", "python3 -m unittest discover -s scripts/benchmark"),
    ("discovery", "python3 scripts/discovery/run.py --check && python3 -m unittest discover -s scripts/discovery"),
    ("screening stale", "python3 scripts/screening/check.py --stale && python3 -m unittest discover -s scripts/screening"),
    ("ledger tests", "python3 -m unittest discover -s scripts/ledger"),
    ("maintenance tests", "python3 -m unittest discover -s scripts/maintenance"),
    ("lexifina tests", "python3 -m unittest discover -s scripts/lexifina"),
    ("intel tests", "python3 -m unittest discover -s scripts/intel"),
    ("queue policy tests", "python3 -m unittest discover -s scripts/backlog"),
    ("bulk", "python3 scripts/bulk/batch.py check --all && python3 -m unittest discover -s scripts/bulk"),
    ("telemetry tests", "python3 -m unittest discover -s scripts/telemetry"),
    ("site tests", "python3 -m unittest discover -s scripts/site"),
    ("legal review", "python3 scripts/legal_review/packets.py --check && "
                     "python3 -m unittest discover -s scripts/legal_review"),
]


def lake_command() -> str:
    burst = os.environ.get("BIH_BURST_ROOT")
    if burst and Path(burst, "bin/lake").exists():
        return shlex.quote(str(Path(burst, "bin/lake"))) + " build"
    return "lake build"


def run(name: str, cmd: str, logs: Path) -> bool:
    env = dict(os.environ)
    env["PATH"] = str(Path.home() / ".elan/bin") + os.pathsep + env.get("PATH", "")
    start = time.monotonic()
    proc = subprocess.run(cmd, shell=True, cwd=ROOT, env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                          text=True, errors="replace")
    secs = time.monotonic() - start
    log = logs / (name.replace(" ", "-") + ".log")
    log.write_text(proc.stdout, encoding="utf8")
    if proc.returncode == 0:
        last = next((line.strip() for line in reversed(proc.stdout.splitlines()) if line.strip()), "")
        print(f"ok    {name:18} {secs:6.1f}s  {last[:100]}", flush=True)
        return True
    print(f"FAIL  {name:18} {secs:6.1f}s  exit {proc.returncode}: {cmd}\n----- output ({log}) -----", flush=True)
    sys.stdout.write(proc.stdout if proc.stdout.endswith("\n") or not proc.stdout else proc.stdout + "\n")
    print("----- end -----", flush=True)
    return False


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--ci", action="store_true", help="also the other CI steps")
    ap.add_argument("--no-build", action="store_true", help="skip lake build (it has just passed)")
    args = ap.parse_args(argv)
    logs = Path(os.environ.get("TMPDIR") or "/tmp") / "check_all"
    logs.mkdir(parents=True, exist_ok=True)
    failed = []
    if not args.no_build:
        if not run("lake build", lake_command(), logs):
            print("lake build failed: the audit and the other checks need a built library; fix the build first.")
            return 1
    for name, cmd in SKILL_STEPS + (CI_STEPS if args.ci else []):
        if not run(name, cmd, logs):
            failed.append(name)
    print("all checks passed" if not failed else f"{len(failed)} failed: {', '.join(failed)}")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
