#!/usr/bin/env python3
"""Writes the body of a "Cross-check: BIH-…" issue (docs/method/cross-check.md "Cross-check") to stdout.

  cross_check_issue.py BIH-0007 BIH-0008 … > /tmp/body.md
  queue.py add --title "Cross-check: BIH-0007, BIH-0008" --body-file /tmp/body.md

The body gives each finding's one-sentence claim (its title), for a defect kind with a proof predicate
(`dead_rule`, `impossible_duty`, MH-357; `definition_defect`, MH-363, with the reading it rests on) the claim's fields from `defect` and the predicate to prove, and the
articles it cites, with their corpus folders. It leaves out the explanation and the first Lean module on
purpose: the cross-check session writes its own formalization without seeing them.
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.append(str(ROOT / "scripts"))
import findings_store  # noqa: E402
MAX = 5


def corpus_dirs() -> dict[tuple, str]:
    # keyed by legal order and title: the state and FBiH laws share titles ("Zakon o upravnom postupku");
    # and by gazette too, for two versions of one act with the same title (RS rehabilitation rulebook 49/23, 69/24)
    out = {}
    for meta in sorted((ROOT / "corpus").glob("*/*/meta.json")):
        m = json.loads(meta.read_text(encoding="utf8"))
        key = (m.get("jurisdiction", meta.parent.parent.name), m["title"])
        out[key] = str(meta.parent.relative_to(ROOT))
        out[key + (m.get("gazette", ""),)] = str(meta.parent.relative_to(ROOT))
    return out


def folder(jurisdiction: str, act: str, dirs: dict[tuple, str], gazette: str = "") -> str:
    # norms may add a note in parentheses after the title: "… (international treaty)"
    plain = re.sub(r"\s*\([^()]*\)\s*$", "", act)
    # findings write a canton "canton:Posavski", its meta.json "canton-posavski"
    if jurisdiction.startswith("canton:"):
        jurisdiction = "canton-" + jurisdiction[len("canton:"):].strip().lower().replace(" ", "-").translate(str.maketrans("čćšžđ", "ccszd"))
    found = (dirs.get((jurisdiction, act, gazette)) or dirs.get((jurisdiction, plain, gazette))
             or dirs.get((jurisdiction, act)) or dirs.get((jurisdiction, plain)))
    return f"`{found}/articles.jsonl`" if found else "not found by title: look it up in `corpus/INDEX.md`"


# what the second formalization proves, by kind (scripts/check_findings.py PROOF_PREDICATE)
GOAL = {"duty_conflict": "the conflict (`conflict : GenuineConflict a b`)",
        "permission_conflict": "the conflict (`conflict : GenuineConflict a b`)",
        "dead_rule": "the dead rule (`defect : DeadRule n`)",
        "impossible_duty": "the impossible duty (`defect : ImpossibleDuty n`)",
        "definition_defect": "the definition defect on the stated reading (`defect : DefinitionUnsatisfiable D` or "
                             "`defect : DefinitionIndeterminate D`, as the failure says)"}


def claim_lines(f: dict) -> list[str]:
    """A defect kind's claim, field by field from `defect` (never from the explanation)."""
    if "defect" not in f:
        return []
    from render_report import defect_lines
    return ["Claim in detail (the finding's `defect`):", ""] + defect_lines(f)


def body(ids: list[str], findings: dict | None = None) -> str:
    """The issue body for `ids`; `findings` (id -> finding) defaults to all of them."""
    if findings is None:
        findings = {f["id"]: f for f in findings_store.load(ROOT)}
    dirs = corpus_dirs()
    out = ["Second, independent formalization of the findings below (`docs/method/cross-check.md`). "
           "A finding is `certified` only when two formalizations made independently both prove it (the conflict, "
           "or for a dead rule, an impossible duty or a definition defect the defect).", "",
           "**Do not open the first formalization before your own builds**: not `BihLaw/Findings/<Id>.lean`, not "
           "the finding's `explanation` or `explanation_bs` (its file in `findings/records/`, or "
           "`findings/findings.json`), not its entry in `FINDINGS.md`, and not the PR or `docs/progress.md` line "
           "of the issue that proved it. Work from the "
           "claim and the articles' text below (read the whole articles and the definitions and scope articles "
           "they rely on, in `corpus/`).", ""]
    for i in ids:
        f = findings[i]
        out += [f"### {i}", "", f"Claim: {f['title']}", f"Kind: {f['kind'].replace('_', ' ')}",
                f"Prove: {GOAL.get(f['kind'], 'the claim')}", ""] + claim_lines(f) + ["Articles:"]
        acts: dict[tuple[str, str, str], list[str]] = {}
        for n in f["norms"]:
            articles = acts.setdefault((n["jurisdiction"], n["act"], n["gazette"]), [])
            if n["article"] not in articles:
                articles.append(n["article"])
        for (jurisdiction, act, gazette), articles in acts.items():
            out.append(f"- {act} ({gazette}): {'; '.join(articles)}. Text: {folder(jurisdiction, act, dirs, gazette)}")
        out.append("")
    out += ["### Steps", "",
            "1. For each finding, write `BihLaw/Findings/<Id>CrossCheck.lean` (namespace "
            "`BihLaw.Findings.<Id>CrossCheck`, imported from `BihLaw/Findings.lean`) following \"Formalizing a "
            "candidate\" in `docs/method/formalizing.md` (for a dead rule, an impossible duty or a definition defect also "
            "\"Defects other than conflicts\" in `docs/method/defects.md`), and prove what each finding's \"Prove\" line says. Commit it before step 2.",
            "2. Only then open the first module and the explanation, and compare: both must prove it, and their "
            "`applies` must cover the same legal conditions (for an impossible duty also the same compliance "
            "condition and witness situation class; for a definition defect the same definitions, scope and "
            "reading, and the same failure; `docs/method/cross-check.md`). Write every difference in the "
            "finding's `explanation`.",
            "3. If both prove it and no condition one of them leaves out removes it: set "
            "`lean.cross_check` (`module`, `theorem`, `issue`) and status `certified`. Otherwise set it back to "
            "`candidate` (doubt written in `explanation`) or `rejected` with the reason.",
            "4. Run the deliver skill's \"Check\" step.", "",
            "Done when every finding above is certified with `lean.cross_check`, back to candidate, or rejected, "
            "and the PR is merged."]
    return "\n".join(out) + "\n"


def main() -> int:
    ids = sys.argv[1:]
    if not ids or len(ids) > MAX or any(not re.fullmatch(r"BIH-\d{4}", i) for i in ids):
        print(f"usage: cross_check_issue.py BIH-0001 [… at most {MAX} ids]", file=sys.stderr)
        return 2
    sys.path.insert(0, str(ROOT / "scripts"))
    from check_findings import PROOF_PREDICATE
    findings = {f["id"]: f for f in findings_store.load(ROOT)}
    unknown = [i for i in ids if i not in findings]
    unprovable = [i for i in ids if i in findings and findings[i]["kind"] not in PROOF_PREDICATE]
    if unknown or unprovable:
        for i in unknown:
            print(f"{i}: no such finding", file=sys.stderr)
        for i in unprovable:
            print(f"{i}: kind {findings[i]['kind']} has no Lean proof predicate and cross-check contract yet "
                  "(docs/method/defects.md \"Defects other than conflicts\")", file=sys.stderr)
        return 2
    sys.stdout.write(body(ids))
    return 0


if __name__ == "__main__":
    sys.exit(main())
