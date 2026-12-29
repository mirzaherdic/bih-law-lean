#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of seven FBiH acts on the confiscation of proceeds of crime, corruption and
organised crime (fbih_confiscation.py; MH-2898).

  python3 scripts/corpus/fbih_confiscation_norms.py

The norms are written by hand, after reading each article, in fbih_confiscation_norms.txt ('@ <slug>' starts an act); format and
build are those of state_police_officers_norms.py, with the addressee codes below. Run it again after a rebuild of the text: it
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

FBIH = HERE.parents[1] / "corpus" / "fbih"
ISSUE = "MH-2898"
WHO = {
    "LAW": "this Law", "RB": "this Rulebook", "DE": "this Decree", "INS": "this Instruction",
    "CT": "court (sud)", "HC": "directly higher court (neposredno viši sud)", "PR": "prosecutor (tužitelj)",
    "PJ": "judge for preliminary proceedings (sudija za prethodni postupak)",
    "HJ": "judge for the preliminary hearing (sudija za prethodno saslušanje)",
    "FED": "Federation (Federacija BiH)", "GOV": "Government of the Federation (Vlada Federacije BiH)",
    "MOJ": "Federal Ministry of Justice (Federalno ministarstvo pravde)",
    "AG": "Federal Agency for the Management of Confiscated Property (Agencija)",
    "DIR": "director of the Agency (direktor Agencije)", "OA": "official of the Agency (službeno lice Agencije)",
    "IN": "institution ordered to conduct the financial investigation (institucija koja je dobila naredbu)",
    "COM": "Commission for the valuation of confiscated property (Komisija)",
    "BC": "commission conducting the public bidding (komisija)", "PC": "president of the bidding commission (predsjednik komisije)",
    "SP": "Special Department of the Federal Prosecutor's Office (Posebni odjel tužilaštva)",
    "CDC": "Special Department of the Supreme Court (Posebni odjel suda)",
    "SD": "special deputy chief federal prosecutor (posebni zamjenik glavnog federalnog tužioca)",
    "CFP": "Chief Federal Prosecutor (glavni federalni tužitelj)",
    "FP": "federal prosecutors assigned to the Special Department (federalni tužioci)",
    "CJ": "collaborator of justice (saradnik pravosuđa)", "CP": "court police (sudska policija)", "POL": "police (policija)",
    "POA": "police bodies, administrative bodies and administrative organisations (policijski organi, organi uprave)",
    "STF": "professional associates, investigators, civil servants and employees (stručni saradnici, istražioci tužilaštva, "
           "državni službenici i namještenici)",
    "SC": "Supreme Court of the Federation (Vrhovni sud Federacije)",
    "PSC": "president of the Supreme Court of the Federation (predsjednik Vrhovnog suda Federacije)",
    "PDC": "president of the Special Department of the Court (predsjednik Posebnog odjela suda)",
    "HJPC": "High Judicial and Prosecutorial Council of BiH (Visoko sudsko i tužilačko vijeće BiH)",
}
# articles of other acts are no references within the act: those refs are written by hand
FOREIGN_CITES = re.compile(r"\b(?:član\w*|čl\.) \d+\w*\.?(?:(?:, | i )\d+\w*\.?)*(?: stava? \(?\d+\)?\.?)?(?= Krivičnog zakona| Zakona o)")
# the instruction and the decision cite points: 'tačka 40. ovog uputstva', 'tački 12. stav (3) ovog uputstva', 'tačke I ove odluke'
POINT = re.compile(r"\btačk\w+ (\d+|[IV]+)\.?(?: stav \((\d+)\))?(?= i troškove| ovog uputstva| ove odluke)")
refs_of_writer = writer.refs_of


def refs_of(text: str, article: str) -> list[str]:
    text = FOREIGN_CITES.sub("", re.sub(r"\bOv(oga?) (?=člana|zakona)", r"ov\1 ", text))   # printed 'stava 2. Ovog člana'
    points = [f"čl. {n}" + (f" st. {s}" if s else "") for n, s in POINT.findall(text)]
    points += [f"{article} st. {s}" for s in re.findall(r"\bstava? \((\d+)\) ove tačke", text)]
    text = re.sub(r"\b(čl\.|član\w*) (\d+)\. (stava? \d+)\. (tačk\w*|tač\.) ([a-z]\))", r"\1 \2. \3 \4 \5", text)
    return list(dict.fromkeys(refs_of_writer(text, article) + points))


def build(slug: str, lines: list[str]) -> None:
    writer.build(slug, lines)
    folder = FBIH / slug
    for name in ("norms.jsonl", "coverage.jsonl"):
        path = folder / name
        rows = [json.loads(line) for line in path.read_text(encoding="utf8").splitlines()]
        for row in rows:
            if "id" in row:
                row["id"] = row["id"].replace("state/", "fbih/", 1)
                row["refs"] = [r for r in dict.fromkeys(row["refs"]) if r != row["article"]]
            else:
                row["norms"] = [n.replace("state/", "fbih/", 1) for n in row["norms"]]
        if rows:
            path.write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows), encoding="utf8")
        else:
            path.unlink()


def main() -> int:
    writer.ISSUE, writer.WHO, writer.STATE, writer.refs_of = ISSUE, WHO, FBIH, refs_of
    acts: dict[str, list[str]] = {}
    for line in (HERE / "fbih_confiscation_norms.txt").read_text(encoding="utf8").split("\n"):
        if line.startswith("@ "):
            acts[slug := line[2:]] = []
        elif line and not line.startswith("#"):
            acts[slug].append(line)
    problems = []
    for slug, lines in acts.items():
        build(slug, lines)
        problems += check_norms.check(FBIH / slug, FBIH / slug / "norms.jsonl")
    print("\n".join(problems) or "check_norms: no problem")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
