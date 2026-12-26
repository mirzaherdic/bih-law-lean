#!/usr/bin/env python3
"""The repository's validation: one list of steps (`STEPS`). GitHub Actions runs all of it on every PR; delivery sessions
run the fast stages and build only the Lean modules they changed (MH-954, MH-1154).

  python3 scripts/check_all.py --regenerate   rewrite the generated files (scripts/integrate.py; refused in CI)
  python3 scripts/check_all.py --preflight    the fast stages, no Lean build: before every push, and first in CI
  python3 scripts/check_all.py --changed      the Markdown files you changed are not too long (scripts/text_sizes.py); build only
                                              the Lean modules changed since origin/main: sessions, before pushing
  python3 scripts/check_all.py                every stage: the whole of CI (not on the runner host: CI runs it)
  python3 scripts/check_all.py --stage tests  one stage (json, fast, tests, lean); CI runs `tests` and `lean` so
  python3 scripts/check_all.py --no-build     every stage, when `lake build` has just passed
  python3 scripts/check_all.py --list         print the steps

Verifying never writes a tracked file: a stale generated file fails its step, which names the command that rewrites
it. The stages run in order. Every step of a stage runs and all its failures are reported; a failed stage stops the
later, more expensive ones (they are listed as not run). In the `lean` stage a failed build stops the rest, which reads
the built library. The steps of `fast` and `tests` are independent and run a few at a time.

A step prints one line when it passes; a failing one prints its whole output and the path of its log. In GitHub
Actions each step's output is a named group, each failure an error annotation, and the job summary has the durations.
`.github/workflows/ci.yml` names no check of its own (scripts/telemetry/test_validation.py): add a check here.

`lake build` runs through "$BIH_BURST_ROOT/bin/lake" when that is set (the host's shared build slots), else `lake`
from PATH (~/.elan/bin added). Logs go to $TMPDIR/check_all/. Exit status: 0 when every step passed.
"""
import argparse
import os
import re
import shlex
import subprocess
import sys
import tempfile
import threading
import time
from pathlib import Path
from typing import NamedTuple

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))
import integrate  # noqa: E402  the generators
import text_sizes  # noqa: E402

STAGES = ("json", "fast", "tests", "lean")
PREFLIGHT = ("json", "fast")
PARALLEL = {"fast": 3, "tests": 2}   # steps of a stage run at once (a few: delivery sessions share their host)


class Step(NamedTuple):
    name: str
    stage: str
    cmd: str
    what: str


def tests(folder: str) -> str:
    return f"python3 -m unittest discover -s scripts/{folder}"


# Within a stage, cheapest first.
STEPS = [
    Step("json", "json", "python3 scripts/check_json.py", "every JSON file parses; finding ids are unique"),

    Step("legal domains", "fast", "python3 scripts/corpus/legal_domains.py check",
         "every act and every act a finding cites has valid domain metadata (MH-955)"),
    Step("site", "fast", tests("site"), "findings website: every finding printed once (MH-656)"),
    Step("instructions", "fast", tests("telemetry"),
         "source index and records, method split and routing, blind view, telemetry, validation manifest (MH-637)"),
    Step("text sizes", "fast", "python3 scripts/text_sizes.py --check",
         "no Markdown file that sessions read is too long for one Read call"),
    Step("indexes", "fast", "python3 scripts/indexes.py --check",
         "import indexes, the source index and the conventions and notes index are current (MH-953, MH-1039)"),
    Step("report", "fast", "python3 scripts/render_report.py --check", "FINDINGS.md is current"),
    Step("findings file", "fast", "python3 scripts/findings_store.py build --check",
         "finding records are well formed, published ids stay, findings.json is current (MH-958)"),
    Step("lint file", "fast", "python3 scripts/lint_store.py build --check",
         "findings/lint/ is valid and findings/lint.json current (MH-1035)"),
    Step("proof shortcuts", "fast", "python3 scripts/audit/run.py --source-only",
         "source scan for proof shortcuts (the built library is audited in the lean stage)"),
    Step("schema tests", "fast", tests("schema"), "finding model (fictional defect kinds), quotes"),
    Step("lint tests", "fast", tests("lint"), "cross-reference and text linter"),
    Step("validity", "fast", "python3 scripts/corpus/validity.py", "validity dates (banking decisions, MH-358)"),
    Step("validity lean", "fast", "python3 scripts/corpus/validity_lean.py --check",
         "generated Lean validity modules are current (MH-368)"),
    Step("bulk", "fast", "python3 scripts/bulk/batch.py check --all",
         "bulk batches are current (MH-508; stored outputs, not a fresh search)"),
    Step("bulk tests", "fast", tests("bulk"), "bulk runs"),
    Step("legal review", "fast", "python3 scripts/legal_review/packets.py --check",
         "lawyer-review packets: criteria hold, phrases verbatim (MH-658)"),
    Step("legal review tests", "fast", tests("legal_review"), "lawyer-review packets"),
    Step("ledger tests", "fast", tests("ledger"), "coverage ledger"),
    Step("maintenance tests", "fast", tests("maintenance"), "maintenance delta fixture; its Lean module is current (MH-510)"),
    Step("benchmark tests", "fast", tests("benchmark"), "benchmark sample"),
    Step("lexifina tests", "fast", tests("lexifina"), "Lexifina comparison (MH-659)"),
    Step("intel tests", "fast", tests("intel"), "competitive-intelligence monitor (MH-661; no network)"),
    Step("queue policy tests", "fast", tests("backlog"), "Tier 1 guard, bounded queue, priorities (MH-2298, MH-727; no network)"),
    Step("routing tests", "fast", tests("routing"), "model routing, proof guard, regression cases (MH-2329; no network)"),
    Step("discovery", "fast", "python3 scripts/discovery/run.py --check",
         "discovery schedules: evidence valid, generated modules current (MH-355)"),
    Step("findings", "fast", "python3 scripts/check_findings.py",
         "findings and lint entries: fields, ids, references, quotes, generated lint modules"),
    Step("screening", "fast", "python3 scripts/screening/check.py --stale",
         "applicable-analysis records complete and evidence-linked (MH-506; not a fresh search)"),
    Step("ledger", "fast", "python3 scripts/ledger/ledger.py --check",
         "coverage ledger is current (MH-507; derived, not a fresh search)"),

    Step("integration tests", "tests", tests("integration"),
         "derived files after merging two branches equal a clean rebuild (MH-953)"),
    Step("findings store tests", "tests", tests("findings"),
         "one file per finding: concurrent changes, ids, invalid files, branches from before the split (MH-958)"),
    Step("merge queue tests", "tests", tests("merging"),
         "simulated PRs: stale, conflicting, main moving, killed worker; only commits CI passed reach main (MH-957)"),
    Step("merge train tests", "tests", tests("merge_train"),
         "CI on several candidates at once: a failure, conflict or cancellation among them; no PR's change in another"),
    Step("screening tests", "tests", tests("screening"), "applicable-analysis records, with negative controls"),
    Step("corpus tests", "tests", tests("corpus"), "corpus tooling"),

    Step("lake build", "lean", "lake build", "every theorem checked"),
    Step("audit", "lean", "python3 scripts/audit/run.py", "proof integrity: no proof shortcuts; standard axioms only"),
    Step("audit tests", "lean", tests("audit"), "audit, with negative controls that must not compile"),
    Step("discovery tests", "lean", tests("discovery"), "discovery; tampered answers must not compile"),
]

# Source folders of the Lean libraries in lakefile.lean, longest first: a path below one is a module of that library.
LEAN_ROOTS = (("vendor/lexifina/", "Logic"), ("vendor/", "LexifinaCompat"), ("", "BihLaw"))


def lean_module(path: str) -> str | None:
    """The module a repository path is, or None (test fixtures, lakefile.lean)."""
    for folder, lib in LEAN_ROOTS:
        rest = path[len(folder):]
        if path.startswith(folder) and rest.endswith(".lean") and rest[:-5].split("/")[0] == lib:
            return rest[:-5].replace("/", ".")
    return None


def only_imports(text: str) -> bool:
    """An index module (BihLaw/Findings.lean): building it would build everything it imports."""
    code = re.sub(r"--.*", "", re.sub(r"/-.*?-/", "", text, flags=re.S))
    lines = [line for line in code.splitlines() if line.strip()]
    return bool(lines) and all(line.startswith("import ") for line in lines)


def changed_modules(root: Path = ROOT, base: str = "origin/main") -> tuple[list[str], list[str]]:
    """Lean modules changed since the branch left `base`, committed or not: (to build, index modules left to CI)."""
    def git(*args: str) -> str:
        return subprocess.run(["git", "-c", "core.quotePath=false", *args], cwd=root, check=True,
                              capture_output=True, text=True).stdout
    fork = git("merge-base", "HEAD", base).strip()
    paths = set(git("diff", "--name-only", "--diff-filter=d", fork).splitlines())
    paths |= set(git("ls-files", "--others", "--exclude-standard").splitlines())
    build, index = [], []
    for path in sorted(paths):
        if module := lean_module(path):
            (index if only_imports((root / path).read_text(encoding="utf8")) else build).append(module)
    return build, index


def verify_changed(logs: Path) -> int:
    try:
        build, index = changed_modules()
    except subprocess.CalledProcessError as e:
        print(f"cannot tell which modules changed: {e.stderr.strip()}")
        return 1
    if index:
        print(f"left to CI (index modules, they import everything): {', '.join(index)}")
    if not build:
        print("no Lean module to build; CI runs the full build")
        return 0
    res, out = execute("changed modules", "lake build " + " ".join(map(shlex.quote, build)), False, logs)
    report(res, f"lake build ({len(build)} changed modules)", out, logs)
    print("CI builds the rest, with every module that imports these" if res.code == 0 else "1 failed: changed modules")
    return 1 if res.code else 0


# What `--regenerate` runs: no search and no Lean (a new or changed discovery schedule needs `scripts/discovery/run.py
# --search` first, a bulk batch its `batch.py run`). The list, with each generator's inputs, is in scripts/integrate.py.
REGENERATE = [(g.name, g.write) for g in integrate.GENERATORS]


def in_actions() -> bool:
    return os.environ.get("GITHUB_ACTIONS") == "true"


def shell_command(cmd: str) -> str:
    burst = os.environ.get("BIH_BURST_ROOT")
    if cmd.startswith("lake build") and burst and Path(burst, "bin/lake").exists():
        return shlex.quote(str(Path(burst, "bin/lake"))) + cmd[len("lake"):]
    return cmd


class Result(NamedTuple):
    name: str
    code: int
    secs: float


def execute(name: str, cmd: str, lean: bool, logs: Path) -> tuple[Result, str]:
    env = dict(os.environ)
    env["PATH"] = str(Path.home() / ".elan/bin") + os.pathsep + env.get("PATH", "")
    if lean:
        env["CI"] = "true"   # the tests that need a build skip without one unless CI is set: here they must run
    start = time.monotonic()
    proc = subprocess.run(shell_command(cmd), shell=True, cwd=ROOT, env=env, stdout=subprocess.PIPE,
                          stderr=subprocess.STDOUT, text=True, errors="replace")
    secs = time.monotonic() - start
    (logs / (name.replace(" ", "-") + ".log")).write_text(proc.stdout, encoding="utf8")
    return Result(name, proc.returncode, secs), proc.stdout


def report(res: Result, cmd: str, out: str, logs: Path) -> None:
    text = out if out.endswith("\n") or not out else out + "\n"
    if res.code == 0:
        last = next((line.strip() for line in reversed(out.splitlines()) if line.strip()), "")
        print(f"ok    {res.name:20} {res.secs:6.1f}s  {last[:100]}")
        if in_actions():
            print(f"::group::{res.name}: {cmd}\n{text}::endgroup::")
    else:
        print(f"FAIL  {res.name:20} {res.secs:6.1f}s  exit {res.code}: {cmd}\n"
              f"----- output ({logs / (res.name.replace(' ', '-') + '.log')}) -----\n{text}----- end -----")
        if in_actions():
            print(f"::error title=Check failed: {res.name}::exit {res.code}; reproduce with: {cmd}")
    sys.stdout.flush()


def run_stage(stage: str, steps: list[Step], logs: Path) -> list[Result]:
    """Runs every step of the stage (after a failed build: none of the rest) and reports each as it ends."""
    results: list[Result] = []
    if stage in PARALLEL:   # plain threads: scripts/queue.py hides the module that concurrent.futures needs
        waiting, lock = list(steps), threading.Lock()

        def work() -> None:
            while True:
                with lock:
                    if not waiting:
                        return
                    s = waiting.pop(0)
                res, out = execute(s.name, s.cmd, False, logs)
                with lock:
                    report(res, s.cmd, out, logs)
                    results.append(res)

        threads = [threading.Thread(target=work) for _ in range(PARALLEL[stage])]
        for t in threads:
            t.start()
        for t in threads:
            t.join()
        if len(results) != len(steps):
            raise RuntimeError(f"stage {stage}: a step did not finish")
        return results
    for s in steps:
        res, out = execute(s.name, s.cmd, stage == "lean", logs)
        report(res, s.cmd, out, logs)
        results.append(res)
        if res.code and s.cmd == "lake build":
            break
    return results


def write_summary(title: str, results: list[Result], skipped: list[str]) -> None:
    path = os.environ.get("GITHUB_STEP_SUMMARY")
    if not path:
        return
    rows = [f"### {title}", "", "| Check | Result | Seconds |", "|---|---|---|"]
    rows += [f"| {r.name} | {'ok' if r.code == 0 else '**failed**'} | {r.secs:.1f} |" for r in results]
    rows += [f"| {name} | not run | |" for name in skipped]
    with open(path, "a", encoding="utf8") as f:
        f.write("\n".join(rows) + "\n\n")


def verify(stages: tuple[str, ...], logs: Path, build: bool = True, title: str = "Validation") -> int:
    start = time.monotonic()
    chosen = [s for s in STEPS if s.stage in stages and (build or s.cmd != "lake build")]
    results: list[Result] = []
    for stage in stages:
        results += run_stage(stage, [s for s in chosen if s.stage == stage], logs)
        if any(r.code for r in results):
            break
    ran = {r.name for r in results}
    failed = [s.name for s in chosen if s.name in {r.name for r in results if r.code}]
    skipped = [s.name for s in chosen if s.name not in ran]
    if skipped:
        print(f"not run, because an earlier check failed: {', '.join(skipped)}")
    write_summary(title, results, skipped)
    secs = time.monotonic() - start
    print(f"{len(failed)} failed: {', '.join(failed)} ({secs:.0f}s)" if failed
          else f"all checks passed ({title}: {len(ran)} steps, {secs:.0f}s)")
    return 1 if failed else 0


def regenerate() -> int:
    if in_actions():
        print("--regenerate is refused in CI: it would hide a stale file by rewriting it")
        return 2
    return integrate.main([])


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    mode = ap.add_mutually_exclusive_group()
    mode.add_argument("--regenerate", action="store_true", help="rewrite the generated files, verify nothing")
    mode.add_argument("--preflight", action="store_true", help="only the fast stages (no Lean build)")
    mode.add_argument("--changed", action="store_true", help="sizes of the Markdown files and build of the Lean modules changed since origin/main")
    mode.add_argument("--stage", choices=STAGES, help="only this stage")
    mode.add_argument("--list", action="store_true", help="print the steps")
    mode.add_argument("--ci", action="store_true", help="every stage (the default; kept for older instructions)")
    ap.add_argument("--no-build", action="store_true", help="skip lake build (it has just passed)")
    args = ap.parse_args(argv)
    if args.list:
        for s in STEPS:
            print(f"{s.stage:6} {s.name:20} {s.cmd}\n{'':28}{s.what}")
        return 0
    base = Path(os.environ.get("TMPDIR") or tempfile.gettempdir()) / "check_all"
    base.mkdir(parents=True, exist_ok=True)
    logs = Path(tempfile.mkdtemp(prefix=time.strftime("%m%d-%H%M%S-"), dir=base))   # sessions share TMPDIR
    if args.regenerate:
        return regenerate()
    if args.preflight:
        return verify(PREFLIGHT, logs, title="Preflight")
    if args.changed:
        return max(text_sizes.main(["--changed"]), verify_changed(logs))
    if args.stage:
        return verify((args.stage,), logs, not args.no_build, f"Stage {args.stage}")
    return verify(STAGES, logs, not args.no_build, "Full validation")


if __name__ == "__main__":
    sys.exit(main())
