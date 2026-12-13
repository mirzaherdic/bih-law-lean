#!/usr/bin/env python3
"""Checks findings/findings.json and the Lean sources. Exit 1 with one line per problem.

- every finding has the fields docs/method.md requires, with allowed values;
- ids are unique (BIH-0001, BIH-0002, ...);
- a certified finding names a theorem that exists in its module, and that module is
  imported by BihLaw/Findings.lean;
- no `sorry`, `admit` or new `axiom` anywhere under BihLaw/.
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
KINDS = {"duty_conflict", "permission_conflict", "competence", "other"}
SCOPES = {"intra_act", "law_vs_bylaw", "law_vs_law", "entity_vs_state", "amendment", "cross_jurisdiction"}
STATUSES = {"certified", "candidate", "rejected"}
SEVERITIES = {"high", "medium", "low"}
JURISDICTIONS = re.compile(r"^(state|fbih|rs|brcko|canton:[A-Za-zČĆŽŠĐčćžšđ -]+)$")
RANKS = {"constitution", "law", "bylaw"}
NORM_FIELDS = ["jurisdiction", "rank", "act", "gazette", "article", "url", "quote"]
REQUIRED = ["id", "title", "kind", "scope", "status", "severity", "norms", "explanation", "found_in", "found_at"]


def main() -> int:
    problems: list[str] = []
    findings = json.loads((ROOT / "findings/findings.json").read_text(encoding="utf8"))
    if not isinstance(findings, list):
        print("findings/findings.json must be a JSON array")
        return 1
    imports = set(re.findall(r"^import\s+(\S+)", (ROOT / "BihLaw/Findings.lean").read_text(encoding="utf8"), re.M))
    seen: set[str] = set()
    for n, f in enumerate(findings):
        label = f.get("id", f"#{n}")
        for key in REQUIRED:
            if key not in f or f[key] in ("", None, []):
                problems.append(f"{label}: missing {key}")
        if not re.fullmatch(r"BIH-\d{4}", str(f.get("id", ""))):
            problems.append(f"{label}: id must look like BIH-0001")
        if f.get("id") in seen:
            problems.append(f"{label}: duplicate id")
        seen.add(f.get("id"))
        for key, allowed in (("kind", KINDS), ("scope", SCOPES), ("status", STATUSES), ("severity", SEVERITIES)):
            if f.get(key) not in allowed:
                problems.append(f"{label}: {key} must be one of {sorted(allowed)}")
        norms = f.get("norms") or []
        if len(norms) < 2:
            problems.append(f"{label}: a conflict needs at least two norms")
        for i, norm in enumerate(norms):
            for key in NORM_FIELDS:
                if not norm.get(key):
                    problems.append(f"{label}: norm {i + 1} is missing {key}")
            if norm.get("jurisdiction") and not JURISDICTIONS.match(norm["jurisdiction"]):
                problems.append(f"{label}: norm {i + 1} jurisdiction must be state, fbih, rs, brcko or canton:<name>")
            if norm.get("rank") and norm["rank"] not in RANKS:
                problems.append(f"{label}: norm {i + 1} rank must be one of {sorted(RANKS)}")
        if f.get("status") == "rejected" and not f.get("rejected_reason"):
            problems.append(f"{label}: a rejected finding needs rejected_reason")
        if f.get("status") == "certified":
            lean = f.get("lean") or {}
            module, theorem = lean.get("module", ""), lean.get("theorem", "")
            if not module or not theorem:
                problems.append(f"{label}: a certified finding needs lean.module and lean.theorem")
                continue
            if module not in imports:
                problems.append(f"{label}: {module} is not imported by BihLaw/Findings.lean")
            path = ROOT / (module.replace(".", "/") + ".lean")
            if not path.exists():
                problems.append(f"{label}: {path.relative_to(ROOT)} does not exist")
                continue
            short = theorem.split(".")[-1]
            if not re.search(rf"^\s*theorem\s+{re.escape(short)}\b", path.read_text(encoding="utf8"), re.M):
                problems.append(f"{label}: no theorem {short} in {path.relative_to(ROOT)}")
    for path in sorted((ROOT / "BihLaw").rglob("*.lean")):
        text = re.sub(r"/-.*?-/", "", path.read_text(encoding="utf8"), flags=re.S)
        text = re.sub(r"--.*", "", text)
        for word in ("sorry", "admit"):
            if re.search(rf"\b{word}\b", text):
                problems.append(f"{path.relative_to(ROOT)}: contains {word}")
        if re.search(r"^\s*axiom\b", text, re.M):
            problems.append(f"{path.relative_to(ROOT)}: declares an axiom")
    for line in problems:
        print(line)
    if not problems:
        print(f"OK: {len(findings)} finding(s), {sum(f.get('status') == 'certified' for f in findings)} certified.")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
