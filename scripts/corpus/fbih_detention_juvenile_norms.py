#!/usr/bin/env python3
"""Writes norms.jsonl of five FBiH bylaws: the decrees on educational recommendations, the juvenile prison in Orašje and compensation
for unfounded detention, the house rules in detention and electronic monitoring (fbih_detention_juvenile_bylaws.py; MH-2967).

  python3 scripts/corpus/fbih_detention_juvenile_norms.py

The norms are written by hand, after reading each article, in fbih_detention_juvenile_norms.txt; the format is that of
fbih_clemency_witnesses_norms.py ('4.2.ta' is čl. 4 st. 2 tač. a). Run it again after a rebuild of the text: it overwrites the files.
"""
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
import fbih_clemency_witnesses_norms as base  # noqa: E402
import state_police_officers_norms as writer  # noqa: E402

JUVENILE_LAW = "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku"
WHO = {
    "DEC": "this Decree", "RB": "this Rulebook", "PR": "prosecutor (tužitelj)", "JJ": "juvenile judge (sudija za maloljetnike)",
    "PJ": "prosecutor or juvenile judge (tužitelj ili sudija za maloljetnike)", "GA": "guardianship authority (organ starateljstva)",
    "GAH": "head of the guardianship authority (rukovodilac organa starateljstva)",
    "GAP": "authorised person of the guardianship authority (ovlaštena osoba organa starateljstva)",
    "MD": "mediator (posrednik)", "JU": "juvenile (maloljetnik)", "IP": "injured party",
    "LR": "juvenile's legal representatives (zakonski zastupnici maloljetnika)",
    "AP": "authorised person of the institution or organisation applying the treatment (ovlašteno lice)",
    "FML": "Federal Minister of Labour and Social Policy (federalni ministar za rad i socijalnu politiku)",
    "FMJ": "Federal Minister of Justice (federalni ministar pravde)", "MJ": "Federal Ministry of Justice (Federalno ministarstvo pravde)",
    "FAO": "Federal Attorney's Office (Federalno pravobranilaštvo)",
    "FMF": "Federal Ministry of Finance (Federalno ministarstvo finansija)",
    "CT": "court (sud)", "PRI": "prison administration (ustanova za izdržavanje kazne)",
    "PD": "prison director (rukovodilac / direktor ustanove)", "PO": "prison official (službena osoba ustanove)",
    "EXP": "authorised expert of the prison (ovlašteno stručno lice ustanove)",
    "CRC": "Conditional Release Commission (Komisija za uvjetni otpust)", "CON": "convicted person (osuđeni)",
    "UA": "administration of the institution (uprava ustanove)", "DIR": "head of the institution (direktor zavoda)",
    "DE": "detainee (pritvorenik)", "GU": "guard of the institution (straža zavoda)", "DOC": "doctor of the institution (ljekar zavoda)",
    "DHW": "doctor or another health worker of the institution (ljekar ili drugi zdravstveni radnik zavoda)",
    "DUTY": "chief duty officer (glavni dežurni zavoda)", "OFF": "authorised official of the institution (ovlaštena službena osoba zavoda)",
    "OFD": "official authorised by the head of the institution (službena osoba koju ovlasti direktor zavoda)",
    "PASG": "person authorised by the head of the institution to assign detainees to rooms (osoba koju ovlasti direktor zavoda)",
    "AO": "authorised official (ovlaštena službena osoba)", "CP": "court police (sudska policija)", "CO": "counsel (branitelj)",
}
# 'člana 89. stav 1. Zakona' (in čl. 25 st. 1 'zakona') is 7/14 in the decree on recommendations; 'člana 436. stav 2. Zakona o krivičnom postupku'
FOREIGN = re.compile(r"član\w* (\d+)\.?(?: stav \(?(\d+)\)?\.?)? ([Zz]akona(?: o (?:krivičnom postupku|izvršenju (?:krivičnih )?sankcija))?)")
TITLES = {"krivičnom": "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
          "izvršenju": "Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine"}


def refs_of(text: str, article: str, last: int) -> list[str]:
    """References to the act's own articles, then those to the parent laws, by title and article."""
    foreign = []

    def take(m: re.Match) -> str:
        words = m[3].split()
        foreign.append((TITLES[words[2]] if len(words) > 2 else JUVENILE_LAW) + f" čl. {m[1]}" + (f" st. {m[2]}" if m[2] else ""))
        return "§"

    text = FOREIGN.sub(take, text)
    text = re.sub(r"tačka ([a-z]\))", r"tač. \1", text)
    items = []

    def item(m: re.Match) -> str:   # 'člana 2. tač. a) i b) ove uredbe': items of an article of one paragraph
        items.extend(f"čl. {m[1]} tač. {t}" for t in re.findall(r"([a-z])\)", m[2]))
        return "§"

    text = re.sub(r"član\w* (\d+)\. tač\. ([a-z]\)(?: i [a-z]\))*)", item, text)
    return own_refs(text, article, last) + items + foreign


def value(text: str) -> int | float | str:
    return float(text) if re.fullmatch(r"\d+\.\d+", text) else old_value(text)


own_refs, old_value = base.refs_of, base.value


def main() -> int:
    writer.WHO, base.refs_of, base.value = WHO, refs_of, value
    acts: dict[str, list[str]] = {}
    for line in Path(__file__).with_suffix(".txt").read_text(encoding="utf8").split("\n"):
        if line.startswith("@ "):
            acts[slug := line[2:]] = []
        elif line and not line.startswith("#"):
            acts[slug].append(line)
    problems = []
    for slug, lines in acts.items():
        base.build(slug, lines)
        problems += check_norms.check(base.FBIH / slug, base.FBIH / slug / "norms.jsonl")
    print("\n".join(problems) or "check_norms: no problem")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
