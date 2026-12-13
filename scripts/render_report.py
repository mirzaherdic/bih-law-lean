#!/usr/bin/env python3
"""Renders FINDINGS.md from findings/findings.json. `--check` fails if FINDINGS.md is stale."""
import json
import sys
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
NAMES = {"state": "BiH (state)", "fbih": "Federation of BiH", "rs": "Republika Srpska", "brcko": "Brčko District"}
ORDER = {"high": 0, "medium": 1, "low": 2}


def where(j: str) -> str:
    return NAMES.get(j, j.replace("canton:", "Canton ") if j.startswith("canton:") else j)


def render(findings: list[dict]) -> str:
    out = ["# Findings: contradictions in Bosnia and Herzegovina legislation", "",
           "Generated from `findings/findings.json` by `scripts/render_report.py`. Do not edit by hand.", "",
           "**Certified** means a Lean theorem proves the conflict between the formal versions of the cited articles. "
           "It is not legal advice: check each citation and quote against the official gazette.", ""]
    status = Counter(f["status"] for f in findings)
    out += [f"Certified: **{status['certified']}** · Candidates: **{status['candidate']}** · Rejected: **{status['rejected']}**", ""]
    coverage = ROOT / "corpus" / "INDEX.md"
    if coverage.exists():
        out += ["Corpus coverage: see [corpus/INDEX.md](corpus/INDEX.md).", ""]
    for state, title in (("certified", "Certified conflicts"), ("candidate", "Candidates (not yet proven)")):
        items = sorted((f for f in findings if f["status"] == state), key=lambda f: (ORDER.get(f["severity"], 3), f["id"]))
        out += [f"## {title}", ""]
        if not items:
            out += ["None yet.", ""]
        for f in items:
            out += [f"### {f['id']} · {f['title']}", "",
                    f"Severity: {f['severity']} · Kind: {f['kind'].replace('_', ' ')} · Scope: {f['scope'].replace('_', ' ')}"
                    + (f" · Lean: `{f['lean']['theorem']}`" if state == "certified" else ""), "",
                    f["explanation"], ""]
            for n in f["norms"]:
                out += [f"- **{where(n['jurisdiction'])}**, {n['act']}, {n['article']} ({n['gazette']}) [source]({n['url']})",
                        f"  > {n['quote']}"]
            out += [""]
    rejected = [f for f in findings if f["status"] == "rejected"]
    if rejected:
        out += ["## Rejected candidates", ""] + [f"- {f['id']} {f['title']}: {f['rejected_reason']}" for f in rejected] + [""]
    return "\n".join(out)


def main() -> int:
    text = render(json.loads((ROOT / "findings/findings.json").read_text(encoding="utf8")))
    target = ROOT / "FINDINGS.md"
    if "--check" in sys.argv:
        if not target.exists() or target.read_text(encoding="utf8") != text:
            print("FINDINGS.md is stale: run python3 scripts/render_report.py")
            return 1
        return 0
    target.write_text(text, encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
