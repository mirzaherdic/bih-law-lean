#!/usr/bin/env python3
"""Writes norms.jsonl of the state pardon law (93/05), the state free legal aid law (83/16) and its four bylaws (MH-2941).

  python3 scripts/corpus/state_pardon_legal_aid_norms.py

The norms are written by hand, after reading each article and form, in the .txt file next to this script, in the format of
misdemeanour_bylaws_norms.py: '@ <act>' starts an act, then one line per norm: cite | modality | addressee | action | conditions |
values | quote | refs. `cite` is '4.1.a' (čl. 4 st. 1 tač. a), '3..a' (čl. 3 tač. a) or 'F ZOPP-I' (Obrazac ZOPP-I). The quote: empty,
the whole provision; '#90', a paragraph of a form; 'a...b', from the words a to the words b; pieces are joined by ' … '. Codes are in
WHO (addressees) and SHORT (words of the other fields). Run it again after a rebuild of the text. Python 3 standard library.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import misdemeanour_bylaws_norms as writer  # noqa: E402

WHO = {
    "LAW": "this Law", "RB": "this Rulebook", "DEC": "this Decision",
    "PRE": "Presidency of BiH (Predsjedništvo)", "MJ": "Ministry of Justice of BiH", "MIN": "Minister of Justice of BiH",
    "PET": "petitioner for pardon (podnosilac molbe)", "CP": "convicted person (osuđeni)", "PAR": "pardon (pomilovanje)",
    "DEL": "deletion of a conviction by pardon (brisanje osude pomilovanjem)",
    "PRI": "prison administration (uprava ustanove za izvršenje krivičnopravnih sankcija)",
    "PRC": "prison administration and first-instance court (uprava ustanove i sud koji je vodio prvostepeni postupak)",
    "COM": "Pardon Commission (Komisija za pomilovanja)",
    "OFF": "Free Legal Aid Office (Ured za pružanje besplatne pravne pomoći)", "HO": "head of the Free Legal Aid Office (rukovodilac Ureda)",
    "CS": "civil servant of the Free Legal Aid Office (državni službenik Ureda)", "AP": "applicant for legal aid (podnosilac zahtjeva)",
    "BEN": "legal aid beneficiary (korisnik besplatne pravne pomoći)", "PRO": "legal aid provider (pružalac besplatne pravne pomoći)",
    "LEG": "legal aid provider that is a lawyer (advokat - pružalac besplatne pravne pomoći)", "LA": "lawyer (advokat)", "CO": "counsel (branitelj)",
    "CAN": "candidate for the list of providers (kandidat)", "ASS": "association or foundation registered for free legal aid (udruženje, fondacija)",
    "AE": "authorised employee of an association or foundation registered for free legal aid (ovlašteni zaposlenik)",
    "BP": "body conducting the proceedings (organ pred kojim se vodi postupak)", "QC": "commission on negligent or unprofessional legal aid (komisija)",
    "BAR": "competent bar association (nadležna advokatska komora)", "APC": "Appeals Council at the Council of Ministers of BiH (Žalbeno vijeće)",
    "CM": "Council of Ministers of BiH (Vijeće ministara)", "ANY": "any person", "FLA": "free legal aid (besplatna pravna pomoć)",
    "RFLA": "right to free legal aid (pravo na besplatnu pravnu pomoć)", "SYS": "system of free legal aid (sistem besplatne pravne pomoći)",
    "HM": "adult member of the applicant's household (punoljetni član domaćinstva)",
    "AO": "person authorised by the Ministry of Justice of BiH (ovlaštena osoba)",
}
SHORT = {"PASSIVE": "the text names no actor (passive)", "ZBPP": "Zakon o pružanju besplatne pravne pomoći",
         "ZKP": "Zakon o krivičnom postupku Bosne i Hercegovine", "KZ": "Krivični zakon Bosne i Hercegovine",
         "ORG": "organised crime, economic crime and corruption (Section II)", "OTH": "all other offences within the jurisdiction of the Court (Section III)",
         "PISM": "Pravilnik o obliku i sadržaju obrazaca potrebnih u postupku ostvarivanja prava na besplatnu pravnu pomoć"}


def expand(text: str) -> str:
    return re.sub(r"\b(" + "|".join(SHORT) + r")\b", lambda m: SHORT[m[1]], text)


def listed(text: str) -> list[str]:
    return [expand(x.strip()) for x in text.split(";") if x.strip()]


def cite(key: str) -> tuple[str, str]:
    """The article as cited and the id's last part."""
    if key.startswith("F "):
        return f"Obrazac {key[2:]}", f"obrazac-{key[2:]}"
    return writer.cite(key), writer.ident(key)


def main() -> int:
    act, norms, seen, entries = "", {}, {}, {}
    for line in Path(__file__).with_suffix(".txt").read_text(encoding="utf-8").splitlines():
        if line.startswith("@ "):
            act, seen = line[2:].strip(), {}
            rows = (writer.CORPUS / act / "articles.jsonl").read_text(encoding="utf-8").splitlines()
            entries = {e["article"]: e for e in map(json.loads, rows)}
            norms[act] = []
            continue
        if not line or line.startswith("#"):
            continue
        f = [x.strip() for x in line.split(" | ")]
        if len(f) > 8 or len(f) < 4 or line.endswith(" |"):
            sys.exit(f"wrong fields: {line}")
        key, mod, who, action, conditions, values, choice, refs = f + [""] * (8 - len(f))
        article, ident = cite(key)
        seen[key] = seen.get(key, 0) + 1
        entry = entries[article.split(" st. ")[0].split(" tač. ")[0]]
        norms[act].append({
            "id": f"{act}#{ident}" + (f".{seen[key]}" if seen[key] > 1 else ""), "article": article, "modality": writer.MODALITY[mod],
            "addressee": WHO.get(who, who), "action": expand(action), "conditions": listed(conditions),
            "values": {k: writer.value(v) for k, v in (x.split("=") for x in values.split(", ") if x)}, "refs": listed(refs),
            "quote": writer.quote(entry, article, choice)})
    for name, lines in norms.items():
        (writer.CORPUS / name / "norms.jsonl").write_text("".join(json.dumps(n, ensure_ascii=False) + "\n" for n in lines), encoding="utf-8")
        print(name, len(lines), "norms")
    return 0


if __name__ == "__main__":
    sys.exit(main())
