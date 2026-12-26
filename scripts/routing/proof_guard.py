#!/usr/bin/env python3
"""Did a helper only fill in the proofs? (MH-2329)

  proof_guard.py FIXED.lean PROVED.lean [--compile]

FIXED.lean holds the definitions, assumptions and theorem statements, with `sorry` for each proof. PROVED.lean must be
the same text with only the `sorry`s replaced: a changed statement, assumption, definition or import is rejected, and so
is a proof that brings in a command, a comment or a shortcut. --compile also elaborates it with the toolchain pinned in
`lean-toolchain`. Exit 0: accepted. It does not replace `scripts/audit/run.py` or the cross-check.
"""
import argparse
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
HOLE = re.compile(r"[ \t]*\bsorry\b")    # with the space before it: a proof may start on the next line
# A command inside a proof ends it and could change what the next statement means.
FORBIDDEN = re.compile(
    r"\b(sorry|admit|axiom|native_decide|theorem|lemma|def|abbrev|example|instance|structure|class|inductive|opaque|unsafe|"
    r"partial|macro|macro_rules|syntax|elab|elab_rules|notation|infix[lr]?|prefix|postfix|attribute|set_option|open|namespace|"
    r"section|end|variable|universe|import|export|initialize|run_cmd|run_tac|run_meta|local|scoped|private|protected|"
    r"noncomputable|mutual|deriving|implemented_by|extern|sorryAx|ofReduceBool|ofReduceNat|unsafeCast)\b|--|/-|-/|#|@\[|\"|\+native")


LAKE = shutil.which("lake") or str(Path(os.path.expanduser("~/.elan/bin/lake")))


def problems(fixed, proved):
    parts = HOLE.split(fixed)
    if len(parts) < 2:
        return ["the fixed file has no `sorry` to fill in"]
    match = re.fullmatch("(.*?)".join(re.escape(p) for p in parts), proved, re.S)
    if not match:
        return ["the text outside the proofs changed (statement, assumption, definition or import)"]
    found = []
    for number, proof in enumerate(match.groups(), 1):
        if not proof.strip():
            found.append(f"proof {number} is empty")
        if bad := FORBIDDEN.search(proof):
            found.append(f"proof {number} contains `{bad[0]}`")
        if any(line and not line[0].isspace() for line in proof.split("\n")[1:]):
            found.append(f"proof {number} has a line that starts a new command")
    return found


def toolchain_problem(root=ROOT, run=subprocess.run):
    pinned = (root / "lean-toolchain").read_text().strip().rsplit(":v", 1)[-1]
    shown = run([LAKE, "env", "lean", "--version"], cwd=root, capture_output=True, text=True).stdout
    found = re.search(r"version (\S+?),", shown)
    return None if found and found[1] == pinned else f"Lean {found[1] if found else 'not found'}, pinned {pinned}"


def compile_problem(path, root=ROOT, run=subprocess.run):
    done = run([LAKE, "env", "lean", str(Path(path).resolve())], cwd=root, capture_output=True, text=True)
    output = done.stdout + done.stderr
    return f"does not compile:\n{output}" if done.returncode or "declaration uses 'sorry'" in output else None


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("fixed", type=Path)
    parser.add_argument("proved", type=Path)
    parser.add_argument("--compile", action="store_true")
    args = parser.parse_args(argv)
    found = problems(args.fixed.read_text(encoding="utf8"), args.proved.read_text(encoding="utf8"))
    if args.compile and not found:
        found = [p for p in [toolchain_problem()] if p] or [p for p in [compile_problem(args.proved)] if p]
    for problem in found:
        print(f"REJECTED {problem}")
    if not found:
        print("accepted: only the proofs were filled in" + ("; it compiles with the pinned toolchain" if args.compile else ""))
    return 1 if found else 0


if __name__ == "__main__":
    sys.exit(main())
