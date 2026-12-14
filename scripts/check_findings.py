#!/usr/bin/env python3
"""Checks findings/findings.json and the Lean sources. Exit 1 with one line per problem.

- every finding has the fields docs/method.md requires, with allowed values;
- ids are unique (BIH-0001, BIH-0002, ...);
- a certified finding names a theorem that exists in its module, and that module is
  imported by BihLaw/Findings.lean; so does any candidate with `lean` set (proven once);
- a certified finding has `lean.cross_check` (module, theorem, issue): a second module written
  blind (docs/method.md "Cross-check"), other than `lean.module`; only the ids in UNCHECKED may
  lack it while their cross-check issue is open;
- a finding whose Lean module uses `OpenTerm` (BihLaw/Defeasible.lean, MH-261) lists each open term in
  `open_terms` (term, article, decided_by, why): its theorem rests on a human determination;
- no `sorry`, `admit` or new `axiom` anywhere under BihLaw/;
- every findings/lint.json entry (MH-258, MH-259) has the required fields of its category, and its theorem exists in a generated module
  imported by BihLaw/Lint/Generated.lean; the generated Lean files are current (scripts/lint/gen_lean.py).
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

# MH-260: findings certified on one formalization before the cross-check rule, each with the open
# "Cross-check: …" issue that checks it. They may stay certified without lean.cross_check only while
# that issue is open: each cross-check session removes its ids, and the last one removes UNCHECKED.
UNCHECKED = {
    "BIH-0001": "MH-265", "BIH-0002": "MH-265", "BIH-0003": "MH-265", "BIH-0035": "MH-265",
    "BIH-0007": "MH-266", "BIH-0008": "MH-266", "BIH-0009": "MH-266", "BIH-0036": "MH-266",
    "BIH-0011": "MH-267", "BIH-0012": "MH-267", "BIH-0022": "MH-267", "BIH-0029": "MH-267",
}


def check_theorem(label: str, what: str, ref: dict, imports: set[str], problems: list[str]) -> None:
    """`ref` names a module imported by BihLaw/Findings.lean and a theorem declared in it."""
    module, theorem = ref.get("module", ""), ref.get("theorem", "")
    if not module or not theorem:
        problems.append(f"{label}: {what} needs module and theorem")
        return
    if not theorem.startswith(module + "."):
        problems.append(f"{label}: {what}.theorem must be in {module}")
    if module not in imports:
        problems.append(f"{label}: {module} is not imported by BihLaw/Findings.lean")
    path = ROOT / (module.replace(".", "/") + ".lean")
    if not path.exists():
        problems.append(f"{label}: {path.relative_to(ROOT)} does not exist")
        return
    short = theorem.split(".")[-1]
    if not re.search(rf"^\s*theorem\s+{re.escape(short)}\b", path.read_text(encoding="utf8"), re.M):
        problems.append(f"{label}: no theorem {short} in {path.relative_to(ROOT)}")


OPEN_TERM_FIELDS = ["term", "article", "decided_by", "why"]


def check_open_terms(label: str, f: dict, problems: list[str]) -> None:
    """A theorem that takes an `OpenTerm` determination as a hypothesis is not purely formal: the finding says so."""
    terms = f.get("open_terms")
    if terms is not None:
        if not isinstance(terms, list) or not terms:
            problems.append(f"{label}: open_terms must be a non-empty list (or absent)")
            terms = []
        for i, o in enumerate(terms):
            for key in OPEN_TERM_FIELDS:
                if not isinstance(o, dict) or not o.get(key):
                    problems.append(f"{label}: open term {i + 1} is missing {key}")
    lean = f.get("lean") or {}
    modules = [lean.get("module", "")] + [(lean.get("cross_check") or {}).get("module", "")]
    for module in filter(None, modules):
        path = ROOT / (module.replace(".", "/") + ".lean")
        if not path.exists():
            continue
        code = re.sub(r"--.*", "", re.sub(r"/-.*?-/", "", path.read_text(encoding="utf8"), flags=re.S))
        if re.search(r"\bOpenTerm\b", code) and not terms:
            problems.append(f"{label}: {module} uses OpenTerm, so the finding needs open_terms (docs/method.md)")


LINT_REQUIRED = ["id", "category", "act", "article", "quote", "target", "evidence", "certainty", "lean", "found_in"]
# fields each category needs besides LINT_REQUIRED (MH-258 references, MH-259 text checks)
LINT_CATEGORIES = {"broken_internal_ref": ["target_act", "target_article"],
                   "ref_to_deleted": ["target_act", "target_article"],
                   "broken_external_ref": ["target_act", "target_article"],
                   "impossible_date": ["date"],
                   "expired_at_publication": ["deadline", "published"],
                   "repeated_word": ["word", "paragraph", "offset"]}


def check_lint(problems: list[str]) -> int:
    path = ROOT / "findings/lint.json"
    if not path.exists():
        return 0
    entries = json.loads(path.read_text(encoding="utf8"))
    index = ROOT / "BihLaw/Lint/Generated.lean"
    imports = set(re.findall(r"^import\s+(\S+)", index.read_text(encoding="utf8"), re.M)) if index.exists() else set()
    seen: set[str] = set()
    for n, e in enumerate(entries):
        label = e.get("id", f"lint #{n}")
        for key in LINT_REQUIRED + LINT_CATEGORIES.get(e.get("category"), []):
            if e.get(key) in ("", None):
                problems.append(f"{label}: missing {key}")
        if not re.fullmatch(r"LINT-\d{5}", str(e.get("id", ""))):
            problems.append(f"{label}: id must look like LINT-00001")
        if e.get("id") in seen:
            problems.append(f"{label}: duplicate id")
        seen.add(e.get("id"))
        if e.get("category") not in LINT_CATEGORIES:
            problems.append(f"{label}: category must be one of {sorted(LINT_CATEGORIES)}")
        if e.get("certainty") not in ("certain", "probable"):
            problems.append(f"{label}: certainty must be certain or probable")
        if not (ROOT / "corpus" / str(e.get("act")) / "articles.jsonl").exists():
            problems.append(f"{label}: corpus/{e.get('act')}/articles.jsonl does not exist")
        else:
            text = " ".join(" ".join(json.loads(line)["paragraphs"]) for line in
                            (ROOT / "corpus" / e["act"] / "articles.jsonl").read_text(encoding="utf8").splitlines()
                            if line.strip() and json.loads(line)["article"] == e.get("article"))
            if not text:
                problems.append(f"{label}: no {e.get('article')} in corpus/{e['act']}")
            elif str(e.get("quote")) not in text:
                problems.append(f"{label}: quote is not verbatim in {e['act']} {e.get('article')}")
        lean = str(e.get("lean", ""))
        module, short = lean.rsplit(".", 1) if "." in lean else ("", lean)
        if module not in imports:
            problems.append(f"{label}: {module or '(no module)'} is not imported by BihLaw/Lint/Generated.lean")
            continue
        mpath = ROOT / (module.replace(".", "/") + ".lean")
        if not mpath.exists() or not re.search(rf"^theorem\s+{re.escape(short)}\b", mpath.read_text(encoding="utf8"), re.M):
            problems.append(f"{label}: no theorem {short} in {mpath.relative_to(ROOT)}")
    sys.path.insert(0, str(ROOT / "scripts" / "lint"))
    import gen_lean
    rendered = gen_lean.render()
    for p, text in rendered.items():
        if not p.exists() or p.read_text(encoding="utf8") != text:
            problems.append(f"{p.relative_to(ROOT)} is stale: run python3 scripts/lint/gen_lean.py")
    for p in sorted(gen_lean.OUT.rglob("*.lean")) if gen_lean.OUT.exists() else []:
        if p not in rendered:
            problems.append(f"{p.relative_to(ROOT)} is not generated from findings/lint.json: run python3 scripts/lint/gen_lean.py")
    return len(entries)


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
        lean = f.get("lean") or {}
        if f.get("status") == "certified" and not lean:
            problems.append(f"{label}: a certified finding needs lean.module and lean.theorem")
        if lean:
            check_theorem(label, "lean", lean, imports, problems)
        check_open_terms(label, f, problems)
        cross = lean.get("cross_check") or {}
        if cross:
            check_theorem(label, "lean.cross_check", cross, imports, problems)
            if cross.get("module") == lean.get("module"):
                problems.append(f"{label}: lean.cross_check must be a second module, not lean.module")
            elif not str(cross.get("module", "")).endswith("CrossCheck"):
                problems.append(f"{label}: lean.cross_check.module must be BihLaw.Findings.<Id>CrossCheck")
            if not re.fullmatch(r"MH-\d+", str(cross.get("issue", ""))):
                problems.append(f"{label}: lean.cross_check.issue must name the cross-check issue (MH-123)")
            if f.get("id") in UNCHECKED:
                problems.append(f"{label}: cross-checked, remove it from UNCHECKED in scripts/check_findings.py")
        elif f.get("id") in UNCHECKED and f.get("status") != "certified":
            problems.append(f"{label}: no longer certified, remove it from UNCHECKED in scripts/check_findings.py")
        elif f.get("status") == "certified" and f.get("id") not in UNCHECKED:
            problems.append(f"{label}: a certified finding needs lean.cross_check (docs/method.md \"Cross-check\"); "
                            "leave it a candidate with lean set until a second session cross-checks it")
    lint_count = check_lint(problems)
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
        certified = [f for f in findings if f.get("status") == "certified"]
        crossed = sum(bool((f.get("lean") or {}).get("cross_check")) for f in certified)
        print(f"OK: {len(findings)} finding(s), {len(certified)} certified ({crossed} cross-checked, "
              f"{len(certified) - crossed} awaiting their cross-check issue); "
              f"{lint_count} mechanical error(s), each with a Lean theorem.")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
