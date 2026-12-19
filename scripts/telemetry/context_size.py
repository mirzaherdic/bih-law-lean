#!/usr/bin/env python3
"""Instruction context a session must load, per issue type, before and after MH-637.

"Mandatory" is what the deliver skill makes every session of a type read before it works:

- after: CLAUDE.md, the skill, `docs/method.md` (core), the agent guidance, the roadmap's queue section (step 4;
  planned stages also its "Phases"), and the modules the skill's step 2 table lists **before the first ';'** of the
  type's row; the modules after it are conditional ("before writing a schedule", "for a defect kind") and are
  counted apart. Documents the issue did not change (`corpus/README.md`, `documentation/bulk/README.md`, …) are
  task material in both layouts and are not counted.
- before (`--before REV`, default the last commit before MH-637): CLAUDE.md, the skill, and the whole of
  `docs/method.md`, `docs/roadmap.md` and the agent guidance ("Read all three before you start"), for every type.

Tokens are estimated as characters / 2.4: the runner logs show the context growing by 21.7k-24.8k tokens when a
session read 55.7k characters of docs/method.md (nine sessions; the growth also holds that turn's own output), so
markdown with Bosnian quotes and code spans runs at about 2.3-2.6 characters per token. The usual 4 characters per
token would understate it. Both are printed.

  python3 scripts/telemetry/context_size.py [--before REV] [--markdown]
"""
import argparse
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent
SKILL = ".claude/skills/deliver-issue/SKILL.md"
CHARS_PER_TOKEN = 2.4
BEFORE_REV = "e956a661"   # origin/main when MH-637 started (2026-12-19)
BEFORE_FILES = ["CLAUDE.md", SKILL, "docs/method.md", "docs/roadmap.md", "documentation/agent-guidance/README.md"]
PLANNED = {"Sources / ingest", "Extract norms", "Find candidates", "Certify", "Cross-check: BIH-…",
           "Maintenance"}


def git_show(rev: str, path: str) -> str:
    return subprocess.run(["git", "show", f"{rev}:{path}"], cwd=ROOT, capture_output=True, text=True,
                          check=True).stdout


def section(text: str, start: str, stop: str | None) -> str:
    """Lines from the heading `start` up to (not including) the heading `stop`, as the skill's sed reads them."""
    i = text.index(start)
    j = text.index(stop, i) if stop else len(text)
    return text[i:j]


def routing(skill: str) -> dict[str, tuple[list[str], list[str]]]:
    """Issue type -> (mandatory method modules, conditional method modules) from the skill's step 2 table."""
    rows = {}
    for line in section(skill, "## 2. Do the work", "## 3. Check").splitlines():
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        if len(cells) != 2 or cells[0] in ("Type", "---") or not line.startswith("|"):
            continue
        name = re.sub(r"\s*\(.*", "", cells[0]).strip()
        first, _, rest = cells[1].partition(";")
        mods = lambda part: [f"docs/method/{m}" for m in re.findall(r"`([a-z-]+\.md)`", part)
                             if (ROOT / "docs/method" / m).exists()]
        whole = ["docs/roadmap.md"] if "`docs/roadmap.md`" in first else []
        rows[name] = (whole + mods(first), mods(rest))
    return rows


def measure(before_rev: str):
    before = sum(len(git_show(before_rev, f)) for f in BEFORE_FILES)
    roadmap = (ROOT / "docs/roadmap.md").read_text(encoding="utf8")
    queue = section(roadmap, "## Keeping the queue alive", None)
    phases = section(roadmap, "## Phases", "## Keeping the queue alive")
    skill = (ROOT / SKILL).read_text(encoding="utf8")
    core_files = ["CLAUDE.md", SKILL, "docs/method.md", "documentation/agent-guidance/README.md"]
    core = sum(len((ROOT / f).read_text(encoding="utf8")) for f in core_files) + len(queue)
    out = []
    for kind, (mandatory, conditional) in routing(skill).items():
        extra = sum(len((ROOT / f).read_text(encoding="utf8")) for f in mandatory if f != "docs/roadmap.md")
        if "docs/roadmap.md" in mandatory:
            extra += len(roadmap) - len(queue)
        elif kind in PLANNED:
            extra += len(phases)
        cond = sum(len((ROOT / f).read_text(encoding="utf8")) for f in conditional)
        out.append((kind, before, core + extra, cond, [Path(m).name for m in mandatory]))
    return before, core, out


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--before", default=BEFORE_REV)
    ap.add_argument("--markdown", action="store_true")
    args = ap.parse_args(argv)
    before, core, rows = measure(args.before)
    tok = lambda c: f"{c / CHARS_PER_TOKEN / 1000:.1f}k"
    tok4 = lambda c: f"{c / 4 / 1000:.1f}k"
    if args.markdown:
        print("| Issue type | Before: chars (tokens) | After: mandatory chars (tokens) | Saved | Conditional modules: chars |")
        print("|---|---|---|---|---|")
        for kind, b, a, c, _ in rows:
            print(f"| {kind} | {b:,} ({tok(b)}) | {a:,} ({tok(a)}) | {100 * (1 - a / b):.0f}% | {c:,} |")
        print(f"\nShared core after (CLAUDE.md, skill, method core, guidance, queue section): {core:,} chars, "
              f"{tok(core)} tokens at {CHARS_PER_TOKEN} chars/token ({tok4(core)} at 4).")
    else:
        print(f"before ({args.before}): {before:,} chars ≈ {tok(before)} tokens ({tok4(before)} at 4 chars/token), every type")
        print(f"shared core after: {core:,} chars ≈ {tok(core)} tokens ({tok4(core)} at 4)")
        for kind, b, a, c, mods in rows:
            print(f"{kind:38} {a:>7,} chars ≈ {tok(a):>6}  saved {100 * (1 - a / b):3.0f}%  "
                  f"(+{c:,} conditional)  {', '.join(mods)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
