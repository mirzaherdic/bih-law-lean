#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the FBiH, Brčko and RS laws on persons with mental disorders (mental_disorders.py, MH-2456; rs_mental_health.py, MH-2783; the whole acts, MH-3107).

  python3 scripts/corpus/mental_disorders_norms.py

The norms are written by hand, after reading each article, in mental_disorders_norms.txt: '@ <jurisdiction>/<slug>' starts an act, then
one line per norm: cite | modality | addressee | action | conditions | values | quote | refs. `cite` is article.paragraph.item ('34.1', '41..i').
A quote left out is the whole provision, 'a...b' runs from the words a to the words b, 'a' alone to the end of its line; ' … ' joins two such pieces.
A line '! cite | c | note' is a review record: the norms on that provision cover its items.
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
    "PLACED": "person with mental disorders placed in a health institution, voluntarily or involuntarily",
    "COM": "commission for the protection of persons with mental disorders (komisija)", "CARER": "person engaged in the protection and treatment of persons with mental disorders",
    "MW": "mental health workers (psihijatri i drugi mentalno-zdravstveni radnici)", "DEPT": "Department of Health (Odjeljenje za zdravstvo i ostale usluge Brčko distrikta)",
    "HEAD": "head of the Department of Health (šef Odjeljenja za zdravstvo i ostale usluge)",
    "PW": "person with mental health disorders (lice sa smetnjama u mentalnom zdravlju)", "PWD": "person with mental health disorders wholly or partly deprived of legal capacity",
    "WARD": "person with mental health disorders placed in a psychiatric ward, psychiatric clinic, special hospital or institute for forensic psychiatry",
    "HW": "health worker (zdravstveni radnik); health associate (zdravstveni saradnik)", "TEAM": "expert team of the health institution (stručni tim)",
    "PS": "doctor specialised in psychiatry or in child and adolescent psychiatry (doktor medicine – specijalista)",
    "HEADW": "head of the psychiatric ward or clinic (načelnik); director of the special hospital or institute for forensic psychiatry (direktor)",
    "CMH": "mental health centre of the health centre (centar za zaštitu mentalnog zdravlja)", "RCOM": "Commission for the protection of the rights of persons with mental health disorders (Komisija)",
    "MIN": "ministry (Ministarstvo zdravlja i socijalne zaštite RS)", "MR": "minister of health and social protection (ministar)", "INS": "institute of public health (Institut za javno zdravstvo RS)",
    "INSP": "health inspector (zdravstveni inspektor)",
}


def build(name: str, lines: list[str]) -> None:
    folder = CORPUS / name
    acts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(folder / "articles.jsonl", encoding="utf8"))}
    norms, seen, records = [], {}, []
    for line in lines:
        if line.startswith("! "):
            records.append([x.strip() for x in line[2:].split("|", 2)])
            continue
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
                      "refs": [r.strip() for r in refs.split(";") if r.strip()], "quote": re.sub(r"^\(\d+\) ", "", " … ".join(cut(unit, s, cite) for s in spec.split(" … ")))})
    (folder / "norms.jsonl").write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in norms), encoding="utf8")
    with open(folder / "coverage.jsonl", "w", encoding="utf8") as out:
        for cite, _, note in records:
            n, _, st = cite.partition(".")
            provision = f"čl. {n}" + (f" st. {st}" if st else "")
            record = {"provision": provision, "status": "covered", "norms": [r["id"] for r in norms if r["article"] == provision],
                      "note": f"Read in MH-3107: {note}", "issue": "MH-3107"}
            out.write(json.dumps(record, ensure_ascii=False) + "\n")
    print(f"{name}: {len(norms)} norms, {len(records)} review records")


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
