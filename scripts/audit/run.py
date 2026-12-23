#!/usr/bin/env python3
"""Proof integrity audit (MH-344). Run after `lake build`:

    python3 scripts/audit/run.py                # source scan + audit of the built environment
    python3 scripts/audit/run.py --source-only  # source scan only (no build needed)

1. `scan.py` reads every BihLaw/**/*.lean for proof shortcuts and trust bypasses (sorry, native_decide,
   axiom, unsafe, metaprograms, #exit, ...), ignoring comments and strings.
2. `Check.lean.tmpl` is run against `import BihLaw`: every declaration of the project's modules may use only
   the standard axioms `ALLOWED_AXIOMS`, declares no axiom, is unsafe or opaque only where allowed, and every
   theorem named in findings/records/ (`lean.theorem`, `lean.cross_check.theorem`) and findings/lint.json
   (`lean`) exists in the built environment as a theorem.

Exit 1 with one line per problem. The same functions check the negative-control fixtures (test_audit.py).
"""
import json
import os
import re
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import scan  # noqa: E402

ROOT = scan.ROOT
sys.path.append(str(ROOT / "scripts"))    # last: scripts/queue.py must not hide the standard module
import findings_store  # noqa: E402
TEMPLATE = Path(__file__).resolve().parent / "Check.lean.tmpl"
# Lean's three standard axioms: propositional extensionality, quotient soundness, choice. Every other axiom
# (sorryAx, Lean.ofReduceBool, Lean.ofReduceNat, anything declared with `axiom`) is an unchecked assumption.
ALLOWED_AXIOMS = ["propext", "Quot.sound", "Classical.choice"]
# opaque constants a theorem may mention; nothing about them is provable, so they assume nothing
ALLOWED_OPAQUE = ["BihLaw.OpenTerm.Holds"]
# module prefixes whose declarations are audited: the project and the vendored Lexifina code (docs/lexifina.md)
AUDITED_MODULES = ["BihLaw", "Logic", "LexifinaCompat"]
WORKDIR = ROOT / ".lake" / "audit"


def required_theorems(root: Path = ROOT) -> list[str]:
    """Theorem names the findings and the lint entries rely on."""
    names = []
    for f in findings_store.load(root):
        lean = f.get("lean") or {}
        for ref in (lean, lean.get("cross_check") or {}):
            if ref.get("theorem"):
                names.append(ref["theorem"])
    lint = root / "findings/lint.json"
    if lint.exists():
        names += [e["lean"] for e in json.loads(lint.read_text(encoding="utf8")) if e.get("lean")]
    return sorted(set(names))


def _lean_list(items: list[str], names: bool) -> str:
    if names:
        return "[" + ", ".join("`" + n for n in items) + "]"
    return "[" + ", ".join(json.dumps(s, ensure_ascii=False) for s in items) + "]"


def audit_source(text: str, required: list[str]) -> str:
    """`text` (imports first) with `import Lean` and the audit command appended."""
    lines = text.splitlines(keepends=True)
    k = 0
    while k < len(lines) and re.match(r"\s*(import\s|$)", lines[k]):
        k += 1
    check = (TEMPLATE.read_text(encoding="utf8")
             .replace("@ALLOWED@", _lean_list(ALLOWED_AXIOMS, True))
             .replace("@OPAQUE@", _lean_list(ALLOWED_OPAQUE, True))
             .replace("@MODULES@", _lean_list(AUDITED_MODULES, True))
             .replace("@REQUIRED@", _lean_list(required, False)))
    return "".join(lines[:k]) + "import Lean\n" + "".join(lines[k:]) + "\n" + check


def lean_audit(text: str, required: list[str], name: str = "Audit") -> tuple[bool, list[str], str]:
    """Elaborate `text` with the audit appended. (passed, AUDIT problems, full Lean output)."""
    WORKDIR.mkdir(parents=True, exist_ok=True)
    path = WORKDIR / f"{name}.lean"
    path.write_text(audit_source(text, required), encoding="utf8")
    env = dict(os.environ, PATH=str(Path.home() / ".elan" / "bin") + os.pathsep + os.environ.get("PATH", ""))
    proc = subprocess.run(["lake", "env", "lean", str(path)], cwd=ROOT, env=env, capture_output=True, text=True)
    out = proc.stdout + proc.stderr
    problems = re.findall(r"AUDIT: (.*)", out)
    passed = proc.returncode == 0 and not problems and "AUDIT OK" in out
    return passed, problems, out


def main(argv: list[str]) -> int:
    problems = scan.scan_tree() + scan.scan_tree(sub="vendor")
    summary = ""
    if "--source-only" not in argv:
        passed, found, out = lean_audit("import BihLaw\nimport LexifinaCompat\n", required_theorems())
        problems += found
        if not passed and not found:
            problems.append("the Lean audit did not run (run `lake build` first):\n" + out.strip())
        summary = (re.search(r"AUDIT OK: (.*)", out) or [None, ""])[1]
    for p in problems:
        print(p)
    if not problems:
        print("OK: no proof shortcut in BihLaw/ or vendor/" + (f"; {summary}." if summary else "."))
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
