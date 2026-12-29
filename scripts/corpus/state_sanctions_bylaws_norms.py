#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of six state bylaws on the execution of criminal sanctions (MH-2954).

  python3 scripts/corpus/state_sanctions_bylaws_norms.py

The norms are written by hand, after reading each article, in state_sanctions_bylaws_norms.txt ('@ <slug>' starts an act), one line
per norm: cite | modality | addressee | action | conditions | values | quote | further refs. `cite` is '27.1.t1' (čl. 27 st. 1
tač. 1), '41.t1' (čl. 41 tač. 1), '5' or 'F' (the entry 'Obrazac ZAPISNIK'); quotes and codes work as in
state_police_officers_norms.py. '*' before a cite writes a `covered` record (the action names every item). PASS in the conditions stands for "the text names no actor (passive)". Run it again after a rebuild of the text:
it overwrites both files of each act.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
import state_police_officers_norms as writer  # noqa: E402

STATE = HERE.parents[1] / "corpus" / "state"
ISSUE = "MH-2954"
FORM = "Obrazac ZAPISNIK"
WHO = {
    "RB": "this Rulebook", "INS": "this Instruction",
    "C": "court (Sud BiH)", "CT": "court (sud)", "KC": "court (Krivično odjeljenje Suda BiH)",
    "PKC": "president of the Criminal Division of the Court (predsjednik Krivičnog odjeljenja Suda BiH)",
    "Z": "prison administration (zavod / uprava zavoda)", "U": "prison director (upravnik zavoda)",
    "O": "authorised prison officer (ovlašteni zavodski službenik)", "L": "prison doctor (ljekar zavoda)",
    "DP": "detainee (pritvorenik); convicted person (zatvorenik)", "P": "convicted person (zatvorenik)", "OS": "convicted person (osuđeni)",
    "MP": "Ministry of Justice of BiH (Ministarstvo pravde BiH)", "M": "Minister of Justice of BiH (ministar pravde BiH)",
    "I": "prison inspector (inspektor)", "AP": "applicant for postponement (podnosilac molbe za odgađanje)",
    "CS": "civil servant of the Ministry of Justice (državni službenik)", "CO": "commissioner (povjerenik)", "EM": "employer (poslodavac)",
    "SM": "person under a security measure (lice sa izrečenom mjerom sigurnosti)",
    "FPI": "Institute for Forensic Psychiatry Sokolac (Zavod za forenzičku psihijatriju)", "DEP": "forensic department (Odjeljenje)",
    "HD": "head of the forensic department (načelnik Odjeljenja)", "TEAM": "expert team of the forensic department (stručni tim Odjeljenja)",
    "DL": "doctor of the forensic department (ljekar Odjeljenja)", "DO": "officials of the forensic department (službena lica Odjeljenja)",
    "HS": "health service of the prison (zdravstvena služba zavoda)", "H": "health institution (zdravstvena ustanova)",
    "HW": "health workers (zdravstveni radnici)", "MS": "medical staff (stručno medicinsko osoblje)", "PSY": "psychiatrist (psihijatar)",
    "CARE": "persons protecting and treating persons under a security measure (lica koja obavljaju djelatnosti zaštite i liječenja)",
    "POL": "authorised police officials (ovlaštena službena lica policije)",
    "UP": "head of the Detention Unit and the prison (upravnik Pritvorske jedinice i Zavoda u izgradnji)", "BL": "cashier (blagajnik)",
    "LI": "financial controller (likvidator)", "FIN": "financial and material affairs section of the Ministry of Justice (Odsjek za finansijsko-materijalne poslove)",
}
LAW = "Zakon Bosne i Hercegovine o izvršenju krivičnih sankcija, pritvora i drugih mjera"
# all acts here but 8/25 cite the law by the numbers of the consolidated text 12/10; the number in the text 22/16 where the subject shows it
NOW = {"76": "85", "100": "112", "132": "146"}
OLD_LAW = re.compile(r"^L(\d+)(.*)$")
# articles of other acts are no references within the act: those refs are written by hand
FOREIGN = re.compile(r"\bčlan\w* \d+\.?(?:(?!član|Pravilnika|Zakon|Krivičn)[^\n]){0,70}?(?= (?:Zakona|ZIKS|Krivičnog zakona|Pravilnika o))")


def law_ref(ref: str) -> str:
    m = OLD_LAW.match(ref)
    if not m:
        return ref
    now = f"; čl. {NOW[m[1]]} of the text 22/16" if m[1] in NOW else ""
    return f"{LAW} čl. {m[1]}{m[2]} (number of the text 12/10{now})"


def refs_of(text: str, key: str) -> list[str]:
    text = re.sub(r"\bstava (\d+)\. (?=člana \d)", r"stava (\1) ", FOREIGN.sub("", text))
    return writer.refs_of(text, key)


def build(slug: str, lines: list[str]) -> None:
    folder = STATE / slug
    acts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(folder / "articles.jsonl", encoding="utf8"))}
    norms, records, seen = [], [], {}
    for line in lines:
        f = [x.strip() for x in line.split("|")] + [""] * 8
        cite = f[0].lstrip("*")
        m = re.fullmatch(r"(F|\d+)(?:\.(\d+))?(?:\.t([a-z]|\d+))?", cite)
        if not m:
            raise SystemExit(f"{cite}: not a cite")
        art, st, tac = m.groups()
        article = FORM if art == "F" else f"čl. {art}"
        paragraphs = acts[article]
        if article != FORM and (len(paragraphs) > 1) != bool(st) and not (st and paragraphs[0].startswith("(1)")):
            raise SystemExit(f"{cite}: the article has {len(paragraphs)} paragraphs")
        numbered = [p for p in paragraphs if st and p.startswith(f"({st}) ")]
        unit = "\n".join(paragraphs) if article == FORM else numbered[0] if numbered else paragraphs[int(st or 1) - 1]
        key = article + (f" st. {st}" if st else "") + (f" tač. {tac}" if tac else "")
        if tac:
            unit = check_norms.list_item(unit, tac)
            if not unit:
                raise SystemExit(f"{cite}: no such item")
            unit = re.sub(r"^\(?\w+\)\s*", "", unit.strip())
        base = f"state/{slug}#" + ("obrazac-ZAPISNIK" if art == "F" else f"cl-{art}") + (f"-{st}" if st else "") + (f"-t{tac}" if tac else "")
        seen[base] = seen.get(base, 0) + 1
        nid = base + (f".{seen[base]}" if seen[base] > 1 else "")
        quote = re.sub(r"^\(\d+\) ", "", writer.cut(unit, f[6], cite)).rstrip()
        values: dict = {}
        for pair in filter(None, (v.strip() for v in f[5].split(";"))):
            k, _, v = pair.partition("=")
            values[k] = int(v) if re.fullmatch(r"\d+", v) else float(v) if re.fullmatch(r"\d+\.\d+", v) else v
        refs = refs_of(quote, article) + [law_ref(r.strip()) for r in f[7].split(";") if r.strip()]
        if article == FORM:
            refs = [law_ref(r.strip()) for r in f[7].split(";") if r.strip()]
        conditions = [re.sub("^PASS$", "the text names no actor (passive)", c.strip()) for c in f[4].split(";") if c.strip()]
        norms.append({"id": nid, "article": key, "modality": writer.MODALITY[f[1]], "addressee": writer.who(f[2]), "action": f[3],
                      "conditions": conditions, "values": values, "refs": [r for r in dict.fromkeys(refs) if r != key], "quote": quote})
        if f[0].startswith("*"):
            records.append({"provision": key, "status": "covered", "norms": [nid],
                            "note": f"Read in {ISSUE}: the norm's action names every item of the list", "issue": ISSUE})
    for name, rows in (("norms.jsonl", norms), ("coverage.jsonl", records)):
        if rows:
            (folder / name).write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows), encoding="utf8")
        else:
            (folder / name).unlink(missing_ok=True)
    print(f"{slug}: {len(norms)} norms, {len(records)} coverage records")


def main() -> int:
    writer.WHO = WHO
    acts: dict[str, list[str]] = {}
    for line in (HERE / "state_sanctions_bylaws_norms.txt").read_text(encoding="utf8").split("\n"):
        if line.startswith("@ "):
            acts[slug := line[2:]] = []
        elif line and not line.startswith("#"):
            acts[slug].append(line)
    problems = []
    for slug, lines in acts.items():
        build(slug, lines)
        problems += check_norms.check(STATE / slug, STATE / slug / "norms.jsonl")
    print("\n".join(problems) or "check_norms: no problem")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
