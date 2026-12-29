#!/usr/bin/env python3
"""Writes norms.jsonl of the RS law on free legal aid (67/20, 67/26) and the Brčko law on the Office for legal aid (19/07, 23/19) (MH-2943).

  python3 scripts/corpus/legal_aid_norms.py

The norms are written by hand, after reading each article, in legal_aid_norms/{rs,brcko}.txt, one line per norm:
cite | modality | addressee | action | conditions | values | quote | refs. A cite is article.paragraph.item ('18..1': an item of an
article without numbered paragraphs); addressee codes are in WHO, conditions that recur in SHORT, and a quote left out is the whole
provision ('a...b' cuts it, 'a' runs to the end of the line). References are written by hand. Run it again after a rebuild of the
text: it overwrites the files.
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
ACTS = {"rs": "zakon-o-ostvarivanju-prava-na-besplatnu-pravnu-pomoc-u-republici-srpskoj",
        "brcko": "zakon-o-kancelariji-za-pravnu-pomoc-brcko-distrikta-bosne-i-hercegovine"}
WHO = {
    "LAW": "this Law", "AP": "applicant for legal aid (podnosilac zahtjeva)", "BEN": "legal aid beneficiary (korisnik)",
    # Republika Srpska
    "CEN": "Centre for the Provision of Free Legal Aid (Centar)", "DC": "director of the Centre (direktor Centra)",
    "ST": "employees of the Centre (zaposleni u Centru)", "MJ": "Ministry of Justice of the Republic (Ministarstvo pravde)",
    "M": "Minister of Justice of the Republic (ministar pravde)", "GOV": "Government of RS (Vlada Republike Srpske)", "RS": "Republika Srpska",
    "BODY": "body before which the proceedings are conducted (organ pred kojim se postupak vodi)",
    # Brčko District
    "OFF": "Office for Legal Aid (Kancelarija za pravnu pomoć)", "DO": "director of the Office (direktor Kancelarije)",
    "LO": "lawyer of the Office (advokat Kancelarije)", "DL": "director and lawyers of the Office (direktor i advokati Kancelarije)",
    "ALL": "director, lawyers, civil servants and employees of the Office (direktor, advokati, službenici i namještenici Kancelarije)",
    "JC": "Judicial Commission (Pravosudna komisija)", "PBC": "president of the Basic Court (predsjednik Osnovnog suda)",
    "JT": "judge trying the case (sudija koji sudi)", "BD": "Brčko District (Brčko distrikt BiH)", "ASM": "Assembly of the Brčko District (Skupština)",
}
SHORT = {"&PAS": "the text names no actor (passive)", "&APP": "the text names no appellant"}
VALUES = {"&A8": "deadline_days=8; deadline_from=delivery of the decision"}


def build(order: str, slug: str) -> list[str]:
    folder = CORPUS / order / slug
    acts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(folder / "articles.jsonl", encoding="utf8"))}
    norms, seen = [], {}
    for line in (HERE / "legal_aid_norms" / f"{order}.txt").read_text(encoding="utf8").splitlines():
        if not line or line.startswith("#"):
            continue
        fields = [x.strip() for x in line.split("|")]
        if len(fields) > 8:
            raise SystemExit(f"{line[:60]}: {len(fields)} fields")
        cite, mod, who, action, conditions, values, spec, refs = (fields + [""] * 8)[:8]
        n, st, item = (cite.split(".") + ["", ""])[:3]
        paragraphs = acts[f"čl. {n}"]
        if bool(st) != (len(paragraphs) > 1):
            raise SystemExit(f"{cite}: {len(paragraphs)} paragraphs")
        unit = check_norms.paragraph(paragraphs, st) if st else paragraphs[0]
        if item:
            unit = check_norms.list_item_match(unit, item)[1].strip()
        base = f"{order}/{slug}#cl-{n}" + (f"-{st}" if st else "") + (f"-t{item}" if item else "")
        seen[base] = seen.get(base, 0) + 1
        pairs = [p.split("=", 1) for p in VALUES.get(values, values).split(";") if p.strip()]
        norms.append({
            "id": base + (f".{seen[base]}" if seen[base] > 1 else ""),
            "article": f"čl. {n}" + (f" st. {st}" if st else "") + (f" tač. {item}" if item else ""), "modality": MODALITY[mod],
            "addressee": "; ".join(WHO.get(w.strip(), w.strip()) for w in who.split(";")), "action": action,
            "conditions": [SHORT.get(c.strip(), c.strip()) for c in conditions.split(";") if c.strip()],
            "values": {k.strip(): int(v) if v.strip().isdigit() else v.strip() for k, v in pairs},
            "refs": [r.strip() for r in refs.split(";") if r.strip()],
            "quote": re.sub(r"^\(\d+\) ", "", cut(unit, spec, cite))})
    (folder / "norms.jsonl").write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in norms), encoding="utf8")
    problems = check_norms.check(folder, folder / "norms.jsonl")
    print(f"{order}: {len(norms)} norms; " + ("\n".join(problems) or "check_norms: no problem"))
    return problems


if __name__ == "__main__":
    sys.exit(1 if [p for order, slug in ACTS.items() for p in build(order, slug)] else 0)
