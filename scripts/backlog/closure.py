#!/usr/bin/env python3
"""The state of the Tier 1 findings and searches for the closure audit (MH-239). Reads only; files nothing.

  closure.py             the open candidates that cite a core act, by how far each got, and the open searches
  closure.py --linear    also reads Linear: which of them an unfinished issue names (the rest are untracked)
  closure.py --ids       with the ids of every group

coverage.py answers whether the register's acts are ingested, extracted and named in a search record. It does not look at
what became of the findings, nor at how much of an act each technique covered: this does.
"""
import argparse
import json
import sys
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import coverage  # noqa: E402
import tier1  # noqa: E402

# Kinds that cannot be certified (docs/method/defects.md, "Proof predicates").
NO_PREDICATE = {"gap", "competence", "inverted_rule"}
GROUPS = {
    "cross_checked": "proved, cross-checked and left open on a recorded doubt",
    "proved_once": "proved once, no cross-check",
    "no_predicate": "not proved; its kind has no proof predicate",
    "unproved": "not proved; its kind can be proved",
}


def group(finding: dict, cross_checked: bool) -> str:
    """How far an open candidate got."""
    if cross_checked:
        return "cross_checked"
    if finding.get("lean"):
        return "proved_once"
    return "no_predicate" if finding["kind"] in NO_PREDICATE else "unproved"


def core_findings(guard: tier1.Guard) -> list[dict]:
    return [f for f in guard.findings.values() if guard.cited_acts(f) & guard.core]


def candidates(findings: list[dict], root: Path = coverage.ROOT) -> dict[str, list[str]]:
    out = {g: [] for g in GROUPS}
    for f in findings:
        if f["status"] == "candidate":
            module = root / f"BihLaw/Findings/Bih{f['id'][4:]}CrossCheck.lean"
            out[group(f, module.is_file())].append(f["id"])
    return out


def searches(ledger: dict, core: set[str]) -> dict[str, Counter]:
    """Per technique, how many core acts have each status."""
    out: dict[str, Counter] = {}
    for act in core:
        for technique, row in ledger[act]["techniques"].items():
            out.setdefault(technique, Counter())[row["status"]] += 1
    return out


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--linear", action="store_true")
    parser.add_argument("--ids", action="store_true")
    args = parser.parse_args()
    register = coverage.Coverage()
    guard = register.guard
    findings = core_findings(guard)
    print(f"{len(guard.core)} core acts; {len(findings)} findings cite one:",
          ", ".join(f"{n} {s}" for s, n in Counter(f["status"] for f in findings).most_common()))
    named = None
    if args.linear:
        named = {i for title in coverage.unfinished_titles() for i in tier1.finding_ids(title)}
    print("\nOpen candidates")
    for g, ids in candidates(findings).items():
        parts = {"": ids} if named is None else {"named in an unfinished issue": [i for i in ids if i in named],
                                                 "in no unfinished issue": [i for i in ids if i not in named]}
        print(f"- {GROUPS[g]}: {len(ids)}")
        for name, part in parts.items():
            if name:
                print(f"    {name}: {len(part)}")
            if args.ids and part:
                print("    " + ", ".join(part))
    print("\nSearches of the core acts, by technique")
    for technique, n in searches(register.ledger, guard.core).items():
        print(f"- {technique}: " + ", ".join(f"{k} {v}" for k, v in n.most_common()))
    return 0


if __name__ == "__main__":
    sys.exit(main())
