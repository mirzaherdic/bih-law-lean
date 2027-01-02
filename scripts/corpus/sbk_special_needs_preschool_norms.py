#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of five Srednjobosanski kanton rulebooks: pupils with special needs, the register of secondary schools,
preschool programmes outside kindergartens, the compulsory preschool programme, preschool records (the texts: sbk_school_rulebooks.py) (MH-3520).

  python3 scripts/corpus/sbk_special_needs_preschool_norms.py

The norms are written by hand, after reading each article, in the .txt file next to this script, in the format of sbk_school_standards_norms.py
(cite | modality | addressee | action | c: | v: | q: | r:; '+' a condition of all following norms; '*', '=' and '!' for coverage records), whose
`quote` and `value` this script uses. A key that starts with 'A:' is an entry after the articles, cited whole ('A:Prilog 1', 'A:Naputak').
Python 3 standard library.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
import misdemeanour_bylaws_norms as writer  # noqa: E402
import sbk_school_standards_norms as base  # noqa: E402

ISSUE = "MH-3520"
WHO = {
    "RB": "this Rulebook (Pravilnik)", "PP": "this Programme (Program predškole)",
    "S": "school (primary or secondary)", "SP": "school (primary; osnovna škola)", "SS": "school (secondary; srednja škola)",
    "STT": "school (school professional team; školski stručni tim)", "SI": "special educational institution (posebna / specijalna odgojno-obrazovna ustanova)",
    "MOB": "stationary or mobile professional team (stacionirani ili mobilni stručni tim; of a resource centre or the Ministry)",
    "T": "teacher (učitelj / nastavnik)", "DEF": "special educator (defektolog)", "PN": "pupil (with developmental difficulties; učenik s teškoćama u razvoju)",
    "PSE": "pupil (with special educational needs)", "GR": "special educational group (posebna odgojno-obrazovna skupina)", "LIST": "orientation list of difficulties (Orijentacijska lista)",
    "MIN": "ministry (Ministarstvo prosvjete, znanosti, kulture i športa)", "MINB": "ministry (Ministarstvo obrazovanja, nauke, kulture i sporta)",
    "MR": "minister (ministar)", "DEP": "ministry (Odjel za školstvo; its department for schools)",
    "FO": "founder (osnivač) of a secondary school", "REG": "Register of secondary schools (Registar srednjih škola)",
    "CO": "expert commission (stručno povjerenstvo)", "COP": "expert commission (president; predsjednik povjerenstva)",
    "SIP": "special institution giving primary education to children with developmental difficulties, founded by the Canton (posebna ustanova)",
    "LEG": "legal person carrying out a preschool programme under čl. 2 st. 1 (pravna osoba)", "HEAD": "head of the organisational unit (voditelj)",
    "EI": "educational institution (odgojno-obrazovna ustanova: preschool institution or regular primary school)", "PA": "parent (roditelj)",
    "PI": "preschool institution (predškolska ustanova)", "PID": "preschool institution (director; direktor)",
    "PIO": "preschool institution (authorised person; ovlašteno lice)", "ED": "educator (odgajatelj)",
    "MK": "main register of children (matična knjiga)", "RMK": "index to the main register (registar uz matičnu knjigu)", "CH": "chronicle (ljetopis)",
    "MB": "minute books (knjige zapisnika)", "LC": "list of enrolled children (popis djece)", "WJ": "work journal (dnevnik rada)",
    "SJ": "work journal of specialised programmes (dnevnik rada specijaliziranih programa)", "LF": "list of children placed in other families (popis djece smještene u druge porodice)",
    "LM": "list of funds collected (popis prikupljenih sredstava)", "PL": "work plan of the educator (plan rada odgajatelja)",
}
SHORT = {
    "PASSIVE": "the text names no actor (passive)", "ZOS": "Zakon o osnovnoj školi", "ZSS": "Zakon o srednjoj školi", "ZPO": "Zakon o predškolskom odgoju i obrazovanju",
    "OLDLAW": "adopted under the preschool law 11/01, repealed by 10/17, whose čl. 79 st. 2 keeps earlier bylaws in force only so far as they do not contradict it, until new ones are adopted",
    "CUMUL": "the text does not say whether the conditions are cumulative",
}
base.SHORT = SHORT   # `expand` and `listed` of the base script read it


def locate(key: str, entries: dict) -> tuple[str, str, str]:
    """The provision, the last part of its id and its text."""
    if key.startswith("A:"):
        name = key[2:]
        return name, check_norms.annex_id(check_norms.ANNEX.fullmatch(name)), "\n".join(entries[name])
    article = writer.cite(key)
    text, problem = check_norms.provision(entries[" ".join(article.split()[:2])], check_norms.ARTICLE.fullmatch(article))
    if problem:
        sys.exit(f"{article}: {problem}")
    return article, writer.ident(key), text


def main() -> int:
    acts, act, entries, seen, always = {}, "", {}, {}, ""
    for line in Path(__file__).with_suffix(".txt").read_text(encoding="utf-8").splitlines():
        if not line or line.startswith("#"):
            continue
        if line.startswith("@ "):
            act, seen, always = "canton-srednjobosanski/" + line[2:].strip(), {}, ""
            rows = (writer.CORPUS / act / "articles.jsonl").read_text(encoding="utf-8").splitlines()
            entries = {e["article"]: e["paragraphs"] for e in map(json.loads, rows)}
            norms, records = acts[act] = ([], [])
            continue
        if line.startswith("+"):
            always = line[1:].strip()
            continue
        if line[0] in "=!":
            key, note = line[1:].strip().split(" | ")
            article = locate(key, entries)[0]
            record = {"provision": article, "status": "covered" if line[0] == "=" else "no_norm"}
            if line[0] == "=":
                record["norms"] = [n["id"] for n in norms if n["article"] == article or n["article"].startswith(article + " tač.")]
            records.append({**record, "note": "Read: " + note, "issue": ISSUE})
            continue
        key, mod, who, action, *rest = [x.strip() for x in line.split(" | ")]
        extra = dict(x.split(": ", 1) for x in rest)
        if len(extra) != len(rest) or set(extra) - set("cvqr"):
            sys.exit(f"wrong fields: {line}")
        article, ident, text = locate(key, entries)
        seen[key] = count = seen.get(key, 0) + 1
        ident = f"{act}#{ident}" + (f".{count}" if count > 1 else "")
        norms.append({
            "id": ident, "article": article, "modality": writer.MODALITY[mod[0]], "addressee": WHO.get(who, who), "action": base.expand(action),
            "conditions": base.listed(extra.get("c", "")) + base.listed(always),
            "values": {k: base.value(v) for k, v in (x.split("=", 1) for x in re.split(r", (?=[a-z_0-9]+=)", extra.get("v", "")) if x)},
            "refs": base.listed(extra.get("r", "")),
            "quote": base.quote(text, extra.get("q", "^" if mod.endswith("*") else ""), f"{article}: {action[:40]}")})
        if mod.endswith("*"):
            records.append({"provision": article, "status": "covered", "norms": [ident], "note": "Read: the norm names every item of the list.", "issue": ISSUE})
    for name, written in acts.items():
        for file, rows in zip(("norms", "coverage"), written):
            path = writer.CORPUS / name / f"{file}.jsonl"
            if rows:
                path.write_text("".join(json.dumps(n, ensure_ascii=False) + "\n" for n in rows), encoding="utf-8")
            else:
                path.unlink(missing_ok=True)
        print(name, len(written[0]), "norms,", len(written[1]), "records")
    return 0


if __name__ == "__main__":
    sys.exit(main())
