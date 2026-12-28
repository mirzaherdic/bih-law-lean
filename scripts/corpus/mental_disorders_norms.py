#!/usr/bin/env python3
"""Writes the partial norms.jsonl of the FBiH, Brčko and RS laws on persons with mental disorders (mental_disorders.py, MH-2456; rs_mental_health.py, MH-2783).

  python3 scripts/corpus/mental_disorders_norms.py

The norms are written by hand, after reading each article, in mental_disorders_norms.txt: '@ <jurisdiction>/<slug>' starts an act, then
one line per norm: cite | modality | addressee | action | conditions | values | quote | refs. `cite` is article.paragraph.item ('34.1', '41..i').
A quote left out is the whole provision, 'a...b' runs from the words a to the words b, 'a' alone to the end of its line. Only the provisions on
detention, placement, extension, release and appeal are extracted (`norms_partial` in meta.json). It overwrites norms.jsonl.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
from state_police_officers_norms import MODALITY, cut  # noqa: E402

CORPUS = HERE.parents[1] / "corpus"
WHO = {
    "LAW": "this Law", "C": "court (sud)", "C2": "second-instance court (drugostepeni sud)", "H": "health institution (zdravstvena ustanova)",
    "P": "psychiatrist (psihijatar)", "POL": "authorised police officials (ovlaštena službena lica policije)",
    "PERSON": "person with mental disorders (osoba sa duševnim smetnjama / lice s mentalnim poremećajima)",
}


def build(name: str, lines: list[str]) -> None:
    folder = CORPUS / name
    acts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(folder / "articles.jsonl", encoding="utf8"))}
    norms, seen = [], {}
    for line in lines:
        cite, mod, who, action, conditions, values, spec, refs = ([x.strip() for x in line.split("|")] + [""] * 8)[:8]
        n, st, item = (cite.split(".") + ["", ""])[:3]
        paragraphs = acts[f"čl. {n}"]
        if bool(st) != (len(paragraphs) > 1):
            raise SystemExit(f"{name} {cite}: {len(paragraphs)} paragraphs")
        base = f"{name}#cl-{n}" + (f"-{st}" if st else "") + (f"-t{item}" if item else "")
        seen[base] = seen.get(base, 0) + 1
        unit = paragraphs[int(st) - 1] if st else paragraphs[0]
        if item:
            unit = check_norms.list_item_match(unit, item)[1].strip()
        vals = {k: int(v) if v.isdigit() else v for k, v in (x.strip().split("=", 1) for x in values.split(";") if x.strip())}
        norms.append({"id": base + (f".{seen[base]}" if seen[base] > 1 else ""),
                      "article": f"čl. {n}" + (f" st. {st}" if st else "") + (f" tač. {item}" if item else ""), "modality": MODALITY[mod],
                      "addressee": "; ".join(WHO.get(x.strip(), x.strip()) for x in who.split(";")), "action": action,
                      "conditions": [c.strip() for c in conditions.split(";") if c.strip()], "values": vals,
                      "refs": [r.strip() for r in refs.split(";") if r.strip()], "quote": re.sub(r"^\(\d+\) ", "", cut(unit, spec, cite))})
    (folder / "norms.jsonl").write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in norms), encoding="utf8")
    print(f"{name}: {len(norms)} norms")


def main() -> int:
    acts: dict[str, list[str]] = {}
    for line in (HERE / "mental_disorders_norms.txt").read_text(encoding="utf8").split("\n"):
        if line.startswith("@ "):
            name = line[2:]
            acts[name] = []
        elif line and not line.startswith("#"):
            acts[name].append(line)
    problems = []
    for name, lines in acts.items():
        build(name, lines)
        problems += check_norms.check(CORPUS / name, CORPUS / name / "norms.jsonl")
    print("\n".join(problems) or "check_norms: no problem")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
