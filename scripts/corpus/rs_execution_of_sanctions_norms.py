#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the RS law on the execution of criminal and misdemeanour sanctions (63/18, 55/23, 29/26).

  python3 scripts/corpus/rs_execution_of_sanctions_norms.py

The norms are written by hand, after reading each article, in rs_execution_of_sanctions_norms.txt (čl. 1-106, MH-2619; the rest, MH-2622),
one line per norm: cite | modality | addressee | action | conditions | values | quote | further refs. `cite` is article.paragraph.item
('21.1.2'; '53..1' in an article of one unnumbered paragraph). A quote left out is the whole provision; 'a...b' runs from the words a to the words b of
it, 'a' alone to the end of its line. The articles and paragraphs a quote cites become refs. '*' before a cite: the action names every item of the list (a
`covered` record). It overwrites both files, so run it again after a rebuild of the text.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
from state_police_officers_norms import MODALITY, cut  # noqa: E402

ACT = "rs/zakon-o-izvrsenju-krivicnih-i-prekrsajnih-sankcija-republike-srpske"
FOLDER = HERE.parents[1] / "corpus" / ACT
WHO = {
    "LAW": "this Law", "C": "court (sud)", "BC": "basic court (osnovni sud)", "C1": "court that gave the first-instance judgment (sud koji je donio prvostepenu presudu)",
    "PC": "president of the court (predsjednik suda)", "PDC": "president of the district court (predsjednik okružnog suda)",
    "P": "prison administration (ustanova za izvršenje sankcija)", "D": "prison director (direktor ustanove)", "DD": "deputy prison director (zamjenik direktora ustanove)",
    "AD": "assistant prison director (pomoćnik direktora ustanove)", "HD": "head of department (rukovodilac odjeljenja)",
    "M": "Minister of Justice (ministar pravde)", "MIN": "Ministry of Justice (Ministarstvo pravde)", "GOV": "Government of RS (Vlada Republike Srpske)",
    "RS": "Republika Srpska", "NA": "National Assembly of RS (Narodna skupština)", "IC": "Independent Commission (Nezavisna komisija)",
    "IN": "prison inspector (inspektor)", "AO": "authorised official (ovlašćeno službeno lice)", "EMP": "prison employee (zaposleni u ustanovi)",
    "SEC": "security service (služba obezbjeđenja)", "SO": "member of the security service (pripadnik službe obezbjeđenja)", "TS": "treatment service (služba tretmana)",
    "HS": "health service (zdravstvena služba)", "ES": "economic and instruction service (privredno-instruktorska služba)",
    "DOC": "prison doctor (doktor medicine u ustanovi)", "WI": "work instructor (radni instruktor)", "TR": "trainee in the security service (pripravnik)",
    "PR": "prisoner (zatvorenik)", "CP": "convicted person (osuđeni)", "SP": "person under a sanction (lice prema kome se izvršava sankcija)",
    "AUTH": "any authority executing a sanction (the text names no actor)", "COM": "selection commission (komisija za izbor)",
    "DC": "disciplinary commission (disciplinska komisija)", "DISC": "disciplinary commission (director or deputy); prison director (other employees)",
    "SUSP": "prison director; Minister of Justice for the director and deputy (čl. 55 st. 1)", "CAND": "candidate for employment in a prison (kandidat)",
    "CANDI": "candidate who came to the interview (kandidat)", "APP": "applicant (podnosilac prijave)", "CDD": "candidate for prison director or deputy director",
    "ECU": "economic unit of the prison (privredna jedinica)", "ADE": "assistant director for the economic and instruction service (pomoćnik direktora za privredno-instruktorsku službu)",
    "CRC": "Conditional Release Commission (Komisija za uslovni otpust)", "DET": "detainee (pritvorenik)", "PUN": "person punished for a misdemeanour (kažnjeni)",
    "POL": "internal affairs body (organ unutrašnjih poslova)", "CPOL": "court police (sudska policija)",
    "FP": "specialised health institution: Institute for Forensic Psychiatry Sokolac (Zavod za forenzičku psihijatriju Sokolac)",
    "CBB": "Court of BiH (Sud BiH); Basic Court of the Brčko District (Osnovni sud); Court of Appeal of the Brčko District (Apelacioni sud)",
    "COMPL": "whoever examines the prisoner's complaint (the text names no actor)",
}
SHORT = {"ATL": ["the convicted person is at liberty",
                 "on his or her request, or on the proposal of the social protection body and of counsel of his or her choice"]}
NUMS = r"\d+\.?(?:(?:, | i )\d+\.?)*"
# 'člana 14. stav 2. tačka 1)', 'člana 30b. st. 1. i 2.', 'člana 30. stav 1. tačka 1) podt. 3. i 4.'
CITED = re.compile(rf"\bčlan\w* (?P<a>\d+(?:[a-zčćđšž]\b)?)\.?(?: (?:stav\w*|st\.) (?P<s>{NUMS}))?(?: tačk\w* (?P<t>\d+)\))?")
OWN = re.compile(rf"\b(?:stav\w*|st\.) (?P<s>{NUMS}) ov(?:og|im|om) član")


def refs_of(text: str, article: str) -> list[str]:
    out = []
    for m in CITED.finditer(text):
        if re.match(r"\.? Zakona o ", text[m.end():]):  # an article of another law
            continue
        name, sts = f"čl. {m['a']}", re.findall(r"\d+", m["s"] or "")
        out += [f"{name} st. {s}" + (f" tač. {m['t']}" if m["t"] else "") for s in sts] or [name]
    for m in OWN.finditer(text):
        out += [f"{article} st. {s}" for s in re.findall(r"\d+", m["s"])]
    return list(dict.fromkeys(out))


def value(v: str) -> int | str:
    return int(v) if v.isdigit() else v


def main() -> int:
    acts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(FOLDER / "articles.jsonl", encoding="utf8"))}
    norms, records, seen = [], [], {}
    for line in (HERE / "rs_execution_of_sanctions_norms.txt").read_text(encoding="utf8").split("\n"):
        if not line or line.startswith("#"):
            continue
        cite, mod, who, action, conditions, values, spec, more = ([x.strip() for x in line.split("|")] + [""] * 8)[:8]
        covered, cite = cite.startswith("*"), cite.lstrip("*")
        n, st, item = (cite.split(".") + ["", ""])[:3]
        article = f"čl. {n}"
        paragraphs = acts[article]
        if bool(st) != (len(paragraphs) > 1):
            raise SystemExit(f"{cite}: {len(paragraphs)} paragraphs")
        key = article + (f" st. {st}" if st else "") + (f" tač. {item}" if item else "")
        unit = check_norms.paragraph(paragraphs, st) if st else paragraphs[0]
        if item:
            unit = check_norms.list_item_match(unit, item)[1].strip()
        base = f"{ACT}#cl-{n}" + (f"-{st}" if st else "") + (f"-t{item}" if item else "")
        seen[base] = seen.get(base, 0) + 1
        nid = base + (f".{seen[base]}" if seen[base] > 1 else "")
        quote = re.sub(r"^\(\d+\) ", "", cut(unit, spec, cite))
        conds = [x for c in conditions.split(";") if c.strip() for x in SHORT.get(c.strip(), [c.strip()])]
        refs = [r for r in refs_of(quote, article) if r != key] + [r.strip() for r in more.split(";") if r.strip()]
        norms.append({"id": nid, "article": key, "modality": MODALITY[mod],
                      "addressee": "; ".join(WHO.get(w.strip(), w.strip()) for w in who.split(";")), "action": action, "conditions": conds,
                      "values": {k.strip(): value(v.strip()) for k, v in (p.split("=", 1) for p in values.split(";") if p.strip())},
                      "refs": refs, "quote": quote})
        if covered:
            issue = "MH-2619" if int(re.match(r"\d+", n)[0]) <= 106 else "MH-2622"
            records.append({"provision": key, "status": "covered", "norms": [nid],
                            "note": f"Read in {issue}: the norm's action names every item of the list", "issue": issue})
    for name, rows in (("norms.jsonl", norms), ("coverage.jsonl", records)):
        (FOLDER / name).write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows), encoding="utf8")
    problems = check_norms.check(FOLDER, FOLDER / "norms.jsonl")
    print("\n".join(problems) or f"{len(norms)} norms, {len(records)} coverage records; check_norms: no problem")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
