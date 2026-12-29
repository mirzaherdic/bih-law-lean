#!/usr/bin/env python3
"""Writes norms.jsonl of the RS laws on the confiscation of property derived from crime (65/18) and on the suppression of
corruption, organised and economic crime (39/16, 91/17) (MH-2888).

  python3 scripts/corpus/rs_confiscation_corruption_norms.py

The norms are written by hand, after reading each article, in rs_confiscation_corruption_norms/{confiscation,corruption}.txt, one line
per norm: cite | modality | addressee | action | conditions | values | quote | further refs. The format is that of
rs_execution_of_sanctions_norms.py; codes are in WHO, repeated conditions and values in SHORT. A quote left out is the whole
provision. The articles of this law and the paragraphs of this article that a quote cites become refs; an article of another law
('члана 82. Кривичног законика') does not. The script overwrites norms.jsonl, so run it again after a rebuild of the text.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
from state_police_officers_norms import MODALITY, cut  # noqa: E402

RS = HERE.parents[1] / "corpus" / "rs"
ACTS = {"confiscation": "zakon-o-oduzimanju-imovine-koja-je-proistekla-izvrsenjem-krivicnog-djela",
        "corruption": "zakon-o-suzbijanju-korupcije-organizovanog-i-najtezih-oblika-privrednog-kriminala"}
WHO = {
    "LAW": "this Law", "C": "court (sud)", "C2": "second-instance court (drugostepeni sud)", "P": "prosecutor (tužitelj)",
    "JPP": "judge for preliminary proceedings (sudija za prethodni postupak)", "JPH": "judge for the preliminary hearing (sudija za prethodno saslušanje)",
    "JT": "judge or president of the panel (sudija, odnosno predsjednik vijeća)", "PO": "panel outside the main trial (vanpretresno vijeće)",
    "BODY": "body conducting the proceedings (sud, tužitelj ili drugi organ koji učestvuje u postupku)", "OW": "owner (vlasnik)", "CO": "counsel or proxy (branilac, odnosno punomoćnik)", "PX": "proxy (punomoćnik)",
    "SUC": "legal successor (pravni sljedbenik)", "TP": "third person (treće lice)", "ENT": "persons entitled to appeal",
    "UN": "Unit of the Ministry of the Interior for detecting property (Jedinica)", "MUP": "Ministry of the Interior (Ministarstvo unutrašnjih poslova)",
    "AG": "Agency for the Management of Confiscated Property (Agencija)", "M": "Minister of Justice (ministar pravde)",
    "MJ": "Ministry of Justice (Ministarstvo pravde)", "GOV": "Government of RS (Vlada Republike Srpske)", "RS": "Republika Srpska",
    "OFF": "official (službeno lice)", "CRS": "Central Registry of Securities (Centralni registar hartija od vrijednosti)",
    "REQ": "body requesting international cooperation (organ koji podnosi molbu)", "AUTH": "competent authority",
    "PB": "ministries, republic administrations and organisations, local self-government bodies, legal persons founded by RS or a local unit, institutions, "
          "public enterprises and others performing a public service, companies and other bodies and organisations",
    "SDP": "Special Department of the prosecutor's office (Posebno odjeljenje tužilaštva)", "SDC": "Special Department of the court (Posebno odjeljenje suda)",
    "SPA": "Special Panel of the Supreme Court (Posebno vijeće)", "SP": "special prosecutor (specijalni tužilac)",
    "RP": "republic public prosecutors of the Special Department (republički javni tužioci)", "CRP": "Chief Republic Prosecutor (glavni republički tužilac)",
    "INV": "prosecution investigator (tužilački istražilac)", "HU": "head of the Unit for Investigations and Security (načelnik Jedinice)",
    "PSD": "president of the Special Department of the court (predsjednik Posebnog odjeljenja suda)",
    "PDC": "president of the District Court in Banja Luka (predsjednik Okružnog suda)", "PSC": "president of the Supreme Court (predsjednik Vrhovnog suda)",
    "PCD": "president of the Criminal Department of the Supreme Court (predsjednik Krivičnog odjeljenja)", "EMP": "other employees of the Special Department",
    "POF": "prosecutor's offices in RS (tužilaštva)", "AUT": "competent authorities in RS (nadležni organi)",
    "HJPC": "High Judicial and Prosecutorial Council (Visoki sudski i tužilački savjet)",
}
SHORT = {
    "SEC": "there is a danger that the owner will dispose of property for which there are grounds for suspicion that it derives from crime; "
           "before the criminal proceedings, after they start or after they end",
    "SECV": "deadline_years=1; deadline_from=the final end of the criminal proceedings",
    "BYV": "deadline_months=6; deadline_from=the entry into force of this Law", "NV": "deadline_days=90; deadline_from=the entry into force of this Law",
}
TRY = "try, on the whole territory of RS, the offence of the Criminal Code of RS (64/17):"
NUMS = r"\d+\.?(?:(?:, | и )\d+\.?(?!\)))*"
# 'члана 59. ст. 1. и 3.', 'члана 30. став 1. тачка 1)', 'чл. 52, 55, 56. и 57.', 'чл. 9. до 14.'
CITED = re.compile(rf"\b(?:члан\w*|чл\.) (?:(?P<from>\d+)\. до (?P<to>\d+)\.|(?P<a>{NUMS}))(?: (?:став\w*|ст\.) (?P<s>{NUMS}))?(?: тачк\w* (?P<t>\d+)\))?")
OWN = re.compile(rf"\b(?:став\w*|ст\.) (?P<s>{NUMS})(?: тачк\w* (?P<t>\d+)\))? ов(?:ог|им|ом) члан")
LAW_AFTER = re.compile(r"(\S+) [Зз]акон\w*")


def refs_of(text: str, article: str) -> list[str]:
    found = []
    for m in CITED.finditer(text):
        law = LAW_AFTER.search(text, m.end())
        if not law or law[1] not in ("овог", "овим"):  # an article of another law
            continue
        arts = range(int(m["from"]), int(m["to"]) + 1) if m["from"] else re.findall(r"\d+", m["a"])
        for a in arts:
            sts = re.findall(r"\d+", m["s"] or "")
            found += [(m.start(), f"čl. {a} st. {s}" + (f" tač. {m['t']}" if m["t"] else "")) for s in sts] or [(m.start(), f"čl. {a}")]
    for m in OWN.finditer(text):
        found += [(m.start(), f"{article} st. {s}" + (f" tač. {m['t']}" if m["t"] else "")) for s in re.findall(r"\d+", m["s"])]
    return list(dict.fromkeys(r for _, r in sorted(found, key=lambda f: f[0])))


def build(source: str, slug: str, texts: Path = HERE / "rs_confiscation_corruption_norms", phrases: dict[str, str] = {}) -> list[str]:
    """`texts` holds the act's norm file; `phrases` are codes written out in the conditions (rs_clemency_witnesses_norms.py)."""
    folder = RS / slug
    acts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(folder / "articles.jsonl", encoding="utf8"))}
    norms, seen = [], {}
    for line in (texts / f"{source}.txt").read_text(encoding="utf8").split("\n"):
        if not line or line.startswith("#"):
            continue
        fields = [x.strip() for x in line.split("|")]
        if len(fields) > 8:
            raise SystemExit(f"{line[:60]}: {len(fields)} fields")
        cite, mod, who, action, conditions, values, spec, more = (fields + [""] * 8)[:8]
        n, st, item = (cite.split(".") + ["", ""])[:3]
        article, paragraphs = f"čl. {n}", acts[f"čl. {n}"]
        if bool(st) != (len(paragraphs) > 1):
            raise SystemExit(f"{cite}: {len(paragraphs)} paragraphs")
        key = article + (f" st. {st}" if st else "") + (f" tač. {item}" if item else "")
        unit = check_norms.paragraph(paragraphs, st) if st else paragraphs[0]
        if item:
            unit = check_norms.list_item_match(unit, item)[1].strip()
        base = f"rs/{slug}#cl-{n}" + (f"-{st}" if st else "") + (f"-t{item}" if item else "")
        seen[base] = seen.get(base, 0) + 1
        quote = re.sub(r"^\(\d+\) ", "", cut(unit, spec, cite))
        conditions, values = SHORT.get(conditions, conditions), SHORT.get(values, values)
        pairs = [p.split("=", 1) for p in values.split(";") if p.strip()]
        norms.append({
            "id": base + (f".{seen[base]}" if seen[base] > 1 else ""), "article": key, "modality": MODALITY[mod],
            "addressee": "; ".join(WHO.get(w.strip(), w.strip()) for w in who.split(";")),
            "action": re.sub(r"^TRY\b", TRY, action), "conditions": [phrases.get(c.strip(), c.strip()) for c in conditions.split(";") if c.strip()],
            "values": {k.strip(): int(v) if v.strip().isdigit() else v.strip() for k, v in pairs},
            "refs": list(dict.fromkeys([r for r in refs_of(quote, article) if r != key] + [r.strip() for r in more.split(";") if r.strip()])),
            "quote": quote})
    (folder / "norms.jsonl").write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in norms), encoding="utf8")
    problems = check_norms.check(folder, folder / "norms.jsonl")
    print(f"{source}: {len(norms)} norms; " + ("\n".join(problems) or "check_norms: no problem"))
    return problems


if __name__ == "__main__":
    sys.exit(1 if [p for source, slug in ACTS.items() for p in build(source, slug)] else 0)
