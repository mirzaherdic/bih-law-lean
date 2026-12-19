#!/usr/bin/env python3
"""Renders FINDINGS.md from findings/findings.json. `--check` fails if FINDINGS.md is stale."""
import json
import sys
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))
from check_findings import PROOF_PREDICATE  # noqa: E402  kinds that can be proved and certified
NAMES = {"state": "BiH (state)", "fbih": "Federation of BiH", "rs": "Republika Srpska", "brcko": "Brčko District"}
ORDER = {"high": 0, "medium": 1, "low": 2}
# how each field of a defect kind's `defect` (scripts/check_findings.py DEFECT_KINDS) is printed, in this order
DEFECT_LABELS = {
    "gap": [("domain", "Intended domain"), ("domain_norm", "declared in"), ("situation", "Situation with no applicable outcome"),
            ("searched", "Provisions read"), ("not_discretion", "Why not silence or a discretion")],
    "dead_rule": [("condition", "Condition no situation meets"), ("rule_norm", "in"), ("why_unsatisfiable", "Why")],
    "impossible_duty": [("duty_norm", "Duty"), ("situation", "Situation in its scope"), ("why_impossible", "Why it cannot be met")],
    "definition_defect": [("term", "Term"), ("definition_norms", "defined in"), ("failure", "Failure"), ("why", "Why"),
                          ("reading", "Reading it rests on")],
    "inverted_rule": [("purpose", "Stated purpose"), ("purpose_norm", "in"), ("rule_norm", "Rule"),
                      ("situation", "Situation"), ("why_inverted", "Why it works against the purpose")],
}


def where(j: str) -> str:
    return NAMES.get(j, j.replace("canton:", "Canton ") if j.startswith("canton:") else j)


def norm_ref(f: dict, i: int) -> str:
    n = f["norms"][i - 1]
    return f"{n['act']}, {n['article']}"


def defect_lines(f: dict) -> list[str]:
    """The claim of a defect kind (docs/method/defects.md "Defects other than conflicts"), field by field."""
    defect = f.get("defect")
    if not defect or f["kind"] not in DEFECT_LABELS:
        return []
    out = []
    for key, label in DEFECT_LABELS[f["kind"]]:
        v = defect[key]
        if key.endswith("_norm"):
            v = norm_ref(f, v)
        elif key.endswith("_norms"):
            v = "; ".join(norm_ref(f, i) for i in v)
        elif isinstance(v, list):
            v = "; ".join(v)
        out.append(f"- {label}: {v}")
    return out + [""]


def lean_line(f: dict) -> str:
    if f["kind"] not in PROOF_PREDICATE and f["kind"] in DEFECT_LABELS and f["status"] != "rejected":
        return " · No Lean proof predicate for this kind yet: candidate only"
    lean = f.get("lean") or {}
    if not lean or f["status"] == "rejected":
        return ""
    cross = lean.get("cross_check")
    if cross:
        return f" · Lean: `{lean['theorem']}`, cross-checked by `{cross['theorem']}` ({cross['issue']})"
    if f["status"] == "certified":
        return f" · Lean: `{lean['theorem']}` (one formalization; cross-check pending)"
    second = "BihLaw.Findings." + f["id"].replace("BIH-", "Bih") + "CrossCheck"
    if (Path(__file__).resolve().parent.parent / (second.replace(".", "/") + ".lean")).exists():
        what = "a genuine conflict" if f["kind"] not in DEFECT_LABELS else f"a {f['kind'].replace('_', ' ')}"
        return (f" · Proven once: `{lean['theorem']}`; the cross-check (`{second}`) did not confirm it as "
                f"{what}, see the explanation")
    return f" · Proven once: `{lean['theorem']}`, awaiting its cross-check"


def render(findings: list[dict]) -> str:
    out = ["# Findings: contradictions in Bosnia and Herzegovina legislation", "",
           "Generated from `findings/findings.json` by `scripts/render_report.py`. Do not edit by hand.", "",
           "**Certified** means a Lean theorem proves the conflict (or the defect) on the formal versions of the cited "
           "articles. "
           "**Cross-checked** means a second formalization, written in a separate session without seeing the first, "
           "proves it too (`docs/method/cross-check.md`, \"Cross-check\"); every certified finding is cross-checked. "
           "It is not legal advice: check each citation and quote against the official gazette.", "",
           "Each finding has four separate axes: its **kind** (a conflict between norms, or another defect: a gap, a dead "
           "rule, an impossible duty, a definition defect, an inverted rule); its **proof status** (candidate, proven "
           "once, certified, rejected; conflicts, dead rules, impossible duties and definition defects can be certified so far); the **interpretation** it rests on (open "
           "terms a body decides, listed with the finding); and **human legal review**, shown only where a lawyer has "
           "reviewed the finding. Certified does not mean reviewed.", ""]
    status = Counter(f["status"] for f in findings)
    cross_checked = sum(f["status"] == "certified" and bool((f.get("lean") or {}).get("cross_check")) for f in findings)
    out += [f"Certified: **{status['certified']}** (cross-checked: **{cross_checked}**) · "
            f"Candidates: **{status['candidate']}** · Rejected: **{status['rejected']}**", ""]
    coverage = ROOT / "corpus" / "INDEX.md"
    if coverage.exists():
        out += ["Corpus coverage: see [corpus/INDEX.md](corpus/INDEX.md).", ""]
    for state, title in (("certified", "Certified findings"), ("candidate", "Candidates (not yet proven)")):
        items = sorted((f for f in findings if f["status"] == state), key=lambda f: (ORDER.get(f["severity"], 3), f["id"]))
        out += [f"## {title}", ""]
        if not items:
            out += ["None yet.", ""]
        for f in items:
            out += [f"### {f['id']} · {f['title']}", "",
                    f"Severity: {f['severity']} · Kind: {f['kind'].replace('_', ' ')} · Scope: {f['scope'].replace('_', ' ')}"
                    + lean_line(f), "",
                    f["explanation"], ""]
            out += defect_lines(f)
            review = f.get("legal_review")
            if review:
                out += [f"Human legal review: {review['verdict']} ({review['reviewer']}, {review['date']}): {review['note']}", ""]
            for o in f.get("open_terms") or []:
                out += [f"Rests on a human determination: '{o['term']}' ({o['article']}), decided by {o['decided_by']}: {o['why']}", ""]
            for n in f["norms"]:
                out += [f"- **{where(n['jurisdiction'])}**, {n['act']}, {n['article']} ({n['gazette']}) [source]({n['url']})",
                        f"  > {n['quote']}"]
            out += [""]
    rejected = [f for f in findings if f["status"] == "rejected"]
    if rejected:
        out += ["## Rejected candidates", ""] + [f"- {f['id']} {f['title']}: {f['rejected_reason']}" for f in rejected] + [""]
    out += render_lint()
    return "\n".join(out)


CATEGORY = {"broken_internal_ref": "broken internal reference", "ref_to_deleted": "reference to a deleted provision",
            "broken_external_ref": "broken reference to another act", "impossible_date": "impossible date",
            "expired_at_publication": "deadline past at publication", "repeated_word": "repeated word"}


def render_lint() -> list[str]:
    path = ROOT / "findings" / "lint.json"
    entries = json.loads(path.read_text(encoding="utf8")) if path.exists() else []
    out = ["## Mechanical errors", "",
           "Slips found mechanically by `scripts/lint/run.py` (`findings/lint.json`): cross-references whose target "
           "does not exist in the text, dates that do not exist, fixed deadlines already past when the act was "
           "published, and words printed twice. Each has a Lean theorem (`BihLaw/Lint/Generated/`): from the article "
           "list, paragraph counts and list items copied from `articles.jsonl`, that the target is not there; from the date read, "
           "that the day does not exist or fell before publication; from the paragraph copied, that it prints the word "
           "twice. *Probable* means the result rests on unnumbered paragraphs, our own consolidation, a reference that "
           "names no act, a date in digits, or a repetition not checked against the gazette page.", ""]
    if not entries:
        return out + ["None yet.", ""]
    total = Counter(e["category"] for e in entries)
    out += ["Total: " + " · ".join(f"{CATEGORY[k]}: **{v}**" for k, v in sorted(total.items())), ""]
    for act in sorted({e["act"] for e in entries}):
        mine = [e for e in entries if e["act"] == act]
        counts = Counter(e["category"] for e in mine)
        out += [f"### corpus/{act}", "", " · ".join(f"{CATEGORY[k]}: {v}" for k, v in sorted(counts.items())), ""]
        for e in mine:
            arrow = f" \u2192 {e['target']}" if e["category"] in ("broken_internal_ref", "ref_to_deleted",
                                                                  "broken_external_ref") else ""
            out += [f"- {e['id']} ({e['certainty']}, {CATEGORY[e['category']]}) {e['article']}: \u201c{e['quote']}\u201d"
                    f"{arrow}. {e['evidence']} Lean: `{e['lean']}`"]
        out += [""]
    return out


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
