#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the state law on deposit insurance, the Agency's statute and four decisions (MH-3453).

  python3 scripts/corpus/state_deposit_insurance_norms.py [--refs]

The norms are written by hand, after reading each article, in state_deposit_insurance_norms.txt ('@ <slug>' starts an act), one line
per norm: cite | modality | addressee | action | conditions | values | quote | further refs. Cites, quotes and '*' (a `covered`
record) work as in state_police_officers_norms.py, which writes the files. Added here: '%' before a cite opens a list whose line
gives what all items share ({} in the action stands for the item), and each line '+ a | item | conditions | quote | further refs |
values' after it is the norm of item a); '=' before the refs replaces those read from the quote; the condition PASS says that
the text names no actor. A reference to 'člana 32. Zakona' (the Statute citing the Law) is not one to the act's own article.
--refs prints every norm's refs for review. Run it again after a rebuild of the text: it overwrites both files.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
import state_police_officers_norms as writer  # noqa: E402

WHO = {
    "LAW": "this Law", "STAT": "this Statute", "DEC": "this Decision", "ANY": "any person",
    "A": "Deposit Insurance Agency (Agencija za osiguranje depozita BiH)",
    "MB": "management board of the Deposit Insurance Agency (Upravni odbor)",
    "CH": "chair of the management board of the Deposit Insurance Agency (predsjedavajući Upravnog odbora)",
    "MEM": "member of the management board of the Deposit Insurance Agency (član Upravnog odbora)",
    "DIR": "director of the Deposit Insurance Agency (direktor Agencije)",
    "BD": "branch director of the Deposit Insurance Agency (direktor filijale)",
    "STAFF": "employee of the Deposit Insurance Agency (zaposleni)",
    "FUND": "Deposit Insurance Fund (Fond za osiguranje depozita)",
    "B": "member bank (banka članica)", "BK": "bank (banka)", "DEP": "depositor (deponent)",
    "BA": "banking agency (FBiH or RS)", "CB": "Central Bank of BiH",
}
FOREIGN = re.compile(writer.FOREIGN.pattern + r"|^ ?Zakona\b")


def expand(lines: list[str]) -> list[str]:
    rows, shared = [], []
    for line in lines:
        f = [x.strip() for x in line.split("|")] + [""] * 8
        if f[0].startswith("%"):
            shared = [f[0][1:]] + f[1:8]
            continue
        if f[0].startswith("+ "):
            cite, mod, addr, action, conds, values, _, refs = shared
            f = [f"{cite}.{f[0][2:]}", mod, addr, action.replace("{}", f[1]), "; ".join(c for c in (conds, f[2]) if c),
                 "; ".join(v for v in (values, f[5]) if v), f[3], "; ".join(r for r in (refs, f[4]) if r)]
        f[4] = re.sub(r"\bPASS\b", "the text names no actor (passive)", f[4])
        rows.append(" | ".join(f[:8]))
    return rows


def finish(folder: Path, show: bool) -> None:
    """Applies '=' refs, drops a norm's reference to itself, and refuses a reference to a provision the act does not have."""
    acts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(folder / "articles.jsonl", encoding="utf8"))}
    norms = [json.loads(line) for line in open(folder / "norms.jsonl", encoding="utf8")]
    for n in norms:
        at = next((i for i, r in enumerate(n["refs"]) if r.startswith("=")), None)
        if at is not None:
            n["refs"] = [r for r in [n["refs"][at][1:].strip()] + n["refs"][at + 1:] if r]
        n["refs"] = [r for r in dict.fromkeys(n["refs"]) if r != n["article"]]
        for ref in n["refs"]:
            m = re.fullmatch(r"(čl\. \d+)(?: st\. (\d+))?(?: tač\. ([a-z]))?", ref)
            if ref.startswith("čl.") and (not m or m[1] not in acts or m[2] and check_norms.paragraph_index(acts[m[1]], m[2]) is None):
                raise SystemExit(f"{n['id']}: the reference {ref} does not exist")
        if show and (n["refs"] or re.search(r"\bčl\.|\bčlan(?:a|u|om)\b|\bst(?:av|\.)", n["quote"])):
            print(f"  {n['article']}: {n['refs']} <- {re.findall(r'.{0,14}(?:član(?:a|u|om) |čl[.]|stav|st[.])[^;]{0,45}', n['quote'])}")
    (folder / "norms.jsonl").write_text("".join(json.dumps(n, ensure_ascii=False) + "\n" for n in norms), encoding="utf8")
    if not (folder / "coverage.jsonl").read_text(encoding="utf8"):
        (folder / "coverage.jsonl").unlink()


def main() -> int:
    writer.WHO, writer.ISSUE, writer.FOREIGN = WHO, "MH-3453", FOREIGN
    acts: dict[str, list[str]] = {}
    for line in (HERE / "state_deposit_insurance_norms.txt").read_text(encoding="utf8").split("\n"):
        if line.startswith("@ "):
            acts[slug := line[2:]] = []
        elif line and not line.startswith("#"):
            acts[slug].append(line)
    problems = []
    for slug, lines in acts.items():
        folder = writer.STATE / slug
        writer.build(slug, expand(lines))
        finish(folder, "--refs" in sys.argv)
        problems += check_norms.check(folder, folder / "norms.jsonl")
    print("\n".join(problems) or "check_norms: no problem")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
