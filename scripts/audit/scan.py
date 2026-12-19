#!/usr/bin/env python3
"""Source scan of the project's Lean modules for proof shortcuts and trust bypasses (MH-344).

`code(text)` blanks comments (nested `/- -/`, doc comments, `--`), string and char literals and
`«quoted»` names, keeping every newline, so a word in prose or in a quote is never reported.
`scan(text, path)` then lists each forbidden token with its line:

- `sorry`, `admit`, `sorryAx`: a proof left open;
- `native_decide`, `native` (as in `decide +native`), `ofReduceBool`, `ofReduceNat`, `trustCompiler`:
  a proof that trusts the compiler instead of the kernel;
- `axiom`: a new axiom (an unchecked assumption every theorem could use);
- `unsafe`, `implemented_by`, `extern`: code substituted for a definition;
- `#eval`, `run_cmd`, `run_elab`, `run_meta`, `elab`, `elab_rules`, `macro`, `macro_rules`, `syntax`,
  `initialize`, `builtin_initialize`: metaprograms that run while the module is built and could add
  declarations or change options unseen;
- `#exit`: drops the rest of the module, theorems included, without an error;
- `set_option debug.…` (`debug.skipKernelTC` turns the kernel check off) and `set_option
  allowUnsafeReducibility`;
- `opaque` outside `OPAQUE_FILES`: an opaque constant is no assumption (nothing about it can be proved),
  but each one is a deliberate choice, like `OpenTerm.Holds` (`docs/method/formalizing.md`, "Open terms").

The Lean environment audit (`run.py`) checks the built declarations themselves; this scan catches the
same shortcuts in the text, with a line number, and before anything is built.
"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]

FORBIDDEN = {
    "sorry": "a proof left open",
    "admit": "a proof left open",
    "sorryAx": "a proof left open",
    "native_decide": "trusts the compiler, not the kernel",
    "native": "trusts the compiler, not the kernel (decide +native)",
    "ofReduceBool": "trusts the compiler, not the kernel",
    "ofReduceNat": "trusts the compiler, not the kernel",
    "trustCompiler": "trusts the compiler, not the kernel",
    "axiom": "declares an axiom",
    "unsafe": "unsafe code",
    "implemented_by": "substitutes code for a definition",
    "extern": "substitutes code for a definition",
    "#eval": "runs a metaprogram while building",
    "run_cmd": "runs a metaprogram while building",
    "run_elab": "runs a metaprogram while building",
    "run_meta": "runs a metaprogram while building",
    "elab": "defines a metaprogram",
    "elab_rules": "defines a metaprogram",
    "macro": "defines a macro",
    "macro_rules": "defines a macro",
    "syntax": "defines syntax",
    "initialize": "runs code at import",
    "builtin_initialize": "runs code at import",
    "#exit": "drops the rest of the module",
}
# files allowed to declare `opaque` constants (each one listed in run.py's ALLOWED_OPAQUE)
OPAQUE_FILES = {"BihLaw/Defeasible.lean"}

TOKEN = re.compile(r"#?[A-Za-z_][A-Za-z0-9_!?']*")
OPTION = re.compile(r"\bset_option\s+((?:debug|allowUnsafeReducibility)[A-Za-z0-9_.]*)")
CHAR = re.compile(r"'(?:\\(?:u\{[0-9a-fA-F]+\}|x[0-9a-fA-F]{2}|.)|[^'\\\n])'")
RAW = re.compile(r'r(#*)"')


def _blank(s: str) -> str:
    return re.sub(r"[^\n]", " ", s)


def code(text: str) -> str:
    """The text with comments, strings, chars and «names» replaced by spaces (newlines kept)."""
    out: list[str] = []
    i, n = 0, len(text)
    while i < n:
        c = text[i]
        if text.startswith("/-", i):
            depth, j = 1, i + 2
            while j < n and depth:
                if text.startswith("/-", j):
                    depth, j = depth + 1, j + 2
                elif text.startswith("-/", j):
                    depth, j = depth - 1, j + 2
                else:
                    j += 1
            out.append(_blank(text[i:j]))
            i = j
        elif text.startswith("--", i):
            j = text.find("\n", i)
            j = n if j < 0 else j
            out.append(_blank(text[i:j]))
            i = j
        elif c == '"' or (c == "r" and RAW.match(text, i) and (i == 0 or not _ident(text[i - 1]))):
            if c == "r":
                hashes = RAW.match(text, i).group(1)
                end = text.find('"' + hashes, i + 2 + len(hashes))
                j = n if end < 0 else end + 1 + len(hashes)
            else:
                j = i + 1
                while j < n and text[j] != '"':
                    j += 2 if text[j] == "\\" else 1
                j = min(j + 1, n)
            out.append(_blank(text[i:j]))
            i = j
        elif c == "'" and (i == 0 or not _ident(text[i - 1])) and CHAR.match(text, i):
            j = CHAR.match(text, i).end()
            out.append(_blank(text[i:j]))
            i = j
        elif c == "«":
            j = text.find("»", i)
            j = n if j < 0 else j + 1
            out.append(_blank(text[i:j]))
            i = j
        else:
            out.append(c)
            i += 1
    return "".join(out)


def _ident(c: str) -> bool:
    return c.isalnum() or c in "_'!?."


def scan(text: str, path: str = "") -> list[tuple[int, str, str]]:
    """(line, token, why) for each forbidden token in the code of `text`; `path` relative to the repository."""
    src = code(text)
    found = []
    for m in TOKEN.finditer(src):
        word = m.group(0)  # each part of a dotted name is a token: `Lean.ofReduceBool` is found
        why = FORBIDDEN.get(word)
        if word == "opaque" and path not in OPAQUE_FILES:
            why = "declares an opaque constant (allowed only in " + ", ".join(sorted(OPAQUE_FILES)) + ")"
        if why:
            found.append((src.count("\n", 0, m.start()) + 1, word, why))
    for m in OPTION.finditer(src):
        found.append((src.count("\n", 0, m.start()) + 1, m.group(1), "turns off a check"))
    return sorted(found)


def scan_tree(root: Path = ROOT, sub: str = "BihLaw") -> list[str]:
    """One line per problem in every .lean file under `root/sub`."""
    problems = []
    for p in sorted((root / sub).rglob("*.lean")):
        rel = p.relative_to(root).as_posix()
        for line, word, why in scan(p.read_text(encoding="utf8"), rel):
            problems.append(f"{rel}:{line}: {word}: {why}")
    return problems


if __name__ == "__main__":
    paths = [Path(a) for a in sys.argv[1:]]
    problems = []
    if not paths:
        problems = scan_tree()
    for p in paths:
        rel = p.resolve().relative_to(ROOT).as_posix() if p.resolve().is_relative_to(ROOT) else str(p)
        problems += [f"{rel}:{line}: {word}: {why}" for line, word, why in scan(p.read_text(encoding="utf8"), rel)]
    print("\n".join(problems) if problems else "OK: no proof shortcut in the scanned Lean sources.")
    sys.exit(1 if problems else 0)
