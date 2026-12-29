#!/usr/bin/env python3
"""Writes norms.jsonl of the state decision on costs of criminal procedure (44/05), the rulebook on DNA samples (35/07) and the
rulebook on prisoners' and detainees' submissions (42/05) (MH-2961).

  python3 scripts/corpus/state_costs_dna_complaints_norms.py

The norms are written by hand, after reading each article, in the .txt file next to this script, in the format of
state_pardon_legal_aid_norms.py, whose writer it uses with the codes below; a value may be a decimal ("points=1.5"). Run it again
after a rebuild of the text. Python 3 standard library.
"""
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import state_pardon_legal_aid_norms as base  # noqa: E402

FOUR = "witness; expert witness; interpreter; professional person (stručno lice)"
INMATES = "detainee (pritvorenik); convicted person (zatvorenik)"
WHO = {
    "DEC": "this Decision", "RB": "this Rulebook",
    # costs of criminal procedure
    "BP": "body conducting the proceedings (organ koji vodi krivični postupak)", "CT": "court (Sud BiH)",
    "PCT": "prosecutor's office or court (Tužilaštvo, odnosno Sud)", "W4": FOUR, "WI": "witness", "EX": "expert witness",
    "IN": "interpreter (sudski tumač)", "SU": "suspect or accused (osumnjičeni, odnosno optuženi)",
    "EMP": "employed person (lice u radnom odnosu)", "SELF": "self-employed person (lice koje samostalno obavlja djelatnost)",
    "INS": "professional institution or organisation (stručna ustanova, organizacija)", "OFF": "official on official travel (službeno lice)",
    "INJ": "injured party; legal representative of the injured party", "CL": "person entitled to compensation of costs (lice koje ima pravo na naknadu)",
    "ENT": "enterprise or other organisation entitled to costs or a fee (preduzeće i druga organizacija)",
    "CO": "court-appointed counsel (branilac po službenoj dužnosti)", "LA": "lawyer (advokat)",
    # DNA samples
    "AO": "authorised official (ovlaštena službena osoba)", "DOC": "doctor of medicine of the appropriate specialisation (doktor medicine)",
    "MED": "professional person or medical employee of the appropriate specialisation (stručno lice ili zaposlenik medicinske struke)",
    "AUT": "person who carries out the autopsy (obducent)", "TAK": "person taking the sample",
    "COL": "person collecting and taking the samples (lice koje obavlja prikupljanje i uzimanje uzoraka)",
    "PRO": "prosecutor (tužitelj)", "MS": "Ministry of Security of Bosnia and Herzegovina (Ministarstvo sigurnosti BiH)",
    "LAB": "institution carrying out forensic DNA analysis (forenzička DNK laboratorija)", "ANY": "any person",
    "HOLD": "body or institution holding the samples or results",
    # submissions of prisoners and detainees
    "PR": INMATES, "ZA": "prison administration (zavod / uprava zavoda)", "DIR": "prison director (upravnik zavoda)",
    "ST": "prison staff (službenik)", "INSP": "prison inspector (inspektor)", "MJ": "Ministry of Justice of BiH (Ministarstvo pravde BiH)",
    "BC": "body or official considering the submission (primalac predstavke)",
    "JU": "president of the Court (predsjednik Suda BiH); judge for preliminary proceedings (sudija za prethodni postupak); president of the panel (predsjednik vijeća)",
}
SHORT = {
    "PASSIVE": "the text names no actor (passive)",
    "ZKP": "Zakon o krivičnom postupku Bosne i Hercegovine", "KZ": "Krivični zakon Bosne i Hercegovine",
    "ZIKS": "Zakon Bosne i Hercegovine o izvršenju krivičnih sankcija, pritvora i drugih mjera",
    "WAR": "war crimes (Section I)", "ORG": "organised crime, economic crime and corruption (Section II)",
    "OTH": "all other offences within the jurisdiction of the Court (Section III)",
    "QUASHED": "'in the case of a quashed judgment' (u slučaju ukinute presude): unclear whether this limits only the appellate panel",
}


def value(text: str):
    return float(text) if re.fullmatch(r"\d+\.\d+", text) else int(text) if text.isdigit() else text


if __name__ == "__main__":
    base.WHO, base.SHORT, base.writer.value, base.__file__ = WHO, SHORT, value, __file__
    sys.exit(base.main())
