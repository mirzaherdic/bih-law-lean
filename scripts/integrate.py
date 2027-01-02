#!/usr/bin/env python3
"""Rebuilds every derived file from its canonical inputs, also after merging main (MH-953).

  python3 scripts/integrate.py                      rewrite the derived files that are not current
  python3 scripts/integrate.py --check              fail if one is not current; writes nothing
  python3 scripts/integrate.py --merge origin/main  merge that branch, rebuild the derived files, commit the merge
  python3 scripts/integrate.py --list               each generator with its inputs and outputs

`GENERATORS` is the only list of generators (`check_all.py --regenerate` runs it too). One starts when every earlier
one whose output it reads has ended; the rest run two at a time. Nothing is searched and no proof is checked: a new
discovery schedule needs `scripts/discovery/run.py --search` first, and `check_all.py` verifies the result.

**Canonical files are never edited.** Findings (findings/records/), lint entries (findings/lint/), corpus texts, norms, screening records, schedules,
stored answers and hand-written Lean are inputs. A run fails when a file outside the declared outputs changed during it, and before writing anything
when an input is not valid JSON, repeats a finding id, holds a conflict marker or is unmerged in git.

`--merge` needs a clean tree. A conflict in a derived file is settled by rebuilding the file. A conflict in any other
file is left for the session, listed, and the merge stays open (only docs/progress.md, when both sides did nothing but add
session lines to it, keeps the lines of both, and a website translation in findings/translations/, when both sides renewed
it, is the one made from the merged finding): settle each by reading both sides, `git add` them, run
`integrate.py` again, `git add` its output and commit (or `git merge --abort`). A side from before MH-958, which changed
findings/findings.json itself, has those changes merged into the records first (scripts/findings_store.py adopt); the same
for lint entries and a side from before MH-1035 (scripts/lint_store.py adopt).

Each rewritten file is reported with the inputs changed since the merge base with origin/main (for a merge: since the
common ancestor of both sides). "No input changed" means the committed file was already stale or was edited by hand.
Exit status: 0 when the derived files are current, else 1.
"""
import argparse
import hashlib
import importlib.util
import json
import os
import re
import subprocess
import sys
import tempfile
import time
from fnmatch import fnmatchcase
from pathlib import Path
from typing import NamedTuple

ROOT = Path(__file__).resolve().parent.parent
sys.path.append(str(ROOT / "scripts"))
import findings_store  # noqa: E402
import lint_store  # noqa: E402

AT_ONCE = 2     # generators run together: sessions share their host
PROGRESS = "docs/progress.md"
TRANSLATIONS = "findings/translations/*/BIH-*.json"
SHOWN = 6       # paths printed per list


class Generator(NamedTuple):
    name: str
    write: str
    check: str
    inputs: tuple[str, ...]      # git paths; `*` also matches `/`
    outputs: tuple[str, ...]
    keep: tuple[str, ...] = ()   # hand-written files that match `outputs`


HANDWRITTEN_DISCOVERY = tuple(f"BihLaw/Discovery/{m}.lean" for m in ("Core", "FeatureDemo", "PermissionDemo", "ShareDemo"))
TEXTS = ("corpus/*/articles.jsonl", "corpus/*/meta.json")

FINDINGS = "findings/records/*.json"

GENERATORS = [
    Generator("findings", "python3 scripts/findings_store.py build", "python3 scripts/findings_store.py build --check",
              (FINDINGS, "scripts/findings_store.py"), (findings_store.AGGREGATE,)),
    Generator("lint entries", "python3 scripts/lint_store.py build", "python3 scripts/lint_store.py build --check",
              (lint_store.FILES + "/*.json", "scripts/lint_store.py", "scripts/findings_store.py"), (lint_store.AGGREGATE,)),
    Generator("indexes", "python3 scripts/indexes.py", "python3 scripts/indexes.py --check",
              ("BihLaw/Findings/*.lean", "BihLaw/Maintenance/*.lean", "corpus/sources/*.md", "corpus/conventions/*.md",
               "corpus/notes/*.md", "scripts/indexes.py"),
              ("BihLaw/Findings.lean", "BihLaw/Maintenance.lean", "corpus/sources/README.md", "corpus/sources/README--cantons.md",
               "corpus/conventions-and-notes.md",
               "corpus/conventions-and-notes--education-and-internal-affairs.md",
               "corpus/conventions-and-notes--notes.md", "corpus/conventions-and-notes--notes-cantons.md")),
    Generator("lint lean", "python3 scripts/lint/gen_lean.py", "python3 scripts/lint/gen_lean.py --check",
              ("findings/lint.json", *TEXTS, "scripts/lint/*.py"),
              ("BihLaw/Lint/Generated.lean", "BihLaw/Lint/Generated/*")),
    Generator("validity lean", "python3 scripts/corpus/validity_lean.py", "python3 scripts/corpus/validity_lean.py --check",
              (*TEXTS, "scripts/corpus/validity*.py", "scripts/lint/gen_lean.py"),
              ("BihLaw/Validity/Generated.lean", "BihLaw/Validity/Generated/*")),
    Generator("discovery", "python3 scripts/discovery/run.py", "python3 scripts/discovery/run.py --check",
              ("scripts/discovery/schedules/*", "scripts/discovery/answers.json", FINDINGS, *TEXTS,
               "corpus/*/norms.jsonl", "scripts/discovery/run.py"),
              ("BihLaw/Discovery.lean", "BihLaw/Discovery/*.lean", "documentation/discovery/mh-394-results.json",
               "documentation/discovery/mh-394-candidates.json"),
              HANDWRITTEN_DISCOVERY),
    Generator("report", "python3 scripts/render_report.py", "python3 scripts/render_report.py --check",
              (FINDINGS, "findings/lint.json", "BihLaw/Findings/*CrossCheck.lean", "corpus/INDEX.md",
               "scripts/render_report.py", "scripts/check_findings.py"),
              ("FINDINGS.md",)),
    # An entry's evidence must exist, and may be a discovery module or report.
    Generator("ledger", "python3 scripts/ledger/ledger.py", "python3 scripts/ledger/ledger.py --check",
              ("corpus/*/*.jsonl", "corpus/*/meta.json", "documentation/screening/*.json", "documentation/ledger/seed.json",
               FINDINGS, "scripts/corpus/amendments/*", "BihLaw/Discovery/*", "documentation/discovery/*",
               "scripts/ledger/ledger.py", "scripts/screening/check.py", "scripts/corpus/coverage.py"),
              ("documentation/ledger/ledger.jsonl", "documentation/ledger/outstanding.jsonl",
               "documentation/ledger/SUMMARY.md")),
]


def matches(path: str, patterns: tuple[str, ...]) -> bool:
    return any(fnmatchcase(path, p) for p in patterns)


def is_output(path: str, g: Generator | None = None) -> bool:
    return any(matches(path, x.outputs) and path not in x.keep for x in ([g] if g else GENERATORS))


def reads(later: Generator, earlier: Generator) -> bool:
    """Whether an output pattern of `earlier` may name an input of `later` (compared up to the first `*`)."""
    def meet(a: str, b: str) -> bool:
        a, b = a.split("*")[0], b.split("*")[0]
        return a.startswith(b) or b.startswith(a)
    return any(meet(i, o) for i in later.inputs for o in earlier.outputs
               if "*" in i or "*" in o or i == o)


def shorten(items: list[str]) -> str:
    more = f" and {len(items) - SHOWN} more" if len(items) > SHOWN else ""
    return ", ".join(items[:SHOWN]) + more


class Repo:
    def __init__(self, root: Path = ROOT):
        self.root = root

    def git(self, *args: str, ok: tuple[int, ...] = (0,)) -> subprocess.CompletedProcess:
        r = subprocess.run(["git", *args], cwd=self.root, capture_output=True, text=True, errors="replace")
        if r.returncode not in ok:
            raise RuntimeError(f"git {' '.join(args)}: {(r.stderr or r.stdout).strip()}")
        return r

    def paths(self, *args: str) -> list[str]:
        return sorted({p for p in self.git(*args).stdout.split("\0") if p})

    def rev(self, name: str) -> str | None:
        return self.git("rev-parse", "--verify", "-q", name + "^{commit}", ok=(0, 1)).stdout.strip() or None

    def merge_base(self, other: str) -> str | None:
        return self.git("merge-base", "HEAD", other, ok=(0, 1)).stdout.strip() or None

    def unmerged(self) -> list[str]:
        return self.paths("diff", "--name-only", "--diff-filter=U", "-z")

    def dirty(self) -> dict[str, str]:
        """Each file that differs from the index, with the hash of its content."""
        out = {}
        for p in self.paths("ls-files", "-m", "-d", "-o", "--exclude-standard", "-z"):
            f = self.root / p
            out[p] = hashlib.sha256(f.read_bytes()).hexdigest() if f.is_file() else "deleted"
        return out

    def changed_since(self, base: str) -> list[str]:
        return sorted({*self.paths("diff", "--name-only", "--no-renames", "-z", base),
                       *self.paths("ls-files", "-o", "--exclude-standard", "-z")})

    def base(self) -> str:
        """The commit input changes are counted from."""
        other = self.rev("MERGE_HEAD") or self.rev("origin/main")
        return (other and self.merge_base(other)) or "HEAD"


def input_problems(repo: Repo, writing: bool) -> list[str]:
    """Why the inputs cannot be used. Derived files are left out: they are rebuilt. `writing`: also what would be lost."""
    out = [f"{p}: unmerged; settle the conflict and git add it" for p in repo.unmerged() if not is_output(p)]
    marked = repo.git("grep", "-lzE", "^(<<<<<<< |>>>>>>> )", ok=(0, 1)).stdout.split("\0")
    out += [f"{p}: holds a conflict marker" for p in marked if p and not is_output(p)]
    if out:
        return sorted(set(out))
    files = [p for p in repo.paths("ls-files", "-z", "-c", "-o", "--exclude-standard", "--", "*.json", "*.jsonl")
             if not is_output(p) and (repo.root / p).is_file()]
    if files:
        r = subprocess.run([sys.executable, "scripts/check_json.py", *files], cwd=repo.root, capture_output=True, text=True)
        if r.returncode:
            return (r.stdout + r.stderr).strip().splitlines()
    try:
        return findings_store.input_problems(repo.root, writing) + lint_store.input_problems(repo.root, writing)
    except findings_store.StoreError as e:
        return str(e).splitlines()


class Done(NamedTuple):
    generator: Generator
    code: int
    secs: float
    output: str


def execute(repo: Repo, check: bool) -> list[Done]:
    """Runs every generator, each after the earlier ones it reads from; one after a failed one is not run."""
    waiting, running, done = list(GENERATORS), {}, {}
    try:
        while waiting or running:
            for g in list(waiting):
                before = [e for e in GENERATORS[:GENERATORS.index(g)] if reads(g, e)]
                failed = [e.name for e in before if e.name in done and done[e.name].code]
                if failed and not check:
                    done[g.name] = Done(g, 1, 0.0, f"not run: it reads the output of {', '.join(failed)}")
                    waiting.remove(g)
                elif len(running) < AT_ONCE and (check or all(e.name in done for e in before)):
                    log = tempfile.TemporaryFile("w+", encoding="utf8", errors="replace")
                    cmd = (g.check if check else g.write).split()
                    proc = subprocess.Popen([sys.executable, *cmd[1:]], cwd=repo.root, stdout=log, stderr=subprocess.STDOUT)
                    running[g.name] = (g, proc, log, time.monotonic())
                    waiting.remove(g)
            for name, (g, proc, log, start) in list(running.items()):
                if proc.poll() is not None:
                    log.seek(0)
                    done[name] = Done(g, proc.returncode, time.monotonic() - start, log.read().strip())
                    log.close()
                    del running[name]
            time.sleep(0.05)
    finally:
        for _, proc, _, _ in running.values():
            proc.kill()
            proc.wait()
    return [done[g.name] for g in GENERATORS]


def print_failure(d: Done) -> None:
    lines = d.output.splitlines()
    print(f"FAIL  {d.generator.name}")
    for line in lines[:20]:
        print(f"      {line}")
    if len(lines) > 20:
        print(f"      … {len(lines) - 20} more lines: {d.generator.write}")


def refuse(problems: list[str]) -> int:
    print("the inputs are not usable; no derived file was written:")
    for p in problems[:20]:
        print(f"  {p}")
    if len(problems) > 20:
        print(f"  … {len(problems) - 20} more")
    return 1


def check(repo: Repo) -> int:
    problems = input_problems(repo, writing=False)
    if problems:
        return refuse(problems)
    results = execute(repo, check=True)
    for d in results:
        if d.code:
            print_failure(d)
    failed = [d.generator.name for d in results if d.code]
    print(f"not current or not valid: {', '.join(failed)}; rebuild with python3 scripts/integrate.py" if failed
          else f"derived files are current ({len(results)} generators)")
    return 1 if failed else 0


def regenerate(repo: Repo, base: str | None = None) -> tuple[int, list[str]]:
    """(exit status, the files this run changed)."""
    problems = input_problems(repo, writing=True)
    if problems:
        return refuse(problems), []
    base = base or repo.base()
    before = repo.dirty()
    results = execute(repo, check=False)
    after = repo.dirty()
    changed = sorted(p for p in {*before, *after} if before.get(p) != after.get(p))
    inputs = repo.changed_since(base)
    for d in results:
        if d.code:
            print_failure(d)
            continue
        mine = [p for p in changed if is_output(p, d.generator)]
        print(f"ok    {d.generator.name:14} {d.secs:5.1f}s  " + (f"rewrote {shorten(mine)}" if mine else "current"))
        if mine:
            why = [p for p in inputs if matches(p, d.generator.inputs) and not is_output(p, d.generator)]
            print("      from " + (shorten(why) if why else
                                  f"no input changed since {base[:10]}: the file was already stale or was edited by hand"))
    stray = [p for p in changed if not is_output(p)]
    if stray:
        print(f"FAIL  files outside the declared outputs changed during the run: {shorten(stray)}")
    if stray or any(d.code for d in results):
        return 1, changed
    print(f"{len(changed)} derived file(s) rewritten" + ("; review and commit them, then verify" if changed else ""))
    return 0, changed


def added_lines(base: str, side: str) -> list[str] | None:
    """The session lines `side` added to the progress log, wherever they are; None when it changed anything else."""
    left, added = base.splitlines(keepends=True), []
    for line in side.splitlines(keepends=True):
        if left and line == left[0]:
            left.pop(0)
        elif re.fullmatch(r"- \d{4}-\d\d-\d\d · [A-Z]+-\d+ · [^\n]+\n", line):
            added.append(line)
        else:
            return None
    return None if left else added


def combined_log(base: str, branch: str, main: str) -> str | None:
    """main's docs/progress.md with the session lines the branch added on top of the list; None when a side did anything
    but add session lines."""
    new, landed = added_lines(base, branch), added_lines(base, main)
    first = re.search(r"(?m)^- ", main)
    if new is None or landed is None or not first:
        return None
    return main[:first.start()] + "".join(line for line in new if line not in landed) + main[first.start():]


def settle_log(repo: Repo) -> bool:
    sides = [repo.git("show", f":{n}:{PROGRESS}", ok=(0, 128)) for n in (1, 2, 3)]
    if any(s.returncode for s in sides):
        return False
    base, ours, theirs = (s.stdout for s in sides)
    main = repo.rev("origin/main")
    if not main or repo.git("merge-base", "--is-ancestor", "MERGE_HEAD", main, ok=(0, 1)).returncode:
        ours, theirs = theirs, ours       # the merge queue: HEAD is main or a candidate ahead, the PR is merged into it
    text = combined_log(base, ours, theirs)
    if text is None:
        return False
    (repo.root / PROGRESS).write_text(text, encoding="utf8")
    repo.git("add", "--", PROGRESS)
    print(f"{PROGRESS}: kept the lines both sides added")
    return True


def settle_translations(repo: Repo, conflicts: list[str]) -> list[str]:
    """Website translations both sides renewed: keeps the side made from more of the merged finding's English (on a tie
    the merged branch's). Text made from other English counts as stale on the page, so neither side can mislead. A
    finding that is itself in conflict is left with its translation."""
    spec = importlib.util.spec_from_file_location("site_translations", ROOT / "scripts/site/translations.py")
    tr = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(tr)
    settled = []
    for p in (c for c in conflicts if fnmatchcase(c, TRANSLATIONS)):
        try:
            finding = json.loads((repo.root / "findings/records" / Path(p).name).read_text(encoding="utf8"))
            sides = [(s.stdout, json.loads(s.stdout)) for s in (repo.git("show", f":{n}:{p}", ok=(0, 128)) for n in (3, 2))
                     if not s.returncode]
        except (OSError, ValueError):
            continue
        if sides:
            (repo.root / p).write_text(max(sides, key=lambda side: len(tr.current(finding, side[1])))[0], encoding="utf8")
            repo.git("add", "--", p)
            settled.append(p)
    return settled


def merge(repo: Repo, ref: str) -> int:
    if repo.rev("MERGE_HEAD"):
        print("a merge is already open: settle its conflicts, git add them and run python3 scripts/integrate.py")
        return 1
    if repo.git("status", "--porcelain").stdout.strip():
        print("the working tree is not clean: commit your work first, then merge")
        return 1
    if not repo.rev(ref):
        print(f"{ref} is not a commit here (git fetch first?)")
        return 1
    head, other, base = repo.rev("HEAD"), repo.rev(ref), repo.merge_base(ref)
    unbuilt = [p for c in (head, other) for store in (findings_store, lint_store)
               for p in store.merge_side_problems(repo.root, c)]
    if unbuilt:
        print("not merged:\n" + "\n".join(unbuilt))
        return 1
    r = repo.git("merge", "--no-commit", ref, ok=(0, 1, 2, 128))
    conflicts = repo.unmerged()
    if r.returncode and not conflicts:
        print(f"git merge failed: {(r.stderr or r.stdout).strip()}")
        return 1
    if PROGRESS in conflicts and settle_log(repo):
        conflicts.remove(PROGRESS)
    if translated := settle_translations(repo, conflicts):
        print(f"translations both sides renewed, the one that fits the finding kept: {shorten(translated)}")
        conflicts = repo.unmerged()
    derived = [p for p in conflicts if is_output(p)]
    for p in derived:   # either side will do: the file is rebuilt below
        if repo.git("ls-files", "-u", "--", p).stdout.count(" 3\t"):
            repo.git("checkout", "--theirs", "--", p)
            repo.git("add", "--", p)
        else:
            repo.git("rm", "-q", "-f", "--", p)
    if derived:
        print(f"conflicts in derived files, settled by rebuilding: {shorten(derived)}")
    if repo.rev("MERGE_HEAD"):
        try:
            taken, _ = findings_store.settle_merge(repo.root, head, other, base)
            linted = lint_store.settle_merge(repo.root, head, other, base)
        except findings_store.StoreError as e:
            print(f"the findings or lint entries of the two sides cannot be merged (the merge is open; git merge --abort):\n{e}")
            return 1
        if taken:
            print(f"findings changed before MH-958 taken over: {shorten(taken)}")
        if linted:
            print(f"lint entries from before MH-1035 taken over: {shorten(linted)}")
        conflicts = repo.unmerged()
    canonical = [p for p in conflicts if not is_output(p)]
    if canonical:
        print("conflicts in canonical files, left for you (the merge is open):")
        print("\n".join(f"  {p}" for p in canonical))
        print("read both sides, settle and git add each, run python3 scripts/integrate.py, git add its output, git commit; "
              "or git merge --abort")
        return 1
    code, changed = regenerate(repo, base)
    if code:
        print("not committed: fix the inputs, git add them, run python3 scripts/integrate.py, git add its output, git commit; "
              "or git merge --abort")
        return code
    if not repo.rev("MERGE_HEAD"):   # already up to date, or fast-forwarded
        print(f"nothing to commit for the merge of {ref}" + (": the rewritten files are yours to commit" if changed else ""))
        return 0
    if changed:
        repo.git("add", "-A", "--", *changed)
    repo.git("commit", "--no-edit", "-q")
    print(f"merged {ref}; verify with python3 scripts/check_all.py --changed, then push through the preflight")
    return 0


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    mode = ap.add_mutually_exclusive_group()
    mode.add_argument("--check", action="store_true", help="fail if a derived file is not current; write nothing")
    mode.add_argument("--merge", metavar="REF", help="merge REF and rebuild the derived files")
    mode.add_argument("--list", action="store_true", help="print the generators")
    args = ap.parse_args(argv)
    if args.list:
        for g in GENERATORS:
            print(f"{g.name}: {g.write}\n  reads  {', '.join(g.inputs)}\n  writes {', '.join(g.outputs)}"
                  + (f"\n  never  {', '.join(g.keep)}" if g.keep else ""))
        return 0
    repo = Repo()
    if args.check:
        return check(repo)
    if os.environ.get("GITHUB_ACTIONS") == "true":
        print("refused in CI: rewriting would hide a stale file; use --check")
        return 2
    return merge(repo, args.merge) if args.merge else regenerate(repo)[0]


if __name__ == "__main__":
    sys.exit(main())
