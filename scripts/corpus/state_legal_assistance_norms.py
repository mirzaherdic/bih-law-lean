#!/usr/bin/env python3
"""Writes norms.jsonl of two state laws: international legal assistance in criminal matters, and the application of the Rome
Statute and cooperation with the International Criminal Court (MH-2894; texts: MH-2822).

  python3 scripts/corpus/state_legal_assistance_norms.py

The norms are written by hand, after reading each article, in state_legal_assistance_norms.txt ('@ <slug>' starts an act); format
and build are those of state_police_officers_norms.py, with the addressee codes below. Run it again after a rebuild of the text: it
overwrites the files.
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
ISSUE = "MH-2894"
WHO = {
    "LAW": "this Law", "CT": "court (sud)", "PR": "prosecutor (tužitelj)", "CON": "convicted person (osuđeni)",
    "MJ": "Ministry of Justice of BiH (Ministarstvo pravde BiH)", "MIN": "Minister of Justice of BiH (ministar pravde BiH)",
    "MS": "Ministry of Security of BiH (Ministarstvo sigurnosti BiH)", "CM": "Council of Ministers (Vijeće ministara BiH)",
    "PRES": "Presidency of BiH (Predsjedništvo BiH)",
    "HJPC": "High Judicial and Prosecutorial Council of BiH (Visoko sudsko i tužilačko vijeće BiH)",
    "DJ": "domestic judicial authority (domaći pravosudni organ)", "FJ": "foreign judicial authority (strani pravosudni organ)",
    "RS": "requesting state (država moliteljica)", "SS": "sentencing state (država izricanja kazne)",
    "ES": "enforcing state (država izdržavanja kazne)", "PO": "competent prosecutor's office in BiH (nadležno tužilaštvo)",
    "PBH": "Prosecutor's Office of BiH (Tužilaštvo BiH)", "CBH": "Court of BiH (Sud BiH)",
    "PJ": "judge for preliminary proceedings (sudija za prethodni postupak)",
    "HJ": "judge for the preliminary hearing (sudija za prethodno saslušanje)",
    "CP": "panel of the Court of BiH (vijeće Suda BiH)",
    "AP": "panel of the Appellate Division of the Court of BiH (vijeće Apelacionog odjeljenja Suda BiH)",
    "INT": "body of BiH competent for cooperation with Interpol (nadležni organ BiH za saradnju s Interpolom)",
    "BP": "Border Police of BiH (Granična policija BiH)",
    "FP": "police officers of the requesting state (pripadnici organa unutrašnjih poslova države moliteljice)",
    "BC": "body conducting the proceedings (organ pred kojim se vodi krivični postupak)",
    "RB": "body keeping the criminal record (organ nadležan za vođenje kaznene evidencije)",
    "EM": "entity ministries of justice (entitetska ministarstva pravde)",
    "JC": "Judicial Commission of the Brčko District (Pravosudna komisija)",
    "PRI": "prison administration (kaznenopopravna ustanova)", "CA": "convicted alien (osuđeni stranac)",
    "EX": "person whose extradition is sought (lice čije se izručenje traži)",
    "SU": "person whose surrender is sought (lice čija se predaja traži)",
    "SB": "competent state body (nadležni državni organ)", "AG": "agent of BiH (zastupnik BiH)",
    "ICC": "International Criminal Court (Međunarodni krivični sud)",
}
STATUTE = re.compile(r"\b(?:čl\.|član\w*) (\d+)\.?(?: i (\d+)\.?)?(?: stav (\d+)\.?)? Rimskog statuta")
PROCEDURE = "Zakon o krivičnom postupku Bosne i Hercegovine"
LETTERED = re.compile(r"\b(član\w* )(\d+)([a-z])\b")
AMENDING_ACT_CITES = {"čl. 94"}   # cites the articles of 58/13: the articles meant are written by hand
refs_of_police = writer.refs_of


def refs_of(text: str, article: str) -> list[str]:
    """The writer's references, with lettered articles ('člana 16a.') and those of the Rome Statute named as such."""
    statute = [r for m in STATUTE.finditer(text) for r in
               ([f"Rimski statut čl. {m[1]}" + (f" st. {m[3]}" if m[3] else "")] + ([f"Rimski statut čl. {m[2]}"] if m[2] else []))]
    if article in AMENDING_ACT_CITES:
        return []
    text = LETTERED.sub(lambda m: f"{m[1]}{ord(m[3]):03d}000{m[2]}", STATUTE.sub("", text))
    refs = [re.sub(r"čl\. (\d{3})000(\d+)", lambda m: f"čl. {m[2]}{chr(int(m[1]))}", r) for r in refs_of_police(text, article)]
    # čl. 69 of the legal assistance law means the procedure law of whichever court acts
    if re.search(r"Zakon\w* o krivičnom postupku(?!, po kojem)", text):
        refs.append(PROCEDURE)
    return refs + statute


def build(slug: str, lines: list[str]) -> None:
    writer.build(slug, lines)
    folder = STATE / slug
    path = folder / "norms.jsonl"
    norms = [json.loads(line) for line in path.read_text(encoding="utf8").splitlines()]
    for norm in norms:
        norm["refs"] = [r for r in dict.fromkeys(norm["refs"]) if r != norm["article"]]
    path.write_text("".join(json.dumps(n, ensure_ascii=False) + "\n" for n in norms), encoding="utf8")
    (folder / "coverage.jsonl").unlink()   # no review record is needed: every paragraph and item has a norm


def main() -> int:
    writer.ISSUE, writer.WHO, writer.STATE, writer.refs_of = ISSUE, WHO, STATE, refs_of
    acts: dict[str, list[str]] = {}
    for line in (HERE / "state_legal_assistance_norms.txt").read_text(encoding="utf8").split("\n"):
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
