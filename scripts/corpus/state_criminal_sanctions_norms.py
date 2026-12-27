#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the state law on the execution of criminal sanctions, 22/16 (MH-2618, MH-2621).

  python3 scripts/corpus/state_criminal_sanctions_norms.py

The norms are written by hand, after reading each article, in state_criminal_sanctions_norms_*.txt (one file per part of the act):
cite | modality | addressee | action | conditions | values | quote | further refs. `cite` is article.paragraph.item ('9.1.a';
'2..a' is čl. 2 tač. a, an article of one unnumbered paragraph); a leading '*' says that the norm carries every list item of the
unit and writes a `covered` record. Conditions, values, addressees and refs are separated by ';'. An empty quote is the whole
provision, 'start' runs to the end of the line and 'start...end' to the end words. Lists printed "1." have no item form
(corpus/README.md): their norms stay on the paragraph, one per item, in order. The script overwrites both files: run it again
after a rebuild of the text.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
from entity_free_zones_norms import refs_of  # noqa: E402
from state_police_officers_norms import MODALITY, cut  # noqa: E402

NAME = "state/zakon-bosne-i-hercegovine-o-izvrsenju-krivicnih-sankcija-pritvora-i-drugih-mjera"
FOLDER = HERE.parents[1] / "corpus" / NAME
WHO = {
    "LAW": "this Law", "Z": "prison administration (zavod / uprava zavoda)", "U": "prison director (upravnik zavoda)",
    "O": "authorised prison officer (ovlašteni zavodski službenik)", "S": "prison staff (službenici zavoda)",
    "TR": "trainee prison officer (zavodski službenik - pripravnik)", "L": "prison doctor (ljekar zavoda)",
    "DP": "detainee (pritvorenik); convicted person (zatvorenik)", "D": "detainee (pritvorenik)", "P": "convicted person (zatvorenik)",
    "MP": "Ministry of Justice of BiH (Ministarstvo pravde BiH)", "M": "Minister of Justice of BiH (ministar pravde BiH)",
    "C": "court (Sud BiH)", "KC": "court (Krivično odjeljenje Suda BiH)", "CC": "court conducting the criminal proceedings (sud koji vodi krivični postupak)",
    "DC": "disciplinary commission (Komisija koju imenuje upravnik zavoda)", "I": "prison inspector (inspektor)",
    "NK": "Independent Commission (Nezavisna komisija)", "PS": "Parliamentary Assembly of BiH (Parlamentarna skupština BiH)",
    "PC": "president of the Court (predsjednik Suda BiH)", "PKC": "president of the Criminal Division of the Court (predsjednik Krivičnog odjeljenja Suda BiH)",
    "OS": "convicted person (osuđeni)", "MZ": "convicted minor (osuđeni maloljetnik)", "AP": "applicant for postponement (podnosilac molbe za odgađanje)",
    "KOM": "Conditional Release Commission (Komisija za uslovni otpust)", "CR": "conditionally released person (uslovno otpušteno lice)",
    "SW": "social protection body (organ socijalne zaštite)", "IA": "internal affairs body (organ unutrašnjih poslova)", "PB": "police body (policijski organ)",
    "FP": "Institute for Forensic Psychiatry (Zavod za forenzičku psihijatriju) or other specialised institution",
    "SM": "person under a security measure (lice sa izrečenom mjerom sigurnosti)", "IEM": "institution carrying out the educational measure",
    "OMB": "Ombudsman of BiH (ombudsmen BiH)", "ANY": "any person",
}


def build() -> None:
    acts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(FOLDER / "articles.jsonl", encoding="utf8"))}
    norms, records, seen = [], [], {}
    lines = [x for f in sorted(HERE.glob("state_criminal_sanctions_norms_*.txt"), key=lambda f: int(f.stem.split("_")[-2]))
             for x in f.read_text(encoding="utf8").split("\n") if x and not x.startswith("#")]
    for line in lines:
        fields = [x.strip() for x in line.split("|")]
        if not 4 <= len(fields) <= 8:
            raise SystemExit(f"{len(fields)} fields: {line[:80]}")
        cite, mod, addressee, action, conditions, values, spec, more = (fields + [""] * 8)[:8]
        covered, cite = cite.startswith("*"), cite.lstrip("*")
        n, st, item = (cite.split(".") + ["", ""])[:3]
        paragraphs = acts[f"čl. {n}"]
        if bool(st) != paragraphs[0].startswith("(1) ") or (st and not paragraphs[int(st) - 1].startswith(f"({st}) ")):
            raise SystemExit(f"{cite}: wrong paragraph")
        article = f"čl. {n}" + (f" st. {st}" if st else "") + (f" tač. {item}" if item else "")
        base = f"{NAME}#cl-{n}" + (f"-{st}" if st else "") + (f"-t{item}" if item else "")
        seen[base] = seen.get(base, 0) + 1
        nid = base + (f".{seen[base]}" if seen[base] > 1 else "")
        unit = paragraphs[int(st or 1) - 1]
        if item:
            unit = check_norms.list_item_match(unit, item)[1].strip()
        quote = re.sub(r"^\(\d+\) ", "", cut(unit, spec, cite))
        vals = {k: int(v) if v.isdigit() else v for k, v in (x.strip().split("=", 1) for x in values.split(";") if x.strip())}
        refs = [r for r in refs_of(quote, f"čl. {n}") if r != article] + [r.strip() for r in more.split(";") if r.strip()]
        refs = [r for r in refs if not any(x.startswith(f"{r} st. ") for x in refs)]
        norms.append({"id": nid, "article": article, "modality": MODALITY[mod],
                      "addressee": "; ".join(WHO.get(x.strip(), x.strip()) for x in addressee.split(";")), "action": action,
                      "conditions": [c.strip() for c in conditions.split(";") if c.strip()], "values": vals,
                      "refs": list(dict.fromkeys(refs)), "quote": quote})
        if covered:
            records.append({"provision": article, "status": "covered", "norms": [nid],
                            "note": "Read: the norm's action or conditions list every item.", "issue": "MH-2618" if int(n) < 130 else "MH-2621"})
    for name, rows in (("norms", norms), ("coverage", records)):
        (FOLDER / f"{name}.jsonl").write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows), encoding="utf8")
    print(f"{NAME}: {len(norms)} norms, {len(records)} records")


if __name__ == "__main__":
    build()
    problems = check_norms.check(FOLDER, FOLDER / "norms.jsonl")
    print("\n".join(problems) or "check_norms: no problem")
    sys.exit(1 if problems else 0)
